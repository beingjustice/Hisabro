import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/app/app.dart';
import 'package:hisabro/app/providers.dart';
import 'package:hisabro/core/database/app_database.dart';
import 'package:hisabro/core/l10n/l10n.dart';
import 'package:hisabro/core/widgets/top_bar.dart';
import 'package:hisabro/features/transactions/presentation/transaction_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // The database must be closed inside the test body: a teardown runs outside
  // the fake-async zone the database was used in, and would never complete.
  Future<void> withApp(
    WidgetTester tester,
    Future<void> Function() body,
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
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesProvider.overrideWithValue(preferences),
          databaseProvider.overrideWithValue(db),
        ],
        child: const HisabroApp(),
      ),
    );
    await tester.pumpAndSettle();
    await body();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  /// Adds income from an open space page. A space without money offers it first.
  Future<void> addIncome(
    WidgetTester tester,
    String amount, {
    String category = 'Salary',
    String add = 'Add entry',
    String save = 'Save',
  }) async {
    await tester.tap(find.text(add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('amount')), amount);
    await tester.tap(find.text(category));
    await tester.tap(find.text(save));
    await tester.pumpAndSettle();
  }

  String total(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('total-balance'))).data!;

  testWidgets(
    'adds, then deletes and restores an expense',
    (tester) => withApp(tester, () async {
      expect(total(tester), '৳0');

      await tester.tap(find.text('Spaces'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Personal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add entry'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Expense'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('amount')), '250.50');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Choose a category'), findsOneWidget);
      expect(find.text('Groceries'), findsNothing);

      // There is no money to spend yet.
      await tester.tap(find.text('Food'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        find.text('This space is short by ৳250.50. Add income to it first.'),
        findsOneWidget,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await addIncome(tester, '1000');

      await tester.tap(find.text('Add entry'));
      await tester.pumpAndSettle();
      expect(find.text('৳1,000 left'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('amount')), '250.50');
      await tester.tap(find.text('Food'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(total(tester), '৳749.50');

      await Scrollable.ensureVisible(
        tester.element(find.widgetWithText(TransactionTile, 'Food')),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TransactionTile, 'Food'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      expect(total(tester), '৳1,000');

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(total(tester), '৳749.50');
    }),
  );

  testWidgets(
    'adds an account and switches to dark mode',
    (tester) => withApp(tester, () async {
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accounts'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add account'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'bKash');
      await tester.enterText(find.byType(TextFormField).last, '1500');
      await tester.tap(find.text('Bank'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mobile wallet'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save account'));
      await tester.pumpAndSettle();
      expect(find.text('bKash'), findsOneWidget);
      expect(find.text('৳1,500'), findsOneWidget);
      expect(find.text('Mobile wallet'), findsOneWidget);

      // Setting what is in the wallet now corrects the total.
      await tester.tap(find.text('bKash'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, '900');
      await tester.tap(find.text('Save account'));
      await tester.pumpAndSettle();
      expect(find.text('৳900'), findsOneWidget);

      await tester.tap(find.text('Transfer between accounts'));
      await tester.pumpAndSettle();
      expect(find.text('Category'), findsNothing);
      expect(find.text('To account'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Dark'), findsNothing);
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(find.text('Choose theme'), findsNothing);
      final context = tester.element(find.text('Appearance'));
      expect(Theme.of(context).brightness, Brightness.dark);
    }),
  );

  testWidgets(
    'lends money, blocks overpayment and records a repayment',
    (tester) => withApp(tester, () async {
      await tester.tap(find.text('Lending'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('person')), 'Rahim');
      await tester.enterText(find.byKey(const Key('debt-amount')), '500');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rahim'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Record money received'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('repay-amount')), '501');
      await tester.tap(find.text('Save payment'));
      await tester.pumpAndSettle();
      expect(find.text('Only ৳500 is due'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('repay-amount')), '200');
      await tester.tap(find.text('Save payment'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('outstanding'))).data,
        '৳300',
      );

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(total(tester), '−৳300');
      expect(find.text("You'll get ৳300"), findsOneWidget);
    }),
  );

  testWidgets(
    'sets and removes a budget',
    (tester) => withApp(tester, () async {
      await tester.tap(find.text('Budgets'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('limit')), '3000');
      await tester.tap(find.text('Save limit'));
      await tester.pumpAndSettle();
      expect(find.text('৳3,000 left of ৳3,000'), findsOneWidget);
      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove limit'));
      await tester.pumpAndSettle();
      expect(find.text('৳3,000 left of ৳3,000'), findsNothing);
    }),
  );

  testWidgets(
    'bought bazar items leave the balance on their own',
    (tester) => withApp(tester, () async {
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      String text(String key) =>
          tester.widget<Text>(find.byKey(Key(key))).data!;

      await tap(find.text('Spaces'));
      expect(find.text('Personal'), findsOneWidget);
      await tap(find.byTooltip('New space'));
      await tester.enterText(find.byKey(const Key('space-name')), 'Basha');
      await tap(find.text('Save space'));
      await tap(find.text('Basha'));
      await tap(find.text("Today's bazar"));
      await tap(find.text('Add item'));
      await tester.enterText(find.byKey(const Key('item-name')), 'Rice');
      await tester.enterText(find.byKey(const Key('item-quantity')), '2.5');
      await tap(find.text('Add to list'));
      await tester.enterText(find.byKey(const Key('item-name')), 'Egg');
      await tap(find.text('Add to list'));
      await tap(find.text('Done'));
      expect(find.text('To buy · 2'), findsOneWidget);

      await tap(find.text('Rice'));
      await tester.enterText(find.byKey(const Key('item-price')), '80');
      await tester.pump();
      expect(text('item-total'), '৳200');
      await tap(find.text('Save item'));
      expect(find.text('Bought · 1'), findsOneWidget);
      expect(text('list-total'), '৳200');

      expect(find.text('Paid from'), findsOneWidget);

      // A second list for the same day, and both can be printed together.
      await tap(find.byType(MoreButton));
      await tap(find.text('New list for this day'));
      await tester.enterText(find.byKey(const Key('list-name')), 'Evening');
      await tap(find.text('Make list'));
      expect(find.textContaining('Evening · '), findsOneWidget);
      await tap(find.text('Add item'));
      await tester.enterText(find.byKey(const Key('item-name')), 'Tea');
      await tap(find.text('Add to list'));
      await tap(find.text('Done'));
      await tap(find.byTooltip('Print or share'));
      expect(find.text('Print'), findsOneWidget);
      await tap(find.text('Whole day'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(find.text("Today's bazar"));
      expect(find.text('Evening'), findsOneWidget);
      await tap(find.text('Bazar').last);
      expect(text('list-total'), '৳200');
      await tester.pageBack();
      await tester.pumpAndSettle();
      // An added space can spend before it has income.
      expect(text('month-total'), '৳200');
      expect(text('space-balance'), '−৳200');
      expect(find.text('Return leftover money'), findsNothing);
      await tap(find.text('Add entry'));
      await tap(find.text('Income'));
      await tester.enterText(find.byKey(const Key('amount')), '600');
      await tap(find.text('Salary'));
      await tap(find.text('Save'));
      expect(text('space-balance'), '৳400');

      // Part of what is left goes back, out of the income.
      await tap(find.text('Return leftover money'));
      expect(find.text('৳400 left'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('amount')), '401');
      await tap(find.text('Save'));
      expect(find.text('That is ৳1 more than this space has.'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('amount')), '100');
      await tap(find.text('Save'));
      expect(text('space-balance'), '৳300');
      expect(find.text('Returned'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(text('balance-Basha'), '৳300');
      await tap(find.text('Home'));
      // Another space's money is not part of the Personal balance.
      expect(total(tester), '৳0');
      expect(text('total-expense'), '৳200');
      expect(find.text('Spending by space'), findsOneWidget);

      // The expense opens its list, not the plain form.
      final tile = find.widgetWithText(TransactionTile, 'Groceries');
      await Scrollable.ensureVisible(tester.element(tile), alignment: 0.5);
      await tester.pumpAndSettle();
      await tap(tile);
      expect(text('list-total'), '৳200');
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Only the spaces the user made can be deleted.
      await tap(find.text('Spaces'));
      await tap(find.text('Personal'));
      await tap(find.byType(MoreButton));
      expect(find.text('Edit space'), findsOneWidget);
      expect(find.text('Delete'), findsNothing);
      await tester.tapAt(const Offset(10, 400));
      await tester.pumpAndSettle();
    }),
  );

  testWidgets(
    'pays a monthly bill and saves towards a goal',
    (tester) => withApp(tester, () async {
      Future<void> tap(Finder finder) async {
        await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Spaces'));
      await tap(find.text('Personal'));
      await addIncome(tester, '5000');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(find.text('Home'));
      await tap(find.text('Bills'));
      await tap(find.byTooltip('New bill'));
      await tester.enterText(find.byKey(const Key('bill-name')), 'Internet');
      await tester.enterText(find.byKey(const Key('bill-amount')), '1000');
      await tap(find.text('Save bill'));
      expect(find.text('Due today · Every month'), findsOneWidget);
      await tap(find.text('Pay'));
      await tap(find.text('Save payment'));
      expect(find.text('Due today · Every month'), findsNothing);
      expect(find.text('Internet · ৳1,000'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(total(tester), '৳4,000');

      await tap(find.text('Savings'));
      await tap(find.byTooltip('New goal'));
      await tester.enterText(find.byKey(const Key('goal-name')), 'Eid');
      await tester.enterText(find.byKey(const Key('goal-target')), '4000');
      await tap(find.text('Save goal'));
      await tap(find.text('Eid'));
      await tester.enterText(find.byKey(const Key('goal-amount')), '1000');
      await tap(find.text('Save'));
      expect(find.text('25%'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(total(tester), '৳4,000');
    }),
  );

  testWidgets(
    'switches to Bangla and back without a restart',
    (tester) => withApp(tester, () async {
      addTearDown(() => L10n.isBangla = false);
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Settings'));
      await tap(find.text('Language'));
      await tap(find.text('বাংলা'));
      expect(find.text('সেটিংস'), findsNWidgets(2));
      expect(find.text('Settings'), findsNothing);
      await tap(find.text('হোম'));
      expect(total(tester), '৳০');
      expect(find.text('মোট ব্যালেন্স'), findsOneWidget);
      await tap(find.text('স্পেস'));
      await tap(find.text('ব্যক্তিগত'));
      await addIncome(
        tester,
        '১০০০',
        category: 'বেতন',
        add: 'আয়-খরচ লিখুন',
        save: 'সেভ করুন',
      );
      await tap(find.text('আয়-খরচ লিখুন'));
      await tester.enterText(find.byKey(const Key('amount')), '২৫০');
      await tap(find.text('সেভ করুন'));
      expect(find.text('একটি খাত বাছুন'), findsOneWidget);
      await tap(find.text('খাবার'));
      await tap(find.text('সেভ করুন'));
      expect(find.text('−৳২৫০'), findsOneWidget);
      await tap(find.byType(BackButton));

      await tap(find.text('সেটিংস'));
      await tap(find.text('ভাষা'));
      await tap(find.text('English'));
      await tap(find.text('Home'));
      expect(total(tester), '৳750');
    }),
  );
}
