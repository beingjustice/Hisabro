import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/top_bar.dart';

import '../../../core/widgets/glass.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/cards.dart';
import '../domain/transaction_entry.dart';
import 'transaction_tile.dart';
import '../../../core/l10n/l10n.dart';

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

const _filters = <(String, Set<TransactionType>)>[
  ('All', {...TransactionType.values}),
  ('Expense', {TransactionType.expense}),
  ('Income', {TransactionType.income, TransactionType.returned}),
  ('Transfer', {TransactionType.transfer}),
  ('Lend & borrow', {TransactionType.moneyIn, TransactionType.moneyOut}),
];

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) => GlassScaffold(
    appBar: TopBar(
      title: Text('Activity'.tr),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Insets.md),
          child: Row(
            spacing: Insets.sm,
            children: [
              for (final (i, (label, _)) in _filters.indexed)
                ChoiceChip(
                  label: Text(label.tr),
                  showCheckmark: false,
                  selected: _filter == i,
                  onSelected: (_) => setState(() => _filter = i),
                ),
            ],
          ),
        ),
      ),
    ),
    body: AsyncView(
      value: ref.watch(transactionsProvider),
      onRetry: () => ref.invalidate(transactionsProvider),
      builder: (all) => Builder(builder: (context) => _list(context, all)),
    ),
  );

  Widget _list(BuildContext context, List<TransactionEntry> all) {
    final entries = [
      for (final e in all)
        if (_filters[_filter].$2.contains(e.type)) e,
    ];
    if (entries.isEmpty) {
      return EmptyState(
        icon: LucideIcons.receiptText,
        title: 'Nothing here yet'.tr,
        message: 'Transactions you add will appear here.'.tr,
      );
    }
    final days = <List<TransactionEntry>>[];
    for (final e in entries) {
      if (days.isEmpty ||
          !DateUtils.isSameDay(days.last.first.occurredAt, e.occurredAt)) {
        days.add([]);
      }
      days.last.add(e);
    }
    return ListView.builder(
      padding: PageList.inset(context, const EdgeInsets.all(Insets.md)),
      itemCount: days.length,
      itemBuilder: (context, i) => Padding(
        padding: const EdgeInsets.only(bottom: Insets.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(_dayLabel(days[i].first.occurredAt)),
            CardGroup(
              children: [for (final e in days[i]) TransactionTile(entry: e)],
            ),
          ],
        ),
      ),
    );
  }

  String _dayLabel(DateTime day) {
    final now = DateTime.now();
    if (DateUtils.isSameDay(day, now)) return 'Today'.tr;
    if (DateUtils.isSameDay(day, DateTime(now.year, now.month, now.day - 1))) {
      return 'Yesterday'.tr;
    }
    return formatDate('EEE, d MMM yyyy', day);
  }
}
