import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' show Hash;
import 'package:cryptography/dart.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../shopping/domain/shopping.dart';

const _settingsTable = 'backup_settings';

/// Copying the database out, and joining another phone's copy into it.
extension DatabaseBackup on AppDatabase {
  static const _skipped = 'pending_sync';

  static String _values(TableInfo table, [String prefix = '']) => [
    for (final c in table.$columns)
      if (c.$name != _skipped) 'quote($prefix"${c.$name}")',
  ].join(" || ',' || ");

  /// Whether the user has written anything yet.
  Future<bool> get isUntouched async {
    final row = await customSelect('''
SELECT (SELECT COUNT(*) FROM transactions) + (SELECT COUNT(*) FROM debts)
  + (SELECT COUNT(*) FROM budgets) + (SELECT COUNT(*) FROM shopping_lists)
  + (SELECT COUNT(*) FROM bills) + (SELECT COUNT(*) FROM goals)
  + (SELECT COUNT(*) FROM shopping_spaces) - 1
  + (SELECT COUNT(*) FROM accounts) - 1
  + (SELECT COUNT(*) FROM accounts WHERE opening_balance_minor <> 0) AS n
''').getSingle();
    return row.read<int>('n') == 0;
  }

  /// The same for two phones exactly when they hold the same records.
  Future<String> fingerprint() async {
    final records = BytesBuilder(copy: false);
    for (final table in allTables) {
      records.add(utf8.encode('${table.actualTableName}\n'));
      final rows = await customSelect(
        'SELECT ${_values(table)} AS v FROM ${table.actualTableName} '
        'ORDER BY id',
      ).get();
      for (final r in rows) {
        records.add(utf8.encode('${r.read<String>('v')}\n'));
      }
    }
    final hash = await _sha256(records.takeBytes());
    return [for (final b in hash.bytes) b.toRadixString(16).padLeft(2, '0')]
        .join();
  }

  Future<void> _attached(String path, Future<void> Function() work) async {
    await customStatement('ATTACH DATABASE ? AS other', [path]);
    try {
      await work();
    } finally {
      await customStatement('DETACH DATABASE other');
    }
  }

  /// Writes a complete copy to [path], which must not exist yet.
  Future<void> copyTo(String path, String settings) async {
    await customStatement('VACUUM INTO ?', [path]);
    await _attached(path, () async {
      await customStatement(
        'CREATE TABLE other.$_settingsTable (json TEXT NOT NULL)',
      );
      await customStatement('INSERT INTO other.$_settingsTable VALUES (?)', [
        settings,
      ]);
    });
  }

  /// Joins the copy at [path] into this database and returns its settings.
  /// Nothing is lost: every record of both sides stays, and one changed on both
  /// keeps the later change. Deletions count as changes.
  Future<String?> mergeFrom(String path) async {
    // Opening it upgrades a copy made by an older version of the app.
    final other = AppDatabase(NativeDatabase(File(path)));
    try {
      await other.defaultSpaceId();
    } finally {
      await other.close();
    }
    String? settings;
    final before = await _changes();
    await _attached(path, () async {
      final hasSettings = await customSelect(
        "SELECT 1 FROM other.sqlite_master WHERE name = '$_settingsTable'",
      ).get();
      if (hasSettings.isNotEmpty) {
        settings = (await customSelect(
          'SELECT json FROM other.$_settingsTable',
        ).getSingleOrNull())?.read<String>('json');
      }
      await transaction(() async {
        // Rows may arrive before the rows they refer to.
        await customStatement('PRAGMA defer_foreign_keys = ON');
        final balances = await _adoptBuiltIns();
        for (final table in allTables) {
          await _mergeTable(table);
        }
        final now = _seconds(DateTime.now());
        for (final MapEntry(:key, :value) in balances.entries) {
          await customStatement(
            'UPDATE accounts SET opening_balance_minor = '
            'opening_balance_minor + ?, updated_at = ? WHERE id = ?',
            [value, now, key],
          );
        }
        await _keepOneBudgetEach(now);
        await _joinSameLists(now);
      });
    });
    // Only for real changes, because each one starts another backup.
    if (await _changes() != before) markTablesUpdated(allTables);
    return settings;
  }

  /// How many rows this connection has written since it was opened.
  Future<int> _changes() async => (await customSelect(
    'SELECT total_changes() AS n',
  ).getSingle()).read<int>('n');

  static int _seconds(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

  Future<void> _mergeTable(TableInfo table) async {
    final name = table.actualTableName;
    final columns = [for (final c in table.$columns) '"${c.$name}"'];
    await customStatement('''
INSERT INTO main.$name (${columns.join(', ')})
SELECT ${columns.join(', ')} FROM other.$name WHERE true ORDER BY rowid
ON CONFLICT(id) DO UPDATE SET
  ${columns.map((c) => '$c = excluded.$c').join(', ')}
WHERE excluded.updated_at > $name.updated_at
  OR (excluded.updated_at = $name.updated_at
    AND ${_values(table, 'excluded.')} > ${_values(table, '$name.')})
''');
  }

  /// Every install creates its own Personal space, Cash account and categories.
  /// When the copy comes from another install, this side takes over the copy's
  /// ones. Returns opening balances to add, by account.
  Future<Map<String, int>> _adoptBuiltIns() async {
    final ids = await customSelect(
      'SELECT (SELECT id FROM main.shopping_spaces WHERE is_default) AS mine, '
      '(SELECT id FROM other.shopping_spaces WHERE is_default) AS theirs',
    ).getSingle();
    if (ids.read<String>('mine') == ids.read<String>('theirs')) return const {};

    Future<List<QueryRow>> pairs(String table, String same, [String? value]) =>
        customSelect('''
SELECT m.id AS mine, ${value ?? 0} AS value,
  (SELECT o.id FROM other.$table o WHERE o.deleted_at IS NULL AND $same
    ORDER BY o.rowid LIMIT 1) AS theirs
FROM main.$table m WHERE m.deleted_at IS NULL
''').get();

    final balances = <String, int>{};
    for (final (table, same, value, uses) in [
      (
        'shopping_spaces',
        'o.is_default = m.is_default AND (m.is_default OR o.name = m.name)',
        null,
        [('transactions', 'space_id'), ('shopping_lists', 'space_id')],
      ),
      (
        'categories',
        'o.name = m.name AND o.type = m.type',
        null,
        [('transactions', 'category_id'), ('budgets', 'category_id')],
      ),
      (
        'accounts',
        'o.name = m.name AND o.type = m.type',
        'm.opening_balance_minor',
        [('transactions', 'account_id'), ('transactions', 'to_account_id')],
      ),
    ]) {
      for (final row in await pairs(table, same, value)) {
        final mine = row.read<String>('mine');
        final theirs = row.readNullable<String>('theirs');
        if (theirs == null || theirs == mine) continue;
        for (final (user, column) in uses) {
          await customStatement(
            'UPDATE main.$user SET $column = ? WHERE $column = ?',
            [theirs, mine],
          );
        }
        await customStatement('DELETE FROM main.$table WHERE id = ?', [mine]);
        final balance = row.read<int>('value');
        if (balance != 0) {
          balances.update(theirs, (b) => b + balance, ifAbsent: () => balance);
        }
      }
    }
    return balances;
  }

  Future<void> _keepOneBudgetEach(int now) => customStatement(
    '''
UPDATE budgets SET deleted_at = ?1, updated_at = ?1
WHERE deleted_at IS NULL AND EXISTS (SELECT 1 FROM budgets b
  WHERE b.category_id = budgets.category_id AND b.deleted_at IS NULL
    AND (b.updated_at, b.id) > (budgets.updated_at, budgets.id))
''',
    [now],
  );

  /// Two phones may each have started the list for a day. Their items move to
  /// one list with one expense. Lists with different names stay apart.
  Future<void> _joinSameLists(int now) async {
    final doubles = await customSelect('''
SELECT space_id, day, name, MIN(id) AS id FROM shopping_lists
WHERE deleted_at IS NULL GROUP BY space_id, day, name HAVING COUNT(*) > 1
''').get();
    for (final d in doubles) {
      final id = d.read<String>('id');
      final lists = await customSelect(
        '''
SELECT l.id, t.id AS expense FROM shopping_lists l
LEFT JOIN transactions t ON t.id = l.transaction_id AND t.deleted_at IS NULL
WHERE l.deleted_at IS NULL AND l.space_id = ? AND l.day = ? AND l.name IS ?
ORDER BY l.id
''',
        variables: [
          Variable(d.read<String>('space_id')),
          Variable(d.read<int>('day')),
          Variable(d.readNullable<String>('name')),
        ],
      ).get();
      final expenses = [
        for (final l in lists) ?l.readNullable<String>('expense'),
      ];
      for (final l in lists.skip(1)) {
        final extra = l.read<String>('id');
        await customStatement(
          'UPDATE shopping_items SET list_id = ?, updated_at = ? '
          'WHERE list_id = ?',
          [id, now, extra],
        );
        await customStatement(
          'UPDATE shopping_lists SET deleted_at = ?2, updated_at = ?2 '
          'WHERE id = ?1',
          [extra, now],
        );
      }
      if (expenses.isEmpty) continue;
      await customStatement(
        'UPDATE shopping_lists SET transaction_id = ?, updated_at = ? '
        'WHERE id = ?',
        [expenses.first, now, id],
      );
      await customStatement(
        '''
UPDATE transactions SET updated_at = ?, amount_minor = (
  SELECT SUM((quantity_milli * unit_price_minor + 500) / 1000)
  FROM shopping_items WHERE list_id = ? AND deleted_at IS NULL)
WHERE id = ?
''',
        [now, id, expenses.first],
      );
      for (final e in expenses.skip(1)) {
        await customStatement(
          'UPDATE transactions SET deleted_at = ?2, updated_at = ?2 '
          'WHERE id = ?1',
          [e, now],
        );
      }
    }
  }

  /// Names of the photos that are still in use: receipts and the pictures of
  /// spaces, which are kept in the same folder.
  Future<Set<String>> photoNames() async => {
    for (final r in await customSelect(
      'SELECT receipt_name AS n FROM transactions '
      'WHERE receipt_name IS NOT NULL AND deleted_at IS NULL '
      "UNION SELECT substr(avatar, ${ShoppingSpace.photoPrefix.length + 1}) "
      'FROM shopping_spaces WHERE deleted_at IS NULL '
      "AND avatar LIKE '${ShoppingSpace.photoPrefix}%'",
    ).get())
      r.read<String>('n'),
  };
}

/// Away from the user interface, which must not wait for thousands of records.
Future<Hash> _sha256(Uint8List bytes) =>
    Isolate.run(() => const DartSha256().hashSync(bytes));

String temporaryName() => 'hisabro-${const Uuid().v4()}.sqlite';
