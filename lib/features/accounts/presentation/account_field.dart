import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/select_field.dart';
import '../domain/account.dart';
import 'accounts_page.dart';
import '../../../core/l10n/l10n.dart';

class AccountField extends StatelessWidget {
  AccountField({
    required this.label,
    required this.accounts,
    required this.value,
    required this.onChanged,
  }) : super(key: ValueKey(label));

  final String label;
  final List<Account> accounts;
  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => SelectField<String>(
    label: label,
    value: value,
    onChanged: onChanged,
    options: [
      for (final a in accounts)
        SelectOption(a.id, a.name.trName, accountIcon(a.type)),
    ],
  );
}
