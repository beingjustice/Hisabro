import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/cards.dart';
import '../../accounts/presentation/account_field.dart';
import '../domain/debt.dart';
import 'debts_page.dart';
import '../../../core/l10n/l10n.dart';

class DebtDetailPage extends ConsumerWidget {
  const DebtDetailPage({super.key, required this.id});

  final String id;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete this record?'.tr),
        content: Text(
          'Its payments are removed too, and your account balances change back.'
              .tr,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete'.tr),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(debtRepositoryProvider).delete(id);
      if (context.mounted) context.pop();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete. Please try again.'.tr)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: Text('Details'.tr),
      actions: [
        IconButton(
          tooltip: 'Delete'.tr,
          icon: const Icon(LucideIcons.trash2),
          onPressed: () => _delete(context, ref),
        ),
      ],
    ),
    body: AsyncView(
      value: ref.watch(debtsProvider),
      onRetry: () => ref.invalidate(debtsProvider),
      builder: (debts) {
        final debt = debts.where((d) => d.id == id).firstOrNull;
        return debt == null
            ? EmptyState(
                icon: LucideIcons.handshake,
                title: 'This record was deleted'.tr,
              )
            : _content(context, ref, debt);
      },
    ),
  );

  Widget _content(BuildContext context, WidgetRef ref, Debt debt) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final lent = debt.direction == DebtDirection.lent;
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(Insets.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Insets.sm,
                    children: [
                      Text(
                        lent
                            ? '{name} owes you'.trArgs({'name': debt.person})
                            : 'You owe {name}'.trArgs({'name': debt.person}),
                        style: TextStyle(color: muted),
                      ),
                      Text(
                        Money.format(debt.outstandingMinor),
                        key: const Key('outstanding'),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      LinearProgressIndicator(
                        value: debt.principalMinor == 0
                            ? 0
                            : (debt.repaidMinor / debt.principalMinor).clamp(
                                0,
                                1,
                              ),
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                      Text(
                        '${'{paid} of {total} repaid'.trArgs({'paid': Money.format(debt.repaidMinor), 'total': Money.format(debt.principalMinor)})} · ${debtStatus(debt)}',
                        style: TextStyle(color: muted),
                      ),
                      if (debt.note.isNotEmpty) Text(debt.note),
                    ],
                  ),
                ),
                AsyncView(
                  value: ref.watch(debtEntriesProvider(id)),
                  onRetry: () => ref.invalidate(debtEntriesProvider(id)),
                  builder: (entries) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Insets.md),
                    child: CardGroup(
                      children: [
                        for (final e in entries)
                          ListTile(
                            title: Text(e.type.label),
                            subtitle: Text(
                              '${formatDate('d MMM yyyy', e.occurredAt)}'
                              ' · ${e.accountName.trName}',
                            ),
                            trailing: Text(
                              Money.format(e.amountMinor),
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!debt.isSettled)
            Padding(
              padding: const EdgeInsets.all(Insets.md),
              child: FilledButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  showDragHandle: true,
                  builder: (_) => _RepaySheet(debt: debt),
                ),
                child: Text(
                  lent ? 'Record money received'.tr : 'Record payment'.tr,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RepaySheet extends ConsumerStatefulWidget {
  const _RepaySheet({required this.debt});

  final Debt debt;

  @override
  ConsumerState<_RepaySheet> createState() => _RepaySheetState();
}

class _RepaySheetState extends ConsumerState<_RepaySheet> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: Money.toInput(widget.debt.outstandingMinor),
  );
  String? _accountId;
  bool _busy = false;
  bool _failed = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(String accountId) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await ref
          .read(debtRepositoryProvider)
          .repay(
            debtId: widget.debt.id,
            amountMinor: Money.parse(_amount.text)!,
            accountId: accountId,
            occurredAt: DateTime.now(),
          );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final accountId = _accountId ?? accounts.firstOrNull?.id;
    return SingleChildScrollView(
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
          spacing: Insets.md,
          children: [
            AmountField(
              key: const Key('repay-amount'),
              controller: _amount,
              autofocus: true,
              maxMinor: widget.debt.outstandingMinor,
            ),
            AccountField(
              label: 'Account'.tr,
              accounts: accounts,
              value: accountId,
              onChanged: (id) => setState(() => _accountId = id),
            ),
            if (_failed)
              Text(
                'Could not save. Please try again.'.tr,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            FilledButton(
              onPressed: _busy || accountId == null
                  ? null
                  : () => _save(accountId),
              child: Text('Save payment'.tr),
            ),
          ],
        ),
      ),
    );
  }
}
