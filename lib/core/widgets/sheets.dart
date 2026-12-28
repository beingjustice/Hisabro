import 'package:material_ui/material_ui.dart';

import 'floating_glass.dart';
import 'clear_glass.dart';
import 'soft_behind.dart';
import '../../features/transactions/domain/not_enough_money.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

Future<T?> showAppSheet<T>(BuildContext context, Widget child) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final words = MaterialLocalizations.of(context);
  return navigator.push(
    SoftSheetRoute<T>(
      builder: (_) => _GlassSheet(child: child),
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      barrierLabel: words.scrimLabel,
      barrierOnTapHint: words.scrimOnTapHint(words.bottomSheetLabel),
    ),
  );
}

/// Floats a little above the edges of the screen.
class _GlassSheet extends StatelessWidget {
  const _GlassSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Insets.sm),
    child: ClearGlass(
      radius: 36,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 5,
            margin: const EdgeInsets.only(top: Insets.sm, bottom: Insets.sm),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface
                  .withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Flexible(child: child),
        ],
      ),
    ),
  );
}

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
            SizedBox(
              height: 44,
              child: NavigationToolbar(
                middle: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                trailing: action,
              ),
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
  const SubmitButton({
    super.key,
    required this.label,
    this.isSecondary = false,
    required this.onSubmit,
  });

  final String label;
  final bool isSecondary;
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
  Widget build(BuildContext context) {
    final onPressed = _busy || widget.onSubmit == null ? null : _submit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Insets.sm,
      children: [
        if (_error case final error?)
          Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (widget.isSecondary)
          OutlinedButton(onPressed: onPressed, child: Text(widget.label))
        else
          FilledButton(onPressed: onPressed, child: Text(widget.label)),
      ],
    );
  }
}

/// Asks a question in the middle of the screen. False when closed.
Future<bool> ask(
  BuildContext context, {
  required String title,
  required String message,
  required String yes,
  bool isDestructive = false,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final answer = await navigator.push(
    SoftDialogRoute<bool>(
      context: context,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      builder: (context) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        Widget button(String label, bool answer, Color color, Color text) =>
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  backgroundColor: color,
                  foregroundColor: text,
                ),
                onPressed: () => Navigator.pop(context, answer),
                child: Text(label),
              ),
            );
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.all(40),
          child: ClearGlass(
            radius: 34,
            child: Padding(
              padding: const EdgeInsets.all(Insets.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(Insets.sm),
                    child: Text(title, style: theme.textTheme.titleLarge),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
                    child: Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: Insets.lg),
                  Row(
                    spacing: Insets.sm,
                    children: [
                      button(
                        'Cancel'.tr,
                        false,
                        scheme.onSurface.withValues(alpha: 0.08),
                        scheme.onSurface,
                      ),
                      if (isDestructive)
                        button(
                          yes,
                          true,
                          scheme.error.withValues(alpha: 0.14),
                          scheme.error,
                        )
                      else
                        button(yes, true, scheme.primary, scheme.onPrimary),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
  return answer ?? false;
}

/// Asks before deleting, then runs [onDelete]. Returns whether it was deleted.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
  required Future<void> Function() onDelete,
}) async {
  final confirmed = await ask(
    context,
    title: title,
    message: message,
    yes: 'Delete'.tr,
    isDestructive: true,
  );
  if (!confirmed) return false;
  try {
    await onDelete();
    return true;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(glassNote('Could not delete. Please try again.'.tr));
    }
    return false;
  }
}
