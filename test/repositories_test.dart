import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/core/database/app_database.dart';
import 'package:hisabro/features/accounts/data/drift_account_repository.dart';
import 'package:hisabro/features/accounts/domain/account.dart';
import 'package:hisabro/features/transactions/data/drift_transaction_repository.dart';
import 'package:hisabro/features/transactions/domain/transaction_entry.dart';

void main() {
  late AppDatabase db;
  late DriftAccountRepository accounts;
  late DriftTransactionRepository transactions;
  late Account cash, bank;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    accounts = DriftAccountRepository(db);
    transactions = DriftTransactionRepository(db);
    await accounts.create(
      name: ' Bank ',
      type: AccountType.bank,
      openingBalanceMinor: 100000,
    );
    [cash, bank] = await accounts.watchAll().first;
  });

  tearDown(() => db.close());

  Future<Map<String, int>> balances() async => {
    for (final a in await accounts.watchAll().first) a.name: a.balanceMinor,
  };

  Future<TransactionDraft> draft(
    TransactionType type,
    int amount, {
    DateTime? at,
  }) async {
    final categories = await transactions.watchCategories().first;
    final isTransfer = type == TransactionType.transfer;
    return TransactionDraft(
      type: type,
      amountMinor: amount,
      accountId: bank.id,
      toAccountId: isTransfer ? cash.id : null,
      categoryId: isTransfer
          ? null
          : categories.firstWhere((c) => c.type == type).id,
      occurredAt: at ?? DateTime(2026, 5, 10),
    );
  }

  test('balances follow income, expense and transfer', () async {
    expect(await balances(), {'Cash': 0, 'Bank': 100000});
    await transactions.save(await draft(TransactionType.income, 5000));
    await transactions.save(await draft(TransactionType.expense, 2000));
    await transactions.save(await draft(TransactionType.transfer, 30000));
    expect(await balances(), {'Cash': 30000, 'Bank': 73000});
  });

  test('editing, deleting and restoring keep the balance right', () async {
    await transactions.save(await draft(TransactionType.expense, 2000));
    final saved = (await transactions.watchAll().first).single;
    await transactions.save(
      (await draft(TransactionType.expense, 500)).copyWith(id: saved.id),
    );
    expect((await balances())['Bank'], 99500);
    await transactions.delete(saved.id);
    expect((await balances())['Bank'], 100000);
    expect(await transactions.watchAll().first, isEmpty);
    await transactions.restore(saved.id);
    expect((await balances())['Bank'], 99500);
  });

  test('month summary respects month edges and ignores transfers', () async {
    for (final at in [
      DateTime(2026, 4, 30, 23, 59),
      DateTime(2026, 5),
      DateTime(2026, 5, 31, 23, 59),
      DateTime(2026, 6),
    ]) {
      await transactions.save(
        await draft(TransactionType.expense, 100, at: at),
      );
    }
    await transactions.save(await draft(TransactionType.transfer, 900));
    expect(
      await transactions.watchMonth(DateTime(2026, 5)).first,
      const MonthSummary(incomeMinor: 0, expenseMinor: 200),
    );
  });

  test('invalid drafts are rejected', () async {
    final transfer = await draft(TransactionType.transfer, 100);
    final expense = await draft(TransactionType.expense, 100);
    for (final bad in [
      transfer.copyWith(toAccountId: bank.id),
      transfer.copyWith(toAccountId: null),
      expense.copyWith(amountMinor: 0),
      expense.copyWith(categoryId: null),
    ]) {
      await expectLater(transactions.save(bad), throwsArgumentError);
    }
    expect(await transactions.watchAll().first, isEmpty);
  });

  test('correcting an account balance keeps its history', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final accounts = DriftAccountRepository(db);
    final transactions = DriftTransactionRepository(db);
    final cash = (await accounts.watchAll().first).single;
    final food = (await transactions.watchCategories().first).firstWhere(
      (c) => c.name == 'Food',
    );
    await accounts.update(
      cash.id,
      name: cash.name,
      type: cash.type,
      balanceMinor: 10000,
    );
    await transactions.save(
      TransactionDraft(
        type: TransactionType.expense,
        amountMinor: 2500,
        accountId: cash.id,
        categoryId: food.id,
        occurredAt: DateTime(2026, 5, 10),
      ),
    );
    Future<int> balance() async =>
        (await accounts.watchAll().first).single.balanceMinor;
    expect(await balance(), 7500);
    await accounts.update(cash.id, name: 'Purse', type: cash.type);
    expect(await balance(), 7500);
    await accounts.update(
      cash.id,
      name: 'Purse',
      type: cash.type,
      balanceMinor: 80000,
    );
    expect(await balance(), 80000);
    final entry = (await transactions.watchAll().first).single;
    expect((entry.amountMinor, entry.spaceName), (2500, 'Personal'));
  });
}
