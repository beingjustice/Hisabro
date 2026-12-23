import '../../../core/l10n/l10n.dart';
import '../../../core/money/money.dart';

/// Thrown when an expense is more than the money left in its space.
class NotEnoughMoney implements Exception {
  const NotEnoughMoney(this.shortMinor);

  final int shortMinor;

  String get message =>
      'This space is short by {amount}. Add income to it first.'.trArgs({
        'amount': Money.format(shortMinor),
      });
}
