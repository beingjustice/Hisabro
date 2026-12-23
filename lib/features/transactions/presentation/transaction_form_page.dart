import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/account_field.dart';
import '../../receipts/receipt_field.dart';
import '../../shopping/presentation/space_field.dart';
import '../domain/not_enough_money.dart';
import '../domain/transaction_entry.dart';
import 'transaction_tile.dart';
import '../../../core/l10n/l10n.dart';

class TransactionFormPage extends ConsumerStatefulWidget {
  const TransactionFormPage({
    super.key,
    this.existing,
    this.spaceId,
    this.startWithIncome = false,
    this.returnMinor,
  }) : _isTransfer = false;

  /// Moves money between accounts, outside every space.
  const TransactionFormPage.transfer({super.key})
    : existing = null,
      spaceId = null,
      startWithIncome = false,
      returnMinor = null,
      _isTransfer = true;

  final TransactionEntry? existing;

  /// The space a new entry belongs to.
  final String? spaceId;

  /// For a space that has no money to spend yet.
  final bool startWithIncome;

  /// What is left in the space, when the entry gives it back.
  final int? returnMinor;
  final bool _isTransfer;

  @override
  ConsumerState<TransactionFormPage> createState() =>
      _TransactionFormPageState();
}

class _TransactionFormPageState extends ConsumerState<TransactionFormPage> {
  late final _existing = widget.existing;
  late final _amount = TextEditingController(
    text: switch (_existing?.amountMinor ?? widget.returnMinor) {
      final minor? => Money.toInput(minor),
      null => '',
    },
  );
  late final _note = TextEditingController(text: _existing?.note);
  late var _type =
      _existing?.type ??
      (widget._isTransfer
          ? TransactionType.transfer
          : widget.returnMinor != null
          ? TransactionType.returned
          : widget.startWithIncome
          ? TransactionType.income
          : TransactionType.expense);
  late String? _spaceId = _existing?.spaceId ?? widget.spaceId;
  late var _date = _existing?.occurredAt ?? DateTime.now();
  late String? _accountId = _existing?.accountId;
  late String? _toAccountId = _existing?.toAccountId;
  late String? _categoryId = _existing?.categoryId;
  late String? _receiptName = _existing?.receiptName;

  /// A newly picked photo, copied into the app when the form is saved.
  String? _pickedPath;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(List<Account> accounts) async {
    final amount = Money.parse(_amount.text);
    if (amount == null) {
      setState(() => _error = 'Enter a valid amount'.tr);
      return;
    }
    final draft = TransactionDraft(
      id: _existing?.id,
      type: _type,
      amountMinor: amount,
      accountId: _accountId ?? accounts.first.id,
      toAccountId: _toAccountId,
      categoryId: _categoryId,
      spaceId: _spaceId,
      note: _note.text,
      occurredAt: _date,
      receiptName: _receiptName,
    );
    final error = draft.validate();
    if (error != null) {
      setState(() => _error = error.tr);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final receipts = ref.read(receiptStoreProvider);
    final picked = _pickedPath;
    final old = _existing?.receiptName;
    String? added;
    try {
      if (receipts != null && picked != null) {
        added = await receipts.add(picked);
      }
      final receipt = added ?? _receiptName;
      await ref
          .read(transactionRepositoryProvider)
          .save(draft.copyWith(receiptName: receipt));
      if (old != null && old != receipt) {
        await receipts?.remove(old).catchError((_) {});
      }
      if (mounted) context.pop();
    } catch (e) {
      if (added != null) await receipts?.remove(added).catchError((_) {});
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e is NotEnoughMoney
            ? e.message
            : 'Could not save. Please try again.'.tr;
      });
    }
  }

  Future<void> _delete(String id) async {
    final repository = ref.read(transactionRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await repository.delete(id);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Could not delete. Please try again.'.tr;
      });
      return;
    }
    if (mounted) context.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Entry deleted'.tr),
        persist: false,
        action: SnackBarAction(
          label: 'Undo'.tr,
          onPressed: () => repository.restore(id),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 1, 12, 31),
    );
    if (picked == null) return;
    setState(
      () => _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _date.hour,
        _date.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(switch ((_existing, _type)) {
        (null, TransactionType.transfer) => 'Transfer'.tr,
        (null, TransactionType.returned) => 'Return money'.tr,
        (null, _) => 'Add entry'.tr,
        _ => 'Edit entry'.tr,
      }),
      actions: [
        if (_existing case final existing?)
          IconButton(
            tooltip: 'Delete'.tr,
            onPressed: _busy ? null : () => _delete(existing.id),
            icon: const Icon(LucideIcons.trash2),
          ),
      ],
    ),
    body: AsyncView(
      value: ref.watch(accountsProvider),
      onRetry: () => ref.invalidate(accountsProvider),
      builder: (accounts) => accounts.isEmpty
          ? EmptyState(
              icon: LucideIcons.wallet,
              title: 'Add an account first'.tr,
            )
          : AsyncView(
              value: ref.watch(categoriesProvider),
              onRetry: () => ref.invalidate(categoriesProvider),
              builder: (categories) => _form(accounts, categories),
            ),
    ),
  );

  Widget _form(List<Account> accounts, List<TxCategory> categories) {
    final theme = Theme.of(context);
    final isTransfer = _type == TransactionType.transfer;
    final isReturn = _type == TransactionType.returned;
    final space = ref
        .watch(spacesProvider)
        .value
        ?.where((s) => s.id == _spaceId)
        .firstOrNull;
    const gap = SizedBox(height: Insets.md);
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(Insets.md),
              children: [
                if (!isTransfer && !isReturn) ...[
                  SegmentedButton<TransactionType>(
                    showSelectedIcon: false,
                    segments: [
                      for (final t in TransactionType.inSpace)
                        ButtonSegment(value: t, label: Text(t.label)),
                    ],
                    selected: {_type},
                    onSelectionChanged: (s) => setState(() {
                      _type = s.first;
                      _categoryId = null;
                      _error = null;
                    }),
                  ),
                  const SizedBox(height: Insets.lg),
                ],
                TextField(
                  key: const Key('amount'),
                  controller: _amount,
                  autofocus: _existing == null,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [...numberInput],
                  style: theme.textTheme.headlineMedium,
                  decoration: InputDecoration(
                    labelText: 'Amount'.tr,
                    helperText:
                        (_type == TransactionType.expense || isReturn) &&
                            space != null
                        ? '{amount} left'.trArgs({
                            'amount': Money.format(space.balanceMinor),
                          })
                        : null,
                    prefixText: '${Money.symbol} ',
                  ),
                ),
                gap,
                AccountField(
                  label: isTransfer ? 'From account'.tr : 'Account'.tr,
                  accounts: accounts,
                  value: _accountId ?? accounts.first.id,
                  onChanged: (id) => setState(() => _accountId = id),
                ),
                if (isTransfer) ...[
                  gap,
                  AccountField(
                    label: 'To account'.tr,
                    accounts: accounts,
                    value: _toAccountId,
                    onChanged: (id) => setState(() => _toAccountId = id),
                  ),
                ] else if (!isReturn) ...[
                  gap,
                  Text('Category'.tr, style: theme.textTheme.labelLarge),
                  const SizedBox(height: Insets.sm),
                  Wrap(
                    spacing: Insets.sm,
                    children: [
                      for (final c in categories)
                        if (c.type == _type &&
                            (c.iconKey != groceriesIconKey ||
                                c.id == _existing?.categoryId))
                          ChoiceChip(
                            avatar: Icon(categoryIcon(c.iconKey), size: 18),
                            label: Text(c.name.trName),
                            showCheckmark: false,
                            selected: _categoryId == c.id,
                            onSelected: (_) =>
                                setState(() => _categoryId = c.id),
                          ),
                    ],
                  ),
                  if (_existing != null) ...[
                    gap,
                    SpaceField(
                      value: _spaceId,
                      onChanged: (id) => setState(() => _spaceId = id),
                    ),
                  ],
                ],
                gap,
                TextField(
                  controller: _note,
                  maxLength: 200,
                  decoration: InputDecoration(
                    labelText: 'Note (optional)'.tr,
                    counterText: '',
                  ),
                ),
                gap,
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(LucideIcons.calendar),
                  title: Text(formatDate('EEE, d MMM yyyy', _date)),
                  trailing: const Icon(LucideIcons.chevronRight),
                  onTap: _pickDate,
                ),
                if (ref.watch(receiptStoreProvider) case final receipts?)
                  ReceiptField(
                    photo: switch ((_pickedPath, _receiptName)) {
                      (final path?, _) => File(path),
                      (_, final name?) => receipts.file(name),
                      _ => null,
                    },
                    onChanged: (path) => setState(() {
                      _pickedPath = path;
                      if (path == null) _receiptName = null;
                    }),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Insets.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Insets.sm,
              children: [
                if (_error case final error?)
                  Text(error, style: TextStyle(color: theme.colorScheme.error)),
                FilledButton(
                  onPressed: _busy ? null : () => _save(accounts),
                  child: Text('Save'.tr),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
