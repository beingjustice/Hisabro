import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/select_field.dart';
import '../../../core/l10n/l10n.dart';

/// Chooses a space. A null [value] shows the default space.
class SpaceField extends ConsumerWidget {
  const SpaceField({super.key, required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spaces = ref.watch(spacesProvider).value ?? const [];
    return SelectField<String>(
      label: 'Space'.tr,
      value: value ?? spaces.where((s) => s.isDefault).firstOrNull?.id,
      onChanged: onChanged,
      options: [for (final s in spaces) SelectOption(s.id, s.name.trName)],
    );
  }
}
