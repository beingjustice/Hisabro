import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../transactions/domain/transaction_entry.dart';
import '../domain/shopping.dart';

const _cost = '(i.quantity_milli * i.unit_price_minor + 500) / 1000';

class DriftShoppingRepository implements ShoppingRepository {
  DriftShoppingRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  @override
  Stream<List<ShoppingSpace>> watchSpaces(DateTime now) => _db
      .customSelect(
        '''
SELECT s.id, s.name, s.is_default, s.color, s.avatar,
  COALESCE(SUM(CASE WHEN t.occurred_at >= ? AND t.occurred_at < ?
    THEN t.amount_minor END), 0) AS today,
  COALESCE(SUM(t.amount_minor), 0) AS month,
  ${AppDatabase.spaceBalanceSql} AS balance
FROM shopping_spaces s
LEFT JOIN transactions t ON t.space_id = s.id AND t.deleted_at IS NULL
  AND t.type = 'expense' AND t.occurred_at >= ? AND t.occurred_at < ?
WHERE s.deleted_at IS NULL
GROUP BY s.id ORDER BY s.is_default DESC, s.rowid
''',
        variables: [
          Variable(DateTime(now.year, now.month, now.day)),
          Variable(DateTime(now.year, now.month, now.day + 1)),
          Variable(DateTime(now.year, now.month)),
          Variable(DateTime(now.year, now.month + 1)),
        ],
        readsFrom: {_db.shoppingSpaces, _db.transactions, _db.accounts},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            ShoppingSpace(
              id: r.read<String>('id'),
              name: r.read<String>('name'),
              isDefault: r.read<bool>('is_default'),
              balanceMinor: r.read<int>('balance'),
              todayMinor: r.read<int>('today'),
              monthMinor: r.read<int>('month'),
              color: r.readNullable<String>('color'),
              avatar: r.readNullable<String>('avatar'),
            ),
        ],
      );

  static String _name(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('Enter a name');
    return trimmed;
  }

  @override
  Future<void> createSpace(String name, {String? color, String? avatar}) => _db
      .into(_db.shoppingSpaces)
      .insert(
        ShoppingSpacesCompanion.insert(
          id: _uuid.v4(),
          updatedAt: DateTime.now(),
          name: _name(name),
          color: Value(color),
          avatar: Value(avatar),
        ),
      );

  @override
  Future<void> updateSpace(
    String id, {
    required String name,
    required String? color,
    required String? avatar,
  }) => (_db.update(_db.shoppingSpaces)..where((s) => s.id.equals(id))).write(
    ShoppingSpacesCompanion(
      name: Value(_name(name)),
      color: Value(color),
      avatar: Value(avatar),
      updatedAt: Value(DateTime.now()),
      pendingSync: const Value(true),
    ),
  );

  @override
  Future<void> deleteSpace(String id) => _db.transaction(() async {
    final fallback = await _db.defaultSpaceId();
    if (id == fallback) throw StateError('This space cannot be deleted');
    final now = DateTime.now();
    await (_db.update(
      _db.transactions,
    )..where((t) => t.spaceId.equals(id))).write(
      TransactionsCompanion(
        spaceId: Value(fallback),
        updatedAt: Value(now),
        pendingSync: const Value(true),
      ),
    );
    await (_db.update(_db.shoppingSpaces)..where((s) => s.id.equals(id))).write(
      ShoppingSpacesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        pendingSync: const Value(true),
      ),
    );
    await (_db.update(
      _db.shoppingLists,
    )..where((l) => l.spaceId.equals(id) & l.deletedAt.isNull())).write(
      ShoppingListsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        pendingSync: const Value(true),
      ),
    );
  });

  Selectable<ShoppingList> _lists(String where, List<Variable> variables) => _db
      .customSelect(
        '''
SELECT l.id, l.space_id, s.name AS space_name, l.day, l.name,
  t.account_id,
  COUNT(i.id) AS items, COUNT(i.unit_price_minor) AS bought,
  COALESCE(SUM($_cost), 0) AS total
FROM shopping_lists l
JOIN shopping_spaces s ON s.id = l.space_id
LEFT JOIN shopping_items i ON i.list_id = l.id AND i.deleted_at IS NULL
LEFT JOIN transactions t ON t.id = l.transaction_id AND t.deleted_at IS NULL
WHERE l.deleted_at IS NULL AND $where
GROUP BY l.id ORDER BY l.day DESC, l.rowid
''',
        variables: variables,
        readsFrom: {
          _db.shoppingSpaces,
          _db.shoppingLists,
          _db.shoppingItems,
          _db.transactions,
        },
      )
      .map(
        (r) => ShoppingList(
          id: r.read<String>('id'),
          spaceId: r.read<String>('space_id'),
          spaceName: r.read<String>('space_name'),
          day: r.read<DateTime>('day'),
          totalMinor: r.read<int>('total'),
          itemCount: r.read<int>('items'),
          boughtCount: r.read<int>('bought'),
          accountId: r.readNullable<String>('account_id'),
          name: r.readNullable<String>('name'),
        ),
      );

  @override
  Stream<List<ShoppingList>> watchMonth(String spaceId, DateTime month) =>
      _lists('l.space_id = ? AND l.day >= ? AND l.day < ?', [
        Variable(spaceId),
        Variable(DateTime(month.year, month.month)),
        Variable(DateTime(month.year, month.month + 1)),
      ]).watch();

  @override
  Stream<ShoppingList?> watchList(String listId) =>
      _lists('l.id = ?', [Variable(listId)]).watchSingleOrNull();

  @override
  Future<List<ShoppingList>> listsOn(String spaceId, DateTime day) => _lists(
    'l.space_id = ? AND l.day = ?',
    [Variable(spaceId), Variable(DateTime(day.year, day.month, day.day))],
  ).get();

  Selectable<ShoppingItem> _items(String listId) =>
      (_db.select(_db.shoppingItems)
            ..where((i) => i.listId.equals(listId) & i.deletedAt.isNull())
            ..orderBy([(i) => OrderingTerm.asc(i.rowId)]))
          .map(
            (r) => ShoppingItem(
              id: r.id,
              name: r.name,
              quantityMilli: r.quantityMilli,
              unit: r.unit,
              unitPriceMinor: r.unitPriceMinor,
            ),
          );

  @override
  Future<List<ShoppingItem>> items(String listId) => _items(listId).get();

  @override
  Stream<List<ShoppingItem>> watchItems(String listId) =>
      _items(listId).watch();

  @override
  Future<String> openDay(String spaceId, DateTime day) =>
      _db.transaction(() async {
        final lists = await _onDay(spaceId, day);
        final list =
            lists.where((l) => l.name == null).firstOrNull ?? lists.firstOrNull;
        return list?.id ?? await _insertList(spaceId, day, null);
      });

  Future<List<ShoppingListRow>> _onDay(String spaceId, DateTime day) =>
      (_db.select(_db.shoppingLists)
            ..where(
              (l) =>
                  l.spaceId.equals(spaceId) &
                  l.day.equals(DateTime(day.year, day.month, day.day)) &
                  l.deletedAt.isNull(),
            )
            ..orderBy([(l) => OrderingTerm.asc(l.rowId)]))
          .get();

  Future<String> _insertList(String spaceId, DateTime day, String? name) async {
    final id = _uuid.v4();
    await _db
        .into(_db.shoppingLists)
        .insert(
          ShoppingListsCompanion.insert(
            id: id,
            updatedAt: DateTime.now(),
            spaceId: spaceId,
            day: DateTime(day.year, day.month, day.day),
            name: Value(name),
          ),
        );
    return id;
  }

  /// [name] as it is stored, unless another of [lists] has it. Backups join
  /// lists of the same day and name, so a name must be used once.
  static String? _freeName(String name, List<ShoppingListRow> lists) {
    final trimmed = name.trim();
    final stored = trimmed.isEmpty ? null : trimmed;
    if (lists.any((l) => l.name == stored)) {
      throw ArgumentError(
        stored == null
            ? 'Enter a name'
            : 'This day already has a list with this name',
      );
    }
    return stored;
  }

  @override
  Future<String> createList(String spaceId, DateTime day, {String name = ''}) =>
      _db.transaction(() async {
        final lists = await _onDay(spaceId, day);
        var free = name;
        if (name.trim().isEmpty && lists.isNotEmpty) {
          var number = lists.length;
          do {
            free = 'List {number}'.trArgs({'number': ++number});
          } while (lists.any((l) => l.name == free));
        }
        return _insertList(spaceId, day, _freeName(free, lists));
      });

  @override
  Future<void> renameList(String listId, String name) =>
      _db.transaction(() async {
        final list = await (_db.select(
          _db.shoppingLists,
        )..where((l) => l.id.equals(listId))).getSingle();
        final others = [
          for (final l in await _onDay(list.spaceId, list.day))
            if (l.id != listId) l,
        ];
        final stored = _freeName(name, others);
        await (_db.update(
          _db.shoppingLists,
        )..where((l) => l.id.equals(listId))).write(
          ShoppingListsCompanion(
            name: Value(stored),
            updatedAt: Value(DateTime.now()),
            pendingSync: const Value(true),
          ),
        );
        await _writeExpense(
          listId,
          TransactionsCompanion(note: Value(stored ?? 'Bazar')),
        );
      });

  @override
  Future<void> saveItem(String listId, ShoppingItem item) async {
    final price = item.unitPriceMinor;
    if (item.quantityMilli <= 0) throw ArgumentError('Enter a valid quantity');
    if (price != null && price <= 0) throw ArgumentError('Enter a valid price');
    final row = ShoppingItemsCompanion(
      id: Value(item.id ?? _uuid.v4()),
      listId: Value(listId),
      name: Value(_name(item.name)),
      quantityMilli: Value(item.quantityMilli),
      unit: Value(item.unit),
      unitPriceMinor: Value(price),
      updatedAt: Value(DateTime.now()),
      pendingSync: const Value(true),
    );
    final list = await (_db.select(
      _db.shoppingLists,
    )..where((l) => l.id.equals(listId))).getSingle();
    await _db.spendFrom(list.spaceId, () async {
      if (item.id == null) {
        await _db.into(_db.shoppingItems).insert(row);
      } else {
        await (_db.update(
          _db.shoppingItems,
        )..where((i) => i.id.equals(item.id!))).write(row);
      }
      await _updateExpense(listId);
    });
  }

  @override
  Future<void> deleteItem(String listId, String itemId) =>
      _db.transaction(() async {
        final now = DateTime.now();
        await (_db.update(
          _db.shoppingItems,
        )..where((i) => i.id.equals(itemId))).write(
          ShoppingItemsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            pendingSync: const Value(true),
          ),
        );
        await _updateExpense(listId);
      });

  @override
  Future<void> payFrom(String listId, String accountId) =>
      _db.transaction(() async {
        final list = await _lists('l.id = ?', [Variable(listId)]).getSingle();
        if (list.isRecorded) {
          await _writeExpense(
            listId,
            TransactionsCompanion(accountId: Value(accountId)),
          );
        } else if (list.totalMinor > 0) {
          await _record(list, accountId);
        }
      });

  /// The account last used for this space's bazar, else the first account.
  Future<String> _usualAccount(String spaceId) async {
    final row = await _db
        .customSelect(
          '''
SELECT a.id FROM accounts a
LEFT JOIN (
  SELECT t.account_id, MAX(l.day) AS day FROM shopping_lists l
  JOIN transactions t ON t.id = l.transaction_id AND t.deleted_at IS NULL
  WHERE l.space_id = ? AND l.deleted_at IS NULL GROUP BY t.account_id
) used ON used.account_id = a.id
WHERE a.deleted_at IS NULL
ORDER BY used.day DESC NULLS LAST, a.rowid LIMIT 1
''',
          variables: [Variable(spaceId)],
        )
        .getSingle();
    return row.read<String>('id');
  }

  Future<void> _record(ShoppingList list, String accountId) async {
    final category =
        await (_db.select(_db.categories)
              ..where(
                (c) =>
                    c.deletedAt.isNull() & c.iconKey.equals(groceriesIconKey),
              )
              ..limit(1))
            .getSingleOrNull();
    final now = DateTime.now();
    final day = list.day;
    final isToday =
        day.year == now.year && day.month == now.month && day.day == now.day;
    final id = _uuid.v4();
    await _db
        .into(_db.transactions)
        .insert(
          TransactionsCompanion.insert(
            id: id,
            updatedAt: now,
            type: TransactionType.expense,
            amountMinor: list.totalMinor,
            accountId: accountId,
            categoryId: Value(category?.id),
            spaceId: Value(list.spaceId),
            note: Value(list.name ?? 'Bazar'),
            occurredAt: isToday
                ? now
                : DateTime(day.year, day.month, day.day, 12),
          ),
        );
    await _link(list.id, id);
  }

  Future<void> _link(String listId, String? transactionId) =>
      (_db.update(_db.shoppingLists)..where((l) => l.id.equals(listId))).write(
        ShoppingListsCompanion(
          transactionId: Value(transactionId),
          updatedAt: Value(DateTime.now()),
          pendingSync: const Value(true),
        ),
      );

  /// Keeps the list's expense equal to its bought total.
  Future<void> _updateExpense(String listId) async {
    final list = await _lists('l.id = ?', [Variable(listId)]).getSingle();
    if (!list.isRecorded) {
      if (list.totalMinor > 0) {
        await _record(list, await _usualAccount(list.spaceId));
      }
      return;
    }
    if (list.totalMinor == 0) {
      await _removeExpense(listId);
      await _link(listId, null);
      return;
    }
    await _writeExpense(
      listId,
      TransactionsCompanion(amountMinor: Value(list.totalMinor)),
    );
  }

  Future<void> _removeExpense(String listId) => _writeExpense(
    listId,
    TransactionsCompanion(deletedAt: Value(DateTime.now())),
  );

  Future<void> _writeExpense(String listId, TransactionsCompanion row) async {
    final list = await (_db.select(
      _db.shoppingLists,
    )..where((l) => l.id.equals(listId))).getSingle();
    final id = list.transactionId;
    if (id == null) return;
    await (_db.update(
      _db.transactions,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      row.copyWith(
        updatedAt: Value(DateTime.now()),
        pendingSync: const Value(true),
      ),
    );
  }

  @override
  Future<void> deleteList(String listId) => _db.transaction(() async {
    await _removeExpense(listId);
    final now = DateTime.now();
    await (_db.update(
      _db.shoppingLists,
    )..where((l) => l.id.equals(listId))).write(
      ShoppingListsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        pendingSync: const Value(true),
      ),
    );
  });
}
