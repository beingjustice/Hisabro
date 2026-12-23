import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../transactions/domain/transaction_entry.dart';
import '../domain/debt.dart';
import '../domain/debt_repository.dart';

class DriftDebtRepository implements DebtRepository {
  DriftDebtRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Selectable<Debt> _query({String? id}) => _db
      .customSelect(
        '''
SELECT d.id, d.person, d.direction, d.note, d.due_at,
  COALESCE(SUM(t.amount_minor) FILTER (WHERE
    t.type = CASE d.direction WHEN 'lent' THEN 'moneyOut' ELSE 'moneyIn' END
  ), 0) AS principal,
  COALESCE(SUM(t.amount_minor) FILTER (WHERE
    t.type = CASE d.direction WHEN 'lent' THEN 'moneyIn' ELSE 'moneyOut' END
  ), 0) AS repaid
FROM debts d
LEFT JOIN transactions t ON t.debt_id = d.id AND t.deleted_at IS NULL
WHERE d.deleted_at IS NULL ${id == null ? '' : 'AND d.id = ?'}
GROUP BY d.id
ORDER BY d.due_at IS NULL, d.due_at, d.rowid DESC
''',
        variables: [if (id != null) Variable(id)],
        readsFrom: {_db.debts, _db.transactions},
      )
      .map(
        (row) => Debt(
          id: row.read<String>('id'),
          person: row.read<String>('person'),
          direction: DebtDirection.values.byName(row.read<String>('direction')),
          principalMinor: row.read<int>('principal'),
          repaidMinor: row.read<int>('repaid'),
          note: row.read<String>('note'),
          dueAt: row.readNullable<DateTime>('due_at'),
        ),
      );

  @override
  Stream<List<Debt>> watchAll() => _query().watch();

  @override
  Future<void> create({
    required String person,
    required DebtDirection direction,
    required int amountMinor,
    required String accountId,
    required DateTime occurredAt,
    DateTime? dueAt,
    String note = '',
  }) async {
    final name = person.trim();
    if (name.isEmpty) throw ArgumentError('Enter a name');
    if (amountMinor <= 0) throw ArgumentError('Enter a valid amount');
    final id = _uuid.v4();
    await _db.transaction(() async {
      await _db
          .into(_db.debts)
          .insert(
            DebtsCompanion.insert(
              id: id,
              updatedAt: DateTime.now(),
              person: name,
              direction: direction,
              note: Value(note.trim()),
              dueAt: Value(dueAt),
            ),
          );
      await _move(
        debtId: id,
        moneyIn: direction == DebtDirection.borrowed,
        amountMinor: amountMinor,
        accountId: accountId,
        occurredAt: occurredAt,
      );
    });
  }

  @override
  Future<void> repay({
    required String debtId,
    required int amountMinor,
    required String accountId,
    required DateTime occurredAt,
  }) => _db.transaction(() async {
    final debt = await _query(id: debtId).getSingle();
    if (amountMinor <= 0 || amountMinor > debt.outstandingMinor) {
      throw ArgumentError('Amount must be within what is still due');
    }
    await _move(
      debtId: debtId,
      moneyIn: debt.direction == DebtDirection.lent,
      amountMinor: amountMinor,
      accountId: accountId,
      occurredAt: occurredAt,
    );
  });

  Future<void> _move({
    required String debtId,
    required bool moneyIn,
    required int amountMinor,
    required String accountId,
    required DateTime occurredAt,
  }) => _db
      .into(_db.transactions)
      .insert(
        TransactionsCompanion.insert(
          id: _uuid.v4(),
          updatedAt: DateTime.now(),
          type: moneyIn ? TransactionType.moneyIn : TransactionType.moneyOut,
          amountMinor: amountMinor,
          accountId: accountId,
          debtId: Value(debtId),
          occurredAt: occurredAt,
        ),
      );

  @override
  Future<void> delete(String id) => _db.transaction(() async {
    final now = DateTime.now();
    await (_db.update(_db.debts)..where((d) => d.id.equals(id))).write(
      DebtsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        pendingSync: const Value(true),
      ),
    );
    await (_db.update(
      _db.transactions,
    )..where((t) => t.debtId.equals(id) & t.deletedAt.isNull())).write(
      TransactionsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        pendingSync: const Value(true),
      ),
    );
  });
}
