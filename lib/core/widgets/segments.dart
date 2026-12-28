import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/glass_border.dart';
import 'motion.dart';

const _height = 42.0;

Color _track(ColorScheme scheme) => scheme.onSurface.withValues(
  alpha: scheme.brightness == Brightness.light ? 0.07 : 0.1,
);

Decoration _thumb(ColorScheme scheme) {
  final isLight = scheme.brightness == Brightness.light;
  return ShapeDecoration(
    color: Colors.white.withValues(alpha: isLight ? 0.72 : 0.16),
    shape: GlassBorder(_height / 2, isLight: isLight),
    shadows: [
      if (isLight)
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
    ],
  );
}

/// A few choices side by side, with a capsule that slides to the chosen one.
class Segments<T> extends StatelessWidget {
  const Segments({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final index = options.indexWhere((o) => o.$1 == value);
    return Container(
      height: _height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _track(theme.colorScheme),
        borderRadius: BorderRadius.circular(_height / 2),
      ),
      child: Stack(
        children: [
          if (index >= 0)
            AnimatedAlign(
              duration: motion(context, 260),
              curve: Curves.easeOutCubic,
              alignment: Alignment(
                options.length < 2 ? 0 : index * 2 / (options.length - 1) - 1,
                0,
              ),
              child: FractionallySizedBox(
                widthFactor: 1 / options.length,
                heightFactor: 1,
                child: DecoratedBox(decoration: _thumb(theme.colorScheme)),
              ),
            ),
          Row(
            children: [
              for (final (i, (option, label)) in options.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == index,
                    inMutuallyExclusiveGroup: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(option),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: i == index
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// [Segments] for the pages of a [TabBarView], at the bottom of a bar.
class SegmentTabs extends StatelessWidget implements PreferredSizeWidget {
  const SegmentTabs({super.key, required this.labels});

  final List<String> labels;

  @override
  Size get preferredSize => const Size.fromHeight(_height + Insets.sm);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium;
    return Container(
      height: _height,
      margin: const EdgeInsets.fromLTRB(Insets.md, 0, Insets.md, Insets.sm),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _track(theme.colorScheme),
        borderRadius: BorderRadius.circular(_height / 2),
      ),
      child: TabBar(
        dividerHeight: 0,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: _thumb(theme.colorScheme),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        labelColor: theme.colorScheme.onSurface,
        unselectedLabelColor: theme.colorScheme.onSurface,
        labelStyle: style?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: style?.copyWith(fontWeight: FontWeight.w500),
        tabs: [for (final label in labels) Tab(text: label)],
      ),
    );
  }
}
