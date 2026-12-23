import 'package:freezed_annotation/freezed_annotation.dart';

import '../../transactions/domain/transaction_entry.dart';

part 'budget.freezed.dart';

/// An expense category with what was spent this month and its optional limit.
@freezed
abstract class CategoryBudget with _$CategoryBudget {
  const factory CategoryBudget({
    required TxCategory category,
    required int spentMinor,
    int? limitMinor,
  }) = _CategoryBudget;
}

abstract interface class BudgetRepository {
  Stream<List<CategoryBudget>> watchMonth(DateTime month);

  /// Sets the monthly limit, or removes it when [limitMinor] is null.
  Future<void> setLimit(String categoryId, int? limitMinor);
}
