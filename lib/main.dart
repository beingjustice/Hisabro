import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/notifications/reminders.dart';
import 'features/alarms/data/alarm_sounds.dart';
import 'features/backup/backup_provider.dart';
import 'features/backup/data/backup_service.dart';
import 'features/backup/data/google_config.dart';
import 'features/backup/data/google_drive.dart';
import 'features/receipts/receipt_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final folder = await getApplicationDocumentsDirectory();
  final support = await getApplicationSupportDirectory();
  final temporary = await getTemporaryDirectory();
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
        reminderSchedulerProvider.overrideWithValue(LocalReminderScheduler()),
      ],
      child: const HisabroApp(),
    ),
  );
}
