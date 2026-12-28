import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'glass.dart';

/// Glass that shows what is behind it, bent along its rounded edge.
///
/// For what floats over the page. Each one reads the screen again, so cards,
/// which have nothing but soft colour behind them, use a [GlassBorder] instead.
///
/// Without [blur] text on it needs a [halo].
class ClearGlass extends StatelessWidget {
  const ClearGlass({
    super.key,
    required this.radius,
    this.tint,
    this.blur = 0,
    this.backdrop,
    required this.child,
  });

  final double radius;

  /// How strongly the middle is coloured, from 0 to 1.
  final double? tint;

  /// For glass with a lot to read on it.
  final double blur;

  /// Glasses with the same key read the screen only once. They must not lie
  /// over each other.
  final BackdropKey? backdrop;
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
      alpha: this.tint ?? (isLight ? 0.6 : 0.68),
    );
    final content = CustomPaint(
      foregroundPainter: GlassRim(corners, isLight: isLight),
      child: Material(type: MaterialType.transparency, child: child),
    );
    final route = ModalRoute.of(context);
    final lens = _lens;
    return CustomPaint(
      painter: _Shadow(corners, isLight: isLight),
      child: ClipRRect(
        borderRadius: corners,
        child: _blurred(
          lens == null
              ? ColoredBox(color: tint, child: content)
              : _Lens(
                  program: lens,
                  radius: radius,
                  tint: tint,
                  pixelRatio: MediaQuery.devicePixelRatioOf(context),
                  backdrop: backdrop,
                  // Sheets rise, menus grow, and a page moves aside when another
                  // one slides over it.
                  movements: [?route?.animation, ?route?.secondaryAnimation],
                  child: content,
                ),
          lens == null && blur == 0 ? 4 : blur,
        ),
      ),
    );
  }

  /// Beside [child] and not around it, because the lens needs the whole screen
  /// as what is behind it.
  Widget _blurred(Widget child, double sigma) => sigma == 0
      ? child
      : Stack(
          children: [
            Positioned.fill(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                child: const SizedBox.expand(),
              ),
            ),
            child,
          ],
        );
}

/// Only around the glass, which would show it through.
class _Shadow extends CustomPainter {
  const _Shadow(this.corners, {required this.isLight});

  final BorderRadius corners;
  final bool isLight;

  @override
  void paint(Canvas canvas, Size size) {
    final glass = corners.toRRect(Offset.zero & size);
    // Small glass has a small shadow, which the bar around it does not cut.
    final blur = math.min(14.0, size.shortestSide * 0.12);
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
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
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
    required this.backdrop,
    required this.movements,
    super.child,
  });

  final ui.FragmentProgram program;
  final double radius;
  final Color tint;
  final double pixelRatio;
  final BackdropKey? backdrop;
  final List<Listenable> movements;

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
        value.pixelRatio == _look.pixelRatio &&
        value.backdrop == _look.backdrop;
    if (attached && !listEquals(value.movements, _look.movements)) {
      _unfollow();
      _look = value;
      _follow();
    }
    _look = value;
    if (!isSame) markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _follow();
  }

  void _follow() {
    for (final m in _look.movements) {
      m.addListener(markNeedsPaint);
    }
  }

  void _unfollow() {
    for (final m in _look.movements) {
      m.removeListener(markNeedsPaint);
    }
  }

  @override
  void detach() {
    _unfollow();
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  ui.ImageFilter _filter() {
    final ratio = _look.pixelRatio;
    // Smaller than its size while a menu grows.
    final place = MatrixUtils.transformRect(
      getTransformTo(null),
      Offset.zero & size,
    );
    final scale = size.width == 0 ? 1.0 : place.width / size.width;
    final radius = _look.radius * scale * ratio;
    // A large pane does not have a wider edge than a small one.
    final bevel = math.min(radius * 0.62, 21 * scale * ratio);
    final tint = _look.tint;
    final values = [
      place.left * ratio,
      place.top * ratio,
      place.width * ratio,
      place.height * ratio,
      radius,
      bevel,
      bevel * 1.85,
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
    layer
      ..filter = _filter()
      ..backdropKey = _look.backdrop;
    this.layer = layer;
    context.pushLayer(layer, super.paint, offset);
  }

  @override
  void dispose() {
    _shader.dispose();
    super.dispose();
  }
}
