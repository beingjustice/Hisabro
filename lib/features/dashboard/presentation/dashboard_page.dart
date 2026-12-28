import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/top_bar.dart';

import '../../../core/widgets/glass.dart';
import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/glass_border.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/cards.dart';
import '../../bills/presentation/bills_page.dart';
import '../../debts/domain/debt.dart';
import '../../reports/domain/month_report.dart';
import '../../shopping/domain/shopping.dart';
import '../../reports/presentation/charts.dart';
import '../../transactions/domain/transaction_entry.dart';
import '../../transactions/presentation/transaction_tile.dart';
import '../../../core/l10n/l10n.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => GlassScaffold(
    appBar: TopBar(title: const Text('Hisabro')),
    body: AsyncView(
      value: ref.watch(spacesProvider),
      onRetry: () => ref.invalidate(spacesProvider),
      builder: (allSpaces) => AsyncView(
        value: ref.watch(transactionsProvider),
        onRetry: () => ref.invalidate(transactionsProvider),
        builder: (entries) => Builder(
          builder: (context) => _content(context, allSpaces, entries),
        ),
      ),
    ),
  );

  Widget _content(
    BuildContext context,
    List<ShoppingSpace> allSpaces,
    List<TransactionEntry> entries,
  ) {
    final now = DateTime.now();
    final months = recentMonths(DateTime(now.year, now.month), entries);
    final month = months.last;
    final spaces = [
      for (final s in allSpaces)
        if (s.monthMinor > 0) (name: s.name.trName, minor: s.monthMinor),
    ]..sort((a, b) => b.minor.compareTo(a.minor));
    final personal = allSpaces.where((s) => s.isDefault).firstOrNull;
    const gap = SizedBox(height: Insets.md);
    return SingleChildScrollView(
      padding: PageList.inset(
        context,
        const EdgeInsets.fromLTRB(Insets.md, Insets.sm, Insets.md, Insets.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BalanceCard(
            label: 'Total balance'.tr,
            minor: personal?.balanceMinor ?? 0,
            valueKey: const Key('total-balance'),
            footer: 'Personal'.trName,
            extraLabel: 'Total expense'.tr,
            extraMinor: entries
                .where((e) => e.type == TransactionType.expense)
                .fold<int>(0, (sum, e) => sum + e.amountMinor),
            extraNote: 'All spaces'.tr,
            onTap: personal == null
                ? null
                : () => context.push('/space/${personal.id}'),
          ),
          const SizedBox(height: Insets.lg),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _QuickAction('Budgets', LucideIcons.chartPie, '/budgets'),
              _QuickAction('Lending', LucideIcons.handshake, '/debts'),
              _QuickAction('Bills', LucideIcons.receiptText, '/bills'),
              _QuickAction('Savings', LucideIcons.piggyBank, '/goals'),
            ],
          ),
          gap,
          const _ComingUp(),
          SectionTitle(
            formatDate('MMMM yyyy', now),
            action: 'Report'.tr,
            onAction: () => context.push('/report'),
          ),
          Row(
            spacing: Insets.sm,
            children: [
              MoneyStat('Income', month.incomeMinor, LucideIcons.arrowDownLeft),
              MoneyStat('Spent', month.expenseMinor, LucideIcons.arrowUpRight),
            ],
          ),
          const SizedBox(height: Insets.sm),
          PaddedCard(
            child: TrendChart(
              months: months,
              selected: month.month,
              onSelect: (m) => context.push('/report', extra: m),
            ),
          ),
          const SizedBox(height: Insets.sm),
          PaddedCard(
            child: SpendBars(
              title: 'Spending by category'.tr,
              spends: month.categories.take(5).toList(),
              total: month.expenseMinor,
              empty: 'Nothing spent this month.'.tr,
            ),
          ),
          if (spaces.isNotEmpty) ...[
            const SizedBox(height: Insets.sm),
            PaddedCard(
              child: SpendBars(
                title: 'Spending by space'.tr,
                spends: spaces,
                total: spaces.fold(0, (sum, s) => sum + s.minor),
                empty: '',
              ),
            ),
          ],
          gap,
          SectionTitle(
            'Recent'.tr,
            action: 'See all'.tr,
            onAction: () => context.go('/transactions'),
          ),
          if (entries.isEmpty)
            Card(
              child: EmptyState(
                icon: LucideIcons.receiptText,
                title: 'No transactions yet'.tr,
                message: 'Open a space to record your first one.'.tr,
              ),
            )
          else
            CardGroup(
              children: [
                for (final e in entries.take(5)) TransactionTile(entry: e),
              ],
            ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(this.label, this.icon, this.path);

  final String label;
  final IconData icon;
  final String path;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(Corners.control),
        onTap: () => context.push(path),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Insets.xs),
          child: Column(
            spacing: Insets.sm,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: ShapeDecoration(
                  color: AppTheme.glass(scheme),
                  shape: GlassBorder(
                    18,
                    isLight: scheme.brightness == Brightness.light,
                  ),
                ),
                child: Icon(icon, size: 22, color: scheme.primary),
              ),
              Text(
                label.tr,
                maxLines: 1,
                style: theme.textTheme.labelMedium?.copyWith(letterSpacing: 0),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The next bill and open debts. Takes no space when there are none.
class _ComingUp extends ConsumerWidget {
  const _ComingUp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bill = ref.watch(billsProvider).value?.firstOrNull;
    final debts = ref.watch(debtsProvider).value ?? const <Debt>[];
    int due(DebtDirection direction) => debts
        .where((d) => d.direction == direction)
        .fold(0, (sum, d) => sum + d.outstandingMinor);
    final get = due(DebtDirection.lent);
    final owe = due(DebtDirection.borrowed);
    const arrow = Icon(LucideIcons.chevronRight, size: 18);
    final rows = [
      if (bill != null)
        ListTile(
          leading: const IconBadge(icon: LucideIcons.bell),
          title: Text('${bill.name} · ${Money.format(bill.amountMinor)}'),
          subtitle: Text(billStatus(bill)),
          trailing: arrow,
          onTap: () => context.push('/bills'),
        ),
      if (get > 0 || owe > 0)
        ListTile(
          leading: const IconBadge(icon: LucideIcons.handshake),
          title: Text(
            [
              if (get > 0)
                "You'll get {amount}".trArgs({'amount': Money.format(get)}),
              if (owe > 0)
                'You owe {amount}'.trArgs({'amount': Money.format(owe)}),
            ].join(' · '),
          ),
          subtitle: Text('Lend & borrow'.tr),
          trailing: arrow,
          onTap: () => context.push('/debts'),
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: CardGroup(children: rows),
    );
  }
}
