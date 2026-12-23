import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/database/app_database.dart';
import '../core/l10n/l10n.dart';
import '../core/notifications/reminders.dart';
import '../features/accounts/data/drift_account_repository.dart';
import '../features/accounts/domain/account.dart';
import '../features/accounts/domain/account_repository.dart';
import '../features/alarms/data/alarm_sounds.dart';
import '../features/alarms/domain/alarm.dart';
import '../features/bills/data/drift_bill_repository.dart';
import '../features/bills/domain/bill.dart';
import '../features/budgets/data/drift_budget_repository.dart';
import '../features/budgets/domain/budget.dart';
import '../features/debts/data/drift_debt_repository.dart';
import '../features/debts/domain/debt.dart';
import '../features/debts/domain/debt_repository.dart';
import '../features/goals/data/drift_goal_repository.dart';
import '../features/goals/domain/goal.dart';
import '../features/receipts/receipt_store.dart';
import '../features/shopping/data/drift_shopping_repository.dart';
import '../features/shopping/domain/shopping.dart';
import '../features/transactions/data/drift_transaction_repository.dart';
import '../features/transactions/domain/transaction_entry.dart';
import '../features/transactions/domain/transaction_repository.dart';

/// Overridden in main() once preferences are loaded.
final preferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('preferencesProvider must be overridden'),
);

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => DriftAccountRepository(ref.watch(databaseProvider)),
);

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => DriftTransactionRepository(ref.watch(databaseProvider)),
);

final debtRepositoryProvider = Provider<DebtRepository>(
  (ref) => DriftDebtRepository(ref.watch(databaseProvider)),
);

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => DriftBudgetRepository(ref.watch(databaseProvider)),
);

final shoppingRepositoryProvider = Provider<ShoppingRepository>(
  (ref) => DriftShoppingRepository(ref.watch(databaseProvider)),
);

final billRepositoryProvider = Provider<BillRepository>(
  (ref) => DriftBillRepository(ref.watch(databaseProvider)),
);

final goalRepositoryProvider = Provider<GoalRepository>(
  (ref) => DriftGoalRepository(ref.watch(databaseProvider)),
);

final spacesProvider = StreamProvider.autoDispose<List<ShoppingSpace>>(
  (ref) => ref.watch(shoppingRepositoryProvider).watchSpaces(DateTime.now()),
);

final spaceMonthProvider = StreamProvider.autoDispose
    .family<List<ShoppingList>, (String, DateTime)>(
      (ref, key) =>
          ref.watch(shoppingRepositoryProvider).watchMonth(key.$1, key.$2),
    );

final shoppingListProvider = StreamProvider.autoDispose
    .family<ShoppingList?, String>(
      (ref, id) => ref.watch(shoppingRepositoryProvider).watchList(id),
    );

final shoppingItemsProvider = StreamProvider.autoDispose
    .family<List<ShoppingItem>, String>(
      (ref, id) => ref.watch(shoppingRepositoryProvider).watchItems(id),
    );

final billsProvider = StreamProvider<List<Bill>>(
  (ref) => ref.watch(billRepositoryProvider).watchAll(),
);

final goalsProvider = StreamProvider<List<Goal>>(
  (ref) => ref.watch(goalRepositoryProvider).watchAll(),
);

/// Null where photos cannot be stored, such as in tests.
final receiptStoreProvider = Provider<ReceiptStore?>((ref) => null);

/// Null where notifications are unavailable, such as in tests.
final reminderSchedulerProvider = Provider<ReminderScheduler?>((ref) => null);

/// Null where the phone's sounds are unavailable, such as in tests.
final alarmSoundsProvider = Provider<AlarmSounds?>((ref) => null);

/// Reschedules reminders whenever bills, debts or alarm times change.
final reminderSyncProvider = Provider<void>((ref) {
  ref.watch(languageProvider);
  final scheduler = ref.watch(reminderSchedulerProvider);
  final bills = ref.watch(billsProvider).value;
  final debts = ref.watch(debtsProvider).value;
  final alarms = ref.watch(alarmsProvider);
  final dueMinute = ref.watch(dueMinuteProvider);
  if (scheduler == null || bills == null || debts == null) return;
  scheduler
      .replaceAll(
        buildReminders(bills, debts, DateTime.now(), dueMinute: dueMinute),
        alarms,
      )
      .catchError((Object e) => debugPrint('Could not set reminders: $e'));
});

final debtsProvider = StreamProvider<List<Debt>>(
  (ref) => ref.watch(debtRepositoryProvider).watchAll(),
);

final debtEntriesProvider = StreamProvider.autoDispose
    .family<List<TransactionEntry>, String>(
      (ref, id) =>
          ref.watch(transactionRepositoryProvider).watchAll(debtId: id),
    );

final budgetsProvider = StreamProvider.autoDispose<List<CategoryBudget>>(
  (ref) => ref.watch(budgetRepositoryProvider).watchMonth(DateTime.now()),
);

final accountsProvider = StreamProvider<List<Account>>(
  (ref) => ref.watch(accountRepositoryProvider).watchAll(),
);

final categoriesProvider = StreamProvider<List<TxCategory>>(
  (ref) => ref.watch(transactionRepositoryProvider).watchCategories(),
);

final transactionsProvider = StreamProvider<List<TransactionEntry>>(
  (ref) => ref.watch(transactionRepositoryProvider).watchAll(),
);

final recentTransactionsProvider = StreamProvider<List<TransactionEntry>>(
  (ref) => ref.watch(transactionRepositoryProvider).watchAll(limit: 5),
);

final monthSummaryProvider = StreamProvider.autoDispose<MonthSummary>(
  (ref) => ref.watch(transactionRepositoryProvider).watchMonth(DateTime.now()),
);

/// When bill and debt reminders arrive, in minutes after midnight.
final dueMinuteProvider = NotifierProvider<DueMinuteNotifier, int>(
  DueMinuteNotifier.new,
);

class DueMinuteNotifier extends Notifier<int> {
  static const _key = 'due_reminder_minute';

  @override
  int build() =>
      ref.watch(preferencesProvider).getInt(_key) ?? defaultDueMinute;

  Future<void> set(int minute) async {
    state = minute;
    await ref.read(preferencesProvider).setInt(_key, minute);
  }
}

/// Sorted by time of day.
final alarmsProvider = NotifierProvider<AlarmsNotifier, List<Alarm>>(
  AlarmsNotifier.new,
);

class AlarmsNotifier extends Notifier<List<Alarm>> {
  static const _key = 'alarms';
  Timer? _timer;

  @override
  List<Alarm> build() {
    final lifecycle = AppLifecycleListener(
      onResume: _tidy,
      onShow: _stopRinging,
    );
    // Opening the app answers the alarm, however it was opened.
    _stopRinging();
    ref.onDispose(() {
      lifecycle.dispose();
      _timer?.cancel();
    });
    final saved = ref.watch(preferencesProvider);
    final json = saved.getString(_key);
    final all = json != null
        ? [
            for (final a in jsonDecode(json) as List)
              Alarm.fromJson(a as Map<String, dynamic>),
          ]
        : [
            // Before there was a list, there was one daily alarm.
            if (saved.getBool('daily_alarm') ?? false)
              Alarm(
                id: 1,
                minute: saved.getInt('daily_alarm_minute') ?? 21 * 60,
                days: everyDay,
                label: "Write today's expenses".tr,
              ),
          ];
    final current = _withoutFinished(all);
    _wait(current);
    return current;
  }

  void _stopRinging() => ref
      .read(reminderSchedulerProvider)
      ?.stopRinging()
      .catchError((Object e) => debugPrint('Could not stop alarm: $e'));

  static List<Alarm> _withoutFinished(List<Alarm> all) {
    final now = DateTime.now();
    return [
      for (final a in all)
        if (!a.isFinished(now)) a else if (!a.deleteAfter) a.turned(false, now),
    ];
  }

  void _tidy() {
    if (state.any((a) => a.isFinished(DateTime.now()))) {
      _set(_withoutFinished(state));
    } else {
      _wait(state);
    }
  }

  /// Until the next alarm that rings once is over.
  void _wait(List<Alarm> alarms) {
    _timer?.cancel();
    final times = [for (final a in alarms) ?a.onceAt]..sort();
    _timer = times.isEmpty
        ? null
        : Timer(
            times.first.difference(DateTime.now()) + const Duration(seconds: 1),
            _tidy,
          );
  }

  Future<void> _set(List<Alarm> alarms) async {
    state = alarms..sort((a, b) => a.minute.compareTo(b.minute));
    _wait(state);
    await ref
        .read(preferencesProvider)
        .setString(_key, jsonEncode([for (final a in state) a.toJson()]));
  }

  Future<void> _cancel(int id) async {
    try {
      await ref.read(reminderSchedulerProvider)?.cancelAlarm(id);
    } catch (e) {
      debugPrint('Could not cancel alarm: $e');
    }
  }

  /// Adds [alarm], or replaces the one with its id.
  Future<void> save(Alarm alarm) async {
    if (alarm.id != 0) await _cancel(alarm.id);
    final id = alarm.id != 0
        ? alarm.id
        : state.fold(0, (last, a) => a.id > last ? a.id : last) + 1;
    await _set([
      for (final a in state)
        if (a.id != id) a,
      alarm.withId(id).turned(alarm.isOn, DateTime.now()),
    ]);
  }

  Future<void> delete(Set<int> ids) async {
    for (final id in ids) {
      await _cancel(id);
    }
    await _set([
      for (final a in state)
        if (!ids.contains(a.id)) a,
    ]);
  }
}

/// Null follows the phone's language.
final languageProvider = NotifierProvider<LanguageNotifier, String?>(
  LanguageNotifier.new,
);

class LanguageNotifier extends Notifier<String?> {
  static const _key = 'language';

  static void _apply(String? code) => L10n.isBangla =
      (code ?? PlatformDispatcher.instance.locale.languageCode) == 'bn';

  @override
  String? build() {
    final saved = ref.watch(preferencesProvider).getString(_key);
    _apply(saved);
    return saved;
  }

  Future<void> set(String? code) async {
    _apply(code);
    state = code;
    final preferences = ref.read(preferencesProvider);
    await (code == null
        ? preferences.remove(_key)
        : preferences.setString(_key, code));
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    final saved = ref.watch(preferencesProvider).getString(_key);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await ref.read(preferencesProvider).setString(_key, mode.name);
  }
}
