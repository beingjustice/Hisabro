import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'glass.dart';

/// Glass that shows what is behind it, bent along its rounded edge.
///
/// For something small that stays in place, like the menu: what is behind is
/// not blurred, so text on it needs a [halo].
class ClearGlass extends StatelessWidget {
  const ClearGlass({super.key, required this.radius, required this.child});

  final double radius;
  final Widget child;

  static ui.FragmentProgram? _lens;

  /// Before the first screen. Without it the glass is only a little blurred.
  static Future<void> load() async {
    if (!ui.ImageFilter.isShaderFilterSupported) return;
    try {
      _lens = await ui.FragmentProgram.fromAsset('shaders/clear_glass.frag');
    } on Exception catch (error) {
      debugPrint('No clear glass: $error');
    }
  }

  /// Keeps text and icons readable over whatever scrolls behind.
  static List<Shadow> halo(BuildContext context) {
    final color = Theme.of(context).colorScheme.surface;
    return [
      Shadow(color: color.withValues(alpha: 0.9), blurRadius: 3),
      Shadow(color: color.withValues(alpha: 0.8), blurRadius: 8),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    if (!Glass.blurs || MediaQuery.highContrastOf(context)) {
      return Glass(borderRadius: corners, child: child);
    }
    final scheme = Theme.of(context).colorScheme;
    final isLight = scheme.brightness == Brightness.light;
    final tint = scheme.surfaceContainer.withValues(
      alpha: isLight ? 0.6 : 0.68,
    );
    final content = CustomPaint(
      foregroundPainter: GlassRim(corners, isLight: isLight),
      child: Material(type: MaterialType.transparency, child: child),
    );
    final lens = _lens;
    return CustomPaint(
      painter: _Shadow(corners, isLight: isLight),
      child: ClipRRect(
        borderRadius: corners,
        child: lens == null
            ? BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: ColoredBox(color: tint, child: content),
              )
            : _Lens(
                program: lens,
                radius: radius,
                tint: tint,
                pixelRatio: MediaQuery.devicePixelRatioOf(context),
                // The page moves aside when another one slides over it.
                movement: ModalRoute.of(context)?.secondaryAnimation,
                child: content,
              ),
      ),
    );
  }
}

/// Only around the glass, which would show it through.
class _Shadow extends CustomPainter {
  const _Shadow(this.corners, {required this.isLight});

  final BorderRadius corners;
  final bool isLight;

  @override
  void paint(Canvas canvas, Size size) {
    final glass = corners.toRRect(Offset.zero & size);
    const blur = 14.0;
    final around = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(glass.outerRect.inflate(blur * 3))
      ..addRRect(glass);
    canvas
      ..save()
      ..clipPath(around)
      ..drawRRect(
        glass.shift(const Offset(0, 4)),
        Paint()
          ..color = Colors.black.withValues(alpha: isLight ? 0.13 : 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, blur),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Shadow old) =>
      old.corners != corners || old.isLight != isLight;
}

class _Lens extends SingleChildRenderObjectWidget {
  const _Lens({
    required this.program,
    required this.radius,
    required this.tint,
    required this.pixelRatio,
    required this.movement,
    super.child,
  });

  final ui.FragmentProgram program;
  final double radius;
  final Color tint;
  final double pixelRatio;
  final Listenable? movement;

  @override
  _RenderLens createRenderObject(BuildContext context) =>
      _RenderLens(program.fragmentShader(), this);

  @override
  void updateRenderObject(BuildContext context, _RenderLens renderObject) =>
      renderObject.look = this;
}

/// The effect works on the whole screen, so it has to be told where the glass
/// is, which is known only when painting.
class _RenderLens extends RenderProxyBox {
  _RenderLens(this._shader, this._look);

  final ui.FragmentShader _shader;

  _Lens _look;
  set look(_Lens value) {
    final isSame =
        value.radius == _look.radius &&
        value.tint == _look.tint &&
        value.pixelRatio == _look.pixelRatio;
    if (attached && value.movement != _look.movement) {
      _look.movement?.removeListener(markNeedsPaint);
      value.movement?.addListener(markNeedsPaint);
    }
    _look = value;
    if (!isSame) markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _look.movement?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _look.movement?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  ui.ImageFilter _filter() {
    final ratio = _look.pixelRatio;
    final place = localToGlobal(Offset.zero) * ratio;
    final tint = _look.tint;
    final values = [
      place.dx,
      place.dy,
      size.width * ratio,
      size.height * ratio,
      _look.radius * ratio,
      _look.radius * 0.62 * ratio,
      _look.radius * 1.15 * ratio,
      tint.r,
      tint.g,
      tint.b,
      tint.a,
    ];
    // The first two are the size of the screen, which the engine fills in.
    for (final (index, value) in values.indexed) {
      _shader.setFloat(index + 2, value);
    }
    return ui.ImageFilter.shader(_shader, filterQuality: ui.FilterQuality.low);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    final layer = (this.layer as BackdropFilterLayer?) ?? BackdropFilterLayer();
    layer.filter = _filter();
    this.layer = layer;
    context.pushLayer(layer, super.paint, offset);
  }

  @override
  void dispose() {
    _shader.dispose();
    super.dispose();
  }
}
