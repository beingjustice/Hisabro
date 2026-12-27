import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/core/database/app_database.dart';
import 'package:hisabro/features/accounts/data/drift_account_repository.dart';
import 'package:hisabro/features/accounts/domain/account.dart';
import 'package:hisabro/features/backup/data/backup_service.dart';
import 'package:hisabro/features/backup/data/database_backup.dart';
import 'package:hisabro/features/backup/data/google_drive.dart';
import 'package:hisabro/features/backup/domain/cloud.dart';
import 'package:hisabro/features/shopping/data/drift_shopping_repository.dart';
import 'package:hisabro/features/shopping/domain/shopping.dart';
import 'package:hisabro/features/transactions/data/drift_transaction_repository.dart';
import 'package:hisabro/features/transactions/domain/transaction_entry.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

class FakeCloud implements CloudStore {
  final files = <String, (CloudFile, Uint8List)>{};
  var _clock = DateTime.utc(2026, 1, 1);
  bool offline = false;
  final downloads = <String>[];
  Future<void> Function()? beforeUpload;
  void Function(String name)? onDelete;

  Iterable<CloudFile> get backups =>
      files.values.map((f) => f.$1).where((f) => f.name == 'backup');

  @override
  Future<List<CloudFile>> list() async {
    if (offline) throw BackupProblem.offline;
    return [for (final f in files.values) f.$1];
  }

  @override
  Future<Uint8List> download(String id) async {
    final (file, bytes) = files[id]!;
    downloads.add(file.name);
    return bytes;
  }

  @override
  Future<CloudFile> upload(
    String name,
    Uint8List bytes, {
    Map<String, String> properties = const {},
  }) async {
    if (name == 'backup') {
      final hook = beforeUpload;
      beforeUpload = null;
      await hook?.call();
    }
    _clock = _clock.add(const Duration(seconds: 1));
    final file = CloudFile(
      id: '${files.length + 1}',
      name: name,
      createdAt: _clock,
      properties: properties,
    );
    files[file.id] = (file, bytes);
    return file;
  }

  @override
  Future<void> delete(String id) async {
    final gone = files.remove(id);
    if (gone != null) onDelete?.call(gone.$1.name);
  }
}

class Phone {
  Phone(this.db, this.folder, this.preferences)
    : service = BackupService(
        db: db,
        preferences: preferences,
        temporary: folder,
        receipts: Directory(p.join(folder.path, 'receipts')),
        sounds: Directory(p.join(folder.path, 'sounds')),
      );

  final AppDatabase db;
  final Directory folder;
  final SharedPreferences preferences;
  final BackupService service;

  Future<void> earn(int amount, {String? space, String? receipt}) async {
    final transactions = DriftTransactionRepository(db);
    final accounts = await DriftAccountRepository(db).watchAll().first;
    final categories = await transactions.watchCategories().first;
    await transactions.save(
      TransactionDraft(
        type: TransactionType.income,
        amountMinor: amount,
        accountId: accounts.first.id,
        categoryId: categories.firstWhere((c) => c.name == 'Salary').id,
        spaceId: space ?? await db.defaultSpaceId(),
        occurredAt: DateTime(2026, 5, 10),
        receiptName: receipt,
      ),
    );
  }

  Future<int> total() async => (await DriftAccountRepository(
    db,
  ).watchAll().first).fold<int>(0, (sum, a) => sum + a.balanceMinor);

  Future<int> count(String table) async =>
      (await db
              .customSelect(
                'SELECT COUNT(*) AS n FROM $table WHERE deleted_at IS NULL',
              )
              .getSingle())
          .read<int>('n');
}

/// Every phone needs its own settings, which the real class shares.
class _Settings extends Fake implements SharedPreferences {
  final values = <String, Object>{};
  @override
  Object? get(String key) => values[key];
  @override
  String? getString(String key) => values[key] as String?;
  @override
  int? getInt(String key) => values[key] as int?;
  @override
  Future<bool> setString(String key, String value) async {
    values[key] = value;
    return true;
  }

  @override
  Future<bool> setInt(String key, int value) async {
    values[key] = value;
    return true;
  }

  @override
  Future<bool> remove(String key) async => values.remove(key) != null;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory folder;
  late FakeCloud cloud;
  final open = <AppDatabase>[];

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('hisabro-test');
    cloud = FakeCloud();
  });
  tearDown(() async {
    for (final db in open) {
      await db.close();
    }
    open.clear();
    await folder.delete(recursive: true);
  });

  Future<Phone> phone() async {
    final own = await Directory(p.join(folder.path, 'p${open.length}'))
        .create();
    final db = AppDatabase(NativeDatabase(File(p.join(own.path, 'db.sqlite'))));
    open.add(db);
    return Phone(db, own, _Settings());
  }

  test('signing in on a new phone brings everything back', () async {
    final old = await phone();
    final receipts = await Directory(p.join(old.folder.path, 'receipts'))
        .create();
    await File(p.join(receipts.path, 'a.jpg')).writeAsString('photo');
    final sounds = await Directory(p.join(old.folder.path, 'sounds')).create();
    await File(p.join(sounds.path, 'My song.mp3')).writeAsString('song');
    await old.earn(5000, receipt: 'a.jpg');
    await File(p.join(receipts.path, 'b.jpg')).writeAsString('avatar');
    await DriftShoppingRepository(old.db)
        .createSpace('Basha', color: 'rose', avatar: 'photo:b.jpg');
    await DriftAccountRepository(old.db).create(
      name: 'bKash',
      type: AccountType.mobileWallet,
      openingBalanceMinor: 700,
    );
    old.preferences
      ..setString('theme_mode', 'dark')
      ..setString(
        'alarms',
        jsonEncode([
          {
            'soundUri': 'content://com.hisabro.hisabro.alarm_sounds/sounds/My%20song.mp3',
          },
        ]),
      );
    expect(await old.service.sync(cloud), isFalse);
    final sent = cloud.files.length;
    await old.service.sync(cloud);
    expect(cloud.files, hasLength(sent), reason: 'nothing changed');

    final fresh = await phone();
    expect(await fresh.service.sync(cloud), isTrue);
    expect(await fresh.total(), 5700);
    expect(await fresh.db.fingerprint(), await old.db.fingerprint());
    expect(await fresh.count('shopping_spaces'), 2);
    expect(await fresh.count('accounts'), 2);
    expect(await fresh.count('categories'), 13);
    expect(fresh.preferences.getString('theme_mode'), 'dark');
    String read(String a, String b) =>
        File(p.join(fresh.folder.path, a, b)).readAsStringSync();
    expect(read('receipts', 'a.jpg'), 'photo');
    expect(read('receipts', 'b.jpg'), 'avatar');
    expect(read('sounds', 'My song.mp3'), 'song');
    expect(cloud.files, hasLength(sent), reason: 'the new phone adds nothing');
    expect(
      fresh.folder.listSync().where(
        (f) =>
            f.path.contains('hisabro-') &&
            f.path.endsWith('.sqlite') &&
            !f.path.endsWith('db.sqlite'),
      ),
      isEmpty,
    );
  });

  test(
    'a phone that was cleared gets its data back, never empties the cloud',
    () async {
      final one = await phone();
      await one.earn(900);
      await one.service.sync(cloud);
      await one.db.startOver();
      expect(await one.total(), 0);
      await one.service.sync(cloud);
      expect(await one.total(), 900);
    },
  );

  test('an empty phone rests once it equals the cloud', () async {
    final a = await phone();
    await a.service.sync(cloud);
    var changes = 0;
    final listener = a.db.tableUpdates().listen((_) => changes++);
    cloud.downloads.clear();
    for (var i = 0; i < 3; i++) {
      await a.service.sync(cloud);
    }
    await pumpEventQueue();
    await listener.cancel();
    // A change would start the next backup, and so on without end.
    expect(changes, 0);
    expect(cloud.downloads, isNot(contains('backup')));
    expect(cloud.backups, hasLength(1));

    // Taking over the same copy again changes nothing either.
    await a.service.forget();
    final again = a.db.tableUpdates().listen((_) => changes++);
    await a.service.sync(cloud);
    await pumpEventQueue();
    await again.cancel();
    expect(cloud.downloads, contains('backup'));
    expect(changes, 0);
  });

  test('two phones end up equal, with changes and deletions of both', () async {
    final a = await phone();
    final b = await phone();
    await a.earn(1000);
    await b.earn(200);
    await a.service.sync(cloud);
    await b.service.sync(cloud);
    await a.service.sync(cloud);
    expect((await a.total(), await b.total()), (1200, 1200));

    final repository = DriftTransactionRepository(a.db);
    final entry = (await repository.watchAll().first).firstWhere(
      (t) => t.amountMinor == 1000,
    );
    // Changes are compared by the second.
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    await repository.delete(entry.id);
    await b.earn(30);
    await a.service.sync(cloud);
    await b.service.sync(cloud);
    await a.service.sync(cloud);
    expect((await a.total(), await b.total()), (230, 230));
    expect(await a.db.fingerprint(), await b.db.fingerprint());

    final files = cloud.files.length;
    await b.service.sync(cloud);
    await a.service.sync(cloud);
    expect(cloud.files, hasLength(files), reason: 'they do not answer forever');
  });

  test('a backup sent at the same moment is not missed', () async {
    final a = await phone();
    final b = await phone();
    await a.service.sync(cloud);
    await b.service.sync(cloud);
    await a.earn(10);
    await b.earn(5);
    cloud.beforeUpload = () => b.service.sync(cloud);
    await a.service.sync(cloud);
    expect(await a.total(), 15);
    await b.service.sync(cloud);
    expect(await b.total(), 15);
  });

  test('bazar lists of the same day become one', () async {
    final a = await phone();
    final b = await phone();
    final day = DateTime(2026, 5, 10);
    for (final (x, price) in [(a, 300), (b, 200)]) {
      await x.earn(1000);
      final shopping = DriftShoppingRepository(x.db);
      final list = await shopping.openDay(await x.db.defaultSpaceId(), day);
      await shopping.saveItem(
        list,
        ShoppingItem(
          name: 'Rice',
          quantityMilli: 1000,
          unit: ShoppingUnit.kg,
          unitPriceMinor: price,
        ),
      );
    }
    await a.service.sync(cloud);
    await b.service.sync(cloud);
    await a.service.sync(cloud);
    for (final x in [a, b]) {
      expect(await x.count('shopping_lists'), 1);
      expect(await x.count('shopping_items'), 2);
      expect(await x.total(), 1500);
      await DriftShoppingRepository(x.db)
          .openDay(await x.db.defaultSpaceId(), day);
    }
  });

  test('bazar lists with their own names stay apart', () async {
    final a = await phone();
    final b = await phone();
    final day = DateTime(2026, 5, 10);
    for (final (x, names) in [
      (a, ['', 'Morning']),
      (b, ['Morning', 'Evening']),
    ]) {
      await x.earn(1000);
      final shopping = DriftShoppingRepository(x.db);
      final space = await x.db.defaultSpaceId();
      for (final name in names) {
        await shopping.saveItem(
          await shopping.createList(space, day, name: name),
          const ShoppingItem(
            name: 'Rice',
            quantityMilli: 1000,
            unit: ShoppingUnit.kg,
            unitPriceMinor: 100,
          ),
        );
      }
    }
    await a.service.sync(cloud);
    await b.service.sync(cloud);
    await a.service.sync(cloud);
    for (final x in [a, b]) {
      final lists = await DriftShoppingRepository(x.db)
          .listsOn(await x.db.defaultSpaceId(), day);
      expect(
        {for (final l in lists) l.name: (l.itemCount, l.totalMinor)},
        {null: (1, 100), 'Morning': (2, 200), 'Evening': (1, 100)},
      );
      expect(await x.total(), 1600);
    }
  });

  test('damaged, newer and unreachable backups lose nothing', () async {
    final a = await phone();
    await a.earn(40);
    await a.service.sync(cloud);
    await a.earn(2);
    await a.service.sync(cloud);
    final last = cloud.backups.last;
    cloud.files[last.id] = (last, Uint8List.fromList(List.filled(60, 7)));
    final fresh = await phone();
    await fresh.service.sync(cloud);
    expect(await fresh.total(), 40, reason: 'the one before it is used');

    await cloud.upload('backup', Uint8List(0), properties: {'schema': '99'});
    await expectLater(
      fresh.service.sync(cloud),
      throwsA(BackupProblem.updateApp),
    );
    expect(await fresh.total(), 40);
    cloud.offline = true;
    await expectLater(a.service.sync(cloud), throwsA(BackupProblem.offline));
    expect(await a.total(), 42);
  });

  test('the cloud holds nothing readable', () async {
    final a = await phone();
    await DriftShoppingRepository(a.db).createSpace('SecretPlace');
    await a.service.sync(cloud);
    for (final (_, bytes) in cloud.files.values) {
      final text = latin1.decode(bytes);
      expect(text.contains('SecretPlace') || text.contains('SQLite'), isFalse);
    }
  });

  test('old backups thin out', () {
    final all = [
      for (var i = 0; i < 24 * 400; i += 6)
        CloudFile(
          id: '$i',
          name: 'backup',
          createdAt: DateTime.utc(2026).add(Duration(hours: i)),
        ),
    ];
    final gone = {for (final b in BackupService.outdated(all)) b.id};
    final kept = all.where((b) => !gone.contains(b.id)).toList();
    expect(kept.length, inInclusiveRange(20, 33));
    expect(kept.last.id, all.last.id);
    expect(
      all.last.createdAt.difference(kept.first.createdAt).inDays,
      greaterThan(300),
    );
  });

  test('deleting everything empties the cloud, with the key last', () async {
    final one = await phone();
    final receipts = await Directory(p.join(one.folder.path, 'receipts'))
        .create();
    await File(p.join(receipts.path, 'a.jpg')).writeAsString('photo');
    await one.earn(5000, receipt: 'a.jpg');
    await one.service.sync(cloud);
    expect(cloud.files, hasLength(3));

    final order = <String>[];
    cloud.onDelete = order.add;
    await one.service.deleteCloud(cloud);
    expect(cloud.files, isEmpty);
    expect(order.last, 'key');
    await one.service.deleteFiles();
    expect(await receipts.exists(), isFalse);

    await one.db.startOver();
    await one.service.forget();
    final fresh = await phone();
    await fresh.service.sync(cloud);
    expect(await fresh.total(), 0);
  });

  test(
    'Drive requests stay in the hidden folder and renew the login',
    () async {
      final requests = <http.Request>[];
      var token = 'old';
      final forgotten = <String>[];
      final drive = DriveStore(
        MockClient((r) async {
          requests.add(r);
          if (r.headers['Authorization'] == 'Bearer old') {
            return http.Response('{}', 401);
          }
          final file = {
            'id': '1',
            'name': 'backup',
            'createdTime': '2026-01-01T00:00:00.000Z',
            'appProperties': {'data': 'x'},
          };
          if (r.method == 'GET') {
            return http.Response(
              jsonEncode({
                'files': [file],
              }),
              200,
            );
          }
          if (r.method == 'POST') {
            return http.Response(
              '',
              200,
              headers: {'location': 'https://www.googleapis.com/session'},
            );
          }
          return http.Response(jsonEncode(file), 200);
        }),
        token: () async => token,
        forget: (t) async {
          forgotten.add(t);
          token = 'new';
        },
      );
      expect((await drive.list()).single.properties, {'data': 'x'});
      expect(forgotten, ['old']);
      expect(requests.last.url.queryParameters['spaces'], 'appDataFolder');
      await drive.upload('backup', Uint8List.fromList([1, 2]));
      final start = requests[requests.length - 2];
      expect(jsonDecode(start.body)['parents'], ['appDataFolder']);
      expect(requests.last.bodyBytes, [1, 2]);
    },
  );
}
