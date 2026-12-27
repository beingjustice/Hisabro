import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'glass.dart';

/// The top of every page: a large title on the pages of the menu, otherwise a
/// centred one between round glass buttons.
class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.bottom,
  });

  final Widget title;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;

  static const _height = 60.0;

  @override
  Size get preferredSize =>
      Size.fromHeight(_height + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final hasBack = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final theme = Theme.of(context);
    return AppBar(
      toolbarHeight: _height,
      automaticallyImplyLeading: false,
      leadingWidth: BarButton.size + Insets.md,
      leading: hasBack
          ? const Padding(
              padding: EdgeInsets.only(left: Insets.md),
              child: Center(child: _RoundGlass(child: BackButton())),
            )
          : null,
      centerTitle: hasBack,
      titleSpacing: hasBack ? Insets.sm : Insets.md + Insets.xs,
      titleTextStyle: hasBack
          ? null
          : theme.appBarTheme.titleTextStyle?.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
      title: title,
      actions: [
        for (final action in actions) ...[
          Center(child: action),
          const SizedBox(width: Insets.sm),
        ],
        const SizedBox(width: Insets.sm),
      ],
      bottom: bottom,
    );
  }
}

/// A round glass button for [TopBar].
class BarButton extends StatelessWidget {
  const BarButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  static const size = 44.0;

  final String tooltip;
  final Widget icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _RoundGlass(
    child: IconButton(
      tooltip: tooltip,
      iconSize: 22,
      icon: icon,
      onPressed: onPressed,
    ),
  );
}

/// Not blurred: the bar already fades what is behind the buttons, and each
/// blur costs time in every frame.
class _RoundGlass extends StatelessWidget {
  const _RoundGlass({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLight = scheme.brightness == Brightness.light;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isLight ? 0.09 : 0.35),
            blurRadius: 14,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: GlassRim(
          BorderRadius.circular(BarButton.size / 2),
          isLight: isLight,
        ),
        child: Material(
          color: isLight ? Colors.white : scheme.surfaceContainerHighest,
          shape: const CircleBorder(),
          child: SizedBox.square(dimension: BarButton.size, child: child),
        ),
      ),
    );
  }
}

class MenuAction {
  const MenuAction(
    this.label,
    this.icon,
    this.onTap, {
    this.isDestructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isDestructive;
}

/// A [BarButton] that grows into a glass menu.
class MoreButton extends StatelessWidget {
  const MoreButton({super.key, required this.actions});

  final List<MenuAction> actions;

  Future<void> _open(BuildContext context) async {
    final button = context.findRenderObject()! as RenderBox;
    final corner = button.localToGlobal(Offset(button.size.width, 0));
    final themes = InheritedTheme.capture(
      from: context,
      to: Navigator.of(context, rootNavigator: true).context,
    );
    final picked = await showGeneralDialog<MenuAction>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.08),
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, _, _) => themes.wrap(
        Stack(
          children: [
            Positioned(
              top: corner.dy,
              right: MediaQuery.sizeOf(context).width - corner.dx,
              child: _Menu(actions: actions),
            ),
          ],
        ),
      ),
      transitionBuilder: (_, animation, _, child) => ScaleTransition(
        scale: CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        ),
        alignment: Alignment(
          corner.dx / MediaQuery.sizeOf(context).width * 2 - 1,
          corner.dy / MediaQuery.sizeOf(context).height * 2 - 1,
        ),
        child: child,
      ),
    );
    picked?.onTap();
  }

  @override
  Widget build(BuildContext context) => BarButton(
    tooltip: MaterialLocalizations.of(context).showMenuTooltip,
    icon: const Icon(LucideIcons.ellipsis),
    onPressed: actions.isEmpty ? null : () => _open(context),
  );
}

class _Menu extends StatelessWidget {
  const _Menu({required this.actions});

  final List<MenuAction> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Glass(
      borderRadius: BorderRadius.circular(26),
      opacity: 0.8,
      child: IntrinsicWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Insets.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final action in actions)
                InkWell(
                  onTap: () => Navigator.pop(context, action),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: 48,
                      minWidth: 210,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: 20,
                        color: action.isDestructive
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurface,
                      ),
                      child: Row(
                        spacing: 14,
                        children: [
                          Icon(action.icon),
                          Text(
                            action.label,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: action.isDestructive
                                  ? theme.colorScheme.error
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
