import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/sheets.dart';
import '../../../core/widgets/cards.dart';
import '../../reports/domain/month_report.dart';
import '../../transactions/domain/transaction_entry.dart';
import '../../transactions/presentation/transaction_tile.dart';
import '../domain/shopping.dart';
import 'space_avatar.dart';
import 'space_sheet.dart';
import '../../../core/l10n/l10n.dart';

class SpacePage extends ConsumerStatefulWidget {
  const SpacePage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<SpacePage> createState() => _SpacePageState();
}

class _SpacePageState extends ConsumerState<SpacePage> {
  var _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  Future<void> _open(DateTime day) async {
    try {
      final id = await ref
          .read(shoppingRepositoryProvider)
          .openDay(widget.id, day);
      if (!mounted) return;
      setState(() => _month = DateTime(day.year, day.month));
      context.push('/bazar-list/$id');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the list. Try again.'.tr)),
      );
    }
  }

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (day != null) await _open(day);
  }

  Future<void> _delete() async {
    final deleted = await confirmDelete(
      context,
      title: 'Delete this space?'.tr,
      message:
          'Its bazar lists are removed. Its income, expenses and remaining '
                  'money move to Personal.'
              .tr,
      onDelete: () =>
          ref.read(shoppingRepositoryProvider).deleteSpace(widget.id),
    );
    if (deleted && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final space = ref
        .watch(spacesProvider)
        .value
        ?.where((s) => s.id == widget.id)
        .firstOrNull;
    final name = space?.name ?? '';
    final isPersonal = space?.isDefault ?? false;
    final provider = spaceMonthProvider((widget.id, _month));
    void edit() => showAppSheet<void>(context, SpaceSheet(space: space));
    final page = Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: InkWell(
          onTap: space == null ? null : edit,
          borderRadius: BorderRadius.circular(Corners.control),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Insets.xs),
            child: Row(
              spacing: Insets.sm,
              children: [
                if (space != null) SpaceAvatar(space: space),
                Expanded(
                  child: Text(name.trName, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
        ),
        actions: [
          PopupMenuButton<VoidCallback>(
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              if (space != null)
                PopupMenuItem(value: edit, child: Text('Edit space'.tr)),
              if (space?.isDefault == false)
                PopupMenuItem(value: _delete, child: Text('Delete'.tr)),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AsyncView(
                value: ref.watch(provider),
                onRetry: () => ref.invalidate(provider),
                builder: (lists) => AsyncView(
                  value: ref.watch(transactionsProvider),
                  onRetry: () => ref.invalidate(transactionsProvider),
                  builder: (entries) => _content(
                    lists,
                    entries,
                    space?.balanceMinor ?? 0,
                    isPersonal,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Insets.md),
              child: Row(
                spacing: Insets.sm,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.push(
                        '/space/${widget.id}/add',
                        extra: isPersonal && space!.balanceMinor <= 0,
                      ),
                      child: Text('Add entry'.tr),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _open(DateTime.now()),
                      child: Text("Today's bazar".tr),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (space == null) return page;
    return Theme(
      data: AppTheme.tinted(accentOf(space), Theme.of(context).brightness),
      child: page,
    );
  }

  Widget _content(
    List<ShoppingList> lists,
    List<TransactionEntry> all,
    int balance,
    bool isPersonal,
  ) {
    final theme = Theme.of(context);
    final report = MonthReport(
      _month,
      all.where((e) => e.spaceId == widget.id),
    );
    final others = [
      for (final e in report.entries.reversed)
        if (e.shoppingListId == null) e,
    ];
    Widget hint(String text) => PaddedCard(
      child: SizedBox(
        width: double.infinity,
        child: Text(
          text,
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
    );
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: Insets.md),
      children: [
        BalanceCard(
          label: 'Left in this space'.tr,
          minor: balance,
          valueKey: const Key('space-balance'),
          footer: balance <= 0 && isPersonal
              ? 'Add income before you spend from this space.'.tr
              : balance < 0
              ? 'More was spent than came in.'.tr
              : null,
        ),
        if (balance > 0 && !isPersonal) ...[
          const SizedBox(height: Insets.sm),
          CardGroup(
            children: [
              ListTile(
                leading: const IconBadge(icon: LucideIcons.undo2),
                title: Text('Return leftover money'.tr),
                subtitle: Text('Comes off its income'.tr),
                trailing: const Icon(LucideIcons.chevronRight),
                onTap: () =>
                    context.push('/space/${widget.id}/return', extra: balance),
              ),
            ],
          ),
        ],
        const SizedBox(height: Insets.sm),
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month'.tr,
              icon: const Icon(LucideIcons.chevronLeft),
              onPressed: () => _shift(-1),
            ),
            Expanded(
              child: Text(
                formatDate('MMMM yyyy', _month),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Next month'.tr,
              icon: const Icon(LucideIcons.chevronRight),
              onPressed: () => _shift(1),
            ),
          ],
        ),
        const SizedBox(height: Insets.xs),
        Row(
          spacing: Insets.sm,
          children: [
            MoneyStat('Income', report.incomeMinor, LucideIcons.arrowDownLeft),
            MoneyStat(
              'Spent',
              report.expenseMinor,
              LucideIcons.arrowUpRight,
              valueKey: const Key('month-total'),
            ),
          ],
        ),
        const SizedBox(height: Insets.md),
        SectionTitle('Bazar'.tr, action: 'Pick a date'.tr, onAction: _pickDay),
        if (lists.isEmpty)
          hint('No bazar lists this month.'.tr)
        else
          CardGroup(
            children: [
              for (final l in lists)
                ListTile(
                  onTap: () => context.push('/bazar-list/${l.id}'),
                  leading: const IconBadge(icon: LucideIcons.shoppingBasket),
                  title: Text(formatDate('EEE, d MMM', l.day)),
                  subtitle: Text(
                    l.itemCount == 0
                        ? 'Empty list'.tr
                        : '{bought} of {total} bought'.trArgs({
                            'bought': l.boughtCount,
                            'total': l.itemCount,
                          }),
                  ),
                  trailing: Text(
                    Money.format(l.totalMinor),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
            ],
          ),
        const SizedBox(height: Insets.md),
        SectionTitle('Other income and expenses'.tr),
        if (others.isEmpty)
          hint('Rent, transport, salary and so on go here.'.tr)
        else
          CardGroup(
            children: [
              for (final e in others)
                TransactionTile(entry: e, showSpace: false),
            ],
          ),
        const SizedBox(height: Insets.md),
      ],
    );
  }
}
