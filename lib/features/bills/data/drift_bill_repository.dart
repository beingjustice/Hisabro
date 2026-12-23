import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../transactions/domain/transaction_entry.dart';
import '../domain/bill.dart';

class DriftBillRepository implements BillRepository {
  DriftBillRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  @override
  Stream<List<Bill>> watchAll() {
    final query = _db.select(_db.bills)
      ..where((b) => b.deletedAt.isNull() & b.dueAt.isNotNull())
      ..orderBy([(b) => OrderingTerm.asc(b.dueAt)]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          Bill(
            id: r.id,
            name: r.name,
            amountMinor: r.amountMinor,
            repeat: r.repeat,
            dueAt: r.dueAt!,
            remind: r.remind,
          ),
      ],
    );
  }

  @override
  Future<void> save(Bill bill) async {
    final name = bill.name.trim();
    if (name.isEmpty) throw ArgumentError('Enter a name');
    if (bill.amountMinor <= 0) throw ArgumentError('Enter a valid amount');
    final due = bill.dueAt;
    final id = bill.id;
    final old = id == null
        ? null
        : await (_db.select(
            _db.bills,
          )..where((b) => b.id.equals(id))).getSingle();
    final row = BillsCompanion(
      id: Value(id ?? _uuid.v4()),
      name: Value(name),
      amountMinor: Value(bill.amountMinor),
      repeat: Value(bill.repeat),
      dueAt: Value(DateTime(due.year, due.month, due.day)),
      // An unchanged date keeps its original day of the month.
      anchorDay: old != null && old.dueAt == due
          ? const Value.absent()
          : Value(due.day),
      remind: Value(bill.remind),
      updatedAt: Value(DateTime.now()),
      pendingSync: const Value(true),
    );
    if (id == null) {
      await _db.into(_db.bills).insert(row);
    } else {
      await (_db.update(_db.bills)..where((b) => b.id.equals(id))).write(row);
    }
  }

  @override
  Future<void> pay(
    String billId, {
    required int amountMinor,
    required String accountId,
    String? spaceId,
  }) async {
    final space = spaceId ?? await _db.defaultSpaceId();
    await _db.spendFrom(space, () async {
      if (amountMinor <= 0) throw ArgumentError('Enter a valid amount');
      final bill = await (_db.select(
        _db.bills,
      )..where((b) => b.id.equals(billId))).getSingle();
      final due = bill.dueAt;
      if (due == null) throw StateError('This bill is already paid');
      final category =
          await (_db.select(_db.categories)
                ..where(
                  (c) =>
                      c.deletedAt.isNull() &
                      c.type.equalsValue(TransactionType.expense),
                )
                ..orderBy([(c) => OrderingTerm.desc(c.iconKey.equals('bills'))])
                ..limit(1))
              .getSingleOrNull();
      final now = DateTime.now();
      await _db
          .into(_db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: _uuid.v4(),
              updatedAt: now,
              type: TransactionType.expense,
              amountMinor: amountMinor,
              accountId: accountId,
              categoryId: Value(category?.id),
              spaceId: Value(space),
              note: Value(bill.name),
              occurredAt: now,
            ),
          );
      await (_db.update(_db.bills)..where((b) => b.id.equals(billId))).write(
        BillsCompanion(
          dueAt: Value(bill.repeat.next(due, bill.anchorDay)),
          updatedAt: Value(now),
          pendingSync: const Value(true),
        ),
      );
    });
  }

  @override
  Future<void> delete(String id) =>
      (_db.update(_db.bills)..where((b) => b.id.equals(id))).write(
        BillsCompanion(
          deletedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          pendingSync: const Value(true),
        ),
      );
}
