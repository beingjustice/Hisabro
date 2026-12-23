import 'package:freezed_annotation/freezed_annotation.dart';

part 'goal.freezed.dart';

/// Money set aside for a purpose. It stays in the user's accounts, so saving
/// towards a goal does not change any balance.
@freezed
abstract class Goal with _$Goal {
  const Goal._();

  const factory Goal({
    required String id,
    required String name,
    required int targetMinor,
    required int savedMinor,
  }) = _Goal;

  double get progress => (savedMinor / targetMinor).clamp(0, 1);
  bool get isReached => savedMinor >= targetMinor;
}

abstract interface class GoalRepository {
  Stream<List<Goal>> watchAll();
  Future<void> create({required String name, required int targetMinor});

  /// Adds to the goal, or takes out when [amountMinor] is negative. Throws
  /// [ArgumentError] when taking out more than was saved.
  Future<void> add(String goalId, int amountMinor);
  Future<void> delete(String id);
}
