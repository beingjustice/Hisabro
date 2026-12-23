import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

/// Lets a number field take Latin or Bangla digits.
final numberInput = [
  FilteringTextInputFormatter.allow(RegExp('[0-9\u09E6-\u09EF.]')),
];

/// Money is always held as an integer number of minor units (poisha), never as
/// a double, so sums stay exact.
abstract final class Money {
  static const symbol = '৳';
  static final _pattern = RegExp(r'^\d{1,10}(\.\d{0,2})?$');
  static final _grouping = NumberFormat('#,##,##0', 'en_IN');

  /// Parses user input to minor units. Returns null when it is not a valid
  /// amount with at most two decimals.
  static int? parse(String input) {
    final text = input.trim().latinDigits.replaceAll(',', '');
    if (!_pattern.hasMatch(text)) return null;
    final parts = text.split('.');
    final fraction = parts.length == 2 ? parts[1].padRight(2, '0') : '00';
    return int.parse(parts[0]) * 100 + int.parse(fraction);
  }

  static String format(int minor, {bool showSign = false}) {
    final abs = minor.abs();
    final fraction = abs % 100;
    final decimals = fraction == 0
        ? ''
        : '.${fraction.toString().padLeft(2, '0')}';
    final sign = minor < 0 ? '−' : (showSign && minor > 0 ? '+' : '');
    return '$sign$symbol${_grouping.format(abs ~/ 100)}$decimals'.localDigits;
  }

  /// Plain text for an editable amount field.
  static String toInput(int minor) {
    final fraction = minor % 100;
    final text = fraction == 0
        ? '${minor ~/ 100}'
        : '${minor ~/ 100}.${fraction.toString().padLeft(2, '0')}';
    return text.localDigits;
  }
}
