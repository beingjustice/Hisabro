import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/glass_border.dart';
import 'app_lock.dart';

/// Dots and number keys. It has no text field, so no keyboard app sees the PIN.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onPin,
    this.onBiometric,
  });

  final String title;

  /// Called once all digits are in. Returns what is wrong with it, if anything.
  final Future<String?> Function(String pin) onPin;

  /// Adds a key that asks for the fingerprint or face.
  final VoidCallback? onBiometric;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  var _pin = '';
  String? _error;
  bool _isBusy = false;

  Future<void> _add(int digit) async {
    if (_isBusy) return;
    HapticFeedback.selectionClick();
    setState(() {
      _pin += '$digit';
      _error = null;
      _isBusy = _pin.length == AppLockNotifier.pinLength;
    });
    if (!_isBusy) return;
    String? error;
    try {
      error = await widget.onPin(_pin);
    } catch (_) {
      error = 'Could not save. Please try again.'.tr;
    }
    if (!mounted) return;
    if (error != null) HapticFeedback.heavyImpact();
    setState(() {
      _pin = '';
      _error = error;
      _isBusy = false;
    });
  }

  void _remove() {
    if (_isBusy || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget digit(int n) => _PadKey(
      key: Key('pin-$n'),
      label: '$n',
      onTap: () => _add(n),
      child: Text(
        '$n'.localDigits,
        textScaler: TextScaler.noScaling,
        style: theme.textTheme.headlineSmall,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: Insets.lg),
        Semantics(
          label: '${_pin.length} / ${AppLockNotifier.pinLength}',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Insets.md,
            children: [
              for (var i = 0; i < AppLockNotifier.pinLength; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length ? scheme.primary : null,
                    border: Border.all(
                      width: 1.5,
                      color: i < _pin.length ? scheme.primary : scheme.outline,
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Keeps its height, so the keys do not move under the finger.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Center(
            heightFactor: 1,
            child: Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
            ),
          ),
        ),
        for (final row in [
          [digit(1), digit(2), digit(3)],
          [digit(4), digit(5), digit(6)],
          [digit(7), digit(8), digit(9)],
          [
            if (widget.onBiometric case final ask?)
              _PadKey(
                key: const Key('pin-biometric'),
                label: 'Fingerprint or face'.tr,
                isQuiet: true,
                onTap: ask,
                child: Icon(
                  LucideIcons.fingerprintPattern,
                  color: scheme.primary,
                ),
              )
            else
              const SizedBox.square(dimension: _PadKey.size),
            digit(0),
            _PadKey(
              key: const Key('pin-remove'),
              label: 'Delete'.tr,
              isQuiet: true,
              onTap: _remove,
              child: const Icon(LucideIcons.delete),
            ),
          ],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Insets.lg,
              children: row,
            ),
          ),
      ],
    );
  }
}

class _PadKey extends StatelessWidget {
  const _PadKey({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.isQuiet = false,
  });

  static const size = 70.0;

  /// For screen readers.
  final String label;
  final VoidCallback onTap;
  final Widget child;

  /// Without the circle behind it.
  final bool isQuiet;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: isQuiet
          ? Colors.transparent
          : AppTheme.glass(Theme.of(context).colorScheme),
      shape: isQuiet
          ? const CircleBorder()
          : GlassBorder(
              size / 2,
              isLight: Theme.of(context).brightness == Brightness.light,
            ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: size,
          child: Center(child: child),
        ),
      ),
    ),
  );
}
