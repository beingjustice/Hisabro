import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/app/app.dart';
import 'package:hisabro/app/providers.dart';
import 'package:hisabro/core/database/app_database.dart';
import 'package:hisabro/features/lock/app_lock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuth implements Authenticator {
  bool available = true;
  bool succeeds = true;

  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<bool> authenticate() async => succeeds;
}

void main() {
  Future<void> withApp(
    WidgetTester tester,
    _FakeAuth auth, {
    required bool enabled,
    required Future<void> Function(SharedPreferences) body,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'app_lock': enabled});
    final preferences = await SharedPreferences.getInstance();
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          databaseProvider.overrideWithValue(db),
          authenticatorProvider.overrideWithValue(auth),
        ],
        child: const HisabroApp(),
      ),
    );
    await tester.pumpAndSettle();
    await body(preferences);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  final locked = find.text('Hisabro is locked');

  testWidgets('stays locked until verified', (tester) async {
    final auth = _FakeAuth()..succeeds = false;
    await withApp(
      tester,
      auth,
      enabled: true,
      body: (_) async {
        expect(locked, findsOneWidget);
        await tester.tap(find.text('Unlock'));
        await tester.pumpAndSettle();
        expect(locked, findsOneWidget);
        auth.succeeds = true;
        await tester.tap(find.text('Unlock'));
        await tester.pumpAndSettle();
        expect(locked, findsNothing);

        // Covered while in the background, open again after a short absence.
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pump();
        expect(locked, findsOneWidget);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        expect(locked, findsNothing);
      },
    );
  });

  testWidgets('opens when the phone has no screen lock left', (tester) async {
    await withApp(
      tester,
      _FakeAuth()..available = false,
      enabled: true,
      body: (_) async => expect(locked, findsNothing),
    );
  });

  testWidgets('turning the lock on needs verification', (tester) async {
    final auth = _FakeAuth()..succeeds = false;
    await withApp(
      tester,
      auth,
      enabled: false,
      body: (preferences) async {
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('App lock'));
        await tester.pumpAndSettle();
        expect(preferences.getBool('app_lock'), isFalse);
        auth.succeeds = true;
        await tester.tap(find.text('App lock'));
        await tester.pumpAndSettle();
        expect(preferences.getBool('app_lock'), isTrue);
      },
    );
  });

  testWidgets('report shows an expense in its month', (tester) async {
    await withApp(
      tester,
      _FakeAuth(),
      enabled: false,
      body: (_) async {
        await tester.tap(find.text('Spaces'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Personal'));
        await tester.pumpAndSettle();
        for (final (amount, category) in [
          ('1000', 'Salary'),
          ('250', 'Food'),
        ]) {
          await tester.tap(find.text('Add entry'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byKey(const Key('amount')), amount);
          await tester.tap(find.text(category));
          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();
        }
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Report'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Report'));
        await tester.pumpAndSettle();
        String spent() =>
            tester.widget<Text>(find.byKey(const Key('report-Spent'))).data!;
        expect(spent(), '৳250');
        expect(find.text('৳250 · 100%'), findsOneWidget);
        for (var i = 0; i < 7; i++) {
          await tester.tap(find.byTooltip('Previous month'));
          await tester.pumpAndSettle();
        }
        expect(spent(), '৳0');
        expect(find.text('Nothing spent this month.'), findsOneWidget);
      },
    );
  });
}
