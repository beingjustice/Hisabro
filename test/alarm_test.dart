import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    show DateTimeComponents;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/app/app.dart';
import 'package:hisabro/app/providers.dart';
import 'package:hisabro/core/database/app_database.dart';
import 'package:hisabro/core/notifications/reminders.dart';
import 'package:hisabro/features/alarms/data/alarm_sounds.dart';
import 'package:hisabro/features/alarms/domain/alarm.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeScheduler implements ReminderScheduler {
  bool allowed = true;
  List<Alarm> alarms = const [];
  final cancelled = <int>[];
  int stops = 0;

  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<bool> requestExactTime() async => true;
  @override
  Future<void> replaceAll(List<Reminder> reminders, List<Alarm> alarms) async =>
      this.alarms = alarms;
  @override
  Future<void> cancelAlarm(int id) async => cancelled.add(id);
  @override
  Future<void> stopRinging() async => stops++;
}

class _FakeSounds implements AlarmSounds {
  String? playing;
  final _own = <AlarmSound>[];

  @override
  Future<List<AlarmSound>> all() async => [
    ..._own,
    (uri: 'content://1', name: 'Dawn'),
  ];
  @override
  Future<AlarmSound?> pick() async {
    _own.add((uri: 'content://own', name: 'Song'));
    return _own.last;
  }

  @override
  Future<void> play(String? uri) async => playing = uri;
  @override
  Future<void> stop() async => playing = null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // A Sunday.
  final now = DateTime(2026, 5, 31, 21, 30);

  test('an alarm rings at the next chosen time', () {
    const minute = 21 * 60 + 30;
    expect(const Alarm(minute: minute).nextAt(DateTime(2026, 5, 31, 10)), now);
    expect(
      const Alarm(minute: minute).nextAt(now),
      DateTime(2026, 6, 1, 21, 30),
    );
    const some = Alarm(
      minute: minute,
      days: {DateTime.sunday, DateTime.wednesday},
    );
    expect(some.nextAt(now), DateTime(2026, 6, 3, 21, 30));
    expect(some.repeatText, 'Sun, Wed');
    expect(alarmTimes(some, now), [
      (7, DateTime(2026, 6, 7, 21, 30), DateTimeComponents.dayOfWeekAndTime),
      (3, DateTime(2026, 6, 3, 21, 30), DateTimeComponents.dayOfWeekAndTime),
    ]);
    expect(alarmTimes(const Alarm(minute: minute, days: everyDay), now), [
      (8, DateTime(2026, 6, 1, 21, 30), DateTimeComponents.time),
    ]);
    expect(describeNext(DateTime(2026, 6, 1, 9), now), 'Tomorrow, 9:00 AM');
  });

  test('an alarm survives saving', () {
    final alarm = const Alarm(
      id: 4,
      minute: 60,
      label: 'Rent',
      sound: (uri: 'content://1', name: 'Dawn'),
      vibrates: false,
      ringMinutes: 5,
      snoozeMinutes: 0,
      deleteAfter: true,
    ).turned(true, now);
    final json = Alarm.fromJson(alarm.toJson()).toJson();
    expect(json, alarm.toJson());
    expect(json['onceAt'], DateTime(2026, 6, 1, 1).millisecondsSinceEpoch);
  });

  Future<ProviderContainer> containerWith(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues(saved);
    final container = ProviderContainer(
      overrides: [
        preferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('the old daily alarm becomes the first alarm', () async {
    final container = await containerWith({
      'daily_alarm': true,
      'daily_alarm_minute': 600,
    });
    final alarm = container.read(alarmsProvider).single;
    expect((alarm.minute, alarm.days, alarm.isOn), (600, everyDay, true));
    await container.read(alarmsProvider.notifier).delete({alarm.id});
    container.invalidate(alarmsProvider);
    expect(container.read(alarmsProvider), isEmpty);
  });

  test('alarms that rang once are turned off or removed', () async {
    String at(int id, bool delete) =>
        '{"id":$id,"minute":60,"days":[],"label":"","ring":1,"snooze":5,'
        '"deleteAfter":$delete,"on":true,"onceAt":1000}';
    final container = await containerWith({
      'alarms': '[${at(1, false)},${at(2, true)}]',
    });
    final left = container.read(alarmsProvider).single;
    expect((left.id, left.isOn, left.onceAt), (1, false, null));
  });

  testWidgets('adds, turns off and deletes alarms', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final scheduler = _FakeScheduler()..allowed = false;
    final sounds = _FakeSounds();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          databaseProvider.overrideWithValue(db),
          reminderSchedulerProvider.overrideWithValue(scheduler),
          alarmSoundsProvider.overrideWithValue(sounds),
        ],
        child: const HisabroApp(),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Settings'));
    expect(find.text('No alarm is on'), findsOneWidget);
    await tap(find.text('Alarm'));
    await tap(find.text('Add alarm'));
    await tester.enterText(find.byKey(const Key('alarm-label')), 'Rent');
    await tap(find.text('Once'));
    await tap(find.text('Delete after it rings'));
    await tap(find.text('Sound'));
    await tap(find.text('Dawn'));
    expect(sounds.playing, 'content://1');
    await tap(find.text('Choose from your phone'));
    expect(sounds.playing, 'content://own');
    await tap(find.text('Use this sound'));
    expect(sounds.playing, isNull);
    await tap(find.text('Vibration'));
    await tap(find.text('Rings for'));
    await tap(find.text('5 min'));
    await tap(find.text('Snooze'));
    await tap(find.text('Off').last);

    await tap(find.text('Save alarm'));
    expect(find.textContaining('Notifications are off.'), findsOneWidget);
    expect(scheduler.alarms, isEmpty);
    scheduler.allowed = true;
    await tap(find.text('Save alarm'));
    final rent = scheduler.alarms.single;
    expect(
      (rent.label, rent.isOnce, rent.deleteAfter, rent.sound?.name),
      ('Rent', true, true, 'Song'),
    );
    expect((rent.ringMinutes, rent.snoozeMinutes), (5, 0));
    expect(rent.onceAt, isNotNull);
    expect(rent.vibrates, isFalse);

    // Coming back to the app answers a ringing alarm; looking away does not.
    final stops = scheduler.stops;
    void state(AppLifecycleState s) =>
        tester.binding.handleAppLifecycleStateChanged(s);
    state(AppLifecycleState.inactive);
    state(AppLifecycleState.resumed);
    expect(scheduler.stops, stops);
    state(AppLifecycleState.inactive);
    state(AppLifecycleState.hidden);
    state(AppLifecycleState.inactive);
    state(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(scheduler.stops, stops + 1);

    // A second one, on chosen days.
    await tap(find.text('Add alarm'));
    await tap(find.text('Pick days'));
    final today = weekDays.firstWhere((d) => d.$1 == DateTime.now().weekday).$2;
    await tap(find.text(today));
    await tap(find.text('Save alarm'));
    expect(find.text('Choose at least one day'), findsNWidgets(2));
    await tap(find.text('Mon'));
    await tap(find.text('Fri'));
    await tap(find.text('Save alarm'));
    expect(scheduler.alarms, hasLength(2));
    expect(find.text('Mon, Fri'), findsOneWidget);

    await tap(find.byType(Switch).last);
    expect(scheduler.alarms.where((a) => a.isOn), hasLength(1));

    await tap(find.text('Select'));
    await tap(find.byType(Checkbox).first);
    await tap(find.byType(Checkbox).last);
    expect(find.text('2 selected'), findsOneWidget);
    await tap(find.text('Delete'));
    await tap(find.text('Delete').last);
    expect(scheduler.alarms, isEmpty);
    expect(scheduler.cancelled, containsAll([1, 2]));
    expect(preferences.getString('alarms'), '[]');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  });
}
