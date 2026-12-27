import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/segments.dart';
import '../../../core/widgets/top_bar.dart';
import '../../../core/widgets/wheels.dart';

import '../../../core/widgets/glass.dart';
import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/async_view.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/account_field.dart';
import '../domain/debt.dart';
import '../../../core/l10n/l10n.dart';

class DebtFormPage extends ConsumerStatefulWidget {
  const DebtFormPage({super.key});

  @override
  ConsumerState<DebtFormPage> createState() => _DebtFormPageState();
}

class _DebtFormPageState extends ConsumerState<DebtFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _person = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  var _direction = DebtDirection.lent;
  String? _accountId;
  DateTime? _dueAt;
  bool _busy = false;
  bool _failed = false;

  @override
  void dispose() {
    _person.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(List<Account> accounts) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await ref
          .read(debtRepositoryProvider)
          .create(
            person: _person.text,
            direction: _direction,
            amountMinor: Money.parse(_amount.text)!,
            accountId: _accountId ?? accounts.first.id,
            occurredAt: DateTime.now(),
            dueAt: _dueAt,
            note: _note.text,
          );
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  Future<void> _pickDue() async {
    final now = DateTime.now();
    final picked = await pickDate(
      context,
      initial: _dueAt ?? now,
      first: DateTime(now.year, now.month, now.day),
      last: DateTime(now.year + 20),
    );
    if (picked != null) setState(() => _dueAt = picked);
  }

  @override
  Widget build(BuildContext context) => GlassScaffold(
    appBar: TopBar(title: Text('New lend or borrow'.tr)),
    body: AsyncView(
      value: ref.watch(accountsProvider),
      onRetry: () => ref.invalidate(accountsProvider),
      builder: (accounts) => accounts.isEmpty
          ? EmptyState(
              icon: LucideIcons.wallet,
              title: 'Add an account first'.tr,
            )
          : _form(accounts),
    ),
  );

  Widget _form(List<Account> accounts) => SafeArea(
    child: Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Insets.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Insets.md,
                children: [
                  Segments<DebtDirection>(
                    options: [
                      for (final d in DebtDirection.values) (d, d.label),
                    ],
                    value: _direction,
                    onChanged: (v) => setState(() => _direction = v),
                  ),
                  TextFormField(
                    key: const Key('person'),
                    controller: _person,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Person'.tr,
                      counterText: '',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Enter a name'.tr
                        : null,
                  ),
                  AmountField(
                    key: const Key('debt-amount'),
                    controller: _amount,
                  ),
                  AccountField(
                    label: _direction == DebtDirection.lent
                        ? 'Paid from'.tr
                        : 'Received in'.tr,
                    accounts: accounts,
                    value: _accountId ?? accounts.first.id,
                    onChanged: (id) => setState(() => _accountId = id),
                  ),
                  TextField(
                    controller: _note,
                    maxLength: 200,
                    decoration: InputDecoration(
                      labelText: 'Note (optional)'.tr,
                      counterText: '',
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.calendar),
                    title: Text('Due date'.tr),
                    subtitle: Text(
                      _dueAt == null
                          ? 'Not set'.tr
                          : formatDate('EEE, d MMM yyyy', _dueAt!),
                    ),
                    trailing: _dueAt == null
                        ? const Icon(LucideIcons.chevronRight)
                        : IconButton(
                            tooltip: 'Clear due date'.tr,
                            icon: const Icon(LucideIcons.x),
                            onPressed: () => setState(() => _dueAt = null),
                          ),
                    onTap: _pickDue,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Insets.md),
            child: Column(
              spacing: Insets.sm,
              children: [
                if (_failed)
                  Text(
                    'Could not save. Please try again.'.tr,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                FilledButton(
                  onPressed: _busy ? null : () => _save(accounts),
                  child: Text('Save'.tr),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
