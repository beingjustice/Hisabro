import 'package:flutter/services.dart';

import '../domain/alarm.dart';

/// The alarm sounds on the phone, with the user's own first.
abstract interface class AlarmSounds {
  Future<List<AlarmSound>> all();

  /// Lets the user add an audio file. Null when nothing was picked; throws when
  /// it cannot be played.
  Future<AlarmSound?> pick();

  /// Plays [uri], or the phone's own alarm sound when null.
  Future<void> play(String? uri);
  Future<void> stop();
}

class PhoneAlarmSounds implements AlarmSounds {
  static const _channel = MethodChannel('hisabro/alarm_sounds');

  @override
  Future<List<AlarmSound>> all() async => [
    for (final s in await _channel.invokeListMethod<Map>('all') ?? const [])
      _sound(s),
  ];

  @override
  Future<AlarmSound?> pick() async {
    final picked = await _channel.invokeMethod<Map>('pick');
    return picked == null ? null : _sound(picked);
  }

  static AlarmSound _sound(Map<dynamic, dynamic> s) =>
      (uri: s['uri'] as String, name: s['name'] as String);

  @override
  Future<void> play(String? uri) => _channel.invokeMethod('play', uri);

  @override
  Future<void> stop() => _channel.invokeMethod('stop');
}
