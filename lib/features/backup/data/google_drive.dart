import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:http/http.dart' as http;

import '../domain/cloud.dart';
import 'google_config.dart';

/// Only the app's own hidden folder, nothing else in the user's Drive.
const _scopes = ['https://www.googleapis.com/auth/drive.appdata'];

class GoogleAccount implements CloudAccount {
  Future<void>? _ready;

  Future<void> _initialize() => _ready ??= GoogleSignIn.instance.initialize(
    serverClientId: googleServerClientId,
  );

  @override
  Future<String?> signIn() async {
    await _initialize();
    try {
      final user = await GoogleSignIn.instance.authenticate();
      await user.authorizationClient.authorizeScopes(_scopes);
      return user.email;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    await _initialize();
    await GoogleSignIn.instance.signOut();
  }

  /// Null when Google wants the user to sign in again.
  Future<String?> _token(String email) async {
    await _initialize();
    // By email, because the signed-in user is not kept between app starts.
    final tokens = await GoogleSignInPlatform.instance
        .clientAuthorizationTokensForScopes(
          ClientAuthorizationTokensForScopesParameters(
            request: AuthorizationRequestDetails(
              scopes: _scopes,
              userId: null,
              email: email,
              promptIfUnauthorized: false,
            ),
          ),
        );
    return tokens?.accessToken;
  }

  @override
  CloudStore storeFor(String email) => DriveStore(
    http.Client(),
    token: () => _token(email),
    forget: (token) => GoogleSignInPlatform.instance.clearAuthorizationToken(
      ClearAuthorizationTokenParams(accessToken: token),
    ),
  );
}

class DriveStore implements CloudStore {
  DriveStore(this._client, {required this.token, required this.forget});

  final http.Client _client;
  final Future<String?> Function() token;
  final Future<void> Function(String token) forget;

  static const _patience = Duration(minutes: 2);
  static const _fields = 'id,name,createdTime,appProperties';

  Future<http.Response> _send(
    String method,
    Uri url, {
    Map<String, String> headers = const {},
    List<int>? body,
  }) async {
    for (var attempt = 0; ; attempt++) {
      final String? access;
      final http.Response response;
      try {
        access = await token().timeout(_patience);
        if (access == null) throw BackupProblem.signIn;
        final request = http.Request(method, url)
          ..headers.addAll({'Authorization': 'Bearer $access', ...headers});
        if (body != null) request.bodyBytes = body;
        // The answer's content counts too. One that stops half-way would
        // otherwise keep every later backup waiting.
        response = await _client
            .send(request)
            .then(http.Response.fromStream)
            .timeout(_patience);
      } on TimeoutException {
        throw BackupProblem.offline;
      } on SocketException {
        throw BackupProblem.offline;
      } on http.ClientException {
        throw BackupProblem.offline;
      } on GoogleSignInException {
        throw BackupProblem.offline;
      }
      if (response.statusCode < 300) return response;
      // Another phone deleted it first.
      if (response.statusCode == 404 && method == 'DELETE') return response;
      if (response.statusCode == 401 && attempt == 0) {
        await forget(access);
        continue;
      }
      if (response.statusCode == 401) throw BackupProblem.signIn;
      if (response.statusCode == 403) {
        if (response.body.contains('storageQuotaExceeded')) {
          throw BackupProblem.driveFull;
        }
        if (response.body.contains('nsufficient')) throw BackupProblem.signIn;
      }
      throw BackupProblem.unknown;
    }
  }

  static CloudFile _file(Map<String, dynamic> json) => CloudFile(
    id: json['id'] as String,
    name: json['name'] as String,
    createdAt: DateTime.parse(json['createdTime'] as String),
    properties: {...?(json['appProperties'] as Map?)?.cast<String, String>()},
  );

  @override
  Future<List<CloudFile>> list() async {
    final files = <CloudFile>[];
    String? page;
    do {
      final response = await _send(
        'GET',
        Uri.https('www.googleapis.com', '/drive/v3/files', {
          'spaces': 'appDataFolder',
          'pageSize': '1000',
          'fields': 'nextPageToken,files($_fields)',
          'pageToken': ?page,
        }),
      );
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      for (final f in json['files'] as List) {
        files.add(_file(f as Map<String, dynamic>));
      }
      page = json['nextPageToken'] as String?;
    } while (page != null);
    return files;
  }

  @override
  Future<Uint8List> download(String id) async => (await _send(
    'GET',
    Uri.https('www.googleapis.com', '/drive/v3/files/$id', {'alt': 'media'}),
  )).bodyBytes;

  @override
  Future<CloudFile> upload(
    String name,
    Uint8List bytes, {
    Map<String, String> properties = const {},
  }) async {
    final start = await _send(
      'POST',
      Uri.https('www.googleapis.com', '/upload/drive/v3/files', {
        'uploadType': 'resumable',
        'fields': _fields,
      }),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: utf8.encode(
        jsonEncode({
          'name': name,
          'parents': ['appDataFolder'],
          'appProperties': properties,
        }),
      ),
    );
    final location = start.headers['location'];
    if (location == null) throw BackupProblem.unknown;
    final done = await _send(
      'PUT',
      Uri.parse(location),
      headers: {'Content-Type': 'application/octet-stream'},
      body: bytes,
    );
    return _file(jsonDecode(done.body) as Map<String, dynamic>);
  }

  @override
  Future<void> delete(String id) =>
      _send('DELETE', Uri.https('www.googleapis.com', '/drive/v3/files/$id'));
}
