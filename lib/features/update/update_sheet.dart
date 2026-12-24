import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/sheets.dart';
import 'update_provider.dart';

/// Offers a new version once each time the app starts.
class UpdatePrompt extends ConsumerWidget {
  const UpdatePrompt({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(updateProvider.select((s) => s.available?.code), (_, code) {
      if (code != null) showAppSheet<void>(context, const UpdateSheet());
    });
    return child;
  }
}

class UpdateSheet extends ConsumerWidget {
  const UpdateSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(updateProvider);
    final update = state.available;
    if (update == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final progress = state.progress;
    return SheetForm(
      title: 'New version available'.tr,
      children: [
        Text(
          'Version {version}, {size} MB. Your data stays as it is.'.trArgs({
            'version': update.name.localDigits,
            'size': '${(update.downloadSize / 1e6).ceil()}'.localDigits,
          }),
          style: theme.textTheme.bodyLarge,
        ),
        if (progress != null)
          LinearProgressIndicator(value: progress == 0 ? null : progress),
        if (state.isInstalling)
          Text(
            'Hisabro closes by itself to update. Open it again after a few '
                    'seconds.'
                .tr,
          ),
        if (state.failed)
          Text(
            'Could not update. Check your internet and try again.'.tr,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        FilledButton(
          onPressed: progress == null
              ? () => ref.read(updateProvider.notifier).install()
              : null,
          child: Text(progress == null ? 'Update'.tr : 'Downloading…'.tr),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Later'.tr),
        ),
      ],
    );
  }
}

/// The installed version, and the way to a new one. Empty until it is known.
class VersionTile extends ConsumerWidget {
  const VersionTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(updateProvider);
    final update = state.available;
    return ListTile(
      leading: Icon(
        update == null ? LucideIcons.info : LucideIcons.circleArrowUp,
        color: update == null ? null : Theme.of(context).colorScheme.primary,
      ),
      title: Text('App version'.tr),
      subtitle: Text(
        update == null
            ? (state.installed ?? '').localDigits
            : 'Update to {version}'.trArgs({
                'version': update.name.localDigits,
              }),
      ),
      trailing: update == null ? null : const Icon(LucideIcons.chevronRight),
      onTap: update == null
          ? null
          : () => showAppSheet<void>(context, const UpdateSheet()),
    );
  }
}
