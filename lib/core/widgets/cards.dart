import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/glass_border.dart';
import '../l10n/l10n.dart';
import 'motion.dart';

/// Rows on one card, separated by hairlines.
class CardGroup extends StatelessWidget {
  const CardGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const Divider(indent: Insets.md, endIndent: Insets.md),
          child,
        ],
      ],
    ),
  );
}

/// A card with padding, for charts and summaries.
class PaddedCard extends StatelessWidget {
  const PaddedCard({super.key, required this.child});

  final Widget child;

  /// A chart that moves then only redraws its own card.
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Card(
      child: Padding(padding: const EdgeInsets.all(Insets.md), child: child),
    ),
  );
}

/// The soft square behind a row's icon or initial.
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, this.icon, this.text, this.active = false});

  final IconData? icon;
  final String? text;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = active ? scheme.primary : scheme.onSurface;
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active
            ? scheme.primary.withValues(alpha: 0.14)
            : scheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(Corners.badge),
      ),
      child: icon != null
          ? Icon(icon, size: 20, color: color)
          : Text(
              text!.characters.first.toUpperCase(),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: color),
            ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: Insets.xs),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (action case final action?)
            TextButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    ),
  );
}

/// A labelled amount. Must sit in a [Row].
class MoneyStat extends StatelessWidget {
  const MoneyStat(
    this.label,
    this.minor,
    this.icon, {
    super.key,
    this.valueKey,
  });

  final String label;
  final int minor;
  final IconData icon;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Expanded(
      child: PaddedCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Insets.xs,
          children: [
            Row(
              spacing: 6,
              children: [
                Icon(icon, size: 16, color: muted),
                Text(
                  label.tr,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
            FittedBox(
              child: MoneyText(
                minor,
                valueKey: valueKey,
                style: theme.textTheme.titleLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The dark card with the most important amount of a page.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.label,
    required this.minor,
    required this.valueKey,
    this.footer,
    this.extraLabel,
    this.extraMinor = 0,
    this.extraNote,
    this.onTap,
  });

  final String label;
  final int minor;
  final Key valueKey;
  final String? footer;

  /// A second amount below the first; hidden without a label.
  final String? extraLabel;
  final int extraMinor;
  final String? extraNote;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimaryContainer;
    final soft = ink.withValues(alpha: 0.72);
    final small = theme.textTheme.bodySmall?.copyWith(color: soft);
    final base = theme.colorScheme.primaryContainer;
    // The accent is pale in the dark theme, and white text must stay readable.
    final lift = theme.brightness == Brightness.light ? 0.42 : 0.24;
    return Material(
      color: Colors.transparent,
      // The dark card has the edge of dark glass in both themes.
      shape: GlassBorder(28, isLight: false),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            // Coloured glass: the page shines through a little.
            colors: [
              Color.lerp(
                base,
                theme.colorScheme.primary,
                lift,
              )!.withValues(alpha: 0.8),
              base.withValues(alpha: 0.86),
            ],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Insets.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(color: soft),
                ),
                const SizedBox(height: Insets.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: MoneyText(
                    minor,
                    valueKey: valueKey,
                    style: theme.textTheme.displaySmall?.copyWith(color: ink),
                  ),
                ),
                if (footer case final footer?) ...[
                  const SizedBox(height: Insets.xs),
                  Text(footer, style: small),
                ],
                if (extraLabel case final extraLabel?) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Insets.md),
                    child: Divider(color: ink.withValues(alpha: 0.16)),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              extraLabel,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: ink,
                              ),
                            ),
                            if (extraNote case final note?)
                              Text(note, style: small),
                          ],
                        ),
                      ),
                      MoneyText(
                        extraMinor,
                        valueKey: const Key('total-expense'),
                        style: theme.textTheme.titleLarge?.copyWith(color: ink),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
