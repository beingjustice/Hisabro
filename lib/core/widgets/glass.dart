import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'motion.dart';

/// Frosted glass over whatever is behind it, with light along its edge.
///
/// Blur is costly, so it is only for what floats: menus and sheets. Cards are
/// see-through without blur.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.opacity = 0.7,
    this.color,
    this.hasRim = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final double opacity;

  /// White, or dark grey in the dark theme, when not given.
  final Color? color;
  final bool hasRim;

  /// Turned off at the start on phones with little memory.
  static bool blurs = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSolid = !blurs || MediaQuery.highContrastOf(context);
    final pane = CustomPaint(
      foregroundPainter: hasRim
          ? GlassRim(
              borderRadius,
              isLight: theme.brightness == Brightness.light,
            )
          : null,
      child: Material(
        color: (color ?? theme.colorScheme.surfaceContainer).withValues(
          alpha: isSolid ? 1 : opacity,
        ),
        child: child,
      ),
    );
    return ClipRRect(
      borderRadius: borderRadius,
      child: isSolid
          ? pane
          : BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: pane,
            ),
    );
  }
}

/// Brightest at the top left, where the light comes from.
class GlassRim extends CustomPainter {
  const GlassRim(this.radius, {required this.isLight});

  final BorderRadius radius;
  final bool isLight;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Offset.zero & size;
    Color light(double alpha) => Colors.white.withValues(alpha: alpha);
    canvas.drawRRect(
      radius.toRRect(edge).deflate(0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isLight
              ? [light(1), light(0.35), light(0.8)]
              : [light(0.34), light(0.06), light(0.2)],
        ).createShader(edge),
    );
  }

  @override
  bool shouldRepaint(GlassRim old) =>
      old.radius != radius || old.isLight != isLight;
}

/// A page with soft colour behind it, whose content fades out under the top bar.
/// Scrolling content must leave room for the bars, as [PageList] does.
class GlassScaffold extends StatefulWidget {
  const GlassScaffold({super.key, required this.appBar, required this.body});

  final PreferredSizeWidget appBar;
  final Widget body;

  @override
  State<GlassScaffold> createState() => _GlassScaffoldState();
}

class _GlassScaffoldState extends State<GlassScaffold> {
  /// Only then is there something to fade.
  final _isScrolled = ValueNotifier(false);

  bool _onScroll(ScrollNotification scroll) {
    if (scroll.metrics.axis == Axis.vertical) {
      _isScrolled.value = scroll.metrics.pixels > 2;
    }
    return false;
  }

  @override
  void dispose() {
    _isScrolled.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: widget.appBar.preferredSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              // Past the bar, so that there is no hard edge.
              bottom: -Insets.lg,
              child: IgnorePointer(
                child: ValueListenableBuilder(
                  valueListenable: _isScrolled,
                  builder: (_, isScrolled, child) => AnimatedOpacity(
                    opacity: isScrolled ? 1 : 0,
                    duration: motion(context, 160),
                    child: child,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0, 0.6, 1],
                        colors: [
                          surface,
                          surface.withValues(alpha: 0.88),
                          surface.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            widget.appBar,
          ],
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: _Glow(Theme.of(context).colorScheme)),
          ),
          NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: widget.body,
          ),
        ],
      ),
    );
  }
}

/// Without some colour behind it, glass would look like plain grey.
class _Glow extends CustomPainter {
  const _Glow(this.scheme);

  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final isLight = scheme.brightness == Brightness.light;
    void glow(Offset center, double radius, Color color, double alpha) {
      final circle = Rect.fromCircle(center: center, radius: radius);
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0),
            ],
          ).createShader(circle),
      );
    }

    final width = size.width;
    glow(Offset(width, 0), width * 1.1, scheme.primary, isLight ? 0.24 : 0.2);
    glow(
      Offset(0, width * 1.25),
      width,
      Accent.blue.of(scheme.brightness),
      isLight ? 0.13 : 0.09,
    );
  }

  @override
  bool shouldRepaint(_Glow old) => old.scheme != scheme;
}

/// A list that starts below the top bar, ends above the bottom one and scrolls
/// under both.
class PageList extends StatelessWidget {
  const PageList({
    super.key,
    this.padding = const EdgeInsets.all(Insets.md),
    required this.children,
  });

  final EdgeInsets padding;
  final List<Widget> children;

  /// Also for other scroll views, from a context inside the page.
  static EdgeInsets inset(BuildContext context, EdgeInsets padding) {
    final bars = MediaQuery.paddingOf(context);
    return padding + EdgeInsets.only(top: bars.top, bottom: bars.bottom);
  }

  @override
  Widget build(BuildContext context) =>
      ListView(padding: inset(context, padding), children: children);
}
