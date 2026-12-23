// ignore_for_file: invalid_use_of_visible_for_testing_member
// ignore_for_file: invalid_use_of_protected_member
// Renders the main screens with sample data, for checking the design:
//   flutter test tool/screens_test.dart --dart-define=OUT=<folder>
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
import 'package:hisabro/features/accounts/domain/account.dart';
import 'package:hisabro/features/alarms/domain/alarm.dart';
import 'package:hisabro/features/bills/domain/bill.dart';
import 'package:hisabro/features/debts/domain/debt.dart';
import 'package:hisabro/features/shopping/domain/shopping.dart';
import 'package:hisabro/features/transactions/domain/transaction_entry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _out = String.fromEnvironment('OUT');
const _keyboard = 300.0;

void main() {
  for (final mode in ['light', 'dark', 'bn-light', 'bn-dark']) {
    testWidgets(mode, (tester) async {
      await tester.runAsync(_loadFonts);
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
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
        ],
      );
      await _drive(tester, _seed(container));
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
          final image = await render.toImage(pixelRatio: 1.5);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          final number = '${++index}'.padLeft(2, '0');
          await File('$_out/$mode-$number-$name.png')
              .writeAsBytes(data!.buffer.asUint8List());
        });
      }

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder.first);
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

      await shot('home');
      await tap(_text('Settings'));
      await shot('settings');
      if (mode.endsWith('dark')) {
        await tap(find.text('someone@gmail.com'));
        await shot('settings-backup');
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
      await tap(_text("Today's bazar"));
      await shot('list');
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
      await tap(_text('New bill'));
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
      await back();

      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.pump(const Duration(seconds: 1));
      await _drive(tester, db.close());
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
  await load('Kalpurush', ['assets/fonts/kalpurush/Kalpurush.ttf']);
  await load('MaterialIcons', ['$sdkFonts/MaterialIcons-Regular.otf']);
  await load('packages/lucide_icons_flutter/Lucide', [
    const String.fromEnvironment('LUCIDE'),
  ]);
}

Future<void> _seed(ProviderContainer container) async {
  final accounts = container.read(accountRepositoryProvider);
  final transactions = container.read(transactionRepositoryProvider);
  final shopping = container.read(shoppingRepositoryProvider);
  await accounts.create(
    name: 'City Bank',
    type: AccountType.bank,
    openingBalanceMinor: 4250000,
  );
  await accounts.create(
    name: 'bKash',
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
        person: 'Rahim',
        direction: DebtDirection.lent,
        amountMinor: 200000,
        accountId: cash.id,
        occurredAt: now,
      );
  await container
      .read(billRepositoryProvider)
      .save(
        Bill(
          name: 'Internet',
          amountMinor: 100000,
          repeat: BillRepeat.monthly,
          dueAt: DateTime(now.year, now.month, now.day + 3),
          remind: true,
        ),
      );
  await shopping.createSpace('Basha');
  await shopping.createSpace('Office');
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
}
