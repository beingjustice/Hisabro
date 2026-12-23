import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/core/money/money.dart';

void main() {
  test('parses amounts exactly', () {
    expect(Money.parse('0.29'), 29);
    expect(Money.parse('1,250.5'), 125050);
    expect(Money.parse('12.'), 1200);
  });

  test('rejects invalid amounts', () {
    for (final input in ['', '.', '1.234', '-5', 'abc', '1.2.3']) {
      expect(Money.parse(input), isNull, reason: input);
    }
  });

  test('formats with South Asian grouping', () {
    expect(Money.format(12345678), '৳1,23,456.78');
    expect(Money.format(-5000), '−৳50');
    expect(Money.format(5005, showSign: true), '+৳50.05');
  });

  test('editable text round-trips', () {
    for (final minor in [1, 99, 100, 125050]) {
      expect(Money.parse(Money.toInput(minor)), minor);
    }
  });
}
