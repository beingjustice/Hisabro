import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../features/accounts/domain/account.dart';
import '../../features/bills/domain/bill.dart';
import '../../features/debts/domain/debt.dart';
import '../../features/shopping/domain/shopping.dart';
import '../../features/transactions/domain/not_enough_money.dart';
import '../../features/transactions/domain/transaction_entry.dart';

part 'app_database.g.dart';

/// Columns every synced table needs. Rows are soft-deleted so a deletion can
/// reach the server and other devices.
mixin SyncedTable on Table {
  TextColumn get id => text()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AccountRow')
class Accounts extends Table with SyncedTable {
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get type => textEnum<AccountType>()();
  IntColumn get openingBalanceMinor => integer()();
}

@DataClassName('CategoryRow')
class Categories extends Table with SyncedTable {
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get type => textEnum<TransactionType>()();
  TextColumn get iconKey => text()();
}

@DataClassName('DebtRow')
class Debts extends Table with SyncedTable {
  TextColumn get person => text().withLength(min: 1, max: 60)();
  TextColumn get direction => textEnum<DebtDirection>()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get dueAt => dateTime().nullable()();
}

/// A monthly spending limit. At most one live row per category.
@DataClassName('BudgetRow')
class Budgets extends Table with SyncedTable {
  TextColumn get categoryId => text().references(Categories, #id)();
  IntColumn get limitMinor => integer()();
}

@DataClassName('TransactionRow')
@TableIndex(name: 'transactions_occurred_at', columns: {#occurredAt})
class Transactions extends Table with SyncedTable {
  TextColumn get type => textEnum<TransactionType>()();
  IntColumn get amountMinor => integer()();
  TextColumn get accountId => text().references(Accounts, #id)();
  @ReferenceName('incomingTransfers')
  TextColumn get toAccountId => text().nullable().references(Accounts, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get receiptName => text().nullable()();
  TextColumn get debtId => text().nullable().references(Debts, #id)();

  /// Set for income and expenses. Transfers and debts belong to no space.
  TextColumn get spaceId => text().nullable().references(ShoppingSpaces, #id)();
  DateTimeColumn get occurredAt => dateTime()();

  @override
  List<String> get customConstraints => ['CHECK (amount_minor > 0)'];
}

@DataClassName('ShoppingSpaceRow')
class ShoppingSpaces extends Table with SyncedTable {
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// True for the one space that always exists.
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  /// What the user chose to tell spaces apart, see [ShoppingSpace].
  TextColumn get color => text().nullable()();
  TextColumn get avatar => text().nullable()();
}

/// One day's shopping in a space, optionally recorded as an expense.
@DataClassName('ShoppingListRow')
class ShoppingLists extends Table with SyncedTable {
  TextColumn get spaceId => text().references(ShoppingSpaces, #id)();
  DateTimeColumn get day => dateTime()();

  /// Tells apart the lists of one day. The usual list of a day has none.
  TextColumn get name => text().withLength(min: 1, max: 60).nullable()();
  TextColumn get transactionId =>
      text().nullable().references(Transactions, #id)();
}

@DataClassName('ShoppingItemRow')
class ShoppingItems extends Table with SyncedTable {
  TextColumn get listId => text().references(ShoppingLists, #id)();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  IntColumn get quantityMilli => integer()();
  TextColumn get unit => textEnum<ShoppingUnit>()();
  IntColumn get unitPriceMinor => integer().nullable()();
}

/// [dueAt] is null once a one-time bill is paid.
@DataClassName('BillRow')
class Bills extends Table with SyncedTable {
  TextColumn get name => text().withLength(min: 1, max: 60)();
  IntColumn get amountMinor => integer()();
  TextColumn get repeat => textEnum<BillRepeat>()();
  DateTimeColumn get dueAt => dateTime().nullable()();
  IntColumn get anchorDay => integer()();
  BoolColumn get remind => boolean()();
}

@DataClassName('GoalRow')
class Goals extends Table with SyncedTable {
  TextColumn get name => text().withLength(min: 1, max: 60)();
  IntColumn get targetMinor => integer()();
}

@DataClassName('GoalEntryRow')
class GoalEntries extends Table with SyncedTable {
  TextColumn get goalId => text().references(Goals, #id)();
  IntColumn get amountMinor => integer()();
  DateTimeColumn get occurredAt => dateTime()();
}

@DriftDatabase(
  tables: [
    Accounts,
    Categories,
    Debts,
    Budgets,
    Transactions,
    ShoppingSpaces,
    ShoppingLists,
    ShoppingItems,
    Bills,
    Goals,
    GoalEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'hisabro'));

  /// 6 changed no table. It added [TransactionType.returned], which older
  /// versions of the app cannot read from a backup.
  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seed();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(debts);
        await m.createTable(budgets);
        await m.addColumn(transactions, transactions.debtId);
      }
      if (from < 3) {
        await m.createTable(shoppingSpaces);
        await m.createTable(shoppingLists);
        await m.createTable(shoppingItems);
        await m.createTable(bills);
        await m.createTable(goals);
        await m.createTable(goalEntries);
      }
      if (from < 4) {
        await m.addColumn(transactions, transactions.receiptName);
      }
      // Before the step to 5, which writes to the table as it is now.
      if (from >= 3 && from < 7) {
        await m.addColumn(shoppingSpaces, shoppingSpaces.color);
        await m.addColumn(shoppingSpaces, shoppingSpaces.avatar);
      }
      if (from >= 3 && from < 8) {
        await m.addColumn(shoppingLists, shoppingLists.name);
      }
      if (from < 5) {
        // A database older than 3 got the current table just above.
        if (from >= 3) {
          await m.addColumn(shoppingSpaces, shoppingSpaces.isDefault);
        }
        await m.addColumn(transactions, transactions.spaceId);
        await _moveIntoSpaces();
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Money left in space `s`: its income minus its expenses. The default space
  /// also holds what belongs to no other space, which is the accounts' opening
  /// balances and debts, so all spaces together equal all accounts.
  static const spaceBalanceSql = '''
(SELECT COALESCE(SUM(CASE WHEN t.type IN ('income', 'moneyIn')
    THEN t.amount_minor ELSE -t.amount_minor END), 0)
  FROM transactions t
  WHERE t.deleted_at IS NULL AND t.type <> 'transfer'
    AND (t.space_id = s.id OR (s.is_default AND t.space_id IS NULL)))
+ CASE WHEN s.is_default THEN (SELECT COALESCE(SUM(a.opening_balance_minor), 0)
    FROM accounts a WHERE a.deleted_at IS NULL) ELSE 0 END''';

  Future<int> _spaceBalance(String id) async => (await customSelect(
    'SELECT $spaceBalanceSql AS balance FROM shopping_spaces s WHERE s.id = ?',
    variables: [Variable(id)],
  ).getSingle()).read<int>('balance');

  /// Runs [write], and undoes it with [NotEnoughMoney] when it takes more than
  /// the space has. Changes that make a shortage smaller are allowed. Spending
  /// is only limited in the default space; the others may go below zero.
  Future<T> spendFrom<T>(
    String spaceId,
    Future<T> Function() write, {
    bool isReturn = false,
  }) => transaction(() async {
    if (!isReturn && spaceId != await defaultSpaceId()) return write();
    final before = await _spaceBalance(spaceId);
    final result = await write();
    final after = await _spaceBalance(spaceId);
    if (after < 0 && after < before) {
      throw NotEnoughMoney(-after, isReturn: isReturn);
    }
    return result;
  });

  Future<String> defaultSpaceId() async => (await (select(
    shoppingSpaces,
  )..where((s) => s.isDefault.equals(true))).getSingle()).id;

  Future<String> _createDefaultSpace() async {
    final id = const Uuid().v4();
    await into(shoppingSpaces).insert(
      ShoppingSpacesCompanion.insert(
        id: id,
        updatedAt: DateTime.now(),
        name: 'Personal',
        isDefault: const Value(true),
      ),
    );
    return id;
  }

  /// Before version 5 income and expenses had no space, and priced bazar lists
  /// were left out of the balance until the user recorded them.
  Future<void> _moveIntoSpaces() async {
    final personal = await _createDefaultSpace();
    await customStatement('''
UPDATE transactions SET note = 'Bazar', pending_sync = 1,
  space_id = (SELECT l.space_id FROM shopping_lists l
    JOIN shopping_spaces s ON s.id = l.space_id AND s.deleted_at IS NULL
    WHERE l.transaction_id = transactions.id LIMIT 1)
WHERE id IN (SELECT transaction_id FROM shopping_lists
  WHERE transaction_id IS NOT NULL)
''');
    await customStatement(
      "UPDATE transactions SET space_id = ?, pending_sync = 1 "
      "WHERE space_id IS NULL AND type IN ('income', 'expense')",
      [personal],
    );
    final unrecorded = await customSelect('''
SELECT l.id, l.space_id, l.day,
  SUM((i.quantity_milli * i.unit_price_minor + 500) / 1000) AS total,
  (SELECT id FROM accounts WHERE deleted_at IS NULL
    ORDER BY rowid LIMIT 1) AS account_id,
  (SELECT id FROM categories WHERE deleted_at IS NULL
    AND icon_key = 'groceries' ORDER BY rowid LIMIT 1) AS category_id
FROM shopping_lists l
JOIN shopping_items i ON i.list_id = l.id AND i.deleted_at IS NULL
LEFT JOIN transactions t ON t.id = l.transaction_id AND t.deleted_at IS NULL
WHERE l.deleted_at IS NULL AND t.id IS NULL
GROUP BY l.id HAVING total > 0
''').get();
    final now = DateTime.now();
    for (final row in unrecorded) {
      final accountId = row.readNullable<String>('account_id');
      if (accountId == null) return;
      final id = const Uuid().v4();
      await into(transactions).insert(
        TransactionsCompanion.insert(
          id: id,
          updatedAt: now,
          type: TransactionType.expense,
          amountMinor: row.read<int>('total'),
          accountId: accountId,
          categoryId: Value(row.readNullable<String>('category_id')),
          spaceId: Value(row.read<String>('space_id')),
          note: const Value('Bazar'),
          occurredAt: row.read<DateTime>('day').add(const Duration(hours: 12)),
        ),
      );
      await customStatement(
        'UPDATE shopping_lists SET transaction_id = ?, pending_sync = 1 '
        'WHERE id = ?',
        [id, row.read<String>('id')],
      );
    }
  }

  /// Empties the app, as if it was just installed.
  Future<void> startOver() => transaction(() async {
    await customStatement('PRAGMA defer_foreign_keys = ON');
    for (final table in allTables) {
      await delete(table).go();
    }
    await _seed();
  });

  Future<void> _seed() async {
    await _createDefaultSpace();
    const uuid = Uuid();
    final now = DateTime.now();
    const expense = TransactionType.expense;
    const income = TransactionType.income;
    const defaults = [
      ('Groceries', expense, 'groceries'),
      ('Food', expense, 'food'),
      ('Transport', expense, 'transport'),
      ('Bills', expense, 'bills'),
      ('Rent', expense, 'home'),
      ('Health', expense, 'health'),
      ('Education', expense, 'education'),
      ('Shopping', expense, 'shopping'),
      ('Other', expense, 'other'),
      ('Salary', income, 'salary'),
      ('Business', income, 'business'),
      ('Gift', income, 'gift'),
      ('Other', income, 'other'),
    ];
    await batch((b) {
      b.insert(
        accounts,
        AccountsCompanion.insert(
          id: uuid.v4(),
          updatedAt: now,
          name: 'Cash',
          type: AccountType.cash,
          openingBalanceMinor: 0,
        ),
      );
      b.insertAll(categories, [
        for (final (name, type, icon) in defaults)
          CategoriesCompanion.insert(
            id: uuid.v4(),
            updatedAt: now,
            name: name,
            type: type,
            iconKey: icon,
          ),
      ]);
    });
  }
}
