import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass.dart';
import 'app_lock.dart';
import 'pin_pad.dart';

/// Covers the app until the owner is verified: on start, and after being away
/// for longer than [grace]. The covered screens keep their state.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  /// Only tests change it.
  @visibleForTesting
  static Duration grace = const Duration(seconds: 30);

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> {
  late bool _locked = ref.read(appLockProvider).isOn;
  bool _inactive = false;
  bool _asking = false;
  String? _note;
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
        left != null && DateTime.now().difference(left) >= LockGate.grace;
    final lockNow = away && !_locked && ref.read(appLockProvider).isOn;
    setState(() {
      _inactive = false;
      if (lockNow) _locked = true;
    });
    if (lockNow) _unlock();
  }

  void _open() => setState(() {
    _locked = false;
    _note = null;
  });

  Future<void> _ask(Future<bool> Function(Authenticator auth) check) async {
    if (_asking) return;
    _asking = true;
    try {
      if (await check(ref.read(authenticatorProvider)) && mounted) _open();
    } catch (_) {
      // Stay locked; the user can try again.
    } finally {
      _asking = false;
    }
  }

  Future<void> _unlock() async {
    final lock = ref.read(appLockProvider);
    if (lock.hasPin && lock.biometrics.isEmpty) return;
    await _ask((auth) async {
      // Without any screen lock left on the phone nothing could unlock the
      // app. Removing one needs the PIN, so the owner did it.
      if (!lock.hasPin && !await auth.isAvailable()) return true;
      final verdict = await auth.authenticate(
        reason: 'Unlock your money records'.tr,
        // The app's own PIN is the other way in, when there is one.
        biometricOnly: lock.hasPin,
      );
      return verdict == Verdict.yes;
    });
  }

  Future<String?> _enter(String pin) async {
    final error = await ref.read(appLockProvider.notifier).checkPin(pin);
    if (error == null && mounted) _open();
    return error;
  }

  /// The phone's own lock proves who it is. The forgotten PIN is removed.
  Future<void> _forgot() => _ask((auth) async {
    if (!await auth.isAvailable()) {
      setState(
        () => _note =
            'Your phone has no screen lock to check. If you are signed in with '
                    'Google, install Hisabro again and sign in to get your '
                    'data back.'
                .tr,
      );
      return false;
    }
    final verdict = await auth.authenticate(
      reason: 'Use your phone’s lock to remove the Hisabro PIN'.tr,
    );
    if (verdict != Verdict.yes) return false;
    await ref.read(appLockProvider.notifier).setPin(null);
    return true;
  });

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(appLockProvider);
    // Also covers the preview in the recent-apps screen.
    final covered = _locked || (_inactive && lock.isOn);
    final theme = Theme.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          excluding: _locked,
          child: ExcludeSemantics(excluding: covered, child: widget.child),
        ),
        if (covered) ...[
          Material(
            color: theme.colorScheme.surface,
            child: const GlassBackground(),
          ),
          Material(
            type: MaterialType.transparency,
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(Insets.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Insets.md,
                    children: [
                      Icon(
                        LucideIcons.lock,
                        size: 40,
                        color: theme.colorScheme.primary,
                      ),
                      if (_locked && lock.hasPin) ...[
                        PinPad(
                          title: 'Enter your PIN'.tr,
                          onPin: _enter,
                          onBiometric: lock.biometrics.isEmpty ? null : _unlock,
                        ),
                        if (_note case final note?)
                          Text(note, textAlign: TextAlign.center)
                        else
                          TextButton(
                            onPressed: _forgot,
                            child: Text('Forgot PIN?'.tr),
                          ),
                      ] else ...[
                        Text(
                          'Hisabro is locked'.tr,
                          style: theme.textTheme.titleLarge,
                        ),
                        if (_locked)
                          TextButton(
                            onPressed: _unlock,
                            child: Text('Unlock'.tr),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
