import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../app/providers.dart';
import '../../core/l10n/l10n.dart';

enum Biometric { fingerprint, face }

enum Verdict {
  yes,
  no,

  /// The phone has no fingerprint, face or screen lock saved to compare with.
  notSetUp,
}

/// The phone's own check of who is using it.
abstract interface class Authenticator {
  /// Whether the phone has a screen lock: a fingerprint, face, PIN or pattern.
  Future<bool> isAvailable();

  /// What the phone lets apps ask for. It decides itself which of them it uses.
  Future<Set<Biometric>> sensors();

  /// Without [biometricOnly] the phone's own PIN or pattern counts too.
  Future<Verdict> authenticate({
    required String reason,
    bool biometricOnly = false,
  });
}

class DeviceAuthenticator implements Authenticator {
  static const _channel = MethodChannel('hisabro/lock');
  final _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() => _auth.isDeviceSupported();

  @override
  Future<Set<Biometric>> sensors() async {
    if (Platform.isAndroid) {
      final names = await _channel.invokeListMethod<String>('sensors');
      return {
        for (final b in Biometric.values)
          if (names?.contains(b.name) ?? false) b,
      };
    }
    final types = await _auth.getAvailableBiometrics();
    return {
      if (types.contains(BiometricType.fingerprint)) Biometric.fingerprint,
      if (types.contains(BiometricType.face)) Biometric.face,
    };
  }

  @override
  Future<Verdict> authenticate({
    required String reason,
    bool biometricOnly = false,
  }) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly,
        persistAcrossBackgrounding: true,
      );
      return ok ? Verdict.yes : Verdict.no;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.noCredentialsSet => Verdict.notSetUp,
        _ => Verdict.no,
      };
    }
  }
}

final authenticatorProvider = Provider<Authenticator>(
  (ref) => DeviceAuthenticator(),
);

/// The ways to open the app. Any one of those turned on opens it.
class AppLock {
  const AppLock({required this.hasPin, required this.biometrics});

  final bool hasPin;
  final Set<Biometric> biometrics;

  bool get isOn => hasPin || biometrics.isNotEmpty;
}

final appLockProvider = NotifierProvider<AppLockNotifier, AppLock>(
  AppLockNotifier.new,
);

/// The lock belongs to one phone, so none of this goes into the backup.
class AppLockNotifier extends Notifier<AppLock> {
  static const pinLength = 4;
  static const _pin = 'lock_pin';
  static const _wrong = 'lock_wrong';
  static const _until = 'lock_until';
  static String _key(Biometric b) => 'lock_${b.name}';

  /// Up to version 1.0.5 there was one switch for everything.
  static const _old = 'app_lock';

  static const _freeTries = 5;
  static const _longestWait = Duration(minutes: 30);

  @override
  AppLock build() {
    final preferences = ref.watch(preferencesProvider);
    return AppLock(
      hasPin: preferences.getString(_pin) != null,
      biometrics: {
        for (final b in Biometric.values)
          if (preferences.getBool(_key(b)) ??
              (b == Biometric.fingerprint &&
                  (preferences.getBool(_old) ?? false)))
            b,
      },
    );
  }

  Future<void> setBiometric(Biometric biometric, bool isOn) async {
    await ref.read(preferencesProvider).setBool(_key(biometric), isOn);
    ref.invalidateSelf();
  }

  static Future<String> _hash(String pin, List<int> salt) async {
    final key = await const DartPbkdf2(
      macAlgorithm: DartHmac(DartSha256()),
      iterations: 10000,
      bits: 256,
      pauseFrequency: 0,
    ).deriveKey(secretKey: SecretKey(pin.codeUnits), nonce: salt);
    return _hex(await key.extractBytes());
  }

  static String _hex(List<int> bytes) =>
      [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();

  /// Null removes the PIN. Only a hash of it is kept.
  Future<void> setPin(String? pin) async {
    final preferences = ref.read(preferencesProvider);
    if (pin == null) {
      await preferences.remove(_pin);
    } else {
      final random = Random.secure();
      final salt = [for (var i = 0; i < 16; i++) random.nextInt(256)];
      await preferences.setString(
        _pin,
        '${_hex(salt)}:${await _hash(pin, salt)}',
      );
    }
    await _forgive();
    ref.invalidateSelf();
  }

  Future<void> _forgive() async {
    final preferences = ref.read(preferencesProvider);
    await preferences.remove(_wrong);
    await preferences.remove(_until);
  }

  /// Returns what is wrong, or null when [pin] is right. After five wrong ones
  /// the user has to wait, longer each time.
  Future<String?> checkPin(String pin) async {
    final preferences = ref.read(preferencesProvider);
    final saved = preferences.getString(_pin);
    if (saved == null) return null;
    final until = DateTime.fromMillisecondsSinceEpoch(
      preferences.getInt(_until) ?? 0,
    );
    final wait = until.difference(DateTime.now());
    // Longer than possible means that the phone's clock was changed.
    if (wait > Duration.zero && wait <= _longestWait) return _waitText(wait);
    final [salt, hash] = saved.split(':');
    final bytes = [
      for (var i = 0; i < salt.length; i += 2)
        int.parse(salt.substring(i, i + 2), radix: 16),
    ];
    if (await _hash(pin, bytes) == hash) {
      await _forgive();
      return null;
    }
    final wrong = (preferences.getInt(_wrong) ?? 0) + 1;
    await preferences.setInt(_wrong, wrong);
    if (wrong < _freeTries) return 'Wrong PIN. Try again.'.tr;
    final seconds = min(
      _longestWait.inSeconds,
      30 << min(wrong - _freeTries, 6),
    );
    final next = Duration(seconds: seconds);
    await preferences.setInt(
      _until,
      DateTime.now().add(next).millisecondsSinceEpoch,
    );
    return _waitText(next);
  }

  static String _waitText(Duration wait) => wait.inSeconds < 60
      ? 'Too many wrong tries. Wait {seconds} seconds.'.trArgs({
          'seconds': max(1, wait.inSeconds),
        })
      : 'Too many wrong tries. Wait {minutes} minutes.'.trArgs({
          'minutes': (wait.inSeconds / 60).ceil(),
        });
}
