import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/account.dart';
import '../domain/account_repository.dart';

class DriftAccountRepository implements AccountRepository {
  DriftAccountRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Account>> watchAll() => _db
      .customSelect(
        '''
SELECT a.id, a.name, a.type, a.opening_balance_minor,
  a.opening_balance_minor + COALESCE((
    SELECT SUM(CASE
      WHEN t.type IN ('income', 'moneyIn') THEN t.amount_minor
      WHEN t.type = 'transfer' AND t.to_account_id = a.id THEN t.amount_minor
      ELSE -t.amount_minor END)
    FROM transactions t
    WHERE t.deleted_at IS NULL
      AND (t.account_id = a.id OR t.to_account_id = a.id)
  ), 0) AS balance_minor
FROM accounts a
WHERE a.deleted_at IS NULL
ORDER BY a.rowid
''',
        readsFrom: {_db.accounts, _db.transactions},
      )
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            Account(
              id: row.read<String>('id'),
              name: row.read<String>('name'),
              type: AccountType.values.byName(row.read<String>('type')),
              openingBalanceMinor: row.read<int>('opening_balance_minor'),
              balanceMinor: row.read<int>('balance_minor'),
            ),
        ],
      );

  @override
  Future<void> create({
    required String name,
    required AccountType type,
    required int openingBalanceMinor,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('Enter an account name');
    await _db
        .into(_db.accounts)
        .insert(
          AccountsCompanion.insert(
            id: const Uuid().v4(),
            updatedAt: DateTime.now(),
            name: trimmed,
            type: type,
            openingBalanceMinor: openingBalanceMinor,
          ),
        );
  }

  @override
  Future<void> update(
    String id, {
    required String name,
    required AccountType type,
    int? balanceMinor,
  }) => _db.transaction(() async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('Enter an account name');
    final now = (await watchAll().first).firstWhere((a) => a.id == id);
    await (_db.update(_db.accounts)..where((a) => a.id.equals(id))).write(
      AccountsCompanion(
        name: Value(trimmed),
        type: Value(type),
        openingBalanceMinor: balanceMinor == null
            ? const Value.absent()
            : Value(now.openingBalanceMinor + balanceMinor - now.balanceMinor),
        updatedAt: Value(DateTime.now()),
        pendingSync: const Value(true),
      ),
    );
  });
}
