import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/sheets.dart';
import 'app_lock.dart';
import 'pin_pad.dart';

class AppLockTile extends ConsumerWidget {
  const AppLockTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(appLockProvider);
    return ListTile(
      leading: const Icon(LucideIcons.lockKeyhole),
      title: Text('App lock'.tr),
      subtitle: Text(
        lock.isOn
            ? [
                if (lock.hasPin) 'PIN'.tr,
                if (lock.biometrics.contains(Biometric.fingerprint))
                  'Fingerprint'.tr,
                if (lock.biometrics.contains(Biometric.face)) 'Face'.tr,
              ].join(', ')
            : 'Off'.tr,
      ),
      trailing: const Icon(LucideIcons.chevronRight),
      onTap: () => showAppSheet<void>(context, const _LockSheet()),
    );
  }
}

class _LockSheet extends ConsumerStatefulWidget {
  const _LockSheet();

  @override
  ConsumerState<_LockSheet> createState() => _LockSheetState();
}

class _LockSheetState extends ConsumerState<_LockSheet> {
  /// Null until the phone has answered.
  Set<Biometric>? _sensors;
  String? _error;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _loadSensors();
  }

  Future<void> _loadSensors() async {
    var sensors = <Biometric>{};
    try {
      sensors = await ref.read(authenticatorProvider).sensors();
    } catch (_) {
      // Then only the PIN is offered.
    }
    if (mounted) setState(() => _sensors = sensors);
  }

  Future<void> _change(Future<String?> Function() change) async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    String? error;
    try {
      error = await change();
    } catch (_) {
      error = 'Could not save. Please try again.'.tr;
    }
    if (mounted) {
      setState(() {
        _isBusy = false;
        _error = error;
      });
    }
  }

  /// Whether the user knows the current PIN.
  Future<bool> _askPin() async =>
      await showAppSheet<bool>(
        context,
        _PinSheet(
          title: 'Enter your current PIN'.tr,
          onPin: (sheet, pin) async {
            final error = await ref
                .read(appLockProvider.notifier)
                .checkPin(pin);
            if (error == null && sheet.mounted) Navigator.pop(sheet, true);
            return error;
          },
        ),
      ) ??
      false;

  Future<String?> _choosePin() async {
    final pin = await showAppSheet<String>(context, const _NewPinSheet());
    if (pin != null) await ref.read(appLockProvider.notifier).setPin(pin);
    return null;
  }

  Future<String?> _setPin(bool isOn) async {
    if (isOn) return _choosePin();
    if (await _askPin()) {
      await ref.read(appLockProvider.notifier).setPin(null);
    }
    return null;
  }

  Future<String?> _changePin() async => await _askPin() ? _choosePin() : null;

  Future<String?> _setBiometric(Biometric biometric, bool isOn) async {
    final auth = ref.read(authenticatorProvider);
    final notifier = ref.read(appLockProvider.notifier);
    if (isOn) {
      switch (await auth.authenticate(
        reason: 'Turn on the app lock'.tr,
        biometricOnly: true,
      )) {
        case Verdict.yes:
          await notifier.setBiometric(biometric, true);
        case Verdict.no:
          break;
        case Verdict.notSetUp:
          return biometric == Biometric.face
              ? 'First add your face in your phone’s settings.'.tr
              : 'First add a fingerprint in your phone’s settings.'.tr;
      }
      return null;
    }
    final isOwner = ref.read(appLockProvider).hasPin
        ? await _askPin()
        : !await auth.isAvailable() ||
              await auth.authenticate(reason: 'Turn off the app lock'.tr) ==
                  Verdict.yes;
    if (isOwner) await notifier.setBiometric(biometric, false);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(appLockProvider);
    final theme = Theme.of(context);
    final sensors = _sensors;
    Widget biometric(
      Biometric b,
      IconData icon,
      String title,
      String text,
      String missing,
    ) {
      final isOn = lock.biometrics.contains(b);
      final isMissing = sensors != null && !sensors.contains(b);
      return SwitchListTile.adaptive(
        key: Key('lock-${b.name}'),
        secondary: Icon(icon),
        title: Text(title),
        subtitle: Text(isMissing ? missing : text),
        value: isOn,
        onChanged: sensors == null || (isMissing && !isOn)
            ? null
            : (on) => _change(() => _setBiometric(b, on)),
      );
    }

    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return SheetForm(
      title: 'App lock'.tr,
      children: [
        Text(
          'Choose how Hisabro opens. You can turn on more than one.'.tr,
          style: quiet,
        ),
        CardGroup(
          children: [
            SwitchListTile.adaptive(
              key: const Key('lock-pin'),
              secondary: const Icon(LucideIcons.keyRound),
              title: Text('PIN'.tr),
              subtitle: Text('4 digits, only for Hisabro'.tr),
              value: lock.hasPin,
              onChanged: (on) => _change(() => _setPin(on)),
            ),
            if (lock.hasPin)
              ListTile(
                leading: const Icon(LucideIcons.pencil),
                title: Text('Change PIN'.tr),
                trailing: const Icon(LucideIcons.chevronRight),
                onTap: () => _change(_changePin),
              ),
            biometric(
              Biometric.fingerprint,
              LucideIcons.fingerprintPattern,
              'Fingerprint'.tr,
              'The fingerprint saved on your phone'.tr,
              'This phone has no fingerprint sensor'.tr,
            ),
            biometric(
              Biometric.face,
              LucideIcons.scanFace,
              'Face'.tr,
              'The face saved on your phone'.tr,
              'This phone does not let apps use face unlock'.tr,
            ),
          ],
        ),
        if (_error case final error?)
          Text(error, style: TextStyle(color: theme.colorScheme.error)),
        if (lock.biometrics.isNotEmpty)
          Text(
            lock.hasPin
                ? 'If your phone does not recognise you, your Hisabro PIN '
                          'opens the app.'
                      .tr
                : 'If your phone does not recognise you, your phone’s own PIN '
                          'or pattern opens the app.'
                      .tr,
            style: quiet,
          ),
        if (sensors != null && sensors.length > 1 && lock.biometrics.isNotEmpty)
          Text(
            'Your phone decides whether it asks for your fingerprint or your '
                    'face first.'
                .tr,
            style: quiet,
          ),
      ],
    );
  }
}

class _PinSheet extends StatelessWidget {
  const _PinSheet({required this.title, required this.onPin});

  final String title;
  final Future<String?> Function(BuildContext sheet, String pin) onPin;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Insets.md, 0, Insets.md, Insets.sm),
      child: Center(
        heightFactor: 1,
        child: PinPad(title: title, onPin: (pin) => onPin(context, pin)),
      ),
    ),
  );
}

/// Asks for a new PIN twice.
class _NewPinSheet extends StatefulWidget {
  const _NewPinSheet();

  @override
  State<_NewPinSheet> createState() => _NewPinSheetState();
}

class _NewPinSheetState extends State<_NewPinSheet> {
  String? _first;

  Future<String?> _next(BuildContext sheet, String pin) async {
    if (_first == null) {
      setState(() => _first = pin);
      return null;
    }
    if (pin == _first) {
      Navigator.pop(sheet, pin);
      return null;
    }
    setState(() => _first = null);
    return 'The two PINs were not the same. Start again.'.tr;
  }

  @override
  Widget build(BuildContext context) => _PinSheet(
    title: _first == null ? 'Choose a PIN'.tr : 'Enter the PIN again'.tr,
    onPin: _next,
  );
}
