import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'clear_glass.dart';

/// [child] scrolls under [bar], which floats on glass at the bottom like the
/// menu. Lists in [child] must leave room for it, as PageList does.
class FloatingBar extends StatelessWidget {
  const FloatingBar({super.key, required this.bar, required this.child});

  /// Nothing floats when this is null.
  final Widget? bar;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    extendBody: true,
    body: child,
    bottomNavigationBar: bar == null
        ? null
        : SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.md),
              child: ClearGlass(
                radius: 35,
                child: Padding(
                  padding: const EdgeInsets.all(Insets.sm),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [bar!],
                  ),
                ),
              ),
            ),
          ),
  );
}

/// A short message on glass at the bottom of the screen.
SnackBar glassNote(String text, {String? action, VoidCallback? onAction}) =>
    SnackBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(),
      clipBehavior: Clip.none,
      persist: false,
      content: Builder(
        builder: (context) => ClearGlass(
          radius: 27,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 54),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        text,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                          shadows: ClearGlass.halo(context),
                        ),
                      ),
                    ),
                  ),
                  if (action != null)
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        onAction?.call();
                      },
                      child: Text(action),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
