import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/l10n/l10n.dart';

part 'bill.freezed.dart';

enum BillRepeat {
  monthly('Every month'),
  weekly('Every week'),
  yearly('Every year'),
  once('Only once');

  const BillRepeat(this._label);
  final String _label;
  String get label => _label.tr;

  /// The due date after [due]. [anchorDay] keeps a bill due on the 31st from
  /// drifting to the 28th after February. Null when the bill does not repeat.
  DateTime? next(DateTime due, int anchorDay) {
    DateTime clamped(int year, int month) {
      final last = DateTime(year, month + 1, 0).day;
      return DateTime(year, month, anchorDay < last ? anchorDay : last);
    }

    return switch (this) {
      weekly => DateTime(due.year, due.month, due.day + 7),
      monthly => clamped(due.year, due.month + 1),
      yearly => clamped(due.year + 1, due.month),
      once => null,
    };
  }
}

@freezed
abstract class Bill with _$Bill {
  const Bill._();

  const factory Bill({
    String? id,
    required String name,
    required int amountMinor,
    required BillRepeat repeat,
    required DateTime dueAt,
    required bool remind,
  }) = _Bill;

  int daysLeft(DateTime now) => DateTime.utc(
    dueAt.year,
    dueAt.month,
    dueAt.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
}

abstract interface class BillRepository {
  /// Unpaid bills, soonest first.
  Stream<List<Bill>> watchAll();
  Future<void> save(Bill bill);

  /// Records the expense and moves the bill to its next due date.
  Future<void> pay(
    String billId, {
    required int amountMinor,
    required String accountId,
    String? spaceId,
  });
  Future<void> delete(String id);
}
