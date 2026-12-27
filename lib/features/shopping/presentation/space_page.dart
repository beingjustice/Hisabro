import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/top_bar.dart';

import '../../../core/widgets/glass.dart';
import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/sheets.dart';
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/select_field.dart';
import '../../reports/domain/month_report.dart';
import '../../transactions/domain/transaction_entry.dart';
import '../../transactions/presentation/transaction_tile.dart';
import '../domain/shopping.dart';
import 'list_sheets.dart';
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

  Future<void> _openToday() async {
    final shopping = ref.read(shoppingRepositoryProvider);
    final now = DateTime.now();
    try {
      final lists = await shopping.listsOn(widget.id, now);
      if (!mounted) return;
      String? id;
      if (lists.length > 1) {
        final picked = await pickOption<String>(
          context,
          title: "Today's bazar".tr,
          value: null,
          options: [
            for (final l in lists) SelectOption(l.id, l.name ?? 'Bazar'.tr),
          ],
        );
        id = picked?.value;
      } else {
        id = await shopping.openDay(widget.id, now);
      }
      if (id == null || !mounted) return;
      setState(() => _month = DateTime(now.year, now.month));
      context.push('/bazar-list/$id');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the list. Try again.'.tr)),
      );
    }
  }

  Future<void> _addList() async {
    final id = await showAppSheet<String>(
      context,
      ListSheet.create(spaceId: widget.id),
    );
    if (id != null && mounted) context.push('/bazar-list/$id');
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
    final page = GlassScaffold(
      appBar: TopBar(
        title: InkWell(
          onTap: space == null ? null : edit,
          borderRadius: BorderRadius.circular(Corners.control),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Insets.xs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Insets.sm,
              children: [
                if (space != null) SpaceAvatar(space: space),
                Flexible(
                  child: Text(name.trName, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
        ),
        actions: [
          MoreButton(
            actions: [
              if (space != null)
                MenuAction('Edit space'.tr, LucideIcons.pencil, edit),
              if (space?.isDefault == false)
                MenuAction(
                  'Delete'.tr,
                  LucideIcons.trash2,
                  _delete,
                  isDestructive: true,
                ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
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
                      onPressed: () => _openToday(),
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
    return PageList(
      padding: const EdgeInsets.fromLTRB(Insets.md, Insets.sm, Insets.md, 0),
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
        SectionTitle('Bazar'.tr, action: 'New list'.tr, onAction: _addList),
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
                    [
                      ?l.name,
                      l.itemCount == 0
                          ? 'Empty list'.tr
                          : '{bought} of {total} bought'.trArgs({
                              'bought': l.boughtCount,
                              'total': l.itemCount,
                            }),
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
