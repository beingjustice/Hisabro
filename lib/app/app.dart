import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/l10n.dart';
import '../core/theme/app_theme.dart';
import '../features/backup/backup_provider.dart';
import '../features/lock/lock_gate.dart';
import 'providers.dart';
import 'router.dart';

class HisabroApp extends ConsumerWidget {
  const HisabroApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(languageProvider);
    // Text is looked up while building, so const widgets must rebuild too.
    ref.listen(languageProvider, (_, _) {
      void rebuild(Element element) {
        element
          ..markNeedsBuild()
          ..visitChildren(rebuild);
      }

      context.visitChildElements(rebuild);
    });
    ref.watch(reminderSyncProvider);
    // Keeps the backup running without rebuilding the app.
    ref.listen(backupProvider, (_, _) {});
    return MaterialApp.router(
      title: 'Hisabro',
      debugShowCheckedModeBanner: false,
      locale: Locale(L10n.code),
      supportedLocales: const [Locale('en'), Locale('bn')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
      builder: (_, child) => LockGate(child: child!),
    );
  }
}
