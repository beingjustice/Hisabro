import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import 'patch.dart';

typedef AppPatch = ({String file, int size});

/// The newest version on GitHub. `.github/workflows/release.yml` writes it.
@immutable
class AppUpdate {
  const AppUpdate({
    required this.code,
    required this.name,
    required this.size,
    required this.sha256,
    this.file = everyPhone,
    this.patches = const {},
    this.patch,
  });

  /// Takes the small file for the first of [processors] that has one. The file
  /// for every phone is always there, also for versions before 1.0.7.
  factory AppUpdate.fromJson(
    Map<String, dynamic> json, [
    List<String> processors = const [],
  ]) {
    final files = json['files'] as Map<String, dynamic>? ?? const {};
    final own = processors
        .map((p) => files[p])
        .whereType<Map<String, dynamic>>()
        .firstOrNull;
    return AppUpdate(
      code: json['code'] as int,
      name: json['name'] as String,
      size: (own ?? json)['size'] as int,
      sha256: (own ?? json)['sha256'] as String,
      file: own?['file'] as String? ?? everyPhone,
      patches: {
        for (final MapEntry(:key, :value)
            in (own?['patches'] as Map<String, dynamic>? ?? const {}).entries)
          key: (file: value['file'] as String, size: value['size'] as int),
      },
    );
  }

  /// With the patch for the installed app file, if there is one.
  AppUpdate from(String installedSha256) => AppUpdate(
    code: code,
    name: name,
    size: size,
    sha256: sha256,
    file: file,
    patches: patches,
    patch: patches[installedSha256],
  );

  static const everyPhone = 'hisabro.apk';

  final int code;
  final String name;
  final int size;
  final String sha256;

  /// Its name on GitHub.
  final String file;

  /// Only what is new since an earlier version, by the sha256 of its file.
  final Map<String, AppPatch> patches;
  final AppPatch? patch;

  int get downloadSize => patch?.size ?? size;
}

abstract interface class Updater {
  Future<({int code, String name})> installed();
  Future<AppUpdate> latest();

  /// Returns the path of the checked file.
  Future<String> download(AppUpdate update, void Function(double) onProgress);

  /// Hands the file to Android. From Android 12 on the app then closes and is
  /// updated; older phones ask the user first.
  Future<void> install(String path);
}

class GitHubUpdater implements Updater {
  GitHubUpdater(
    this._client,
    this._folder, {
    this.processors = _processors,
    this.source = _source,
  });

  static const _releases = 'https://github.com/beingjustice/Hisabro/releases';
  static const _channel = MethodChannel('hisabro/update');

  final http.Client _client;

  /// The kinds of processor code that this phone runs, best first.
  final Future<List<String>> Function() processors;

  static Future<List<String>> _processors() async =>
      await _channel.invokeListMethod<String>('processors') ?? const [];

  /// The path of the installed app file.
  final Future<String?> Function() source;

  static Future<String?> _source() => _channel.invokeMethod<String>('source');

  /// `res/xml/update_paths.xml` lets the installer read this folder.
  final Directory _folder;

  @override
  Future<({int code, String name})> installed() async {
    final version = (await _channel.invokeMapMethod<String, Object>(
      'version',
    ))!;
    return (code: version['code']! as int, name: version['name']! as String);
  }

  @override
  Future<AppUpdate> latest() async {
    final response = await _client
        .get(Uri.parse('$_releases/latest/download/version.json'))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw HttpException('No version: ${response.statusCode}');
    }
    final update = AppUpdate.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
      await processors(),
    );
    if (update.patches.isEmpty) return update;
    try {
      final path = await source();
      return path == null ? update : update.from(await fileSha256(path));
    } catch (e) {
      debugPrint('Could not read the installed app: $e');
      return update;
    }
  }

  @override
  Future<String> download(
    AppUpdate update,
    void Function(double) onProgress,
  ) async {
    if (await _folder.exists()) await _folder.delete(recursive: true);
    await _folder.create(recursive: true);
    final target = p.join(_folder.path, 'hisabro.apk');
    if (update.patch case final patch?) {
      try {
        final part = p.join(_folder.path, 'update.patch');
        await _fetch(update, patch.file, patch.size, part, onProgress);
        await applyPatch(
          (await source())!,
          await File(part).readAsBytes(),
          target,
        );
        await _check(target, update);
        return target;
      } on SocketException {
        rethrow;
      } on TimeoutException {
        rethrow;
      } catch (e) {
        // The complete file always works.
        debugPrint('Could not use the small update: $e');
      }
    }
    await _fetch(update, update.file, update.size, target, onProgress);
    await _check(target, update);
    return target;
  }

  Future<void> _fetch(
    AppUpdate update,
    String name,
    int size,
    String target,
    void Function(double) onProgress,
  ) async {
    final response = await _client.send(
      http.Request(
        'GET',
        Uri.parse('$_releases/download/v${update.name}/$name'),
      ),
    );
    if (response.statusCode != 200) {
      throw HttpException('No file: ${response.statusCode}');
    }
    final out = File(target).openWrite();
    var received = 0;
    try {
      await for (final bytes in response.stream.timeout(
        const Duration(seconds: 30),
      )) {
        out.add(bytes);
        received += bytes.length;
        onProgress((received / size).clamp(0, 1));
      }
    } finally {
      await out.close();
    }
  }

  Future<void> _check(String path, AppUpdate update) async {
    if (await fileSha256(path) == update.sha256) return;
    await File(path).delete();
    throw const FormatException('The file is damaged');
  }

  @override
  Future<void> install(String path) =>
      _channel.invokeMethod<void>('install', path);
}
