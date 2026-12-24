import 'package:material_ui/material_ui.dart';

import '../money/money.dart';

/// Short, and none at all when the phone's settings ask for no animation.
Duration motion(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milliseconds);

/// Fades [child] in when it first appears, after a [delay].
class FadeIn extends StatefulWidget {
  const FadeIn({super.key, this.delay = 0, required this.child});

  /// In milliseconds.
  final int delay;
  final Widget child;

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn> with SingleTickerProviderStateMixin {
  static const _length = 160;
  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.delay + _length),
  );
  late final _opacity = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay / (widget.delay + _length),
      1,
      curve: Curves.easeOut,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isDismissed) _controller.forward();
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}

/// An amount that runs to its new value when it changes.
class MoneyText extends StatelessWidget {
  const MoneyText(this.minor, {super.key, this.valueKey, this.style});

  final int minor;
  final Key? valueKey;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<int>(
    // Starts at the value itself, so opening a page shows it at once.
    tween: IntTween(begin: minor, end: minor),
    duration: motion(context, 450),
    curve: Curves.easeOutCubic,
    builder: (_, value, _) =>
        Text(Money.format(value), key: valueKey, style: style),
  );
}

/// Runs from 0 to [value] when it appears, and to a new value when it changes.
class Grow extends StatelessWidget {
  const Grow({super.key, required this.value, required this.builder});

  final double value;
  final Widget Function(double value) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value),
    duration: motion(context, 500),
    curve: Curves.easeOutCubic,
    builder: (_, value, _) => builder(value),
  );
}
