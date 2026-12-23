import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/money/money.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/sheets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/select_field.dart';
import '../../accounts/presentation/account_field.dart';
import '../../shopping/presentation/space_field.dart';
import '../domain/bill.dart';
import '../../../core/l10n/l10n.dart';

String billStatus(Bill bill) => switch (bill.daysLeft(DateTime.now())) {
  < 0 => 'Overdue since {date}'.trArgs({
    'date': formatDate('d MMM', bill.dueAt),
  }),
  0 => 'Due today'.tr,
  1 => 'Due tomorrow'.tr,
  final days when days <= 7 => 'Due in {days} days'.trArgs({'days': days}),
  _ => 'Due {date}'.trArgs({'date': formatDate('d MMM yyyy', bill.dueAt)}),
};

class BillsPage extends ConsumerWidget {
  const BillsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('Bills'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAppSheet<void>(context, const _BillSheet()),
        icon: const Icon(LucideIcons.plus),
        label: Text('New bill'.tr),
      ),
      body: AsyncView(
        value: ref.watch(billsProvider),
        onRetry: () => ref.invalidate(billsProvider),
        builder: (bills) => bills.isEmpty
            ? EmptyState(
                icon: LucideIcons.receiptText,
                title: 'No bills yet'.tr,
                message:
                    'Add rent, electricity or internet to get reminders.'.tr,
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
                    children: [
                      for (final b in bills)
                        ListTile(
                          onTap: () =>
                              showAppSheet<void>(context, _BillSheet(bill: b)),
                          leading: IconBadge(
                            icon: b.remind
                                ? LucideIcons.bellRing
                                : LucideIcons.receiptText,
                          ),
                          title: Text(
                            '${b.name} · ${Money.format(b.amountMinor)}',
                          ),
                          subtitle: Text(
                            '${billStatus(b)} · ${b.repeat.label}',
                            style: TextStyle(
                              color: b.daysLeft(DateTime.now()) < 0
                                  ? scheme.error
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                          trailing: TextButton(
                            onPressed: () =>
                                showAppSheet<void>(context, _PaySheet(bill: b)),
                            child: Text('Pay'.tr),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _BillSheet extends ConsumerStatefulWidget {
  const _BillSheet({this.bill});

  final Bill? bill;

  @override
  ConsumerState<_BillSheet> createState() => _BillSheetState();
}

class _BillSheetState extends ConsumerState<_BillSheet> {
  late final _bill = widget.bill;
  late final _name = TextEditingController(text: _bill?.name);
  late final _amount = TextEditingController(
    text: _bill == null ? '' : Money.toInput(_bill.amountMinor),
  );
  late var _repeat = _bill?.repeat ?? BillRepeat.monthly;
  late var _dueAt = _bill?.dueAt ?? DateUtils.dateOnly(DateTime.now());
  late var _remind = _bill?.remind ?? true;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final scheduler = ref.read(reminderSchedulerProvider);
    // Ask first: saving is what schedules the reminder.
    final allowed =
        !_remind || scheduler == null || await scheduler.requestPermission();
    await ref
        .read(billRepositoryProvider)
        .save(
          Bill(
            id: _bill?.id,
            name: _name.text,
            amountMinor: Money.parse(_amount.text)!,
            repeat: _repeat,
            dueAt: _dueAt,
            remind: _remind,
          ),
        );
    if (mounted) Navigator.pop(context);
    if (!allowed) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Bill saved, but notifications are off. Allow them in your phone '
                    'settings to get reminders.'
                .tr,
          ),
        ),
      );
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 20),
    );
    if (picked != null) setState(() => _dueAt = picked);
  }

  Future<void> _delete(String id) async {
    final deleted = await confirmDelete(
      context,
      title: 'Delete this bill?'.tr,
      message: 'Its reminders stop. Payments you already recorded stay.'.tr,
      onDelete: () => ref.read(billRepositoryProvider).delete(id),
    );
    if (deleted && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => SheetForm(
    title: _bill == null ? 'New bill'.tr : 'Edit bill'.tr,
    children: [
      NameField(
        key: const Key('bill-name'),
        controller: _name,
        hint: 'Internet, rent…'.tr,
        autofocus: _bill == null,
      ),
      AmountField(key: const Key('bill-amount'), controller: _amount),
      SelectField<BillRepeat>(
        label: 'Repeat'.tr,
        value: _repeat,
        onChanged: (r) => setState(() => _repeat = r),
        options: [for (final r in BillRepeat.values) SelectOption(r, r.label)],
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(LucideIcons.calendar),
        title: Text('Next due date'.tr),
        subtitle: Text(formatDate('EEE, d MMM yyyy', _dueAt)),
        trailing: const Icon(LucideIcons.chevronRight),
        onTap: _pickDate,
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Remind me'.tr),
        subtitle: Text(
          'Around {time}, the day before and on the day'.trArgs({
            'time': formatTime(ref.watch(dueMinuteProvider)),
          }),
        ),
        value: _remind,
        onChanged: (v) => setState(() => _remind = v),
      ),
      SubmitButton(label: 'Save bill'.tr, onSubmit: _save),
      if (_bill?.id case final id?)
        TextButton(onPressed: () => _delete(id), child: Text('Delete bill'.tr)),
    ],
  );
}

class _PaySheet extends ConsumerStatefulWidget {
  const _PaySheet({required this.bill});

  final Bill bill;

  @override
  ConsumerState<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends ConsumerState<_PaySheet> {
  late final _amount = TextEditingController(
    text: Money.toInput(widget.bill.amountMinor),
  );
  String? _accountId;
  String? _spaceId;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final accountId = _accountId ?? accounts.firstOrNull?.id;
    return SheetForm(
      title: 'Pay {name}'.trArgs({'name': widget.bill.name}),
      children: [
        AmountField(controller: _amount),
        AccountField(
          label: 'Paid from'.tr,
          accounts: accounts,
          value: accountId,
          onChanged: (id) => setState(() => _accountId = id),
        ),
        SpaceField(
          value: _spaceId,
          onChanged: (id) => setState(() => _spaceId = id),
        ),
        SubmitButton(
          label: 'Save payment'.tr,
          onSubmit: accountId == null
              ? null
              : () async {
                  await ref
                      .read(billRepositoryProvider)
                      .pay(
                        widget.bill.id!,
                        amountMinor: Money.parse(_amount.text)!,
                        accountId: accountId,
                        spaceId: _spaceId,
                      );
                  if (context.mounted) Navigator.pop(context);
                },
        ),
      ],
    );
  }
}
