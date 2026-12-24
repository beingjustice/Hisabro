import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'updater.dart';

/// Null where the app cannot update itself, such as while developing.
final updaterProvider = Provider<Updater?>((ref) => null);

@immutable
class UpdateState {
  const UpdateState({
    this.installed,
    this.available,
    this.progress,
    this.failed = false,
    this.isInstalling = false,
  });

  /// Name of the version on this phone.
  final String? installed;
  final AppUpdate? available;

  /// From 0 to 1 while downloading.
  final double? progress;
  final bool failed;

  /// Whether Android has the file.
  final bool isInstalling;
}

final updateProvider = NotifierProvider<UpdateNotifier, UpdateState>(
  UpdateNotifier.new,
);

class UpdateNotifier extends Notifier<UpdateState> {
  static const _pause = Duration(hours: 1);
  DateTime? _checkedAt;
  (int, String)? _file;

  @override
  UpdateState build() {
    if (ref.watch(updaterProvider) != null) {
      final lifecycle = AppLifecycleListener(onShow: _check);
      ref.onDispose(lifecycle.dispose);
      Future.microtask(_check);
    }
    return const UpdateState();
  }

  Future<void> _check() async {
    final now = DateTime.now();
    if (state.progress != null) return;
    if (_checkedAt case final last? when now.difference(last) < _pause) return;
    _checkedAt = now;
    final updater = ref.read(updaterProvider)!;
    try {
      final installed = await updater.installed();
      if (!ref.mounted) return;
      state = UpdateState(
        installed: installed.name,
        available: state.available,
      );
      final latest = await updater.latest();
      if (!ref.mounted || state.progress != null) return;
      state = UpdateState(
        installed: installed.name,
        available: latest.code > installed.code ? latest : null,
      );
    } catch (e) {
      // Offline, most likely. Opening the app again tries again.
      _checkedAt = null;
      debugPrint('Update check failed: $e');
    }
  }

  /// Downloads the update once and hands it to Android.
  Future<void> install() async {
    final update = state.available;
    if (update == null || state.progress != null) return;
    final updater = ref.read(updaterProvider)!;
    final installed = state.installed;
    try {
      if (_file?.$1 != update.code) {
        void show(double progress) {
          if (!ref.mounted) return;
          state = UpdateState(
            installed: installed,
            available: update,
            progress: progress,
          );
        }

        show(0);
        var shown = 0;
        final path = await updater.download(update, (progress) {
          final percent = (progress * 100).floor();
          if (percent == shown) return;
          shown = percent;
          show(progress);
        });
        _file = (update.code, path);
      }
      if (!ref.mounted) return;
      state = UpdateState(
        installed: installed,
        available: update,
        isInstalling: true,
      );
      await updater.install(_file!.$2);
    } catch (e) {
      debugPrint('Update failed: $e');
      _file = null;
      if (!ref.mounted) return;
      state = UpdateState(
        installed: installed,
        available: update,
        failed: true,
      );
    }
  }
}
