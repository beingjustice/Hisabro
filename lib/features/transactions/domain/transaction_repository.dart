import 'transaction_entry.dart';

abstract interface class TransactionRepository {
  Stream<List<TransactionEntry>> watchAll({int? limit, String? debtId});
  Stream<List<TxCategory>> watchCategories();
  Stream<MonthSummary> watchMonth(DateTime month);

  /// Creates the transaction, or updates it when [draft] has an id.
  /// Throws [ArgumentError] when the draft is invalid.
  Future<void> save(TransactionDraft draft);

  Future<void> delete(String id);
  Future<void> restore(String id);
}
