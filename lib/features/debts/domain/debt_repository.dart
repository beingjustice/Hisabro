import 'debt.dart';

abstract interface class DebtRepository {
  Stream<List<Debt>> watchAll();

  /// Records the debt and moves the money out of (lent) or into (borrowed)
  /// the account.
  Future<void> create({
    required String person,
    required DebtDirection direction,
    required int amountMinor,
    required String accountId,
    required DateTime occurredAt,
    DateTime? dueAt,
    String note = '',
  });

  /// Throws [ArgumentError] when the amount is not between zero and what is
  /// still outstanding.
  Future<void> repay({
    required String debtId,
    required int amountMinor,
    required String accountId,
    required DateTime occurredAt,
  });

  /// Removes the debt and every money movement that belongs to it.
  Future<void> delete(String id);
}
