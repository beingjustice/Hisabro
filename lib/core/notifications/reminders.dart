import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../features/alarms/domain/alarm.dart';
import '../../features/bills/domain/bill.dart';
import '../../features/debts/domain/debt.dart';
import '../money/money.dart';
import '../l10n/l10n.dart';

/// 9 am.
const defaultDueMinute = 9 * 60;

class Reminder {
  const Reminder({required this.at, required this.title, required this.body});

  final DateTime at;
  final String title;
  final String body;
}

/// Reminders at [dueMinute] of the day: the day before and the day a bill is
/// due, and the day a debt is due. Android limits pending alarms, so only the
/// nearest are kept.
List<Reminder> buildReminders(
  List<Bill> bills,
  List<Debt> debts,
  DateTime now, {
  int dueMinute = defaultDueMinute,
}) {
  DateTime at(DateTime day, int minute, [int offset = 0]) =>
      DateTime(day.year, day.month, day.day + offset, 0, minute);
  final all = [
    for (final b in bills)
      if (b.remind) ...[
        Reminder(
          at: at(b.dueAt, dueMinute, -1),
          title: '{name} is due tomorrow'.trArgs({'name': b.name}),
          body: Money.format(b.amountMinor),
        ),
        Reminder(
          at: at(b.dueAt, dueMinute),
          title: '{name} is due today'.trArgs({'name': b.name}),
          body: Money.format(b.amountMinor),
        ),
      ],
    for (final d in debts)
      if (d.dueAt case final due? when !d.isSettled)
        Reminder(
          at: at(due, dueMinute),
          title: d.direction == DebtDirection.lent
              ? '{name} should pay you today'.trArgs({'name': d.person})
              : 'Pay {name} today'.trArgs({'name': d.person}),
          body: Money.format(d.outstandingMinor),
        ),
  ];
  final due = all.where((r) => r.at.isAfter(now)).toList()
    ..sort((a, b) => a.at.compareTo(b.at));
  return due.take(50).toList();
}

abstract interface class ReminderScheduler {
  /// Asks for permission. Returns false when notifications are blocked.
  Future<bool> requestPermission();

  /// Asks to ring at the exact minute. Returns false when the phone may delay
  /// alarms instead.
  Future<bool> requestExactTime();

  /// Schedules [reminders] and [alarms], and removes other reminders and
  /// repeating alarms. An alarm that rings once stays until [cancelAlarm],
  /// because the phone may ring it late.
  Future<void> replaceAll(List<Reminder> reminders, List<Alarm> alarms);

  /// Stops the alarm with this id, also when it is ringing or snoozed.
  Future<void> cancelAlarm(int id);

  /// Silences alarms that are ringing now. Their next times stay.
  Future<void> stopRinging();
}

class LocalReminderScheduler implements ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  late final Future<void> _ready = _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
    onDidReceiveBackgroundNotificationResponse: onAlarmButton,
  );
  Future<void> _last = Future.value();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> requestExactTime() async {
    await _ready;
    final android = _android;
    if (android == null) return true;
    if (await android.canScheduleExactNotifications() ?? false) return true;
    await android.requestExactAlarmsPermission();
    return await android.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    await _ready;
    final android = _android;
    if (android != null) {
      return await android.requestNotificationsPermission() ?? true;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? true;
  }

  Future<void> _queue(Future<void> Function() work) =>
      _last = _last.catchError((_) {}).then((_) => work());

  @override
  Future<void> replaceAll(List<Reminder> reminders, List<Alarm> alarms) =>
      _queue(() => _replace(reminders, alarms));

  @override
  Future<void> cancelAlarm(int id) => _queue(() async {
    await _ready;
    for (var slot = 0; slot < 10; slot++) {
      await _plugin.cancel(id: _alarmId(id, slot));
    }
  });

  @override
  Future<void> stopRinging() =>
      const MethodChannel('hisabro/alarm_sounds').invokeMethod('stopRinging');

  Future<void> _replace(List<Reminder> reminders, List<Alarm> alarms) async {
    await _ready;
    final now = DateTime.now();
    final kept = <int>{};
    for (final (id, r) in reminders.indexed) {
      if (!r.at.isAfter(now)) continue;
      kept.add(id);
      await _plugin.zonedSchedule(
        id: id,
        title: r.title,
        body: r.body,
        // The instant is what matters, so UTC avoids a time zone lookup.
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'due_reminders',
            'Due reminders'.tr,
            channelDescription: 'Bills and debts that are due'.tr,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
    for (final a in alarms) {
      if (!a.isOn || a.isFinished(now)) continue;
      for (final (slot, at, repeat) in alarmTimes(a, now)) {
        kept.add(_alarmId(a.id, slot));
        await _ring(_plugin, a, slot, at, repeat);
      }
    }
    for (final p in await _plugin.pendingNotificationRequests()) {
      final slot = p.id < 1000 ? null : p.id % 10;
      if (kept.contains(p.id) || slot == _onceSlot || slot == _snoozeSlot) {
        continue;
      }
      await _plugin.cancel(id: p.id);
    }
  }
}

const _onceSlot = 0;
const _dailySlot = 8;
const _snoozeSlot = 9;

/// Ids below 1000 belong to reminders. Each alarm has ten: one for each weekday
/// (1-7) and the slots above.
int _alarmId(int alarm, int slot) => 1000 + alarm * 10 + slot;

/// What to schedule for [alarm]: its slot, the first time and how it repeats.
List<(int, DateTime, DateTimeComponents?)> alarmTimes(
  Alarm alarm,
  DateTime now,
) => alarm.isOnce
    ? [(_onceSlot, alarm.onceAt ?? alarm.nextOn(now), null)]
    : alarm.days.length == 7
    ? [(_dailySlot, alarm.nextOn(now), DateTimeComponents.time)]
    : [
        for (final day in alarm.days)
          (day, alarm.nextOn(now, day), DateTimeComponents.dayOfWeekAndTime),
      ];

Future<void> _ring(
  FlutterLocalNotificationsPlugin plugin,
  Alarm alarm,
  int slot,
  DateTime at,
  DateTimeComponents? repeat,
) async {
  final canBeExact =
      await plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.canScheduleExactNotifications() ??
      false;
  final sound = alarm.sound;
  await plugin.zonedSchedule(
    id: _alarmId(alarm.id, slot),
    title: alarm.title,
    body: formatTime(at.hour * 60 + at.minute),
    scheduledDate: tz.TZDateTime.from(at, tz.UTC),
    payload: jsonEncode({'alarm': alarm.toJson(), 'bangla': L10n.isBangla}),
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        // Android fixes a channel's sound and vibration when it is created, so
        // each combination has its own.
        '${alarm.vibrates ? 'alarm' : 'alarm-still'}:${sound?.uri ?? ''}',
        [
          'Alarm'.tr,
          ?sound?.name,
          if (!alarm.vibrates) 'No vibration'.tr,
        ].join(' · '),
        enableVibration: alarm.vibrates,
        icon: 'ic_notification',
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        sound: UriAndroidNotificationSound(
          sound?.uri ?? 'content://settings/system/alarm_alert',
        ),
        // FLAG_INSISTENT: rings until it is answered or times out.
        additionalFlags: Int32List.fromList([4]),
        timeoutAfter: alarm.ringMinutes * 60000,
        actions: [
          if (alarm.snoozeMinutes > 0)
            AndroidNotificationAction(
              _snooze,
              'Snooze {minutes} min'.trArgs({'minutes': alarm.snoozeMinutes}),
            ),
          AndroidNotificationAction('stop', 'Stop'.tr),
        ],
      ),
      iOS: const DarwinNotificationDetails(),
    ),
    androidScheduleMode: canBeExact
        ? AndroidScheduleMode.alarmClock
        : AndroidScheduleMode.inexactAllowWhileIdle,
    matchDateTimeComponents: repeat,
  );
}

const _snooze = 'snooze';

/// Runs in the background when a button on a ringing alarm is tapped. Tapping
/// already stopped the sound.
@pragma('vm:entry-point')
Future<void> onAlarmButton(NotificationResponse response) async {
  if (response.actionId != _snooze) return;
  DartPluginRegistrant.ensureInitialized();
  final data = jsonDecode(response.payload!) as Map<String, dynamic>;
  L10n.isBangla = data['bangla'] as bool;
  final alarm = Alarm.fromJson(data['alarm'] as Map<String, dynamic>);
  await _ring(
    FlutterLocalNotificationsPlugin(),
    alarm,
    _snoozeSlot,
    DateTime.now().add(Duration(minutes: alarm.snoozeMinutes)),
    null,
  );
}
