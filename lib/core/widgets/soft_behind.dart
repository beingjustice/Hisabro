import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'glass.dart';

/// Puts the page behind out of focus while this route is open.
///
/// The glass on top can then be as clear as that of the menu bar, without the
/// letters behind it mixing with its own.
mixin SoftBehind<T> on ModalRoute<T> {
  static const _sigma = 6.0;

  @override
  Widget buildModalBarrier() {
    final barrier = super.buildModalBarrier();
    if (!Glass.blurs) return barrier;
    return AnimatedBuilder(
      animation: animation!,
      builder: (_, child) {
        final sigma = _sigma * animation!.value.clamp(0.0, 1.0);
        return BackdropFilter(
          enabled: sigma > 0.1,
          filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: child,
        );
      },
      child: barrier,
    );
  }
}

class SoftSheetRoute<T> extends ModalBottomSheetRoute<T> with SoftBehind<T> {
  SoftSheetRoute({
    required super.builder,
    super.capturedThemes,
    super.barrierLabel,
    super.barrierOnTapHint,
  }) : super(
         isScrollControlled: true,
         useSafeArea: true,
         backgroundColor: Colors.transparent,
         modalBarrierColor: Colors.black.withValues(alpha: 0.1),
       );
}

class SoftDialogRoute<T> extends DialogRoute<T> with SoftBehind<T> {
  SoftDialogRoute({
    required super.context,
    required super.builder,
    super.themes,
  }) : super(barrierColor: Colors.black.withValues(alpha: 0.1));
}

class SoftMenuRoute<T> extends RawDialogRoute<T> with SoftBehind<T> {
  SoftMenuRoute({
    required super.pageBuilder,
    super.barrierLabel,
    super.transitionBuilder,
  }) : super(
         barrierColor: Colors.black.withValues(alpha: 0.06),
         transitionDuration: const Duration(milliseconds: 240),
       );
}
