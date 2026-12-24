import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/motion.dart';
import '../domain/month_report.dart';
import '../../../core/l10n/l10n.dart';

/// Income next to spending for each month. Tapping a month selects it, which
/// shows its exact figures above.
class TrendChart extends StatelessWidget {
  const TrendChart({
    super.key,
    required this.months,
    required this.selected,
    required this.onSelect,
  });

  final List<MonthReport> months;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  static const _height = 140.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Checked for contrast and colour blindness on each background.
    final (income, spent) = scheme.brightness == Brightness.dark
        ? (const Color(0xFF1AAE8A), const Color(0xFFB9622E))
        : (const Color(0xFF00704F), const Color(0xFFC7763A));
    var largest = 1;
    for (final m in months) {
      for (final v in [m.incomeMinor, m.expenseMinor]) {
        if (v > largest) largest = v;
      }
    }
    Widget bar(int minor, Color color) => Grow(
      value: minor <= 0
          ? 0
          : (_height * minor / largest).clamp(2, _height).toDouble(),
      builder: (height) => Container(
        width: 12,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ),
    );
    Widget legend(String label, Color color) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Insets.xs,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Text(label.tr, style: theme.textTheme.bodySmall),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: Insets.md,
          children: [
            Expanded(
              child: Text('Six months'.tr, style: theme.textTheme.titleMedium),
            ),
            legend('Income', income),
            legend('Spent', spent),
          ],
        ),
        const SizedBox(height: Insets.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final m in months)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: m.month == selected,
                  label: '{month}, income {income}, spent {spent}'.trArgs({
                    'month': formatDate('MMMM', m.month),
                    'income': Money.format(m.incomeMinor),
                    'spent': Money.format(m.expenseMinor),
                  }),
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onSelect(m.month),
                    child: Column(
                      children: [
                        Container(
                          height: _height,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: scheme.outline),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            spacing: 2,
                            children: [
                              bar(m.incomeMinor, income),
                              bar(m.expenseMinor, spent),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            formatDate('MMM', m.month),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: m.month == selected
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant,
                              fontWeight: m.month == selected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Amounts as bars, largest first, each labelled with its share of [total].
class SpendBars extends StatelessWidget {
  const SpendBars({
    super.key,
    required this.title,
    required this.spends,
    required this.total,
    required this.empty,
  });

  final String title;
  final List<CategorySpend> spends;
  final int total;
  final String empty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: Insets.sm),
        if (spends.isEmpty)
          Text(
            empty,
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          )
        else
          for (final s in spends)
            _SpendBar(spend: s, largest: spends.first.minor, total: total),
      ],
    );
  }
}

class _SpendBar extends StatelessWidget {
  const _SpendBar({
    required this.spend,
    required this.largest,
    required this.total,
  });

  final CategorySpend spend;
  final int largest;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (spend.minor * 100 / total).round();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Insets.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Row(
            children: [
              Expanded(child: Text(spend.name)),
              Text(
                '${Money.format(spend.minor)} · '
                        '${percent == 0 ? '<1' : percent}%'
                    .localDigits,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          Grow(
            value: (spend.minor / largest).clamp(0.01, 1),
            builder: (width) => FractionallySizedBox(
              widthFactor: width,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
