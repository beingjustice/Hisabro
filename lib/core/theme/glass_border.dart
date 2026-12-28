import 'package:material_ui/material_ui.dart';

/// The lit edge of glass: a bright line that is strongest at the top left,
/// where the light comes from, and a soft glow inside it that gives thickness.
void paintGlassEdge(Canvas canvas, RRect edge, {required bool isLight}) {
  if (edge.isEmpty) return;
  Color light(double alpha) => Colors.white.withValues(alpha: alpha);
  final area = edge.outerRect;
  void line(double width, List<double> alphas) => canvas.drawRRect(
    edge.deflate(width / 2),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [for (final a in alphas) light(a)],
      ).createShader(area),
  );
  // Wide lines over each other look like a gradient, but need no blur. Small
  // glass has a thinner edge, or it would be all white.
  final wide = (area.shortestSide * 0.09).clamp(2.5, 9.0);
  for (final part in const [1.0, 0.8, 0.6, 0.4, 0.2]) {
    line(wide * part, isLight ? [0.17, 0.03, 0.12] : [0.035, 0.005, 0.025]);
  }
  line(1.2, isLight ? [1, 0.45, 0.85] : [0.5, 0.1, 0.32]);
}

/// Gives cards, buttons and chips the edge of glass. A large [radius] makes a
/// capsule or a circle.
class GlassBorder extends RoundedRectangleBorder {
  GlassBorder(this.radius, {required this.isLight, super.side})
    : super(borderRadius: BorderRadius.circular(radius));

  final double radius;
  final bool isLight;

  @override
  GlassBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
  }) => GlassBorder(radius, isLight: isLight, side: side ?? this.side);

  @override
  GlassBorder scale(double t) =>
      GlassBorder(radius * t, isLight: isLight, side: side.scale(t));

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is GlassBorder && a.isLight != isLight && t < 0.5 ? a : this;

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is GlassBorder && t >= 0.5 ? b : this;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    super.paint(canvas, rect, textDirection: textDirection);
    paintGlassEdge(
      canvas,
      RRect.fromRectAndRadius(rect, Radius.circular(radius)).scaleRadii(),
      isLight: isLight,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlassBorder &&
      other.radius == radius &&
      other.isLight == isLight &&
      other.side == side;

  @override
  int get hashCode => Object.hash(radius, isLight, side);
}
