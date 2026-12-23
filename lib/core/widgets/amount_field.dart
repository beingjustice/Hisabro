import 'package:material_ui/material_ui.dart';

import '../money/money.dart';
import '../l10n/l10n.dart';

class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    this.label = 'Amount',
    this.autofocus = false,
    this.maxMinor,
  });

  final TextEditingController controller;
  final String label;
  final bool autofocus;
  final int? maxMinor;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    autofocus: autofocus,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: numberInput,
    decoration: InputDecoration(
      labelText: label.tr,
      prefixText: '${Money.symbol} ',
    ),
    validator: (value) {
      final minor = Money.parse(value ?? '');
      if (minor == null || minor <= 0) return 'Enter a valid amount'.tr;
      if (maxMinor case final max? when minor > max) {
        return 'Only {amount} is due'.trArgs({'amount': Money.format(max)});
      }
      return null;
    },
  );
}
