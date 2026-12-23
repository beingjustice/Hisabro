import 'dart:typed_data';

class CloudFile {
  const CloudFile({
    required this.id,
    required this.name,
    required this.createdAt,
    this.properties = const {},
  });

  final String id;
  final String name;

  /// The cloud's clock, so phones with a wrong clock do not matter.
  final DateTime createdAt;
  final Map<String, String> properties;
}

/// Private storage in the user's own cloud. Only this app can see the files.
abstract interface class CloudStore {
  Future<List<CloudFile>> list();
  Future<Uint8List> download(String id);
  Future<CloudFile> upload(
    String name,
    Uint8List bytes, {
    Map<String, String> properties = const {},
  });
  Future<void> delete(String id);
}

abstract interface class CloudAccount {
  /// Lets the user choose an account. Returns its email, or null when the user
  /// changed their mind.
  Future<String?> signIn();
  Future<void> signOut();
  CloudStore storeFor(String email);
}

enum BackupProblem implements Exception {
  /// The user has to sign in again.
  signIn,
  offline,
  driveFull,

  /// Another phone has a newer version of the app.
  updateApp,
  unreadable,
  unknown,
}
