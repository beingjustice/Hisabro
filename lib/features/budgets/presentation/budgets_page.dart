import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/cards.dart';
import '../../transactions/presentation/transaction_tile.dart';
import '../domain/budget.dart';
import '../../../core/l10n/l10n.dart';

class BudgetsPage extends ConsumerWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: Text('${'Budgets'.tr} · ${formatDate('MMMM', DateTime.now())}'),
    ),
    body: AsyncView(
      value: ref.watch(budgetsProvider),
      onRetry: () => ref.invalidate(budgetsProvider),
      builder: (budgets) => ListView(
        padding: const EdgeInsets.all(Insets.md),
        children: [
          CardGroup(
            children: [for (final b in budgets) _BudgetTile(budget: b)],
          ),
        ],
      ),
    ),
  );
}

class _BudgetTile extends StatelessWidget {
  const _BudgetTile({required this.budget});

  final CategoryBudget budget;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spent = budget.spentMinor;
    final limit = budget.limitMinor;
    final over = limit != null && spent > limit;
    return ListTile(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => _LimitSheet(budget: budget),
      ),
      leading: IconBadge(icon: categoryIcon(budget.category.iconKey)),
      title: Text(budget.category.name.trName),
      subtitle: limit == null
          ? Text('{amount} spent'.trArgs({'amount': Money.format(spent)}))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: LinearProgressIndicator(
                    value: (spent / limit).clamp(0, 1),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                    color: over ? scheme.error : scheme.primary,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
                Text(
                  over
                      ? '{amount} over {limit}'.trArgs({
                          'amount': Money.format(spent - limit),
                          'limit': Money.format(limit),
                        })
                      : '{amount} left of {limit}'.trArgs({
                          'amount': Money.format(limit - spent),
                          'limit': Money.format(limit),
                        }),
                  style: TextStyle(color: over ? scheme.error : null),
                ),
              ],
            ),
      trailing: limit == null
          ? Text('Set limit'.tr, style: TextStyle(color: scheme.primary))
          : const Icon(LucideIcons.chevronRight),
    );
  }
}

class _LimitSheet extends ConsumerStatefulWidget {
  const _LimitSheet({required this.budget});

  final CategoryBudget budget;

  @override
  ConsumerState<_LimitSheet> createState() => _LimitSheetState();
}

class _LimitSheetState extends ConsumerState<_LimitSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _limit = TextEditingController(
    text: switch (widget.budget.limitMinor) {
      null => '',
      final minor => Money.toInput(minor),
    },
  );
  bool _failed = false;

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  Future<void> _set(int? minor) async {
    try {
      await ref
          .read(budgetRepositoryProvider)
          .setLimit(widget.budget.category.id, minor);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      Insets.md,
      0,
      Insets.md,
      Insets.lg + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Insets.md,
        children: [
          Text(
            '{name} budget'.trArgs({
              'name': widget.budget.category.name.trName,
            }),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          AmountField(
            key: const Key('limit'),
            controller: _limit,
            label: 'Monthly limit'.tr,
            autofocus: true,
          ),
          if (_failed)
            Text(
              'Could not save. Please try again.'.tr,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          FilledButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                _set(Money.parse(_limit.text));
              }
            },
            child: Text('Save limit'.tr),
          ),
          if (widget.budget.limitMinor != null)
            Center(
              child: TextButton(
                onPressed: () => _set(null),
                child: Text('Remove limit'.tr),
              ),
            ),
        ],
      ),
    ),
  );
}
