import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/sheets.dart';
import '../../../core/widgets/wheels.dart';
import '../domain/alarm.dart';
import 'alarm_form.dart';

/// The one row in Settings for everything that rings or reminds.
class AlarmTile extends ConsumerWidget {
  const AlarmTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final times = [
      for (final a in ref.watch(alarmsProvider))
        if (a.isOn) a.nextAt(now),
    ]..sort();
    return ListTile(
      leading: const Icon(LucideIcons.alarmClock),
      title: Text('Alarm'.tr),
      subtitle: Text(
        times.isEmpty
            ? 'No alarm is on'.tr
            : 'Next: {time}'.trArgs({'time': describeNext(times.first, now)}),
      ),
      trailing: const Icon(LucideIcons.chevronRight),
      onTap: () => showAppSheet<void>(context, const AlarmSheet()),
    );
  }
}

class AlarmSheet extends ConsumerStatefulWidget {
  const AlarmSheet({super.key});

  @override
  ConsumerState<AlarmSheet> createState() => _AlarmSheetState();
}

class _AlarmSheetState extends ConsumerState<AlarmSheet> {
  /// Null while not selecting.
  Set<int>? _selected;
  String? _notice;

  Future<void> _edit([Alarm? alarm]) async {
    final notice = await showAppSheet<String>(context, AlarmForm(alarm: alarm));
    if (mounted) setState(() => _notice = notice);
  }

  Future<void> _turn(Alarm alarm, bool on) async {
    final notifier = ref.read(alarmsProvider.notifier);
    String? notice;
    if (on) {
      final access = await requestAlarmAccess(ref);
      notice = access.notice;
      if (!access.allowed) {
        if (mounted) setState(() => _notice = notice);
        return;
      }
    }
    await notifier.save(alarm.turned(on, DateTime.now()));
    if (mounted) setState(() => _notice = notice);
  }

  void _toggle(int id) => setState(() {
    final selected = _selected ??= {};
    if (!selected.remove(id)) selected.add(id);
  });

  Future<void> _delete(Set<int> ids) async {
    final deleted = await confirmDelete(
      context,
      title: 'Delete the selected alarms?'.tr,
      message: 'They will not ring again.'.tr,
      onDelete: () => ref.read(alarmsProvider.notifier).delete(ids),
    );
    if (deleted && mounted) setState(() => _selected = null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final alarms = ref.watch(alarmsProvider);
    final dueMinute = ref.watch(dueMinuteProvider);
    // One may have finished and gone while selecting.
    final selected = alarms.isEmpty
        ? null
        : _selected?.intersection({for (final a in alarms) a.id});
    return SheetForm(
      title: selected == null
          ? 'Alarm'.tr
          : '{count} selected'.trArgs({'count': selected.length}),
      action: alarms.isEmpty
          ? null
          : TextButton(
              onPressed: () =>
                  setState(() => _selected = selected == null ? {} : null),
              child: Text(selected == null ? 'Select'.tr : 'Cancel'.tr),
            ),
      children: [
        if (_notice case final notice?)
          Text(notice, style: TextStyle(color: theme.colorScheme.error)),
        if (alarms.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Insets.lg),
            child: Text(
              'No alarms yet. Add one to remember your expenses, rent or '
                      'anything else.'
                  .tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          CardGroup(
            children: [
              for (final a in alarms)
                _AlarmRow(
                  alarm: a,
                  selected: selected?.contains(a.id),
                  onTap: () => selected == null ? _edit(a) : _toggle(a.id),
                  onLongPress: () => _toggle(a.id),
                  onTurn: (on) => _turn(a, on),
                ),
            ],
          ),
        if (selected == null) ...[
          FilledButton.icon(
            onPressed: _edit,
            icon: const Icon(LucideIcons.plus, size: 20),
            label: Text('Add alarm'.tr),
          ),
          CardGroup(
            children: [
              ListTile(
                leading: const Icon(LucideIcons.bell),
                title: Text('Bill and debt reminders'.tr),
                subtitle: Text(formatTime(dueMinute)),
                trailing: const Icon(LucideIcons.chevronRight),
                onTap: () async {
                  final picked = await pickMinute(context, dueMinute);
                  if (picked != null) {
                    await ref.read(dueMinuteProvider.notifier).set(picked);
                  }
                },
              ),
            ],
          ),
        ] else
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.surface,
            ),
            onPressed: selected.isEmpty ? null : () => _delete(selected),
            icon: const Icon(LucideIcons.trash2, size: 20),
            label: Text('Delete'.tr),
          ),
      ],
    );
  }
}

class _AlarmRow extends StatelessWidget {
  const _AlarmRow({
    required this.alarm,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    required this.onTurn,
  });

  final Alarm alarm;

  /// Null while not selecting.
  final bool? selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final ValueChanged<bool> onTurn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final at = alarm.onceAt;
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(
        Insets.md,
        Insets.xs,
        Insets.sm,
        Insets.xs,
      ),
      title: Text(
        formatTime(alarm.minute),
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: alarm.isOn
              ? theme.colorScheme.onSurface
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: Text(
        [
          if (alarm.label.isNotEmpty) alarm.label,
          if (at == null)
            alarm.repeatText
          else
            describeNext(at, DateTime.now()).split(',').first,
        ].join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: selected == null
          ? Switch.adaptive(value: alarm.isOn, onChanged: onTurn)
          : Checkbox.adaptive(
              activeColor: theme.colorScheme.primary,
              shape: const CircleBorder(),
              value: selected,
              onChanged: (_) => onTap(),
            ),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}
