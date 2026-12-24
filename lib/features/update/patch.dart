import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/dart.dart';

/// Away from the user interface, because the app file has many megabytes.
Future<String> fileSha256(String path) => Isolate.run(() {
  final hash = const DartSha256().newHashSink();
  final file = File(path).openSync();
  try {
    while (true) {
      final bytes = file.readSync(1 << 20);
      if (bytes.isEmpty) break;
      hash.add(bytes);
    }
  } finally {
    file.closeSync();
  }
  hash.close();
  return hashText(hash.hashSync().bytes);
});

String hashText(List<int> bytes) =>
    [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();

/// Writes the new app file to [target] from the installed one at [old] and a
/// patch made by `tool/make_patch.py`, which explains the format.
Future<void> applyPatch(String old, Uint8List patch, String target) =>
    Isolate.run(() {
      final numbers = ByteData.sublistView(patch);
      if (patch.length < 4 || String.fromCharCodes(patch, 0, 4) != 'HSP1') {
        throw const FormatException('Not a patch');
      }
      final source = File(old).openSync();
      final out = File(target).openSync(mode: FileMode.write);
      try {
        var at = 4;
        while (at < patch.length) {
          if (patch[at] == 0) {
            source.setPositionSync(numbers.getUint32(at + 1));
            var left = numbers.getUint32(at + 5);
            while (left > 0) {
              final bytes = source.readSync(left < 1 << 20 ? left : 1 << 20);
              if (bytes.isEmpty) throw const FormatException('Too short');
              out.writeFromSync(bytes);
              left -= bytes.length;
            }
            at += 9;
          } else {
            final length = numbers.getUint32(at + 1);
            out.writeFromSync(patch, at + 5, at + 5 + length);
            at += 5 + length;
          }
        }
      } finally {
        source.closeSync();
        out.closeSync();
      }
    });
