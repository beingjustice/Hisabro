import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/core/l10n/bangla.dart';
import 'package:hisabro/core/l10n/l10n.dart';
import 'package:hisabro/core/money/money.dart';
import 'package:hisabro/features/shopping/domain/shopping.dart';

void main() {
  tearDown(() => L10n.isBangla = false);

  test('every translated text has Bangla with the same placeholders', () {
    const literal = r"""(?:'(?:[^'\\\n$]|\\.)*'|"(?:[^"\\\n$]|\\.)*")""";
    final pattern = RegExp('($literal(?:\\s+$literal)*)\\s*\\.tr(?:Args)?\\b');
    final found = <String>{};
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      for (final m in pattern.allMatches(file.readAsStringSync())) {
        found.add(
          RegExp(literal)
              .allMatches(m[1]!)
              .map((l) => l[0]!.substring(1, l[0]!.length - 1))
              .join(),
        );
      }
    }
    expect(found.length, greaterThan(150));
    expect(found.where((t) => !bangla.containsKey(t)), isEmpty);
    Set<String?> names(String text) => {
      for (final m in RegExp(r'\{\w+\}').allMatches(text)) m[0],
    };
    bangla.forEach((en, bn) => expect(names(bn), names(en), reason: en));
  });

  test('Bangla shows and accepts Bangla digits', () {
    expect(Money.parse('১২৩.৫০'), 12350);
    expect(Quantity.parse('২.৫'), 2500);
    expect(Money.format(12345650), '৳1,23,456.50');
    L10n.isBangla = true;
    expect(Money.format(-12345650), '−৳১,২৩,৪৫৬.৫০');
    expect(
      formatDate('d MMMM yyyy', DateTime(2026, 12, 23)),
      '২৩ ডিসেম্বর ২০২৬',
    );
    expect('Due in {days} days'.trArgs({'days': 3}), '৩ দিন পর দিতে হবে');
    expect('Cash'.trName, 'নগদ');
    expect('Basha'.trName, 'Basha');
  });

  test('times read naturally in both languages', () {
    addTearDown(() => L10n.isBangla = false);
    const minutes = [0, 5 * 60, 9 * 60 + 5, 12 * 60, 16 * 60, 18 * 60, 21 * 60];
    L10n.isBangla = false;
    expect(
      [for (final m in minutes) formatTime(m)],
      [
        '12:00 AM',
        '5:00 AM',
        '9:05 AM',
        '12:00 PM',
        '4:00 PM',
        '6:00 PM',
        '9:00 PM',
      ],
    );
    L10n.isBangla = true;
    expect(
      [for (final m in minutes) formatTime(m)],
      [
        'রাত ১২:০০',
        'ভোর ৫:০০',
        'সকাল ৯:০৫',
        'দুপুর ১২:০০',
        'বিকাল ৪:০০',
        'সন্ধ্যা ৬:০০',
        'রাত ৯:০০',
      ],
    );
  });
}
