import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../l10n/l10n.dart';
import 'motion.dart';

/// Shows loading, error and data states the same way on every screen.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: motion(context, 160),
    layoutBuilder: (current, previous) =>
        Stack(fit: StackFit.passthrough, children: [...previous, ?current]),
    child: value.when(
      data: (data) =>
          KeyedSubtree(key: const ValueKey('data'), child: builder(data)),
      // Data usually comes within a few frames, and a spinner would only flash.
      loading: () => const Center(
        key: ValueKey('loading'),
        child: FadeIn(delay: 300, child: CircularProgressIndicator()),
      ),
      error: (_, _) => EmptyState(
        key: const ValueKey('error'),
        icon: LucideIcons.circleAlert,
        title: 'Could not load your data'.tr,
        action: TextButton(onPressed: onRetry, child: Text('Try again'.tr)),
      ),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Insets.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 32, color: muted),
            const SizedBox(height: Insets.md),
            Text(title, style: theme.textTheme.titleMedium),
            if (message case final message?) ...[
              const SizedBox(height: Insets.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
            ],
            ?action,
          ],
        ),
      ),
    );
  }
}
