import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/l10n/l10n.dart';

abstract interface class Authenticator {
  /// Whether the phone has a fingerprint, face, PIN or pattern to check.
  Future<bool> isAvailable();
  Future<bool> authenticate();
}

class DeviceAuthenticator implements Authenticator {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() => _auth.isDeviceSupported();

  @override
  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Unlock your money records'.tr,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException {
      return false;
    }
  }
}

final authenticatorProvider = Provider<Authenticator>(
  (ref) => DeviceAuthenticator(),
);

final appLockProvider = NotifierProvider<AppLockNotifier, bool>(
  AppLockNotifier.new,
);

class AppLockNotifier extends Notifier<bool> {
  static const _key = 'app_lock';

  @override
  bool build() => ref.watch(preferencesProvider).getBool(_key) ?? false;

  Future<void> set(bool enabled) async {
    state = enabled;
    await ref.read(preferencesProvider).setBool(_key, enabled);
  }
}

/// Covers the app until the owner is verified: on start, and after being away
/// for longer than [grace]. The covered screens keep their state.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({
    super.key,
    required this.child,
    this.grace = const Duration(seconds: 30),
  });

  final Widget child;
  final Duration grace;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> {
  late bool _locked = ref.read(appLockProvider);
  bool _inactive = false;
  bool _asking = false;
  DateTime? _leftAt;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: () => setState(() => _inactive = true),
      onHide: () => _leftAt ??= DateTime.now(),
      onResume: _resume,
    );
    if (_locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _resume() {
    final left = _leftAt;
    _leftAt = null;
    final away =
        left != null && DateTime.now().difference(left) >= widget.grace;
    final lockNow = away && !_locked && ref.read(appLockProvider);
    setState(() {
      _inactive = false;
      if (lockNow) _locked = true;
    });
    if (lockNow) _unlock();
  }

  Future<void> _unlock() async {
    if (_asking) return;
    _asking = true;
    try {
      final auth = ref.read(authenticatorProvider);
      // Without any screen lock left on the phone nothing could unlock the
      // app. Removing one needs the PIN, so the owner did it.
      final ok = !await auth.isAvailable() || await auth.authenticate();
      if (ok && mounted) setState(() => _locked = false);
    } catch (_) {
      // Stay locked; the button lets the user try again.
    } finally {
      _asking = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Also covers the preview in the recent-apps screen.
    final covered = _locked || (_inactive && ref.watch(appLockProvider));
    final theme = Theme.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          excluding: _locked,
          child: ExcludeSemantics(excluding: covered, child: widget.child),
        ),
        if (covered)
          Material(
            color: theme.colorScheme.surface,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: Insets.md,
                children: [
                  Icon(
                    LucideIcons.lock,
                    size: 40,
                    color: theme.colorScheme.primary,
                  ),
                  Text(
                    'Hisabro is locked'.tr,
                    style: theme.textTheme.titleLarge,
                  ),
                  if (_locked)
                    TextButton(onPressed: _unlock, child: Text('Unlock'.tr)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class AppLockTile extends ConsumerWidget {
  const AppLockTile({super.key});

  Future<void> _change(BuildContext context, WidgetRef ref, bool on) async {
    final auth = ref.read(authenticatorProvider);
    final messenger = ScaffoldMessenger.of(context);
    var available = false;
    var verified = false;
    try {
      available = await auth.isAvailable();
      verified = available && await auth.authenticate();
    } catch (_) {
      // Treated as not verified.
    }
    if (verified) {
      await ref.read(appLockProvider.notifier).set(on);
    } else if (!available) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Set a fingerprint or PIN on your phone first.'.tr),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => SwitchListTile(
    secondary: const Icon(LucideIcons.fingerprintPattern),
    title: Text('App lock'.tr),
    subtitle: Text('Ask for fingerprint, face or PIN'.tr),
    value: ref.watch(appLockProvider),
    onChanged: (on) => _change(context, ref, on),
  );
}
