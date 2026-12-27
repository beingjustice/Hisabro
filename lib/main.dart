import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/notifications/reminders.dart';
import 'core/widgets/clear_glass.dart';
import 'core/widgets/glass.dart';
import 'features/alarms/data/alarm_sounds.dart';
import 'features/backup/backup_provider.dart';
import 'features/backup/data/backup_service.dart';
import 'features/backup/data/google_config.dart';
import 'features/backup/data/google_drive.dart';
import 'features/receipts/receipt_store.dart';
import 'features/update/update_provider.dart';
import 'features/update/updater.dart';

/// False on phones with little memory, where blur would make scrolling jerky.
Future<bool> _canBlur() async {
  try {
    const screen = MethodChannel('hisabro/screen');
    return await screen.invokeMethod<bool>('canBlur') ?? true;
  } on MissingPluginException {
    return true;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Together, because the first screen waits for all of them.
  final (preferences, folder, support, temporary, canBlur, _) = await (
    SharedPreferences.getInstance(),
    getApplicationDocumentsDirectory(),
    getApplicationSupportDirectory(),
    getTemporaryDirectory(),
    _canBlur(),
    ClearGlass.load(),
  ).wait;
  Glass.blurs = canBlur;
  runApp(
    ProviderScope(
      overrides: [
        preferencesProvider.overrideWithValue(preferences),
        receiptStoreProvider.overrideWithValue(ReceiptStore(folder)),
        alarmSoundsProvider.overrideWithValue(PhoneAlarmSounds()),
        if (googleServerClientId.isNotEmpty)
          cloudAccountProvider.overrideWithValue(GoogleAccount()),
        backupServiceProvider.overrideWith(
          (ref) => BackupService(
            db: ref.watch(databaseProvider),
            preferences: preferences,
            temporary: temporary,
            receipts: Directory(p.join(folder.path, 'receipts')),
            // Where AlarmSounds.kt keeps the user's own ringtones.
            sounds: Directory(p.join(support.path, 'alarm_sounds')),
          ),
        ),
        // A version made on this computer has another key, so it cannot update.
        if (kReleaseMode && Platform.isAndroid)
          updaterProvider.overrideWithValue(
            GitHubUpdater(
              http.Client(),
              Directory(p.join(temporary.path, 'update')),
            ),
          ),
        reminderSchedulerProvider.overrideWithValue(LocalReminderScheduler()),
      ],
      child: const HisabroApp(),
    ),
  );
}
