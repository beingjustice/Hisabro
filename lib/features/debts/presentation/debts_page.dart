import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/top_bar.dart';
import '../../../core/widgets/segments.dart';

import '../../../core/widgets/glass.dart';
import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/cards.dart';
import '../domain/debt.dart';
import '../../../core/l10n/l10n.dart';

class DebtsPage extends ConsumerWidget {
  const DebtsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => DefaultTabController(
    length: 2,
    child: GlassScaffold(
      appBar: TopBar(
        title: Text('Lend & borrow'.tr),
        bottom: SegmentTabs(labels: ["You'll get".tr, 'You owe'.tr]),
        actions: [
          BarButton(
            tooltip: 'New'.tr,
            icon: const Icon(LucideIcons.plus),
            onPressed: () => context.push('/debts/new'),
          ),
        ],
      ),
      body: AsyncView(
        value: ref.watch(debtsProvider),
        onRetry: () => ref.invalidate(debtsProvider),
        builder: (debts) => TabBarView(
          children: [
            for (final direction in DebtDirection.values)
              _DebtList(
                debts:
                    [
                      for (final d in debts)
                        if (d.direction == direction) d,
                    ]..sort(
                      (a, b) => (a.isSettled ? 1 : 0) - (b.isSettled ? 1 : 0),
                    ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _DebtList extends StatelessWidget {
  const _DebtList({required this.debts});

  final List<Debt> debts;

  @override
  Widget build(BuildContext context) {
    if (debts.isEmpty) {
      return EmptyState(
        icon: LucideIcons.handshake,
        title: 'Nothing here yet'.tr,
        message: 'Tap New to record money lent or borrowed.'.tr,
      );
    }
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = debts.fold(0, (sum, d) => sum + d.outstandingMinor);
    return PageList(
      padding: const EdgeInsets.fromLTRB(Insets.md, 0, Insets.md, 96),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Insets.xs,
            vertical: Insets.md,
          ),
          child: Text(
            Money.format(total),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        CardGroup(
          children: [
            for (final d in debts)
              ListTile(
                onTap: () => context.push('/debts/${d.id}'),
                leading: IconBadge(text: d.person),
                title: Text(d.person),
                subtitle: Text(
                  debtStatus(d),
                  style: TextStyle(
                    color: d.isOverdue(DateTime.now())
                        ? scheme.error
                        : scheme.onSurfaceVariant,
                  ),
                ),
                trailing: Text(
                  Money.format(
                    d.isSettled ? d.principalMinor : d.outstandingMinor,
                  ),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: d.isSettled ? scheme.onSurfaceVariant : null,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

String debtStatus(Debt debt) {
  if (debt.isSettled) return 'Settled'.tr;
  final due = debt.dueAt;
  if (due == null) return 'No due date'.tr;
  final date = formatDate('d MMM yyyy', due);
  return debt.isOverdue(DateTime.now())
      ? 'Overdue since {date}'.trArgs({'date': date})
      : 'Due {date}'.trArgs({'date': date});
}
