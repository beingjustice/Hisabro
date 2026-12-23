import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/select_field.dart';
import '../../backup/backup_provider.dart';
import '../../backup/presentation/backup_tile.dart';
import '../../backup/presentation/delete_data.dart';
import '../../alarms/presentation/alarm_sheet.dart';
import '../../lock/lock_sheet.dart';
import '../../update/update_provider.dart';
import '../../update/update_sheet.dart';
import '../../../core/l10n/l10n.dart';

const _themeOptions = [
  (ThemeMode.system, 'System', LucideIcons.sunMoon),
  (ThemeMode.light, 'Light', LucideIcons.sun),
  (ThemeMode.dark, 'Dark', LucideIcons.moon),
];

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final (_, label, icon) = _themeOptions.firstWhere((o) => o.$1 == mode);
    final languages = [
      SelectOption<String?>(null, 'System'.tr),
      const SelectOption<String?>('en', 'English'),
      const SelectOption<String?>('bn', 'বাংলা'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text('Settings'.tr)),
      body: ListView(
        padding: const EdgeInsets.all(Insets.md),
        children: [
          const CardGroup(children: [BackupTile()]),
          const SizedBox(height: Insets.md),
          CardGroup(
            children: [
              ListTile(
                leading: const Icon(LucideIcons.wallet),
                title: Text('Accounts'.tr),
                subtitle: Text('Cash, bank, mobile wallet and card'.tr),
                trailing: const Icon(LucideIcons.chevronRight),
                onTap: () => context.push('/accounts'),
              ),
              ListTile(
                leading: Icon(icon),
                title: Text('Appearance'.tr),
                subtitle: Text(label.tr),
                trailing: const Icon(LucideIcons.chevronRight),
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  useRootNavigator: true,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => const _ThemeSheet(),
                ),
              ),
              ListTile(
                leading: const Icon(LucideIcons.languages),
                title: Text('Language'.tr),
                subtitle: Text(
                  languages
                      .firstWhere((o) => o.value == ref.watch(languageProvider))
                      .label,
                ),
                trailing: const Icon(LucideIcons.chevronRight),
                onTap: () async {
                  final picked = await pickOption<String?>(
                    context,
                    title: 'Language'.tr,
                    options: languages,
                    value: ref.read(languageProvider),
                  );
                  if (picked != null) {
                    await ref.read(languageProvider.notifier).set(picked.value);
                  }
                },
              ),
              const AlarmTile(),
              const AppLockTile(),
              ListTile(
                leading: const Icon(LucideIcons.shieldCheck),
                title: Text('Privacy policy'.tr),
                trailing: const Icon(LucideIcons.chevronRight),
                onTap: () => context.push('/privacy'),
              ),
              if (ref.watch(updaterProvider) != null) const VersionTile(),
            ],
          ),
          if (ref.watch(backupServiceProvider) != null) ...[
            const SizedBox(height: Insets.md),
            const CardGroup(children: [DeleteDataTile()]),
          ],
        ],
      ),
    );
  }
}

class _ThemeSheet extends ConsumerWidget {
  const _ThemeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final current = ref.watch(themeModeProvider);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.md,
              0,
              Insets.md,
              Insets.sm,
            ),
            child: Text('Choose theme'.tr, style: theme.textTheme.titleLarge),
          ),
          for (final (mode, label, icon) in _themeOptions)
            ListTile(
              leading: Icon(icon),
              title: Text(label.tr),
              subtitle: mode == ThemeMode.system
                  ? Text('Follows your phone'.tr)
                  : null,
              selected: mode == current,
              trailing: mode == current ? const Icon(LucideIcons.check) : null,
              onTap: () {
                ref.read(themeModeProvider.notifier).set(mode);
                Navigator.pop(context);
              },
            ),
          const SizedBox(height: Insets.sm),
        ],
      ),
    );
  }
}
