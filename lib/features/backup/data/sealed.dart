import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

final _cipher = AesGcm.with256bits();

/// First bytes of every file, to tell versions of the format apart.
final _magic = ascii.encode('HSB1');

Future<Uint8List> newKey() async =>
    Uint8List.fromList(await (await _cipher.newSecretKey()).extractBytes());

/// Compresses and encrypts away from the user interface.
Future<Uint8List> seal(Uint8List bytes, Uint8List key) => Isolate.run(() async {
  final box = await _cipher.encrypt(
    gzip.encode(bytes),
    secretKey: SecretKey(key),
  );
  return Uint8List.fromList([..._magic, ...box.concatenation()]);
});

/// Throws when [bytes] are damaged or were sealed with another key.
Future<Uint8List> unseal(Uint8List bytes, Uint8List key) =>
    Isolate.run(() async {
      if (bytes.length < 32 || ascii.decode(bytes.sublist(0, 4)) != 'HSB1') {
        throw const FormatException('Not a Hisabro backup');
      }
      final box = SecretBox.fromConcatenation(
        bytes.sublist(4),
        nonceLength: _cipher.nonceLength,
        macLength: _cipher.macAlgorithm.macLength,
      );
      return Uint8List.fromList(
        gzip.decode(await _cipher.decrypt(box, secretKey: SecretKey(key))),
      );
    });
