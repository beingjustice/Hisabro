import '../../transactions/domain/transaction_entry.dart';
import '../../../core/l10n/l10n.dart';

typedef CategorySpend = ({String name, int minor});

/// Income and spending of one month. Transfers and debts are listed in
/// [entries] but are neither income nor spending.
class MonthReport {
  MonthReport(this.month, Iterable<TransactionEntry> all)
    : entries = [
        for (final e in all)
          if (e.occurredAt.year == month.year &&
              e.occurredAt.month == month.month)
            e,
      ]..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));

  final DateTime month;

  /// Oldest first.
  final List<TransactionEntry> entries;

  int _sum(TransactionType type) => entries
      .where((e) => e.type == type)
      .fold(0, (sum, e) => sum + e.amountMinor);

  late final int incomeMinor =
      _sum(TransactionType.income) - _sum(TransactionType.returned);
  late final int expenseMinor = _sum(TransactionType.expense);
  int get netMinor => incomeMinor - expenseMinor;

  /// Spending by category, largest first.
  late final List<CategorySpend> categories = () {
    final totals = <String?, CategorySpend>{};
    for (final e in entries) {
      if (e.type != TransactionType.expense) continue;
      final before = totals[e.categoryId]?.minor ?? 0;
      totals[e.categoryId] = (
        name: (e.categoryName ?? 'Other').trName,
        minor: before + e.amountMinor,
      );
    }
    return totals.values.toList()..sort((a, b) => b.minor.compareTo(a.minor));
  }();
}

const trendMonths = 6;

/// Reports for the months up to and including [last], oldest first.
List<MonthReport> recentMonths(DateTime last, List<TransactionEntry> all) => [
  for (var i = trendMonths - 1; i >= 0; i--)
    MonthReport(DateTime(last.year, last.month - i), all),
];

String describeEntry(TransactionEntry e) => switch (e.type) {
  TransactionType.transfer => 'Transfer to {account}'.trArgs({
    'account': e.toAccountName!.trName,
  }),
  TransactionType.returned => e.type.label,
  _ => e.person ?? (e.categoryName ?? 'Other').trName,
};

/// Negative when money left the user's accounts.
int signedMinor(TransactionEntry e) => switch (e.type) {
  TransactionType.expense ||
  TransactionType.moneyOut ||
  TransactionType.returned => -e.amountMinor,
  _ => e.amountMinor,
};
