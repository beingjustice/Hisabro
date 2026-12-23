import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/goal.dart';

class DriftGoalRepository implements GoalRepository {
  DriftGoalRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Selectable<Goal> _query({String? id}) => _db
      .customSelect(
        '''
SELECT g.id, g.name, g.target_minor, COALESCE(SUM(e.amount_minor), 0) AS saved
FROM goals g
LEFT JOIN goal_entries e ON e.goal_id = g.id AND e.deleted_at IS NULL
WHERE g.deleted_at IS NULL ${id == null ? '' : 'AND g.id = ?'}
GROUP BY g.id ORDER BY g.rowid
''',
        variables: [if (id != null) Variable(id)],
        readsFrom: {_db.goals, _db.goalEntries},
      )
      .map(
        (r) => Goal(
          id: r.read<String>('id'),
          name: r.read<String>('name'),
          targetMinor: r.read<int>('target_minor'),
          savedMinor: r.read<int>('saved'),
        ),
      );

  @override
  Stream<List<Goal>> watchAll() => _query().watch();

  @override
  Future<void> create({required String name, required int targetMinor}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('Enter a name');
    if (targetMinor <= 0) throw ArgumentError('Enter a valid amount');
    await _db
        .into(_db.goals)
        .insert(
          GoalsCompanion.insert(
            id: _uuid.v4(),
            updatedAt: DateTime.now(),
            name: trimmed,
            targetMinor: targetMinor,
          ),
        );
  }

  @override
  Future<void> add(String goalId, int amountMinor) => _db.transaction(() async {
    final goal = await _query(id: goalId).getSingle();
    if (amountMinor == 0 || goal.savedMinor + amountMinor < 0) {
      throw ArgumentError('Amount must be within what is saved');
    }
    final now = DateTime.now();
    await _db
        .into(_db.goalEntries)
        .insert(
          GoalEntriesCompanion.insert(
            id: _uuid.v4(),
            updatedAt: now,
            goalId: goalId,
            amountMinor: amountMinor,
            occurredAt: now,
          ),
        );
  });

  @override
  Future<void> delete(String id) =>
      (_db.update(_db.goals)..where((g) => g.id.equals(id))).write(
        GoalsCompanion(
          deletedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          pendingSync: const Value(true),
        ),
      );
}
