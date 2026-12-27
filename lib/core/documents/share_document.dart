import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<String> _save(String name, Uint8List bytes) async {
  final folder = await getTemporaryDirectory();
  final file = File(p.join(folder.path, name));
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

Future<void> shareDocument(
  String name,
  String mimeType,
  Uint8List bytes,
) async {
  await SharePlus.instance.share(
    ShareParams(files: [XFile(await _save(name, bytes), mimeType: mimeType)]),
  );
}

/// Opens Android's print screen, which can also save as PDF.
Future<void> printPdf(String name, Uint8List bytes) async {
  await const MethodChannel('hisabro/print')
      .invokeMethod<void>('pdf', await _save(name, bytes));
}
