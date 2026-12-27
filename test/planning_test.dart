import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/core/database/app_database.dart';
import 'package:hisabro/features/accounts/data/drift_account_repository.dart';
import 'package:hisabro/features/accounts/domain/account.dart';
import 'package:hisabro/features/bills/data/drift_bill_repository.dart';
import 'package:hisabro/features/budgets/data/drift_budget_repository.dart';
import 'package:hisabro/features/debts/data/drift_debt_repository.dart';
import 'package:hisabro/features/debts/domain/debt.dart';
import 'package:hisabro/features/goals/data/drift_goal_repository.dart';
import 'package:hisabro/features/shopping/data/drift_shopping_repository.dart';
import 'package:hisabro/features/shopping/domain/shopping.dart';
import 'package:hisabro/features/transactions/data/drift_transaction_repository.dart';
import 'package:hisabro/features/transactions/domain/transaction_entry.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final day = DateTime(2026, 5, 10);

  Future<int> balance(AppDatabase db) async =>
      (await DriftAccountRepository(db).watchAll().first).first.balanceMinor;

  Future<String> cashId(AppDatabase db) async =>
      (await DriftAccountRepository(db).watchAll().first).first.id;

  test('borrowing, repaying and deleting move the balance', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final debts = DriftDebtRepository(db);
    final account = await cashId(db);
    await debts.create(
      person: ' Karim ',
      direction: DebtDirection.borrowed,
      amountMinor: 1000,
      accountId: account,
      occurredAt: day,
      dueAt: day,
    );
    expect(await balance(db), 1000);
    final id = (await debts.watchAll().first).single.id;
    Future<void> repay(int amount) => debts.repay(
      debtId: id,
      amountMinor: amount,
      accountId: account,
      occurredAt: day,
    );
    await repay(400);
    await expectLater(repay(601), throwsArgumentError);
    await expectLater(repay(0), throwsArgumentError);
    var debt = (await debts.watchAll().first).single;
    expect(debt.person, 'Karim');
    expect(debt.dueAt, day);
    expect(debt.outstandingMinor, 600);
    expect(debt.isOverdue(day), isFalse);
    expect(debt.isOverdue(DateTime(2026, 5, 11)), isTrue);
    expect(await balance(db), 600);

    await repay(600);
    debt = (await debts.watchAll().first).single;
    expect(debt.isSettled, isTrue);
    expect(await balance(db), 0);

    await debts.delete(id);
    expect(await debts.watchAll().first, isEmpty);
    expect(await DriftTransactionRepository(db).watchAll().first, isEmpty);
  });

  test('budgets count only this month and keep one limit', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final budgets = DriftBudgetRepository(db);
    final transactions = DriftTransactionRepository(db);
    final account = await cashId(db);
    final category = (await transactions.watchCategories().first).first;
    await DriftAccountRepository(db).update(
      account,
      name: 'Cash',
      type: AccountType.cash,
      balanceMinor: 10000,
    );
    for (final at in [DateTime(2026, 4, 30), day, DateTime(2026, 6)]) {
      await transactions.save(
        TransactionDraft(
          type: TransactionType.expense,
          amountMinor: 700,
          accountId: account,
          categoryId: category.id,
          occurredAt: at,
        ),
      );
    }
    await budgets.setLimit(category.id, 5000);
    await budgets.setLimit(category.id, 6000);
    var row = (await budgets.watchMonth(day).first).first;
    expect(
      (row.category.id, row.spentMinor, row.limitMinor),
      (category.id, 700, 6000),
    );
    await budgets.setLimit(category.id, null);
    row = (await budgets.watchMonth(day).first).first;
    expect(row.limitMinor, isNull);
    await budgets.setLimit(category.id, 100);
    expect((await budgets.watchMonth(day).first).first.limitMinor, 100);
  });

  test('upgrading a version 1 database keeps existing data', () async {
    const synced =
        'id TEXT NOT NULL PRIMARY KEY, updated_at INTEGER NOT NULL, '
        'deleted_at INTEGER, pending_sync INTEGER NOT NULL DEFAULT 1';
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
CREATE TABLE accounts ($synced, name TEXT NOT NULL, type TEXT NOT NULL,
  opening_balance_minor INTEGER NOT NULL);
CREATE TABLE categories ($synced, name TEXT NOT NULL, type TEXT NOT NULL,
  icon_key TEXT NOT NULL);
CREATE TABLE transactions ($synced, type TEXT NOT NULL,
  amount_minor INTEGER NOT NULL,
  account_id TEXT NOT NULL REFERENCES accounts (id),
  to_account_id TEXT REFERENCES accounts (id),
  category_id TEXT REFERENCES categories (id),
  note TEXT NOT NULL DEFAULT '', occurred_at INTEGER NOT NULL,
  CHECK (amount_minor > 0));
INSERT INTO accounts VALUES ('a', 0, NULL, 1, 'Cash', 'cash', 10000);
INSERT INTO categories VALUES ('c', 0, NULL, 1, 'Food', 'expense', 'food');
INSERT INTO transactions VALUES
  ('t', 0, NULL, 1, 'expense', 2500, 'a', NULL, 'c', 'lunch', 1778400000);
PRAGMA user_version = 1;
''');
        },
      ),
    );
    addTearDown(db.close);
    expect(await balance(db), 7500);
    final entry = (await DriftTransactionRepository(
      db,
    ).watchAll().first).single;
    expect(entry.receiptName, isNull);
    expect(
      (entry.note, entry.categoryName, entry.debtId, entry.spaceName),
      ('lunch', 'Food', null, 'Personal'),
    );
    await DriftDebtRepository(db).create(
      person: 'Rahim',
      direction: DebtDirection.lent,
      amountMinor: 500,
      accountId: 'a',
      occurredAt: day,
    );
    expect(await balance(db), 7000);
    final shopping = DriftShoppingRepository(db);
    await shopping.createSpace('Basha');
    expect(
      [for (final s in await shopping.watchSpaces(day).first) s.name],
      ['Personal', 'Basha'],
    );
    expect(await DriftBillRepository(db).watchAll().first, isEmpty);
    expect(await DriftGoalRepository(db).watchAll().first, isEmpty);
  });

  test('upgrading from version 4 puts bazar and entries in spaces', () async {
    final folder = Directory.systemTemp.createTempSync('hisabro');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/old.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    final shopping = DriftShoppingRepository(old);
    await shopping.createSpace('Basha');
    final basha = (await shopping.watchSpaces(day).first).last.id;
    final transactions = DriftTransactionRepository(old);
    final income = (await transactions.watchCategories().first).firstWhere(
      (c) => c.type == TransactionType.income,
    );
    await transactions.save(
      TransactionDraft(
        type: TransactionType.income,
        amountMinor: 10000,
        accountId: await cashId(old),
        categoryId: income.id,
        spaceId: basha,
        occurredAt: day,
      ),
    );
    Future<void> list(DateTime date, int? price) async => shopping.saveItem(
      await shopping.openDay(basha, date),
      ShoppingItem(
        name: 'Rice',
        quantityMilli: 1500,
        unit: ShoppingUnit.kg,
        unitPriceMinor: price,
      ),
    );
    await list(day, 1000);
    await list(DateTime(2026, 5, 11), 3000);
    await list(DateTime(2026, 5, 12), null);
    await old.close();
    // Take the file back to version 4, with the second list not recorded.
    final raw = sqlite3.open(file.path);
    raw.execute('''
PRAGMA foreign_keys = OFF;
DELETE FROM transactions WHERE amount_minor = 4500 OR type = 'income';
UPDATE shopping_lists SET transaction_id = NULL
  WHERE transaction_id NOT IN (SELECT id FROM transactions);
UPDATE transactions SET note = 'Bazar · Basha';
ALTER TABLE transactions DROP COLUMN space_id;
DELETE FROM shopping_spaces WHERE is_default = 1;
ALTER TABLE shopping_spaces DROP COLUMN is_default;
ALTER TABLE shopping_spaces DROP COLUMN color;
ALTER TABLE shopping_spaces DROP COLUMN avatar;
ALTER TABLE shopping_lists DROP COLUMN name;
PRAGMA user_version = 4;
''');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(await balance(db), -6000);
    final spaces = await DriftShoppingRepository(db).watchSpaces(day).first;
    expect(
      [for (final s in spaces) (s.name, s.monthMinor, s.balanceMinor)],
      [('Personal', 0, 0), ('Basha', 6000, -6000)],
    );
    final entries = await DriftTransactionRepository(db).watchAll().first;
    expect(
      [for (final e in entries) (e.note, e.spaceName, e.amountMinor)],
      [('Bazar', 'Basha', 4500), ('Bazar', 'Basha', 1500)],
    );
    expect(entries.every((e) => e.shoppingListId != null), isTrue);
  });

  test('upgrading from version 6 keeps the spaces', () async {
    final folder = Directory.systemTemp.createTempSync('hisabro');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/old.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    await DriftShoppingRepository(old).createSpace('Basha');
    await old.close();
    final raw = sqlite3.open(file.path);
    raw.execute('''
ALTER TABLE shopping_spaces DROP COLUMN color;
ALTER TABLE shopping_spaces DROP COLUMN avatar;
ALTER TABLE shopping_lists DROP COLUMN name;
PRAGMA user_version = 6;
''');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final shopping = DriftShoppingRepository(db);
    final basha = (await shopping.watchSpaces(day).first).last;
    expect((basha.name, basha.color, basha.avatar), ('Basha', null, null));
    await shopping.updateSpace(
      basha.id,
      name: 'Basha',
      color: 'teal',
      avatar: 'home',
    );
    expect((await shopping.watchSpaces(day).first).last.color, 'teal');
  });

  test('upgrading from version 7 keeps the bazar lists', () async {
    final folder = Directory.systemTemp.createTempSync('hisabro');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/old.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    final personal = await old.defaultSpaceId();
    final list = await DriftShoppingRepository(old).openDay(personal, day);
    await old.close();
    sqlite3.open(file.path)
      ..execute('''
ALTER TABLE shopping_lists DROP COLUMN name;
PRAGMA user_version = 7;
''')
      ..close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final shopping = DriftShoppingRepository(db);
    expect(await shopping.openDay(personal, day), list);
    await shopping.createList(personal, day, name: 'Evening');
    expect(
      [for (final l in await shopping.listsOn(personal, day)) l.name],
      [null, 'Evening'],
    );
  });
}
