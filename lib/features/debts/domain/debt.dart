import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/l10n/l10n.dart';

part 'debt.freezed.dart';

enum DebtDirection {
  lent('I lent'),
  borrowed('I borrowed');

  const DebtDirection(this._label);
  final String _label;
  String get label => _label.tr;
}

@freezed
abstract class Debt with _$Debt {
  const Debt._();

  const factory Debt({
    required String id,
    required String person,
    required DebtDirection direction,
    required int principalMinor,
    required int repaidMinor,
    required String note,
    DateTime? dueAt,
  }) = _Debt;

  int get outstandingMinor => principalMinor - repaidMinor;
  bool get isSettled => outstandingMinor <= 0;

  bool isOverdue(DateTime now) {
    final due = dueAt;
    return !isSettled &&
        due != null &&
        due.isBefore(DateTime(now.year, now.month, now.day));
  }
}
