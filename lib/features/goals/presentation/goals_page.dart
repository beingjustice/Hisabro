import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/sheets.dart';
import '../../../core/widgets/cards.dart';
import '../domain/goal.dart';
import '../../../core/l10n/l10n.dart';

class GoalsPage extends ConsumerWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text('Savings goals'.tr)),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => showAppSheet<void>(context, const _NewGoalSheet()),
      icon: const Icon(LucideIcons.plus),
      label: Text('New goal'.tr),
    ),
    body: AsyncView(
      value: ref.watch(goalsProvider),
      onRetry: () => ref.invalidate(goalsProvider),
      builder: (goals) => goals.isEmpty
          ? EmptyState(
              icon: LucideIcons.piggyBank,
              title: 'No goals yet'.tr,
              message: 'Set money aside for a phone, a trip or Eid.'.tr,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                Insets.md,
                Insets.md,
                Insets.md,
                96,
              ),
              children: [
                CardGroup(
                  children: [for (final g in goals) _GoalTile(goal: g)],
                ),
              ],
            ),
    ),
  );
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({required this.goal});

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: () => showAppSheet<void>(context, _GoalSheet(goal: goal)),
      leading: IconBadge(
        icon: goal.isReached ? LucideIcons.circleCheck : LucideIcons.piggyBank,
        active: goal.isReached,
      ),
      title: Text(goal.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          Text(
            '{saved} of {target}'.trArgs({
              'saved': Money.format(goal.savedMinor),
              'target': Money.format(goal.targetMinor),
            }),
          ),
        ],
      ),
      trailing: Text('${(goal.progress * 100).floor()}%'.localDigits),
    );
  }
}

class _NewGoalSheet extends ConsumerStatefulWidget {
  const _NewGoalSheet();

  @override
  ConsumerState<_NewGoalSheet> createState() => _NewGoalSheetState();
}

class _NewGoalSheetState extends ConsumerState<_NewGoalSheet> {
  final _name = TextEditingController();
  final _target = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SheetForm(
    title: 'New goal'.tr,
    children: [
      NameField(key: const Key('goal-name'), controller: _name),
      AmountField(
        key: const Key('goal-target'),
        controller: _target,
        label: 'Target amount'.tr,
      ),
      SubmitButton(
        label: 'Save goal'.tr,
        onSubmit: () async {
          await ref
              .read(goalRepositoryProvider)
              .create(
                name: _name.text,
                targetMinor: Money.parse(_target.text)!,
              );
          if (context.mounted) Navigator.pop(context);
        },
      ),
    ],
  );
}

class _GoalSheet extends ConsumerStatefulWidget {
  const _GoalSheet({required this.goal});

  final Goal goal;

  @override
  ConsumerState<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<_GoalSheet> {
  final _amount = TextEditingController();
  bool _takeOut = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SheetForm(
    title: widget.goal.name,
    children: [
      SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: false, label: Text('Add money'.tr)),
          ButtonSegment(value: true, label: Text('Take out'.tr)),
        ],
        selected: {_takeOut},
        onSelectionChanged: (s) => setState(() => _takeOut = s.first),
      ),
      AmountField(
        key: const Key('goal-amount'),
        controller: _amount,
        autofocus: true,
      ),
      Text(
        'The money stays in your accounts. This only tracks what you have set '
                'aside.'
            .tr,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      SubmitButton(
        label: 'Save'.tr,
        onSubmit: () async {
          final minor = Money.parse(_amount.text)!;
          await ref
              .read(goalRepositoryProvider)
              .add(widget.goal.id, _takeOut ? -minor : minor);
          if (context.mounted) Navigator.pop(context);
        },
      ),
      const SizedBox(height: Insets.xs),
      TextButton(
        onPressed: () async {
          final deleted = await confirmDelete(
            context,
            title: 'Delete this goal?'.tr,
            message: 'Your account balances do not change.'.tr,
            onDelete: () =>
                ref.read(goalRepositoryProvider).delete(widget.goal.id),
          );
          if (deleted && context.mounted) Navigator.pop(context);
        },
        child: Text('Delete goal'.tr),
      ),
    ],
  );
}
