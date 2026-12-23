import '../../../core/l10n/l10n.dart';

const everyDay = {1, 2, 3, 4, 5, 6, 7};

/// Saturday first, as weeks start in Bangladesh.
const weekDays = [
  (DateTime.saturday, 'Sat'),
  (DateTime.sunday, 'Sun'),
  (DateTime.monday, 'Mon'),
  (DateTime.tuesday, 'Tue'),
  (DateTime.wednesday, 'Wed'),
  (DateTime.thursday, 'Thu'),
  (DateTime.friday, 'Fri'),
];

typedef AlarmSound = ({String uri, String name});

class Alarm {
  const Alarm({
    this.id = 0,
    required this.minute,
    this.days = const {},
    this.label = '',
    this.sound,
    this.vibrates = true,
    this.ringMinutes = 1,
    this.snoozeMinutes = 10,
    this.deleteAfter = false,
    this.isOn = true,
    this.onceAt,
  });

  factory Alarm.fromJson(Map<String, dynamic> json) => Alarm(
    id: json['id'] as int,
    minute: json['minute'] as int,
    days: {...(json['days'] as List).cast<int>()},
    label: json['label'] as String,
    sound: json['soundUri'] == null
        ? null
        : (uri: json['soundUri'] as String, name: json['soundName'] as String),
    vibrates: json['vibrates'] as bool? ?? true,
    ringMinutes: json['ring'] as int,
    snoozeMinutes: json['snooze'] as int,
    deleteAfter: json['deleteAfter'] as bool,
    isOn: json['on'] as bool,
    onceAt: json['onceAt'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(json['onceAt'] as int),
  );

  /// Zero until it is saved.
  final int id;

  /// Minutes after midnight.
  final int minute;

  /// [DateTime.weekday] numbers. Empty rings once.
  final Set<int> days;
  final String label;

  /// Null uses the alarm sound chosen on the phone.
  final AlarmSound? sound;
  final bool vibrates;
  final int ringMinutes;

  /// Zero hides the snooze button.
  final int snoozeMinutes;

  /// Removes an alarm that rings once instead of turning it off.
  final bool deleteAfter;
  final bool isOn;

  /// When an alarm that rings once is due. Only set while it is on.
  final DateTime? onceAt;

  bool get isOnce => days.isEmpty;

  bool isFinished(DateTime now) =>
      isOn && isOnce && !(onceAt?.isAfter(now) ?? false);

  Alarm withId(int id) => _copy(id: id);

  /// Turned on or off, choosing again when an alarm that rings once is due.
  Alarm turned(bool on, DateTime now) =>
      _copy(isOn: on, onceAt: on && isOnce ? nextAt(now) : null);

  Alarm _copy({int? id, bool? isOn, DateTime? onceAt}) => Alarm(
    id: id ?? this.id,
    minute: minute,
    days: days,
    label: label,
    sound: sound,
    vibrates: vibrates,
    ringMinutes: ringMinutes,
    snoozeMinutes: snoozeMinutes,
    deleteAfter: deleteAfter,
    isOn: isOn ?? this.isOn,
    onceAt: isOn == null ? this.onceAt : onceAt,
  );

  /// The next time the clock shows [minute], on [weekday] when given.
  DateTime nextOn(DateTime now, [int? weekday]) {
    for (var offset = 0; ; offset++) {
      final at = DateTime(now.year, now.month, now.day + offset, 0, minute);
      if (at.isAfter(now) && (weekday == null || at.weekday == weekday)) {
        return at;
      }
    }
  }

  DateTime nextAt(DateTime now) => isOnce
      ? nextOn(now)
      : [for (final d in days) nextOn(now, d)]
            .reduce((a, b) => a.isBefore(b) ? a : b);

  String get title => label.isEmpty ? 'Alarm'.tr : label;

  String get repeatText => isOnce
      ? 'Once'.tr
      : days.length == 7
      ? 'Every day'.tr
      : [
          for (final (day, name) in weekDays)
            if (days.contains(day)) name.tr,
        ].join(', ');

  Map<String, dynamic> toJson() => {
    'id': id,
    'minute': minute,
    'days': [...days],
    'label': label,
    'soundUri': sound?.uri,
    'soundName': sound?.name,
    'vibrates': vibrates,
    'ring': ringMinutes,
    'snooze': snoozeMinutes,
    'deleteAfter': deleteAfter,
    'on': isOn,
    'onceAt': onceAt?.millisecondsSinceEpoch,
  };
}

/// "Today, 9:00 PM", "Tomorrow, 9:00 PM" or "Sat, 9:00 PM".
String describeNext(DateTime at, DateTime now) {
  final days = DateTime.utc(
    at.year,
    at.month,
    at.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  final day = switch (days) {
    0 => 'Today'.tr,
    1 => 'Tomorrow'.tr,
    _ => weekDays.firstWhere((d) => d.$1 == at.weekday).$2.tr,
  };
  return '$day, ${formatTime(at.hour * 60 + at.minute)}';
}
