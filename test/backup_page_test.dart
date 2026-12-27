import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/app/app.dart';
import 'package:hisabro/app/providers.dart';
import 'package:hisabro/core/database/app_database.dart';
import 'package:hisabro/features/backup/backup_provider.dart';
import 'package:hisabro/features/backup/data/backup_service.dart';
import 'package:hisabro/features/backup/data/google_drive.dart';
import 'package:hisabro/features/backup/domain/cloud.dart';
import 'package:http/http.dart' show StreamedResponse;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAccount implements CloudAccount {
  String? email = 'me@example.com';
  int signOuts = 0;

  @override
  Future<String?> signIn() async => email;
  @override
  Future<void> signOut() async => signOuts++;
  @override
  CloudStore storeFor(String email) => _NoStore();
}

class _FakeService extends BackupService {
  _FakeService(AppDatabase db, SharedPreferences preferences)
    : super(
        db: db,
        preferences: preferences,
        temporary: Directory(''),
        receipts: Directory(''),
        sounds: Directory(''),
      );

  int syncs = 0;
  int cloudDeletes = 0;
  BackupProblem? problem;
  Completer<void>? wait;

  @override
  Future<bool> sync(CloudStore store) async {
    syncs++;
    await wait?.future;
    if (problem case final p?) throw p;
    return false;
  }

  @override
  Future<void> deleteCloud(CloudStore store) async {
    if (problem case final p?) throw p;
    cloudDeletes++;
  }

  @override
  Future<void> deleteFiles() async {}
}

class _NoStore extends Fake implements CloudStore {}

void main() {
  testWidgets('signs in, backs up after a change, and signs out', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final account = _FakeAccount()..email = null;
    final service = _FakeService(db, preferences);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          databaseProvider.overrideWithValue(db),
          cloudAccountProvider.overrideWithValue(account),
          backupServiceProvider.overrideWithValue(service),
        ],
        child: const HisabroApp(),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await tap('Settings');
    await tap('Sign in with Google');
    expect(find.text('Sign-in was cancelled.'), findsOneWidget);
    expect(service.syncs, 0);

    // Also the first time nothing spins: the text says what is going on.
    account.email = 'me@example.com';
    service.wait = Completer();
    await tap('Sign in with Google');
    expect(find.text('me@example.com'), findsOneWidget);
    expect(find.text('Getting your data…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    service.wait!.complete();
    service.wait = null;
    await tester.pumpAndSettle();
    expect(find.textContaining('Backed up'), findsOneWidget);
    expect(service.syncs, 1);

    // A change is backed up by itself a little later.
    Future<void> earn() => tester.runAsync(
      () => db.customUpdate(
        'UPDATE accounts SET opening_balance_minor = opening_balance_minor + 5',
        updates: {db.accounts},
      ),
    );
    await earn();
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(service.syncs, 2);

    // Later backups are silent, also while busy or briefly offline.
    service.wait = Completer();
    service.problem = BackupProblem.offline;
    await earn();
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(service.syncs, 3);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.textContaining('Backed up'), findsOneWidget);
    service.wait!.complete();
    service.wait = null;
    await tester.pumpAndSettle();
    expect(find.textContaining('Backed up'), findsOneWidget);

    // Data is only removed from the phone after a finished backup.
    service.problem = BackupProblem.offline;
    await tap('me@example.com');
    await tap('Sign out and remove data');
    await tap('Delete');
    expect(find.textContaining('Nothing was removed'), findsOneWidget);
    expect((await db.select(db.accounts).get()).single.openingBalanceMinor, 10);

    service.problem = null;
    await tap('Sign out and remove data');
    await tap('Delete');
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect((await db.select(db.accounts).get()).single.openingBalanceMinor, 0);
    expect(account.signOuts, 1);
    expect(preferences.getKeys(), isNot(contains('backup_owner')));

    // Someone else's data is not mixed in without asking.
    await tap('Sign in with Google');
    await earn();
    await tester.pumpAndSettle();
    await tap('me@example.com');
    await tap('Sign out');
    account.email = 'other@example.com';
    await tap('Sign in with Google');
    expect(find.textContaining('is from me@example.com'), findsOneWidget);
    await tap('Cancel');
    expect(find.text('Sign in with Google'), findsOneWidget);

    // Everything goes, but the phone only after the cloud.
    account.email = 'me@example.com';
    await tap('Sign in with Google');
    await preferences.setString(
      'alarms',
      '[{"id":1,"minute":540,"days":[1],"label":"","ring":1,"snooze":0,'
          '"deleteAfter":false,"on":true}]',
    );
    ProviderScope.containerOf(tester.element(find.byType(HisabroApp)))
        .invalidate(alarmsProvider);
    service.problem = BackupProblem.offline;
    await Scrollable.ensureVisible(
      tester.element(find.text('Delete all my data')),
      alignment: 0.5,
    );
    await tap('Delete all my data');
    await tap('Delete everything');
    await tap('Delete');
    expect(find.textContaining('still on this phone'), findsOneWidget);
    expect(
      (await db.select(db.accounts).get()).single.openingBalanceMinor,
      greaterThan(0),
    );
    service.problem = null;
    await tap('Delete everything');
    await tap('Delete');
    expect(service.cloudDeletes, 1);
    expect((await db.select(db.accounts).get()).single.openingBalanceMinor, 0);
    expect(preferences.getString('alarms'), '[]');
    expect(preferences.getKeys(), isNot(contains('backup_email')));
    expect(find.text('Sign in with Google'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  });

  testWidgets('a Google answer that never ends counts as no internet', (
    tester,
  ) async {
    final never = StreamController<List<int>>();
    addTearDown(never.close);
    for (final isTokenStuck in [true, false]) {
      final drive = DriveStore(
        MockClient.streaming(
          (_, _) async => StreamedResponse(never.stream, 200),
        ),
        token: () =>
            isTokenStuck ? Completer<String?>().future : Future.value('t'),
        forget: (_) async {},
      );
      Object? error;
      drive.list().then(
        (_) {},
        onError: (Object e) {
          error = e;
        },
      );
      await tester.pump(const Duration(minutes: 1));
      expect(error, isNull);
      await tester.pump(const Duration(minutes: 2));
      expect(error, BackupProblem.offline);
    }
  });
}
