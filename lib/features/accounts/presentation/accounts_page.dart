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
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/select_field.dart';
import '../../../core/widgets/sheets.dart';
import '../domain/account.dart';
import '../../../core/l10n/l10n.dart';

IconData accountIcon(AccountType type) => switch (type) {
  AccountType.cash => LucideIcons.banknote,
  AccountType.bank => LucideIcons.landmark,
  AccountType.mobileWallet => LucideIcons.smartphone,
  AccountType.card => LucideIcons.creditCard,
};

class AccountsPage extends ConsumerWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => GlassScaffold(
    appBar: TopBar(
      title: Text('Accounts'.tr),
      actions: [
        BarButton(
          tooltip: 'Add account'.tr,
          icon: const Icon(LucideIcons.plus),
          onPressed: () => showAppSheet<void>(context, const _AccountSheet()),
        ),
      ],
    ),
    body: AsyncView(
      value: ref.watch(accountsProvider),
      onRetry: () => ref.invalidate(accountsProvider),
      builder: (accounts) => PageList(
        children: [
          CardGroup(
            children: [
              for (final a in accounts)
                ListTile(
                  onTap: () =>
                      showAppSheet<void>(context, _AccountSheet(account: a)),
                  leading: IconBadge(icon: accountIcon(a.type)),
                  title: Text(a.name.trName),
                  subtitle: Text(a.type.label),
                  trailing: Text(
                    Money.format(a.balanceMinor),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
            ],
          ),
          if (accounts.length > 1) ...[
            const SizedBox(height: Insets.md),
            OutlinedButton.icon(
              onPressed: () => context.push('/transfer'),
              icon: const Icon(LucideIcons.arrowLeftRight, size: 18),
              label: Text('Transfer between accounts'.tr),
            ),
          ],
        ],
      ),
    ),
  );
}

class _AccountSheet extends ConsumerStatefulWidget {
  const _AccountSheet({this.account});

  final Account? account;

  @override
  ConsumerState<_AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends ConsumerState<_AccountSheet> {
  late final _account = widget.account;
  late final _name = TextEditingController(text: _account?.name.trName);

  /// Empty when the balance is negative, which cannot be typed.
  late final _oldBalance = switch (_account?.balanceMinor) {
    null => '0'.localDigits,
    < 0 => '',
    final minor => Money.toInput(minor),
  };
  late final _balance = TextEditingController(text: _oldBalance);
  late var _type = _account?.type ?? AccountType.bank;

  bool get _keepsBalance => _account != null && _balance.text == _oldBalance;

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SheetForm(
    title: _account == null ? 'Add account'.tr : 'Edit account'.tr,
    children: [
      NameField(controller: _name, label: 'Account name'.tr),
      SelectField<AccountType>(
        label: 'Type'.tr,
        value: _type,
        onChanged: (t) => setState(() => _type = t),
        options: [
          for (final t in AccountType.values)
            SelectOption(t, t.label, accountIcon(t)),
        ],
      ),
      TextFormField(
        controller: _balance,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: numberInput,
        decoration: InputDecoration(
          labelText: 'Current balance'.tr,
          prefixText: '${Money.symbol} ',
          helperText: 'How much money is in it right now'.tr,
        ),
        validator: (v) => _keepsBalance || Money.parse(v ?? '') != null
            ? null
            : 'Enter a valid amount'.tr,
      ),
      SubmitButton(
        label: 'Save account'.tr,
        onSubmit: () async {
          final repository = ref.read(accountRepositoryProvider);
          await switch (_account) {
            null => repository.create(
              name: _name.text,
              type: _type,
              openingBalanceMinor: Money.parse(_balance.text)!,
            ),
            final account => repository.update(
              account.id,
              name: _name.text == account.name.trName
                  ? account.name
                  : _name.text,
              type: _type,
              balanceMinor: _keepsBalance ? null : Money.parse(_balance.text),
            ),
          };
          if (context.mounted) Navigator.pop(context);
        },
      ),
    ],
  );
}
