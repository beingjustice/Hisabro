import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// Keeps receipt photos and the pictures of spaces in the app's private folder.
/// They are referred to by file name, because the folder's full path can change.
class ReceiptStore {
  ReceiptStore(Directory appFolder)
    : _folder = Directory(p.join(appFolder.path, 'receipts'));

  final Directory _folder;

  File file(String name) => File(p.join(_folder.path, name));

  /// Copies the photo in and returns its name.
  Future<String> add(String sourcePath) async {
    await _folder.create(recursive: true);
    final extension = p.extension(sourcePath).toLowerCase();
    final name =
        '${const Uuid().v4()}${extension.isEmpty ? '.jpg' : extension}';
    await File(sourcePath).copy(file(name).path);
    return name;
  }

  Future<void> remove(String name) async {
    final target = file(name);
    if (await target.exists()) await target.delete();
  }
}
