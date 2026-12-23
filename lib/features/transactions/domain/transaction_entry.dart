import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/l10n/l10n.dart';

part 'transaction_entry.freezed.dart';
part 'transaction_entry.g.dart';

enum TransactionType {
  expense('Expense'),
  income('Income'),
  transfer('Transfer'),

  /// Money received or paid because of a debt; see the debts feature.
  moneyIn('Received'),
  moneyOut('Paid'),

  /// Money given back out of a space's income, such as what is left of the
  /// money for the bazar. It lowers the income and is not spending.
  returned('Returned');

  const TransactionType(this._label);
  final String _label;
  String get label => _label.tr;

  /// Types that belong to a space.
  static const inSpace = [expense, income];

  bool get isDebt => this == moneyIn || this == moneyOut;
}

@freezed
abstract class TxCategory with _$TxCategory {
  const factory TxCategory({
    required String id,
    required String name,
    required TransactionType type,
    required String iconKey,
  }) = _TxCategory;

  factory TxCategory.fromJson(Map<String, dynamic> json) =>
      _$TxCategoryFromJson(json);
}

/// Groceries are recorded through a space's bazar lists, not typed in.
const groceriesIconKey = 'groceries';

/// A transaction with the names needed to show it in a list.
@freezed
abstract class TransactionEntry with _$TransactionEntry {
  const factory TransactionEntry({
    required String id,
    required TransactionType type,
    required int amountMinor,
    required String accountId,
    required String accountName,
    String? toAccountId,
    String? toAccountName,
    String? categoryId,
    String? categoryName,
    String? categoryIconKey,
    String? debtId,
    String? spaceId,
    String? spaceName,
    String? person,

    /// The bazar list this expense was recorded from.
    String? shoppingListId,
    String? receiptName,
    required String note,
    required DateTime occurredAt,
  }) = _TransactionEntry;

  factory TransactionEntry.fromJson(Map<String, dynamic> json) =>
      _$TransactionEntryFromJson(json);
}

/// What the user enters. [validate] holds the business rules.
@freezed
abstract class TransactionDraft with _$TransactionDraft {
  const TransactionDraft._();

  const factory TransactionDraft({
    String? id,
    required TransactionType type,
    required int amountMinor,
    required String accountId,
    String? toAccountId,
    String? categoryId,

    /// The default space when null. Ignored for transfers.
    String? spaceId,
    @Default('') String note,
    String? receiptName,
    required DateTime occurredAt,
  }) = _TransactionDraft;

  String? validate() {
    if (type.isDebt) return 'Record this under Lend & borrow';
    if (amountMinor <= 0) return 'Enter an amount greater than zero';
    if (type == TransactionType.transfer) {
      if (toAccountId == null) return 'Choose the account to transfer to';
      if (toAccountId == accountId) return 'Choose two different accounts';
    } else if (categoryId == null && type != TransactionType.returned) {
      return 'Choose a category';
    }
    return null;
  }
}

@freezed
abstract class MonthSummary with _$MonthSummary {
  const factory MonthSummary({
    required int incomeMinor,
    required int expenseMinor,
  }) = _MonthSummary;
}
