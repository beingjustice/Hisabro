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
import '../../accounts/presentation/account_field.dart';
import '../domain/shopping.dart';
import 'list_sheets.dart';
import '../../../core/l10n/l10n.dart';

class ShoppingListPage extends ConsumerWidget {
  const ShoppingListPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(shoppingListProvider(id));
    final items = ref.watch(shoppingItemsProvider(id));
    return GlassScaffold(
      appBar: TopBar(
        title: Text(switch (list.value) {
          null => 'Bazar'.tr,
          final l =>
            '${l.name ?? l.spaceName.trName} · ${formatDate('d MMM', l.day)}',
        }),
        actions: [
          BarButton(
            tooltip: 'Print or share'.tr,
            icon: const Icon(LucideIcons.printer),
            onPressed: (items.value?.isEmpty ?? true) || list.value == null
                ? null
                : () => _print(context, ref, list.value!),
          ),
          MoreButton(
            actions: [
              if (list.value case final list?) ...[
                MenuAction(
                  'New list for this day'.tr,
                  LucideIcons.plus,
                  () => _addList(context, list),
                ),
                MenuAction(
                  'List name'.tr,
                  LucideIcons.pencil,
                  () => showAppSheet<String>(
                    context,
                    ListSheet.rename(list: list),
                  ),
                ),
              ],
              MenuAction(
                'Delete list'.tr,
                LucideIcons.trash2,
                () => _delete(context, ref),
                isDestructive: true,
              ),
            ],
          ),
        ],
      ),
      body: AsyncView(
        value: items,
        onRetry: () => ref.invalidate(shoppingItemsProvider(id)),
        builder: (items) => _content(context, ref, items, list.value),
      ),
    );
  }

  Future<void> _print(
    BuildContext context,
    WidgetRef ref,
    ShoppingList list,
  ) async {
    final onDay = await ref
        .read(shoppingRepositoryProvider)
        .listsOn(list.spaceId, list.day);
    if (!context.mounted) return;
    await showAppSheet<void>(
      context,
      PrintSheet(
        list: list,
        onDay: [
          for (final l in onDay)
            if (l.itemCount > 0) l,
        ],
      ),
    );
  }

  Future<void> _addList(BuildContext context, ShoppingList list) async {
    final id = await showAppSheet<String>(
      context,
      ListSheet.create(spaceId: list.spaceId, day: list.day),
    );
    if (id != null && context.mounted) {
      context.pushReplacement('/bazar-list/$id');
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final deleted = await confirmDelete(
      context,
      title: 'Delete this list?'.tr,
      message:
          'All its items are removed, and its cost goes back into your '
                  'balance.'
              .tr,
      onDelete: () => ref.read(shoppingRepositoryProvider).deleteList(id),
    );
    if (deleted && context.mounted) context.pop();
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    List<ShoppingItem> items,
    ShoppingList? list,
  ) {
    void edit([ShoppingItem? item]) =>
        showAppSheet<void>(context, _ItemSheet(listId: id, item: item));
    final theme = Theme.of(context);
    Widget section(String title, Iterable<ShoppingItem> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.xs,
              Insets.sm,
              0,
              Insets.sm,
            ),
            child: Text(
              '$title · ${'${items.length}'.localDigits}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (items.isNotEmpty)
          CardGroup(
            children: [
              for (final i in items) _ItemTile(item: i, onTap: () => edit(i)),
            ],
          ),
      ],
    );
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            child: items.isEmpty
                ? EmptyState(
                    icon: LucideIcons.listChecks,
                    title: 'What do you need to buy?'.tr,
                    message:
                        'Add items now. Tap one while shopping to enter its '
                                'price.'
                            .tr,
                  )
                : PageList(
                    children: [
                      section('To buy'.tr, items.where((i) => !i.isBought)),
                      section('Bought'.tr, items.where((i) => i.isBought)),
                    ],
                  ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(Insets.md),
            child: Column(
              spacing: Insets.sm,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total'.tr,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      Money.format(list?.totalMinor ?? 0),
                      key: const Key('list-total'),
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
                if (list != null && list.totalMinor > 0)
                  AccountField(
                    label: 'Paid from'.tr,
                    accounts: ref.watch(accountsProvider).value ?? const [],
                    value: list.accountId,
                    onChanged: (account) => ref
                        .read(shoppingRepositoryProvider)
                        .payFrom(id, account),
                  ),
                FilledButton.icon(
                  onPressed: edit,
                  icon: const Icon(LucideIcons.plus),
                  label: Text('Add item'.tr),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.onTap});

  final ShoppingItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final quantity =
        '${Quantity.format(item.quantityMilli).localDigits} ${item.unit.label}';
    return ListTile(
      onTap: onTap,
      leading: Icon(
        item.isBought ? LucideIcons.circleCheck : LucideIcons.circle,
        color: item.isBought ? scheme.primary : scheme.outline,
      ),
      title: Text(item.name),
      subtitle: Text(
        item.isBought
            ? '$quantity × ${Money.format(item.unitPriceMinor!)}'
            : quantity,
      ),
      trailing: item.isBought
          ? Text(
              Money.format(item.totalMinor),
              style: theme.textTheme.titleSmall,
            )
          : Text('Add price'.tr, style: TextStyle(color: scheme.primary)),
    );
  }
}

class _ItemSheet extends ConsumerStatefulWidget {
  const _ItemSheet({required this.listId, this.item});

  final String listId;
  final ShoppingItem? item;

  @override
  ConsumerState<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends ConsumerState<_ItemSheet> {
  late final _item = widget.item;
  late final _name = TextEditingController(text: _item?.name);
  late final _quantity = TextEditingController(
    text: (_item == null ? '1' : Quantity.format(_item.quantityMilli))
        .localDigits,
  );
  late final _price = TextEditingController(
    text: switch (_item?.unitPriceMinor) {
      null => '',
      final price => Money.toInput(price),
    },
  );
  late var _unit = _item?.unit ?? ShoppingUnit.kg;
  final _nameFocus = FocusNode();
  String? _added;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _price.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    await ref
        .read(shoppingRepositoryProvider)
        .saveItem(
          widget.listId,
          ShoppingItem(
            id: _item?.id,
            name: name,
            quantityMilli: Quantity.parse(_quantity.text)!,
            unit: _unit,
            unitPriceMinor: _price.text.trim().isEmpty
                ? null
                : Money.parse(_price.text),
          ),
        );
    if (!mounted) return;
    if (_item != null) {
      Navigator.pop(context);
      return;
    }
    // Stay open so a whole list can be typed in one go.
    setState(() => _added = name);
    _name.clear();
    _price.clear();
    _quantity.text = '1'.localDigits;
    _nameFocus.requestFocus();
  }

  Future<void> _delete(String itemId) async {
    await ref
        .read(shoppingRepositoryProvider)
        .deleteItem(widget.listId, itemId);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final numbers = numberInput;
    const keyboard = TextInputType.numberWithOptions(decimal: true);
    return SheetForm(
      title: _item == null ? 'Add item'.tr : 'Edit item'.tr,
      children: [
        NameField(
          key: const Key('item-name'),
          controller: _name,
          label: 'Item'.tr,
          hint: 'Rice, onion…'.tr,
          focusNode: _nameFocus,
          autofocus: _item == null,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Insets.sm,
          children: [
            Expanded(
              child: TextFormField(
                key: const Key('item-quantity'),
                controller: _quantity,
                keyboardType: keyboard,
                inputFormatters: numbers,
                decoration: InputDecoration(labelText: 'Quantity'.tr),
                validator: (v) => Quantity.parse(v ?? '') == null
                    ? 'Enter a quantity'.tr
                    : null,
              ),
            ),
            Expanded(
              child: SelectField<ShoppingUnit>(
                label: 'Unit'.tr,
                value: _unit,
                onChanged: (u) => setState(() => _unit = u),
                options: [
                  for (final u in ShoppingUnit.values) SelectOption(u, u.label),
                ],
              ),
            ),
          ],
        ),
        TextFormField(
          key: const Key('item-price'),
          controller: _price,
          autofocus: _item != null,
          keyboardType: keyboard,
          inputFormatters: numbers,
          decoration: InputDecoration(
            labelText: 'Price per {unit}'.trArgs({'unit': _unit.label}),
            helperText: 'Leave empty until you buy it'.tr,
            prefixText: '${Money.symbol} ',
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return null;
            return (Money.parse(v) ?? 0) <= 0 ? 'Enter a valid price'.tr : null;
          },
        ),
        ListenableBuilder(
          listenable: Listenable.merge([_quantity, _price]),
          builder: (_, _) {
            final quantity = Quantity.parse(_quantity.text);
            final price = Money.parse(_price.text);
            return Row(
              children: [
                Expanded(
                  child: Text('Total'.tr, style: theme.textTheme.titleMedium),
                ),
                Text(
                  quantity == null || price == null
                      ? '—'
                      : Money.format(Quantity.cost(quantity, price)),
                  key: const Key('item-total'),
                  style: theme.textTheme.titleLarge,
                ),
              ],
            );
          },
        ),
        if (_added case final added?)
          Text(
            '{name} added. Add another, or tap Done.'.trArgs({'name': added}),
            style: TextStyle(color: theme.colorScheme.primary),
          ),
        SubmitButton(
          label: _item == null ? 'Add to list'.tr : 'Save item'.tr,
          onSubmit: _save,
        ),
        if (_item?.id case final id?)
          TextButton(
            onPressed: () => _delete(id),
            child: Text('Remove item'.tr),
          )
        else
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Done'.tr),
          ),
      ],
    );
  }
}
