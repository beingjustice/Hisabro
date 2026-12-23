import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/select_field.dart';
import '../../../core/widgets/sheets.dart';
import '../data/alarm_sounds.dart';
import '../domain/alarm.dart';

Future<int?> pickMinute(BuildContext context, int minute) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    helpText: 'Choose time'.tr,
    cancelText: 'Cancel'.tr,
    confirmText: 'OK'.tr,
    // The Bangla clock has 24 hours; the English one has AM and PM, which
    // matches how the app writes times.
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
      child: Localizations.override(
        context: context,
        locale: const Locale('en'),
        child: child,
      ),
    ),
  );
  return picked == null ? null : picked.hour * 60 + picked.minute;
}

/// Asks for what an alarm needs to ring, with a notice when something is off.
Future<({bool allowed, String? notice})> requestAlarmAccess(
  WidgetRef ref,
) async {
  final scheduler = ref.read(reminderSchedulerProvider);
  if (scheduler == null) return (allowed: true, notice: null);
  if (!await scheduler.requestPermission()) {
    return (
      allowed: false,
      notice:
          'Notifications are off. Allow them in your phone settings, then '
                  'turn the alarm on.'
              .tr,
    );
  }
  return (
    allowed: true,
    notice: await scheduler.requestExactTime()
        ? null
        : 'The alarm may ring a few minutes late, because exact alarms are '
                  'not allowed.'
              .tr,
  );
}

enum _Repeat { once, daily, days }

/// Adds or changes an alarm. Closes with a notice when it may ring late.
class AlarmForm extends ConsumerStatefulWidget {
  const AlarmForm({super.key, this.alarm});

  final Alarm? alarm;

  @override
  ConsumerState<AlarmForm> createState() => _AlarmFormState();
}

class _AlarmFormState extends ConsumerState<AlarmForm> {
  late final _old = widget.alarm;
  late final _label = TextEditingController(text: _old?.label);
  late var _minute = _old?.minute ?? 21 * 60;
  late var _repeat = switch (_old?.days.length) {
    0 => _Repeat.once,
    null || 7 => _Repeat.daily,
    _ => _Repeat.days,
  };
  late var _days = switch (_old?.days) {
    final days? when days.isNotEmpty && days.length < 7 => {...days},
    _ => {DateTime.now().weekday},
  };
  late var _sound = _old?.sound;
  late var _vibrates = _old?.vibrates ?? true;
  late var _ring = _old?.ringMinutes ?? 1;
  late var _snooze = _old?.snoozeMinutes ?? 10;
  late var _deleteAfter = _old?.deleteAfter ?? false;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Alarm get _alarm => Alarm(
    id: _old?.id ?? 0,
    minute: _minute,
    days: switch (_repeat) {
      _Repeat.once => const {},
      _Repeat.daily => everyDay,
      _Repeat.days => _days,
    },
    label: _label.text.trim(),
    sound: _sound,
    vibrates: _vibrates,
    ringMinutes: _ring,
    snoozeMinutes: _snooze,
    deleteAfter: _repeat == _Repeat.once && _deleteAfter,
  );

  Future<void> _save() async {
    if (_repeat == _Repeat.days && _days.isEmpty) {
      throw ArgumentError('Choose at least one day');
    }
    final notifier = ref.read(alarmsProvider.notifier);
    final access = await requestAlarmAccess(ref);
    if (!access.allowed) throw ArgumentError(access.notice);
    await notifier.save(_alarm);
    if (mounted) Navigator.pop(context, access.notice);
  }

  Future<void> _delete(int id) async {
    final deleted = await confirmDelete(
      context,
      title: 'Delete this alarm?'.tr,
      message: 'It will not ring again.'.tr,
      onDelete: () => ref.read(alarmsProvider.notifier).delete({id}),
    );
    if (deleted && mounted) Navigator.pop(context);
  }

  Future<void> _pickTime() async {
    final minute = await pickMinute(context, _minute);
    if (minute != null) setState(() => _minute = minute);
  }

  Future<void> _pickSound() async {
    FocusScope.of(context).unfocus();
    final picked = await showAppSheet<({AlarmSound? sound})>(
      context,
      _SoundSheet(selected: _sound, sounds: ref.read(alarmSoundsProvider)),
    );
    if (picked != null) setState(() => _sound = picked.sound);
  }

  Future<void> _pickMinutes(
    String title,
    List<int> options,
    int value,
    ValueChanged<int> onPicked,
  ) async {
    FocusScope.of(context).unfocus();
    final picked = await pickOption<int>(
      context,
      title: title,
      value: value,
      options: [for (final m in options) SelectOption(m, _minutes(m))],
    );
    if (picked != null) setState(() => onPicked(picked.value));
  }

  static String _minutes(int minutes) =>
      minutes == 0 ? 'Off'.tr : '{minutes} min'.trArgs({'minutes': minutes});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final alarm = _alarm;
    final noDays = _repeat == _Repeat.days && _days.isEmpty;
    Widget row(IconData icon, String title, String value, VoidCallback onTap) =>
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: const Icon(LucideIcons.chevronRight),
          onTap: onTap,
        );
    return SheetForm(
      title: _old == null ? 'New alarm'.tr : 'Edit alarm'.tr,
      children: [
        Card(
          child: InkWell(
            key: const Key('alarm-time'),
            onTap: _pickTime,
            child: Padding(
              padding: const EdgeInsets.all(Insets.md),
              child: Column(
                spacing: Insets.xs,
                children: [
                  Text(
                    formatTime(_minute),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Text(
                    noDays
                        ? 'Choose at least one day'.tr
                        : 'Next: {time}'.trArgs({
                            'time': describeNext(alarm.nextAt(now), now),
                          }),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SegmentedButton<_Repeat>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: _Repeat.once, label: Text('Once'.tr)),
            ButtonSegment(value: _Repeat.daily, label: Text('Every day'.tr)),
            ButtonSegment(value: _Repeat.days, label: Text('Pick days'.tr)),
          ],
          selected: {_repeat},
          onSelectionChanged: (s) => setState(() => _repeat = s.single),
        ),
        if (_repeat == _Repeat.days)
          Row(
            spacing: 6,
            children: [
              for (final (day, name) in weekDays)
                Expanded(
                  child: _DayButton(
                    label: name.tr,
                    selected: _days.contains(day),
                    onTap: () => setState(() {
                      _days = _days.contains(day)
                          ? _days.difference({day})
                          : {..._days, day};
                    }),
                  ),
                ),
            ],
          ),
        TextField(
          key: const Key('alarm-label'),
          controller: _label,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: 'Label'.tr,
            hintText: 'Write expenses, pay rent…'.tr,
            counterText: '',
          ),
        ),
        CardGroup(
          children: [
            row(
              LucideIcons.music,
              'Sound'.tr,
              _sound?.name ?? "Phone's alarm sound".tr,
              _pickSound,
            ),
            SwitchListTile(
              secondary: const Icon(LucideIcons.vibrate),
              title: Text('Vibration'.tr),
              value: _vibrates,
              onChanged: (v) => setState(() => _vibrates = v),
            ),
            row(
              LucideIcons.bellRing,
              'Rings for'.tr,
              _minutes(_ring),
              () => _pickMinutes(
                'Rings for'.tr,
                const [1, 2, 5, 10, 15],
                _ring,
                (m) => _ring = m,
              ),
            ),
            row(
              LucideIcons.alarmClockPlus,
              'Snooze'.tr,
              _minutes(_snooze),
              () => _pickMinutes(
                'Snooze'.tr,
                const [0, 5, 10, 15, 30],
                _snooze,
                (m) => _snooze = m,
              ),
            ),
            if (_repeat == _Repeat.once)
              SwitchListTile(
                secondary: const Icon(LucideIcons.trash2),
                title: Text('Delete after it rings'.tr),
                value: _deleteAfter,
                onChanged: (v) => setState(() => _deleteAfter = v),
              ),
          ],
        ),
        SubmitButton(label: 'Save alarm'.tr, onSubmit: _save),
        if (_old?.id case final id?)
          TextButton(
            onPressed: () => _delete(id),
            child: Text('Delete alarm'.tr),
          ),
      ],
    );
  }
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? scheme.primary : scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corners.badge),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? scheme.onPrimary : scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tapping a sound plays it, so it can be heard before it is chosen.
class _SoundSheet extends StatefulWidget {
  const _SoundSheet({required this.selected, required this.sounds});

  final AlarmSound? selected;
  final AlarmSounds? sounds;

  @override
  State<_SoundSheet> createState() => _SoundSheetState();
}

class _SoundSheetState extends State<_SoundSheet> {
  late var _selected = widget.selected;
  List<AlarmSound> _all = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final all = await widget.sounds?.all() ?? const [];
      if (mounted) setState(() => _all = all);
    } catch (_) {
      // The phone's own alarm sound can still be chosen.
    }
  }

  Future<void> _pick() async {
    setState(() => _error = null);
    widget.sounds?.stop().ignore();
    try {
      final picked = await widget.sounds?.pick();
      if (picked == null) return;
      await _load();
      if (mounted) _choose(picked);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'This file cannot be played. Try another.'.tr);
      }
    }
  }

  @override
  void dispose() {
    widget.sounds?.stop().ignore();
    super.dispose();
  }

  void _choose(AlarmSound? sound) {
    setState(() => _selected = sound);
    widget.sounds?.play(sound?.uri).ignore();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(Insets.md, 0, Insets.md, Insets.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Insets.md,
        children: [
          Text('Sound'.tr, style: Theme.of(context).textTheme.titleLarge),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: Insets.sm,
                  ),
                  leading: const Icon(LucideIcons.folderOpen),
                  title: Text('Choose from your phone'.tr),
                  subtitle: Text(
                    _error ?? 'Any song or recording'.tr,
                    style: _error == null
                        ? null
                        : TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  trailing: const Icon(LucideIcons.chevronRight),
                  onTap: _pick,
                ),
                const Divider(),
                for (final sound in [null, ..._all])
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: Insets.sm,
                    ),
                    title: Text(sound?.name ?? "Phone's alarm sound".tr),
                    selected: sound?.uri == _selected?.uri,
                    trailing: sound?.uri == _selected?.uri
                        ? const Icon(LucideIcons.check, size: 20)
                        : null,
                    onTap: () => _choose(sound),
                  ),
              ],
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, (sound: _selected)),
            child: Text('Use this sound'.tr),
          ),
        ],
      ),
    ),
  );
}
