import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/app/app.dart';
import 'package:hisabro/app/providers.dart';
import 'package:hisabro/core/database/app_database.dart';
import 'package:hisabro/core/theme/app_theme.dart';
import 'package:hisabro/features/lock/app_lock.dart';
import 'package:hisabro/features/lock/lock_gate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuth implements Authenticator {
  bool available = true;
  bool succeeds = true;
  bool enrolled = true;
  Set<Biometric> has = {Biometric.fingerprint};
  final asked = <bool>[];

  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<Set<Biometric>> sensors() async => has;
  @override
  Future<Verdict> authenticate({
    required String reason,
    bool biometricOnly = false,
  }) async {
    asked.add(biometricOnly);
    if (biometricOnly && !enrolled) return Verdict.notSetUp;
    return succeeds ? Verdict.yes : Verdict.no;
  }
}

void main() {
  Future<void> withApp(
    WidgetTester tester,
    _FakeAuth auth, {
    required bool enabled,
    required Future<void> Function(SharedPreferences) body,
  }) async {
    addTearDown(() => LockGate.grace = const Duration(seconds: 30));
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

  Future<void> enter(WidgetTester tester, String pin) async {
    for (final digit in pin.split('')) {
      await tester.tap(find.byKey(Key('pin-$digit')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('App lock'));
    await tester.pumpAndSettle();
  }

  bool isOn(WidgetTester tester, String key) =>
      tester.widget<SwitchListTile>(find.byKey(Key(key))).value;

  Future<void> away(WidgetTester tester) async {
    // The gate reads the real clock, so its grace period is set to nothing.
    LockGate.grace = Duration.zero;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('fingerprint is turned on and off after a check', (tester) async {
    final auth = _FakeAuth()..enrolled = false;
    await withApp(
      tester,
      auth,
      enabled: false,
      body: (preferences) async {
        await openSheet(tester);
        Future<void> tap(String key) async {
          await tester.tap(find.byKey(Key(key)));
          await tester.pumpAndSettle();
        }

        await tap('lock-fingerprint');
        expect(find.textContaining('First add a fingerprint'), findsOneWidget);
        auth
          ..enrolled = true
          ..succeeds = false;
        await tap('lock-fingerprint');
        expect(isOn(tester, 'lock-fingerprint'), isFalse);
        auth.succeeds = true;
        await tap('lock-fingerprint');
        expect(isOn(tester, 'lock-fingerprint'), isTrue);
        expect(auth.asked, everyElement(isTrue));

        // This phone has no face unlock for apps.
        await tap('lock-face');
        expect(isOn(tester, 'lock-face'), isFalse);

        auth.succeeds = false;
        await tap('lock-fingerprint');
        expect(isOn(tester, 'lock-fingerprint'), isTrue);
        auth.succeeds = true;
        await tap('lock-fingerprint');
        expect(isOn(tester, 'lock-fingerprint'), isFalse);
      },
    );
  });

  testWidgets('a PIN locks the app and only the right one opens it', (
    tester,
  ) async {
    final auth = _FakeAuth();
    await withApp(
      tester,
      auth,
      enabled: false,
      body: (preferences) async {
        await openSheet(tester);
        await tester.tap(find.byKey(const Key('lock-pin')));
        await tester.pumpAndSettle();
        await enter(tester, '1234');
        await enter(tester, '1235');
        expect(find.textContaining('not the same'), findsOneWidget);
        await enter(tester, '1234');
        await enter(tester, '1234');
        expect(isOn(tester, 'lock-pin'), isTrue);
        expect(preferences.getString('lock_pin'), isNot(contains('1234')));

        await away(tester);
        expect(find.text('Enter your PIN'), findsOneWidget);
        // Without fingerprint or face the phone's window does not come up.
        expect(auth.asked, isEmpty);
        await enter(tester, '9999');
        expect(find.text('Wrong PIN. Try again.'), findsOneWidget);
        await enter(tester, '1234');
        expect(find.text('Enter your PIN'), findsNothing);

        // After five wrong ones even the right one has to wait.
        await away(tester);
        for (var i = 0; i < 5; i++) {
          await enter(tester, '9999');
        }
        await enter(tester, '1234');
        expect(find.textContaining('Too many wrong tries'), findsOneWidget);
        expect(find.text('Enter your PIN'), findsOneWidget);

        // The phone's own lock removes a forgotten PIN.
        auth.succeeds = false;
        await tester.tap(find.text('Forgot PIN?'));
        await tester.pumpAndSettle();
        expect(find.text('Enter your PIN'), findsOneWidget);
        auth.succeeds = true;
        await tester.tap(find.text('Forgot PIN?'));
        await tester.pumpAndSettle();
        expect(find.text('Enter your PIN'), findsNothing);
        expect(preferences.getString('lock_pin'), isNull);
      },
    );
  });

  testWidgets('turning the PIN off needs the PIN', (tester) async {
    await withApp(
      tester,
      _FakeAuth()..has = {},
      enabled: false,
      body: (preferences) async {
        await openSheet(tester);
        final pin = find.byKey(const Key('lock-pin'));
        await tester.tap(pin);
        await tester.pumpAndSettle();
        await enter(tester, '1234');
        await enter(tester, '1234');

        await tester.tap(find.text('Change PIN'));
        await tester.pumpAndSettle();
        await enter(tester, '1234');
        await enter(tester, '5678');
        await enter(tester, '5678');

        await tester.tap(pin);
        await tester.pumpAndSettle();
        await enter(tester, '1234');
        expect(find.text('Wrong PIN. Try again.'), findsOneWidget);
        await enter(tester, '5678');
        expect(isOn(tester, 'lock-pin'), isFalse);
        expect(preferences.getString('lock_pin'), isNull);
      },
    );
  });

  testWidgets('a space gets another name, picture and colour', (tester) async {
    await withApp(
      tester,
      _FakeAuth(),
      enabled: false,
      body: (_) async {
        Future<void> tap(Finder finder) async {
          await Scrollable.ensureVisible(
            tester.element(finder),
            alignment: 0.5,
          );
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        await tap(find.text('Spaces'));
        await tap(find.text('Personal'));
        await tap(find.text('Personal'));
        await tester.enterText(find.byKey(const Key('space-name')), 'Amar');
        await tap(find.byKey(const Key('avatar-heart')));
        await tap(find.byKey(const Key('color-rose')));
        await tap(find.text('Save space'));
        expect(find.text('Edit space'), findsNothing);
        expect(find.text('Amar'), findsOneWidget);
        final icon = tester.widget<Icon>(find.byIcon(LucideIcons.heart));
        expect(icon.color, Accent.rose.light);
        final button = find.text("Today's bazar");
        expect(
          Theme.of(tester.element(button)).colorScheme.primary,
          Accent.rose.light,
        );
      },
    );
  });

  test('every space colour can be read', () {
    double contrast(Color a, Color b) {
      final [x, y] = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (y + 0.05) / (x + 0.05);
    }

    for (final accent in Accent.values) {
      for (final brightness in Brightness.values) {
        final s = AppTheme.tinted(accent, brightness).colorScheme;
        for (final (front, back) in [
          (s.onPrimary, s.primary),
          (s.primary, s.secondaryContainer),
          (s.primary, s.surfaceContainer),
          (s.onPrimaryContainer, s.primaryContainer),
        ]) {
          expect(contrast(front, back), greaterThan(4.5), reason: '$accent');
        }
      }
    }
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
        await Scrollable.ensureVisible(
          tester.element(find.text('Report')),
          alignment: 0.5,
        );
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
