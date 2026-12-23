import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../transactions/domain/transaction_entry.dart';
import '../domain/budget.dart';

class DriftBudgetRepository implements BudgetRepository {
  DriftBudgetRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<CategoryBudget>> watchMonth(DateTime month) => _db
      .customSelect(
        '''
SELECT c.id, c.name, c.icon_key,
  (SELECT b.limit_minor FROM budgets b
    WHERE b.category_id = c.id AND b.deleted_at IS NULL) AS limit_minor,
  (SELECT COALESCE(SUM(t.amount_minor), 0) FROM transactions t
    WHERE t.category_id = c.id AND t.type = 'expense'
      AND t.deleted_at IS NULL
      AND t.occurred_at >= ? AND t.occurred_at < ?) AS spent
FROM categories c
WHERE c.deleted_at IS NULL AND c.type = 'expense'
ORDER BY limit_minor IS NULL, c.rowid
''',
        variables: [
          Variable(DateTime(month.year, month.month)),
          Variable(DateTime(month.year, month.month + 1)),
        ],
        readsFrom: {_db.categories, _db.budgets, _db.transactions},
      )
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            CategoryBudget(
              category: TxCategory(
                id: row.read<String>('id'),
                name: row.read<String>('name'),
                type: TransactionType.expense,
                iconKey: row.read<String>('icon_key'),
              ),
              spentMinor: row.read<int>('spent'),
              limitMinor: row.readNullable<int>('limit_minor'),
            ),
        ],
      );

  @override
  Future<void> setLimit(String categoryId, int? limitMinor) async {
    if (limitMinor != null && limitMinor <= 0) {
      throw ArgumentError('Enter a valid amount');
    }
    final now = DateTime.now();
    await _db.transaction(() async {
      final changed =
          await (_db.update(_db.budgets)..where(
                (b) => b.categoryId.equals(categoryId) & b.deletedAt.isNull(),
              ))
              .write(
                BudgetsCompanion(
                  limitMinor: limitMinor == null
                      ? const Value.absent()
                      : Value(limitMinor),
                  deletedAt: Value(limitMinor == null ? now : null),
                  updatedAt: Value(now),
                  pendingSync: const Value(true),
                ),
              );
      if (changed == 0 && limitMinor != null) {
        await _db
            .into(_db.budgets)
            .insert(
              BudgetsCompanion.insert(
                id: const Uuid().v4(),
                updatedAt: now,
                categoryId: categoryId,
                limitMinor: limitMinor,
              ),
            );
      }
    });
  }
}
