import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'sheets.dart';

class SelectOption<T> {
  const SelectOption(this.value, this.label, [this.icon]);

  final T value;
  final String label;
  final IconData? icon;
}

/// A form field that opens its options in a bottom sheet. Unlike a dropdown
/// menu, the sheet stays in place when the keyboard closes.
class SelectField<T> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<SelectOption<T>> options;
  final T? value;
  final ValueChanged<T> onChanged;

  Future<void> _open(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final picked = await pickOption<T>(
      context,
      title: label,
      options: options,
      value: value,
    );
    if (picked != null) onChanged(picked.value);
  }

  @override
  Widget build(BuildContext context) {
    final selected = options.where((o) => o.value == value).firstOrNull;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Corners.control),
        onTap: () => _open(context),
        child: InputDecorator(
          isEmpty: selected == null,
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: const Icon(LucideIcons.chevronDown, size: 20),
          ),
          child: selected == null
              ? null
              : Text(
                  selected.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
        ),
      ),
    );
  }
}

/// Shows [options] in a bottom sheet. Null when nothing was picked.
Future<SelectOption<T>?> pickOption<T>(
  BuildContext context, {
  required String title,
  required List<SelectOption<T>> options,
  required T? value,
}) => showAppSheet<SelectOption<T>>(
  context,
  _OptionsSheet<T>(title: title, options: options, value: value),
);

class _OptionsSheet<T> extends StatelessWidget {
  const _OptionsSheet({
    required this.title,
    required this.options,
    required this.value,
  });

  final String title;
  final List<SelectOption<T>> options;
  final T? value;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 44,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: Insets.sm),
            children: [
              for (final o in options)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: Insets.lg,
                  ),
                  leading: o.icon == null ? null : Icon(o.icon),
                  title: Text(o.label),
                  selected: o.value == value,
                  trailing: o.value == value
                      ? const Icon(LucideIcons.check, size: 20)
                      : null,
                  onTap: () => Navigator.pop(context, o),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
