import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/dart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// The newest version on GitHub. `.github/workflows/release.yml` writes it.
@immutable
class AppUpdate {
  const AppUpdate({
    required this.code,
    required this.name,
    required this.size,
    required this.sha256,
  });

  AppUpdate.fromJson(Map<String, dynamic> json)
    : code = json['code'] as int,
      name = json['name'] as String,
      size = json['size'] as int,
      sha256 = json['sha256'] as String;

  final int code;
  final String name;
  final int size;
  final String sha256;
}

abstract interface class Updater {
  Future<({int code, String name})> installed();
  Future<AppUpdate> latest();

  /// Returns the path of the checked file.
  Future<String> download(AppUpdate update, void Function(double) onProgress);

  /// Opens Android's own question whether to install.
  Future<void> install(String path);
}

class GitHubUpdater implements Updater {
  GitHubUpdater(this._client, this._folder);

  static const _releases = 'https://github.com/beingjustice/Hisabro/releases';
  static const _channel = MethodChannel('hisabro/update');

  final http.Client _client;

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
    return AppUpdate.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<String> download(
    AppUpdate update,
    void Function(double) onProgress,
  ) async {
    if (await _folder.exists()) await _folder.delete(recursive: true);
    await _folder.create(recursive: true);
    final response = await _client.send(
      http.Request(
        'GET',
        Uri.parse('$_releases/download/v${update.name}/hisabro.apk'),
      ),
    );
    if (response.statusCode != 200) {
      throw HttpException('No file: ${response.statusCode}');
    }
    final file = File(p.join(_folder.path, 'hisabro.apk'));
    final out = file.openWrite();
    final hash = const DartSha256().newHashSink();
    var received = 0;
    try {
      await for (final bytes in response.stream.timeout(
        const Duration(seconds: 30),
      )) {
        out.add(bytes);
        hash.add(bytes);
        received += bytes.length;
        onProgress((received / update.size).clamp(0, 1));
      }
    } finally {
      await out.close();
    }
    hash.close();
    final actual = [
      for (final b in (await hash.hash()).bytes)
        b.toRadixString(16).padLeft(2, '0'),
    ].join();
    if (actual != update.sha256) {
      await file.delete();
      throw const FormatException('The file is damaged');
    }
    return file.path;
  }

  @override
  Future<void> install(String path) =>
      _channel.invokeMethod<void>('install', path);
}
