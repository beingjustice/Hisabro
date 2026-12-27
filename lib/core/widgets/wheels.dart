import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import 'sheets.dart';

/// Null when closed without choosing.
Future<DateTime?> pickDate(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) {
  final start = initial.isBefore(first)
      ? first
      : initial.isAfter(last)
      ? last
      : initial;
  return _pick(
    context,
    'Choose date'.tr,
    CupertinoDatePickerMode.date,
    DateTime(start.year, start.month, start.day),
    first: first,
    last: last,
  );
}

/// Minutes after midnight, or null when closed without choosing.
Future<int?> pickMinute(BuildContext context, int minute) async {
  final picked = await _pick(
    context,
    'Choose time'.tr,
    CupertinoDatePickerMode.time,
    DateTime(2000, 1, 1, minute ~/ 60, minute % 60),
  );
  return picked == null ? null : picked.hour * 60 + picked.minute;
}

Future<DateTime?> _pick(
  BuildContext context,
  String title,
  CupertinoDatePickerMode mode,
  DateTime initial, {
  DateTime? first,
  DateTime? last,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showAppSheet<DateTime>(
    context,
    _WheelSheet(
      title: title,
      mode: mode,
      initial: initial,
      first: first,
      last: last,
    ),
  );
}

class _WheelSheet extends StatefulWidget {
  const _WheelSheet({
    required this.title,
    required this.mode,
    required this.initial,
    this.first,
    this.last,
  });

  final String title;
  final CupertinoDatePickerMode mode;
  final DateTime initial;
  final DateTime? first;
  final DateTime? last;

  @override
  State<_WheelSheet> createState() => _WheelSheetState();
}

class _WheelSheetState extends State<_WheelSheet> {
  late var _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SheetForm(
      title: widget.title,
      children: [
        SizedBox(
          height: 210,
          child: CupertinoTheme(
            data: CupertinoThemeData(
              brightness: theme.brightness,
              primaryColor: theme.colorScheme.primary,
              textTheme: CupertinoTextThemeData(
                dateTimePickerTextStyle: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontFamilyFallback: AppTheme.fontFallback,
                  fontSize: 21,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            child: CupertinoDatePicker(
              mode: widget.mode,
              initialDateTime: widget.initial,
              minimumDate: widget.first,
              maximumDate: widget.last,
              minimumYear: widget.first?.year ?? 1,
              maximumYear: widget.last?.year,
              onDateTimeChanged: (value) => _value = value,
            ),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _value),
          child: Text('OK'.tr),
        ),
      ],
    );
  }
}
