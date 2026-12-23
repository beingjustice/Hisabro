import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/l10n/l10n.dart';
import 'data/backup_service.dart';
import 'data/database_backup.dart';
import 'domain/cloud.dart';

/// Both are null where backup is unavailable, such as in most tests.
final cloudAccountProvider = Provider<CloudAccount?>((ref) => null);
final backupServiceProvider = Provider<BackupService?>((ref) => null);

@immutable
class BackupState {
  const BackupState({
    this.email,
    this.isBusy = false,
    this.lastAt,
    this.problem,
  });

  /// Null while signed out.
  final String? email;
  final bool isBusy;

  /// When this phone and the cloud were last equal.
  final DateTime? lastAt;
  final BackupProblem? problem;

  /// Whether the user waits for their data, right after signing in. Every
  /// later backup is silent, and so is trying again after a problem.
  bool get isFirst => isBusy && lastAt == null && problem == null;

  /// The problem to show. One that goes away by itself, such as no internet,
  /// only counts once it has lasted a day.
  BackupProblem? get notice => switch (problem) {
    BackupProblem.offline || BackupProblem.unknown
        when lastAt != null &&
            DateTime.now().difference(lastAt!) < const Duration(days: 1) =>
      null,
    _ => problem,
  };
}

String describeProblem(BackupProblem problem) => switch (problem) {
  BackupProblem.signIn =>
    'Sign in with Google again to continue the backup.'.tr,
  BackupProblem.offline =>
    'No internet. The backup continues by itself later.'.tr,
  BackupProblem.driveFull =>
    'Your Google Drive is full. Free some space to continue.'.tr,
  BackupProblem.updateApp =>
    'Update Hisabro. Your backup is from a newer version.'.tr,
  BackupProblem.unreadable =>
    'The backup could not be read. Your data on this phone is safe.'.tr,
  BackupProblem.unknown => 'Backup failed. It is tried again soon.'.tr,
};

final backupProvider = NotifierProvider<BackupNotifier, BackupState>(
  BackupNotifier.new,
);

class BackupNotifier extends Notifier<BackupState> {
  static const _email = 'backup_email';
  static const _last = 'backup_last';

  /// The account this phone's data belongs to, also after signing out.
  static const _owner = 'backup_owner';

  Timer? _timer;
  CloudStore? _store;
  Future<void>? _running;

  /// While data is being removed, nothing may be sent or fetched.
  bool _isPaused = false;

  @override
  BackupState build() {
    final preferences = ref.watch(preferencesProvider);
    final email = preferences.getString(_email);
    final last = preferences.getInt(_last);
    if (ref.watch(backupServiceProvider) case final service?) {
      final changes = service.db.tableUpdates().listen(
        (_) => _soon(const Duration(seconds: 3)),
      );
      final lifecycle = AppLifecycleListener(
        onShow: () => _soon(Duration.zero),
        onHide: () => _soon(Duration.zero),
      );
      ref.onDispose(() {
        changes.cancel();
        lifecycle.dispose();
        _timer?.cancel();
      });
      if (email != null) {
        _timer = Timer(const Duration(seconds: 1), () => sync().ignore());
      }
    }
    return BackupState(
      email: email,
      lastAt: last == null ? null : DateTime.fromMillisecondsSinceEpoch(last),
    );
  }

  void _soon(Duration delay) {
    if (state.email == null) return;
    _timer?.cancel();
    _timer = Timer(delay, () => sync().ignore());
  }

  /// The account whose data is on this phone, when it is not [email]'s.
  Future<String?> otherOwner(String email) async {
    final owner = ref.read(preferencesProvider).getString(_owner);
    if (owner == null || owner == email) return null;
    return await ref.read(backupServiceProvider)!.db.isUntouched ? null : owner;
  }

  /// Starts using [email]'s Drive: its data comes to this phone, and this
  /// phone's data goes there.
  Future<void> start(String email) async {
    final preferences = ref.read(preferencesProvider);
    if (preferences.getString(_owner) != email) {
      await ref.read(backupServiceProvider)!.forget();
    }
    await preferences.setString(_email, email);
    await preferences.setString(_owner, email);
    _store = null;
    state = BackupState(email: email);
    await sync();
  }

  /// One at a time. A call during a sync runs once more after it, because the
  /// change that caused it may have come too late for the first.
  Future<void> sync() async {
    final running = _running;
    if (running != null) {
      await running;
      if (_running != null) return _running;
    }
    final run = _sync();
    _running = run;
    try {
      await run;
    } finally {
      _running = null;
    }
  }

  Future<void> _sync() async {
    final email = state.email;
    final service = ref.read(backupServiceProvider);
    final account = ref.read(cloudAccountProvider);
    if (email == null || service == null || account == null || _isPaused) {
      return;
    }
    _timer?.cancel();
    state = BackupState(
      email: email,
      isBusy: true,
      lastAt: state.lastAt,
      problem: state.problem,
    );
    try {
      final tookSettings = await service.sync(
        _store ??= account.storeFor(email),
      );
      if (!ref.mounted) return;
      final now = DateTime.now();
      await ref
          .read(preferencesProvider)
          .setInt(_last, now.millisecondsSinceEpoch);
      if (!ref.mounted) return;
      state = BackupState(email: email, lastAt: now);
      if (tookSettings) {
        ref
          ..invalidate(themeModeProvider)
          ..invalidate(languageProvider)
          ..invalidate(alarmsProvider)
          ..invalidate(dueMinuteProvider);
      }
    } catch (e) {
      debugPrint('Backup failed: $e');
      if (!ref.mounted) return;
      state = BackupState(
        email: email,
        lastAt: state.lastAt,
        problem: e is BackupProblem ? e : BackupProblem.unknown,
      );
      if (e != BackupProblem.signIn && e != BackupProblem.updateApp) {
        _soon(const Duration(minutes: 1));
      }
    }
  }

  /// With [erase], empties this phone too. That needs a finished backup, so it
  /// throws and changes nothing when the backup fails.
  Future<void> signOut({required bool erase}) async {
    if (erase) {
      await sync();
      if (state.problem case final problem?) throw problem;
    }
    await _paused(() => _leave(erase: erase));
  }

  /// Deletes the backups in the user's Drive, then everything on this phone.
  /// When the first fails, it throws and the phone keeps its data.
  Future<void> deleteEverything() => _paused(() async {
    final service = ref.read(backupServiceProvider)!;
    if (state.email case final email?) {
      await service.deleteCloud(
        _store ??= ref.read(cloudAccountProvider)!.storeFor(email),
      );
    }
    await ref.read(alarmsProvider.notifier).delete({
      for (final a in ref.read(alarmsProvider)) a.id,
    });
    await _leave(erase: true);
    await service.deleteFiles();
  });

  Future<void> _paused(Future<void> Function() work) async {
    _isPaused = true;
    _timer?.cancel();
    try {
      while (_running != null) {
        await _running;
      }
      await work();
    } finally {
      _isPaused = false;
      // Only does something when still signed in, so after a failure.
      _soon(const Duration(minutes: 1));
    }
  }

  Future<void> _leave({required bool erase}) async {
    final preferences = ref.read(preferencesProvider);
    final service = ref.read(backupServiceProvider)!;
    // First, so that the empty data can never count as a change to back up.
    await preferences.remove(_email);
    await preferences.remove(_last);
    state = const BackupState();
    _store = null;
    if (erase) {
      await service.db.startOver();
      await service.forget();
      await preferences.remove(_owner);
    }
    try {
      await ref.read(cloudAccountProvider)!.signOut();
    } catch (e) {
      debugPrint('Google sign-out failed: $e');
    }
  }
}
