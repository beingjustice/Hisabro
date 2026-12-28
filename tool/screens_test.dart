// ignore_for_file: invalid_use_of_visible_for_testing_member
// ignore_for_file: invalid_use_of_protected_member
// Renders the main screens with sample data, for checking the design:
//   flutter test --enable-impeller tool/screens_test.dart \
//     --dart-define=OUT=<folder>
// The modes named "site" make the pictures of the website.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/app/app.dart';
import 'package:hisabro/app/providers.dart';
import 'package:hisabro/core/database/app_database.dart';
import 'package:hisabro/core/l10n/l10n.dart';
import 'package:hisabro/core/widgets/cards.dart';
import 'package:hisabro/core/widgets/clear_glass.dart';
import 'package:hisabro/core/widgets/top_bar.dart';
import 'package:hisabro/features/accounts/domain/account.dart';
import 'package:hisabro/features/alarms/domain/alarm.dart';
import 'package:hisabro/features/backup/backup_provider.dart';
import 'package:hisabro/features/backup/data/backup_service.dart';
import 'package:hisabro/features/bills/domain/bill.dart';
import 'package:hisabro/features/debts/domain/debt.dart';
import 'package:hisabro/features/lock/app_lock.dart';
import 'package:hisabro/features/lock/lock_gate.dart';
import 'package:hisabro/features/shopping/data/bazar_bill.dart';
import 'package:hisabro/features/shopping/domain/shopping.dart';
import 'package:hisabro/features/transactions/domain/transaction_entry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _out = String.fromEnvironment('OUT');
const _keyboard = 300.0;

class _Phone implements Authenticator {
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<Set<Biometric>> sensors() async => {Biometric.fingerprint};
  @override
  Future<Verdict> authenticate({
    required String reason,
    bool biometricOnly = false,
  }) async => Verdict.yes;
}

void main() {
  LockGate.grace = Duration.zero;
  for (final mode in [
    'light',
    'dark',
    'bn-light',
    'bn-dark',
    'site-light',
    'bn-site-light',
  ]) {
    final isSite = mode.contains('site');
    testWidgets(mode, (tester) async {
      await tester.runAsync(_loadFonts);
      await tester.runAsync(ClearGlass.load);
      tester.view.physicalSize = const Size(720, 1600);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'theme_mode': mode.split('-').last,
        'language': mode.startsWith('bn') ? 'bn' : 'en',
        if (mode.endsWith('dark')) ...{
          'backup_email': 'someone@gmail.com',
          'backup_last': DateTime.now().millisecondsSinceEpoch,
        },
      });
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        'alarms',
        jsonEncode([
          for (final a in [
            const Alarm(id: 1, minute: 480, days: {6, 7, 1}, isOn: false),
            Alarm(
              id: 2,
              minute: 21 * 60,
              days: everyDay,
              label: mode.startsWith('bn') ? 'আজকের খরচ লিখুন' : 'Expenses',
            ),
            const Alarm(
              id: 3,
              minute: 23 * 60 + 58,
              label: 'Rent',
            ).turned(true, DateTime.now()),
          ])
            a.toJson(),
        ]),
      );
      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      final container = ProviderContainer(
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          databaseProvider.overrideWithValue(db),
          authenticatorProvider.overrideWithValue(_Phone()),
          backupServiceProvider.overrideWithValue(
            BackupService(
              db: db,
              preferences: preferences,
              temporary: Directory.systemTemp,
              receipts: Directory(''),
              sounds: Directory(''),
            ),
          ),
        ],
      );
      await _drive(
        tester,
        _seed(
          container,
          names: isSite && mode.startsWith('bn') ? _banglaNames : const {},
          withBasha: !isSite,
        ),
      );
      final boundary = GlobalKey();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(key: boundary, child: const HisabroApp()),
        ),
      );
      await tester.pumpAndSettle();

      var index = 0;
      Future<void> shot(String name) async {
        await tester.runAsync(() async {
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await render.toImage(
            // The glass is drawn for the pixels of the phone.
            pixelRatio: tester.view.devicePixelRatio,
          );
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          final number = '${++index}'.padLeft(2, '0');
          await File('$_out/$mode-$number-$name.png')
              .writeAsBytes(data!.buffer.asUint8List());
          if (!isSite) return;
          // Where the cards are, for the website to lift them off the screen.
          final cards = [
            for (final e
                in find
                    .byWidgetPredicate(
                      (w) => w is Card || w is BalanceCard || w is ListTile,
                    )
                    .evaluate())
              if (tester.getRect(find.byElementPredicate((x) => x == e))
                  case final rect when rect.top < 800)
                {
                  'type': '${e.widget.runtimeType}',
                  'box': [
                    rect.left.round(),
                    rect.top.round(),
                    rect.width.round(),
                    rect.height.round(),
                  ],
                },
          ];
          await File('$_out/$mode-$number-$name.json')
              .writeAsString(jsonEncode(cards));
        });
      }

      Future<void> tap(Finder finder) async {
        await Scrollable.ensureVisible(
          tester.element(finder.first),
          alignment: 0.5,
        );
        await tester.pumpAndSettle();
        await tester.tap(finder.first);
        await tester.pumpAndSettle();
      }

      Future<void> keyboard(bool open) async {
        tester.view.viewInsets = open
            ? const FakeViewPadding(bottom: _keyboard * 3)
            : FakeViewPadding.zero;
        await tester.pumpAndSettle();
      }

      Future<void> back() async {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }

      Future<void> scroll(double by) async {
        await tester.drag(find.byType(Scrollable).first, Offset(0, -by));
        await tester.pumpAndSettle();
      }

      Future<void> close() async {
        await tester.pumpWidget(const SizedBox());
        container.dispose();
        await tester.pump(const Duration(seconds: 1));
        await _drive(tester, db.close());
      }

      if (isSite) {
        Future<void> enter(TransactionType type, int amount) =>
            _drive(tester, _enterInBasha(container, type, amount));
        await enter(TransactionType.income, 200000);
        await tester.pumpAndSettle();
        await shot('home');
        final basha = mode.startsWith('bn') ? 'বাসা' : 'Basha';
        await tap(_text('Spaces'));
        await tap(_text(basha));
        await shot('given');
        await tap(_text("Today's bazar"));
        await _drive(tester, _buy(container, inBangla: mode.startsWith('bn')));
        await tester.pumpAndSettle();
        await shot('bazar');
        await back();
        await shot('left');
        await enter(TransactionType.returned, 50000);
        await tester.pumpAndSettle();
        await shot('returned');
        await back();
        await tap(_text('Personal'));
        await shot('personal');
        await back();
        await tap(_text('Home'));
        await tap(_text('Report'));
        await shot('report');
        await back();
        for (final page in ['Budgets', 'Lending', 'Bills', 'Savings']) {
          await tap(_text(page));
          await shot(page.toLowerCase());
          await back();
        }
        await tap(_text('Settings'));
        await tap(_text('Alarm'));
        await shot('alarms');
        await back();
        return close();
      }

      await shot('home');
      await tap(_text('Settings'));
      await shot('settings');
      if (mode.endsWith('dark')) {
        await tap(find.text('someone@gmail.com'));
        await shot('settings-backup');
        await back();
      }
      await tap(_text('Appearance'));
      await shot('theme');
      await back();
      await tap(_text('Language'));
      await shot('language');
      await back();
      await tap(_text('App lock'));
      await shot('lock');
      await tap(_text('PIN'));
      await shot('lock-pin');
      for (var i = 0; i < 8; i++) {
        await tap(find.byKey(const Key('pin-1')));
      }
      await shot('lock-on');
      await back();
      await scroll(600);
      await shot('settings-end');
      if (mode.endsWith('dark')) {
        await tap(_text('Delete all my data'));
        await shot('settings-delete');
        await back();
      }
      await tap(_text('Privacy policy'));
      await shot('privacy');
      await scroll(5000);
      await shot('privacy-end');
      await back();
      await tap(_text('Alarm'));
      await shot('alarms');
      await tester.longPress(find.byType(Switch).last);
      await tester.pumpAndSettle();
      await shot('alarms-select');
      await tap(_text('Cancel'));
      await tap(_text('Add alarm'));
      await shot('alarm-form');
      await tap(_text('Pick days'));
      await shot('alarm-days');
      await tap(_text('Once'));
      await shot('alarm-once');
      await tap(_text('Sound'));
      await shot('alarm-sound');
      await back();
      await tap(find.byKey(const Key('alarm-time')));
      await shot('alarm-time');
      await back();
      await back();
      await back();
      await tap(_text('Accounts'));
      await shot('accounts');
      await tap(find.byTooltip('Add account'.tr));
      await keyboard(true);
      await shot('account-form');
      await tap(_text('Bank').last);
      await keyboard(false);
      await shot('account-type');
      await back();
      if (_text('Save account').evaluate().isNotEmpty) await back();

      await tap(_text('Cash').first);
      await shot('account-edit');
      await back();
      await back();

      await tap(_text('Spaces'));
      await shot('spaces');
      await tap(_text('Personal'));
      await shot('personal');
      await tap(_text('Add entry'));
      await shot('entry');
      await scroll(400);
      await shot('entry-end');
      await back();
      await back();
      await tap(_text('Basha'));
      await shot('space');
      await scroll(300);
      await shot('space-scrolled');
      await tap(_text('New list'));
      await shot('list-new');
      await tap(_text('Date'));
      await shot('date');
      await back();
      await back();
      await tap(_text("Today's bazar"));
      await shot('list-choose');
      await tap(_text('Bazar').last);
      await shot('list');
      await tap(find.byType(MoreButton));
      await shot('more');
      await tap(_text('Delete list'));
      await shot('ask');
      await tap(_text('Cancel'));
      await tap(find.byTooltip('Print or share'.tr));
      await shot('print');
      await back();
      await tester.runAsync(() async {
        final shopping = container.read(shoppingRepositoryProvider);
        final space = (await shopping.watchSpaces(DateTime.now()).first)[1].id;
        final bazar = [
          for (final l in await shopping.listsOn(space, DateTime.now()))
            (l, await shopping.items(l.id)),
        ];
        for (final format in BillFormat.values) {
          await File('$_out/$mode-bazar.${format.name}')
              .writeAsBytes(await buildBazarBill(bazar, format));
        }
        await File('$_out/$mode-bill.png').writeAsBytes(
          await buildBazarBill(bazar.take(1).toList(), BillFormat.png),
        );
      });
      await tap(_text('Rice'));
      await keyboard(true);
      await shot('item');
      await keyboard(false);
      await tap(_text('kg').last);
      await shot('item-unit');
      await back();
      if (_text('Save item').evaluate().isNotEmpty) await back();
      await back();
      await back();

      await tap(_text('Home'));
      await tap(_text('Bills'));
      await tap(find.byTooltip('New bill'.tr));
      await shot('bill');
      await tap(_text('Every month').last);
      await shot('bill-repeat');
      await back();
      if (_text('Save bill').evaluate().isNotEmpty) await back();
      await back();

      await scroll(480);
      await shot('home-charts');
      await scroll(900);
      await shot('home-end');
      await scroll(-2000);
      for (final page in ['Budgets', 'Lending', 'Savings', 'Report']) {
        await tap(_text(page));
        await shot(page.toLowerCase());
        if (page == 'Lending') {
          await tap(_text('Rahim'));
          await shot('debt');
          await back();
        }
        await back();
      }
      await tap(_text('Activity'));
      await shot('activity');
      await tap(_text('Spaces'));
      await tap(_text('Basha'));
      await shot('space');
      await tap(_text('Basha'));
      await shot('space-edit');
      await tap(find.byKey(const Key('avatar-home')));
      await tap(find.byKey(const Key('color-violet')));
      await shot('space-edited');
      await tap(_text('Save space'));
      await shot('space-violet');
      await back();
      await shot('spaces-end');

      // Last, because it locks the app.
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
      await tap(find.byKey(const Key('pin-1')));
      await tap(find.byKey(const Key('pin-2')));
      await shot('locked');

      await close();
    });
  }
}

Finder _text(String english) => find.text(english.trName.tr);

/// Awaits database work, which needs the test's fake clock to keep moving.
Future<void> _drive(WidgetTester tester, Future<void> work) async {
  var done = false;
  Object? error;
  work.then(
    (_) => done = true,
    onError: (Object e) {
      error = e;
      done = true;
    },
  );
  for (var i = 0; i < 2000 && !done; i++) {
    await tester.pump(const Duration(milliseconds: 5));
    // Stream cancellation finishes in the real zone.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  }
  if (error != null || !done) fail('Database work failed: $error');
}

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      final bytes = await File(path).readAsBytes();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  const sdkFonts = 'C:/src/flutter/bin/cache/artifacts/material_fonts';
  await load('Roboto', [
    for (final w in ['Regular', 'Medium', 'Bold'])
      'assets/fonts/roboto/Roboto-$w.ttf',
  ]);
  await load('Anek', [
    for (final w in ['Regular', 'Bold']) 'assets/fonts/anek/AnekBangla-$w.ttf',
  ]);
  await load('Kalpurush', ['assets/fonts/kalpurush/Kalpurush.ttf']);
  await load('MaterialIcons', ['$sdkFonts/MaterialIcons-Regular.otf']);
  await load('packages/lucide_icons_flutter/Lucide', [
    const String.fromEnvironment('LUCIDE'),
  ]);
}

const _banglaNames = {
  'City Bank': 'সিটি ব্যাংক',
  'bKash': 'বিকাশ',
  'Rahim': 'রহিম',
  'Internet': 'ইন্টারনেট',
  'Rent': 'বাসা ভাড়া',
  'Eid shopping': 'ঈদের বাজার',
  'New laptop': 'নতুন ল্যাপটপ',
  'Basha': 'বাসা',
  'Office': 'অফিস',
};

Future<void> _seed(
  ProviderContainer container, {
  Map<String, String> names = const {},
  bool withBasha = true,
}) async {
  String own(String name) => names[name] ?? name;
  final accounts = container.read(accountRepositoryProvider);
  final transactions = container.read(transactionRepositoryProvider);
  final shopping = container.read(shoppingRepositoryProvider);
  await accounts.create(
    name: own('City Bank'),
    type: AccountType.bank,
    openingBalanceMinor: 4250000,
  );
  await accounts.create(
    name: own('bKash'),
    type: AccountType.mobileWallet,
    openingBalanceMinor: 385050,
  );
  final [cash, bank, wallet] = await accounts.watchAll().first;
  final categories = await transactions.watchCategories().first;
  final now = DateTime.now();
  for (final (name, amount, account) in [
    ('Salary', 3500000, bank),
    ('Transport', 12000, cash),
    ('Food', 45000, wallet),
    ('Groceries', 184050, cash),
  ]) {
    final category = categories.firstWhere((c) => c.name == name);
    await transactions.save(
      TransactionDraft(
        type: category.type,
        amountMinor: amount,
        accountId: account.id,
        categoryId: category.id,
        occurredAt: now,
      ),
    );
  }
  await container
      .read(budgetRepositoryProvider)
      .setLimit(categories.firstWhere((c) => c.name == 'Food').id, 500000);
  await container
      .read(debtRepositoryProvider)
      .create(
        person: own('Rahim'),
        direction: DebtDirection.lent,
        amountMinor: 200000,
        accountId: cash.id,
        occurredAt: now,
      );
  await container
      .read(billRepositoryProvider)
      .save(
        Bill(
          name: own('Internet'),
          amountMinor: 100000,
          repeat: BillRepeat.monthly,
          dueAt: DateTime(now.year, now.month, now.day + 3),
          remind: true,
        ),
      );
  await shopping.createSpace(own('Basha'));
  await shopping.createSpace(own('Office'));
  if (!withBasha) {
    await container
        .read(billRepositoryProvider)
        .save(
          Bill(
            name: own('Rent'),
            amountMinor: 1200000,
            repeat: BillRepeat.monthly,
            dueAt: DateTime(now.year, now.month, now.day + 8),
            remind: true,
          ),
        );
    final goals = container.read(goalRepositoryProvider);
    for (final (name, target, saved) in [
      ('Eid shopping', 1500000, 900000),
      ('New laptop', 6000000, 1450000),
    ]) {
      await goals.create(name: own(name), targetMinor: target);
      final id = (await goals.watchAll().first)
          .firstWhere((g) => g.name == own(name))
          .id;
      await goals.add(id, saved);
    }
    return;
  }
  final home = (await shopping.watchSpaces(now).first)[1];
  await transactions.save(
    TransactionDraft(
      type: TransactionType.income,
      amountMinor: 500000,
      accountId: bank.id,
      categoryId: categories.firstWhere((c) => c.name == 'Salary').id,
      spaceId: home.id,
      occurredAt: now,
    ),
  );
  final list = await shopping.openDay(home.id, now);
  for (final (name, quantity, unit, price) in [
    ('Rice', 5000, ShoppingUnit.kg, 7800),
    ('Egg', 1000, ShoppingUnit.dozen, 14500),
    ('Onion', 2000, ShoppingUnit.kg, null),
  ]) {
    await shopping.saveItem(
      list,
      ShoppingItem(
        name: name,
        quantityMilli: quantity,
        unit: unit,
        unitPriceMinor: price,
      ),
    );
  }
  await shopping.saveItem(
    await shopping.createList(home.id, now, name: 'Evening'),
    const ShoppingItem(
      name: 'Milk',
      quantityMilli: 1000,
      unit: ShoppingUnit.litre,
      unitPriceMinor: 9000,
    ),
  );
}

Future<String> _basha(ProviderContainer container) async =>
    (await container
            .read(shoppingRepositoryProvider)
            .watchSpaces(DateTime.now())
            .first)[1]
        .id;

Future<void> _enterInBasha(
  ProviderContainer container,
  TransactionType type,
  int amount,
) async {
  final transactions = container.read(transactionRepositoryProvider);
  await transactions.save(
    TransactionDraft(
      type: type,
      amountMinor: amount,
      accountId:
          (await container.read(accountRepositoryProvider).watchAll().first)
              .first
              .id,
      categoryId: (await transactions.watchCategories().first)
          .where((c) => c.type == type && c.name == 'Other')
          .firstOrNull
          ?.id,
      spaceId: await _basha(container),
      occurredAt: DateTime.now(),
    ),
  );
}

/// Bazar for exactly 1,500 taka.
Future<void> _buy(ProviderContainer container, {required bool inBangla}) async {
  final shopping = container.read(shoppingRepositoryProvider);
  final list = await shopping.openDay(await _basha(container), DateTime.now());
  for (final (name, bangla, quantity, unit, price) in [
    ('Rice', 'চাল', 10000, ShoppingUnit.kg, 7000),
    ('Fish', 'মাছ', 1500, ShoppingUnit.kg, 32000),
    ('Egg', 'ডিম', 1000, ShoppingUnit.dozen, 14500),
    ('Onion', 'পেঁয়াজ', 2500, ShoppingUnit.kg, 7000),
  ]) {
    await shopping.saveItem(
      list,
      ShoppingItem(
        name: inBangla ? bangla : name,
        quantityMilli: quantity,
        unit: unit,
        unitPriceMinor: price,
      ),
    );
  }
}
