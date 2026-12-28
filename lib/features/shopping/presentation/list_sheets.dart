import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/floating_glass.dart';
import '../../../core/widgets/segments.dart';
import '../../../core/widgets/wheels.dart';

import '../../../app/providers.dart';
import '../../../core/documents/share_document.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/sheets.dart';
import '../data/bazar_bill.dart';
import '../domain/shopping.dart';

/// Adds a bazar list and closes with its id, or renames [list].
class ListSheet extends ConsumerStatefulWidget {
  const ListSheet.create({super.key, required this.spaceId, this.day})
    : list = null;
  ListSheet.rename({super.key, required ShoppingList this.list})
    : spaceId = list.spaceId,
      day = list.day;

  final String spaceId;
  final DateTime? day;
  final ShoppingList? list;

  @override
  ConsumerState<ListSheet> createState() => _ListSheetState();
}

class _ListSheetState extends ConsumerState<ListSheet> {
  late final _name = TextEditingController(text: widget.list?.name);
  late var _day = widget.day ?? DateTime.now();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    FocusScope.of(context).unfocus();
    final day = await pickDate(
      context,
      initial: _day,
      first: DateTime(2000),
      last: DateTime(DateTime.now().year + 1, 12, 31),
    );
    if (day != null) setState(() => _day = day);
  }

  Future<void> _save() async {
    final shopping = ref.read(shoppingRepositoryProvider);
    var id = widget.list?.id;
    if (id == null) {
      id = await shopping.createList(widget.spaceId, _day, name: _name.text);
    } else {
      await shopping.renameList(id, _name.text);
    }
    if (mounted) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.list == null;
    return SheetForm(
      title: isNew ? 'New bazar list'.tr : 'List name'.tr,
      children: [
        if (isNew)
          CardGroup(
            children: [
              ListTile(
                leading: const Icon(LucideIcons.calendar),
                title: Text('Date'.tr),
                subtitle: Text(formatDate('EEE, d MMM yyyy', _day)),
                trailing: const Icon(LucideIcons.chevronRight),
                onTap: _pickDay,
              ),
            ],
          ),
        TextField(
          key: const Key('list-name'),
          controller: _name,
          autofocus: !isNew,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: 'List name'.tr,
            hintText: 'Morning, evening…'.tr,
            helperText: isNew ? 'You can leave it empty'.tr : null,
            counterText: '',
          ),
        ),
        SubmitButton(
          label: isNew ? 'Make list'.tr : 'Save name'.tr,
          onSubmit: _save,
        ),
      ],
    );
  }
}

/// Prints or shares [list], or everything bought that day in its space.
class PrintSheet extends ConsumerStatefulWidget {
  const PrintSheet({super.key, required this.list, required this.onDay});

  final ShoppingList list;

  /// All lists of the same day and space.
  final List<ShoppingList> onDay;

  @override
  ConsumerState<PrintSheet> createState() => _PrintSheetState();
}

class _PrintSheetState extends ConsumerState<PrintSheet> {
  var _wholeDay = false;
  var _format = BillFormat.pdf;

  Future<void> _make(Future<void> Function(String, Uint8List) use) async {
    final shopping = ref.read(shoppingRepositoryProvider);
    final lists = _wholeDay ? widget.onDay : [widget.list];
    final bytes = await buildBazarBill([
      for (final l in lists) (l, await shopping.items(l.id)),
    ], _format);
    final day = DateFormat('yyyy-MM-dd').format(widget.list.day);
    await use('Hisabro-bazar-$day.${_format.name}', bytes);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _share(String name, Uint8List bytes) =>
      shareDocument(name, _format.mimeType, bytes);

  Future<void> _download(String name, Uint8List bytes) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await saveDocument(name, _format.mimeType, bytes)) {
      return _share(name, bytes);
    }
    messenger.showSnackBar(
      glassNote(
        _format == BillFormat.pdf
            ? 'Saved in Downloads, folder Hisabro'.tr
            : 'Saved in your gallery, folder Hisabro'.tr,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SheetForm(
    title: 'Print or share'.tr,
    children: [
      if (widget.onDay.length > 1)
        Segments<bool>(
          options: [(false, 'This list'.tr), (true, 'Whole day'.tr)],
          value: _wholeDay,
          onChanged: (v) => setState(() => _wholeDay = v),
        ),
      Segments<BillFormat>(
        options: [for (final f in BillFormat.values) (f, f.name.toUpperCase())],
        value: _format,
        onChanged: (v) => setState(() => _format = v),
      ),
      Text(
        _format == BillFormat.pdf
            ? 'A bill on A4 paper, ready to print.'.tr
            : 'A picture of the bill, only as long as the list.'.tr,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      SubmitButton(label: 'Download'.tr, onSubmit: () => _make(_download)),
      SubmitButton(
        label: 'Share'.tr,
        isSecondary: true,
        onSubmit: () => _make(_share),
      ),
      if (_format == BillFormat.pdf &&
          defaultTargetPlatform == TargetPlatform.android)
        SubmitButton(
          label: 'Print'.tr,
          isSecondary: true,
          onSubmit: () => _make(printPdf),
        ),
    ],
  );
}
