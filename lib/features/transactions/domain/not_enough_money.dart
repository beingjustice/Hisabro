import '../../../core/l10n/l10n.dart';
import '../../../core/money/money.dart';

/// Thrown when an expense or a return is more than the money in its space.
class NotEnoughMoney implements Exception {
  const NotEnoughMoney(this.shortMinor, {this.isReturn = false});

  final int shortMinor;
  final bool isReturn;

  String get message =>
      (isReturn
              ? 'That is {amount} more than this space has.'
              : 'This space is short by {amount}. Add income to it first.')
          .trArgs({'amount': Money.format(shortMinor)});
}
