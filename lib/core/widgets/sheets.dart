import 'package:material_ui/material_ui.dart';

import '../../features/transactions/domain/not_enough_money.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

Future<T?> showAppSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => child,
    );

/// Layout and form shared by every bottom sheet that takes input.
class SheetForm extends StatelessWidget {
  const SheetForm({
    super.key,
    required this.title,
    this.action,
    required this.children,
  });

  final String title;

  /// Sits at the end of the title row.
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Insets.md,
        0,
        Insets.md,
        Insets.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Insets.md,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                ?action,
              ],
            ),
            ...children,
          ],
        ),
      ),
    ),
  );
}

class NameField extends StatelessWidget {
  const NameField({
    super.key,
    required this.controller,
    this.label = 'Name',
    this.hint,
    this.focusNode,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    focusNode: focusNode,
    autofocus: autofocus,
    maxLength: 60,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(
      labelText: label.tr,
      hintText: hint,
      counterText: '',
    ),
    validator: (v) => v == null || v.trim().isEmpty ? 'Enter a name'.tr : null,
  );
}

/// Validates the surrounding form, runs [onSubmit] once at a time and shows
/// a message when it fails.
class SubmitButton extends StatefulWidget {
  const SubmitButton({super.key, required this.label, required this.onSubmit});

  final String label;
  final Future<void> Function()? onSubmit;

  @override
  State<SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<SubmitButton> {
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    if (!(Form.maybeOf(context)?.validate() ?? true)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      await widget.onSubmit!();
    } on ArgumentError catch (e) {
      error = '${e.message}'.tr;
    } on NotEnoughMoney catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Could not save. Please try again.'.tr;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Insets.sm,
    children: [
      if (_error case final error?)
        Text(
          error,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      FilledButton(
        onPressed: _busy || widget.onSubmit == null ? null : _submit,
        child: Text(widget.label),
      ),
    ],
  );
}

/// Asks before deleting, then runs [onDelete]. Returns whether it was deleted.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
  required Future<void> Function() onDelete,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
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
  if (confirmed != true) return false;
  try {
    await onDelete();
    return true;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete. Please try again.'.tr)),
      );
    }
    return false;
  }
}
