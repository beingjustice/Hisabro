import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'bangla.dart';

/// The language the app is showing. Set by the language provider; the app
/// rebuilds every widget when it changes, so text can be looked up anywhere,
/// including in reminders and reports.
abstract final class L10n {
  static bool _isBangla = false;
  static bool get isBangla => _isBangla;
  static set isBangla(bool value) {
    if (value) initializeDateFormatting('bn');
    _isBangla = value;
  }

  static String get code => _isBangla ? 'bn' : 'en';
}

extension Translate on String {
  /// This English text in the current language.
  String get tr => L10n.isBangla ? bangla[this] ?? this : this;

  /// Like [tr], filling `{name}` placeholders from [args].
  String trArgs(Map<String, Object> args) {
    var text = tr;
    args.forEach((name, value) {
      text = text.replaceAll(
        '{$name}',
        value is int ? '$value'.localDigits : '$value',
      );
    });
    return text;
  }

  /// Names the app itself created, such as "Cash" or "Food". Anything else the
  /// user typed stays as it is.
  String get trName => L10n.isBangla ? banglaNames[this] ?? this : this;

  String get localDigits => L10n.isBangla
      ? replaceAllMapped(
          RegExp('[0-9]'),
          (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0x30 + 0x09E6),
        )
      : this;

  /// Bangla digits as 0-9, so either can be typed.
  String get latinDigits => replaceAllMapped(
    RegExp('[\u09E6-\u09EF]'),
    (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0x09E6 + 0x30),
  );
}

/// A time of day, given in minutes after midnight.
String formatTime(int minuteOfDay) {
  final hour = minuteOfDay ~/ 60;
  final time =
      '${(hour + 11) % 12 + 1}:${'${minuteOfDay % 60}'.padLeft(2, '0')}';
  if (!L10n.isBangla) return '$time ${hour < 12 ? 'AM' : 'PM'}';
  final part = switch (hour) {
    < 4 || >= 20 => 'রাত',
    < 6 => 'ভোর',
    < 12 => 'সকাল',
    < 15 => 'দুপুর',
    < 18 => 'বিকাল',
    _ => 'সন্ধ্যা',
  };
  return '$part ${time.localDigits}';
}

/// Bangla has no familiar short month names, so it always gets the full one.
String formatDate(String pattern, DateTime date) => L10n.isBangla
    ? DateFormat(
        pattern.replaceFirst(RegExp('M{3,4}'), 'MMMM'),
        'bn',
      ).format(date)
    : DateFormat(pattern).format(date);
