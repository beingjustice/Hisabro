import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../domain/cloud.dart';
import 'database_backup.dart';
import 'sealed.dart';

/// Keeps this phone and the user's cloud equal. Every backup is complete, so
/// one is enough to set up a new phone.
class BackupService {
  BackupService({
    required this.db,
    required this.preferences,
    required this.temporary,
    required this.receipts,
    required this.sounds,
  });

  final AppDatabase db;
  final SharedPreferences preferences;
  final Directory temporary;
  final Directory receipts;
  final Directory sounds;

  static const _backup = 'backup';
  static const _key = 'key';
  static const _receipt = 'receipt:';
  static const _sound = 'sound:';

  /// What was last taken from or sent to the cloud.
  static const _seenKey = 'backup_seen';
  static const _settingsKey = 'backup_settings';

  /// Settings that move to a new phone. The app lock belongs to one phone.
  static const _settings = [
    'theme_mode',
    'language',
    'alarms',
    'due_reminder_minute',
  ];

  String _settingsJson() =>
      jsonEncode({for (final key in _settings) key: ?preferences.get(key)});

  Future<void> _adoptSettings(String json) async {
    final saved = jsonDecode(json) as Map<String, dynamic>;
    for (final key in _settings) {
      final value = saved[key];
      if (value is String) await preferences.setString(key, value);
      if (value is int) await preferences.setInt(key, value);
    }
  }

  /// Forgets the account, so the next sign-in starts from its latest backup.
  Future<void> forget() async {
    await preferences.remove(_seenKey);
    await preferences.remove(_settingsKey);
  }

  /// Deletes every file of this app in the user's cloud.
  Future<void> deleteCloud(CloudStore store) async {
    // Again when another phone was sending something meanwhile.
    for (var round = 0; round < 5; round++) {
      final files = await store.list();
      if (files.isEmpty) return;
      // The key goes last, so what is left after a failure stays readable.
      for (final isKey in [false, true]) {
        for (final f in files) {
          if ((f.name == _key) == isKey) await store.delete(f.id);
        }
      }
    }
    throw BackupProblem.unknown;
  }

  /// Deletes the receipt photos and own ringtones on this phone.
  Future<void> deleteFiles() async {
    for (final folder in [receipts, sounds]) {
      if (await folder.exists()) await folder.delete(recursive: true);
    }
  }

  Future<Uint8List> _loadKey(CloudStore store, List<CloudFile> files) async {
    List<CloudFile> keys(List<CloudFile> all) =>
        all.where((f) => f.name == _key).toList()..sort(_byAge);
    var found = keys(files);
    if (found.isEmpty) {
      await store.upload(_key, await newKey());
      // Another phone may have done the same just now; the first one counts.
      found = keys(await store.list());
    }
    return store.download(found.first.id);
  }

  static int _byAge(CloudFile a, CloudFile b) {
    final age = a.createdAt.compareTo(b.createdAt);
    return age != 0 ? age : a.id.compareTo(b.id);
  }

  static List<CloudFile> _backups(List<CloudFile> files) =>
      files.where((f) => f.name == _backup).toList()..sort(_byAge);

  /// Returns whether settings were taken over from the cloud.
  Future<bool> sync(CloudStore store) async {
    var files = await store.list();
    final key = await _loadKey(store, files);
    var tookSettings = false;
    final own = <String>{};
    for (var round = 0; round < 5; round++) {
      final backups = _backups(files);
      final untouched = await db.isUntouched;
      final isNew = preferences.getInt(_seenKey) == null;
      // An empty phone always starts from the cloud, whatever it remembers,
      // unless the cloud is just as empty.
      final startsOver =
          untouched &&
          (backups.isEmpty ||
              backups.last.properties['data'] != await db.fingerprint());
      final seen = startsOver ? null : preferences.getInt(_seenKey);
      if (seen == null) {
        final settings = await _takeNewest(store, key, backups);
        if (untouched && isNew && settings != null) {
          await _adoptSettings(settings);
          tookSettings = true;
        }
      } else {
        for (final b in backups) {
          if (b.createdAt.millisecondsSinceEpoch > seen &&
              !own.contains(b.id)) {
            await _take(store, key, b);
          }
        }
      }
      await _uploadFiles(store, key, files);
      final data = await db.fingerprint();
      final settings = _settingsJson();
      final isCurrent =
          backups.isNotEmpty &&
          backups.last.properties['data'] == data &&
          (preferences.getString(_settingsKey) ?? settings) == settings;
      if (backups.isNotEmpty) {
        await preferences.setInt(
          _seenKey,
          backups.last.createdAt.millisecondsSinceEpoch,
        );
      }
      if (!isCurrent) own.add((await _send(store, key, data, settings)).id);
      await preferences.setString(_settingsKey, settings);
      if (isCurrent) break;
      // Whether another phone sent something while this one was busy.
      files = await store.list();
      final latest = _backups(files);
      final before = preferences.getInt(_seenKey) ?? 0;
      if (latest.every(
        (b) =>
            own.contains(b.id) ||
            b.createdAt.millisecondsSinceEpoch <= before ||
            backups.any((old) => old.id == b.id),
      )) {
        await preferences.setInt(
          _seenKey,
          latest.last.createdAt.millisecondsSinceEpoch,
        );
        break;
      }
      await preferences.setInt(_seenKey, before);
    }
    await _downloadFiles(store, key, files);
    for (final old in outdated(_backups(files))) {
      await store.delete(old.id);
    }
    return tookSettings;
  }

  /// A damaged backup must not stop a new phone, so older ones are tried too.
  Future<String?> _takeNewest(
    CloudStore store,
    Uint8List key,
    List<CloudFile> backups,
  ) async {
    for (final b in backups.reversed) {
      final (ok, settings) = await _take(store, key, b);
      if (ok) return settings;
    }
    if (backups.isNotEmpty) throw BackupProblem.unreadable;
    return null;
  }

  Future<(bool, String?)> _take(
    CloudStore store,
    Uint8List key,
    CloudFile backup,
  ) async {
    final schema = int.tryParse(backup.properties['schema'] ?? '') ?? 0;
    if (schema > db.schemaVersion) throw BackupProblem.updateApp;
    final bytes = await store.download(backup.id);
    final file = File(p.join(temporary.path, temporaryName()));
    try {
      await file.writeAsBytes(await unseal(bytes, key), flush: true);
      return (true, await db.mergeFrom(file.path));
    } catch (_) {
      return (false, null);
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  Future<CloudFile> _send(
    CloudStore store,
    Uint8List key,
    String data,
    String settings,
  ) async {
    final file = File(p.join(temporary.path, temporaryName()));
    try {
      await db.copyTo(file.path, settings);
      final sealed = await seal(await file.readAsBytes(), key);
      return await store.upload(
        _backup,
        sealed,
        properties: {'data': data, 'schema': '${db.schemaVersion}'},
      );
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  /// Receipt photos and own ringtones in use, by name in the cloud.
  Future<Map<String, File>> _files() async {
    final alarms = preferences.getString('alarms');
    return {
      for (final name in await db.receiptNames())
        '$_receipt$name': File(p.join(receipts.path, p.basename(name))),
      if (alarms != null)
        for (final a in jsonDecode(alarms) as List)
          if ((a as Map)['soundUri'] case final String uri
              when uri.contains('.alarm_sounds/'))
            '$_sound${Uri.parse(uri).pathSegments.last}': File(
              p.join(sounds.path, p.basename(Uri.parse(uri).pathSegments.last)),
            ),
    };
  }

  Future<void> _uploadFiles(
    CloudStore store,
    Uint8List key,
    List<CloudFile> files,
  ) async {
    final there = {for (final f in files) f.name};
    for (final MapEntry(key: name, value: file) in (await _files()).entries) {
      if (there.contains(name) || !await file.exists()) continue;
      files.add(
        await store.upload(name, await seal(await file.readAsBytes(), key)),
      );
    }
  }

  Future<void> _downloadFiles(
    CloudStore store,
    Uint8List key,
    List<CloudFile> files,
  ) async {
    final there = {for (final f in files) f.name: f.id};
    for (final MapEntry(key: name, value: file) in (await _files()).entries) {
      final id = there[name];
      if (id == null || await file.exists()) continue;
      final Uint8List bytes;
      try {
        bytes = await unseal(await store.download(id), key);
      } on BackupProblem {
        rethrow;
      } catch (_) {
        continue;
      }
      await file.parent.create(recursive: true);
      final part = File('${file.path}.tmp');
      await part.writeAsBytes(bytes, flush: true);
      await part.rename(file.path);
    }
  }

  /// Backups that can go: all but the last 10, and the last of each of 7 days,
  /// 4 weeks and 12 months. [backups] are oldest first.
  static List<CloudFile> outdated(List<CloudFile> backups) {
    final newest = backups.reversed.toList();
    final keep = {...newest.take(10).map((b) => b.id)};
    void keepLastOfEach(int count, String Function(DateTime) period) {
      final periods = <String>{};
      for (final b in newest) {
        if (periods.length == count) return;
        if (periods.add(period(b.createdAt.toUtc()))) keep.add(b.id);
      }
    }

    keepLastOfEach(7, (t) => '${t.year}-${t.month}-${t.day}');
    keepLastOfEach(
      4,
      (t) => '${t.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay ~/ 7}',
    );
    keepLastOfEach(12, (t) => '${t.year}-${t.month}');
    return [
      for (final b in backups)
        if (!keep.contains(b.id)) b,
    ];
  }
}
