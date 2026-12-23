import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/transaction_entry.dart';
import '../domain/transaction_repository.dart';

class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<TransactionEntry>> watchAll({int? limit, String? debtId}) {
    final from = _db.alias(_db.accounts, 'from_account');
    final to = _db.alias(_db.accounts, 'to_account');
    final t = _db.transactions;
    final c = _db.categories;
    final d = _db.debts;
    final l = _db.shoppingLists;
    final s = _db.shoppingSpaces;
    final query =
        _db.select(t).join([
            innerJoin(from, from.id.equalsExp(t.accountId)),
            leftOuterJoin(to, to.id.equalsExp(t.toAccountId)),
            leftOuterJoin(c, c.id.equalsExp(t.categoryId)),
            leftOuterJoin(d, d.id.equalsExp(t.debtId)),
            leftOuterJoin(s, s.id.equalsExp(t.spaceId)),
            leftOuterJoin(
              l,
              l.transactionId.equalsExp(t.id) & l.deletedAt.isNull(),
            ),
          ])
          ..where(t.deletedAt.isNull())
          ..orderBy([
            OrderingTerm.desc(t.occurredAt),
            OrderingTerm.desc(t.rowId),
          ]);
    if (limit != null) query.limit(limit);
    if (debtId != null) query.where(t.debtId.equals(debtId));
    return query.watch().map(
      (rows) => rows.map((row) {
        final tx = row.readTable(t);
        final category = row.readTableOrNull(c);
        return TransactionEntry(
          id: tx.id,
          type: tx.type,
          amountMinor: tx.amountMinor,
          accountId: tx.accountId,
          accountName: row.readTable(from).name,
          toAccountId: tx.toAccountId,
          toAccountName: row.readTableOrNull(to)?.name,
          categoryId: tx.categoryId,
          categoryName: category?.name,
          categoryIconKey: category?.iconKey,
          debtId: tx.debtId,
          spaceId: tx.spaceId,
          spaceName: row.readTableOrNull(s)?.name,
          receiptName: tx.receiptName,
          shoppingListId: row.readTableOrNull(l)?.id,
          person: row.readTableOrNull(d)?.person,
          note: tx.note,
          occurredAt: tx.occurredAt,
        );
      }).toList(),
    );
  }

  @override
  Stream<List<TxCategory>> watchCategories() {
    final query = _db.select(_db.categories)
      ..where((c) => c.deletedAt.isNull())
      ..orderBy([(c) => OrderingTerm.asc(c.rowId)]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          TxCategory(id: r.id, name: r.name, type: r.type, iconKey: r.iconKey),
      ],
    );
  }

  @override
  Stream<MonthSummary> watchMonth(DateTime month) {
    final t = _db.transactions;
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    final income = t.amountMinor.sum(
      filter: t.type.equalsValue(TransactionType.income),
    );
    final expense = t.amountMinor.sum(
      filter: t.type.equalsValue(TransactionType.expense),
    );
    final returned = t.amountMinor.sum(
      filter: t.type.equalsValue(TransactionType.returned),
    );
    final query = _db.selectOnly(t)
      ..addColumns([income, expense, returned])
      ..where(
        t.deletedAt.isNull() &
            t.occurredAt.isBiggerOrEqualValue(start) &
            t.occurredAt.isSmallerThanValue(end),
      );
    return query.watchSingle().map(
      (row) => MonthSummary(
        incomeMinor: (row.read(income) ?? 0) - (row.read(returned) ?? 0),
        expenseMinor: row.read(expense) ?? 0,
      ),
    );
  }

  @override
  Future<void> save(TransactionDraft draft) async {
    final error = draft.validate();
    if (error != null) throw ArgumentError(error);
    final isTransfer = draft.type == TransactionType.transfer;
    final spaceId = isTransfer
        ? null
        : draft.spaceId ?? await _db.defaultSpaceId();
    final row = TransactionsCompanion(
      type: Value(draft.type),
      amountMinor: Value(draft.amountMinor),
      accountId: Value(draft.accountId),
      toAccountId: Value(isTransfer ? draft.toAccountId : null),
      categoryId: Value(isTransfer ? null : draft.categoryId),
      spaceId: Value(spaceId),
      note: Value(draft.note.trim()),
      receiptName: Value(draft.receiptName),
      occurredAt: Value(draft.occurredAt),
      updatedAt: Value(DateTime.now()),
      pendingSync: const Value(true),
    );
    Future<void> write() async {
      final id = draft.id;
      if (id == null) {
        await _db
            .into(_db.transactions)
            .insert(row.copyWith(id: Value(const Uuid().v4())));
      } else {
        await _update(id, row);
      }
    }

    final isReturn = draft.type == TransactionType.returned;
    await (isReturn || draft.type == TransactionType.expense
        ? _db.spendFrom(spaceId!, write, isReturn: isReturn)
        : write());
  }

  @override
  Future<void> delete(String id) => _setDeleted(id, DateTime.now());

  @override
  Future<void> restore(String id) => _setDeleted(id, null);

  Future<void> _setDeleted(String id, DateTime? at) => _update(
    id,
    TransactionsCompanion(
      deletedAt: Value(at),
      updatedAt: Value(DateTime.now()),
      pendingSync: const Value(true),
    ),
  );

  Future<void> _update(String id, TransactionsCompanion row) async {
    final count = await (_db.update(
      _db.transactions,
    )..where((t) => t.id.equals(id))).write(row);
    if (count == 0) throw StateError('This transaction no longer exists');
  }
}
