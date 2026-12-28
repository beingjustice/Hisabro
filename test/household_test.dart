import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/core/database/app_database.dart';
import 'package:image/image.dart' as img;
import 'package:hisabro/features/backup/data/database_backup.dart';
import 'package:hisabro/core/notifications/reminders.dart';
import 'package:hisabro/features/accounts/data/drift_account_repository.dart';
import 'package:hisabro/features/accounts/domain/account.dart';
import 'package:hisabro/features/bills/data/drift_bill_repository.dart';
import 'package:hisabro/features/bills/domain/bill.dart';
import 'package:hisabro/features/debts/domain/debt.dart';
import 'package:hisabro/features/goals/data/drift_goal_repository.dart';
import 'package:hisabro/features/reports/domain/month_report.dart';
import 'package:hisabro/features/shopping/data/bazar_bill.dart';
import 'package:hisabro/features/shopping/data/drift_shopping_repository.dart';
import 'package:hisabro/features/shopping/domain/shopping.dart';
import 'package:hisabro/features/transactions/data/drift_transaction_repository.dart';
import 'package:hisabro/features/transactions/domain/not_enough_money.dart';
import 'package:hisabro/features/transactions/domain/transaction_entry.dart';

void main() {
  late AppDatabase db;
  late String cash;
  final day = DateTime(2026, 5, 10);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    cash = (await DriftAccountRepository(db).watchAll().first).single.id;
  });
  tearDown(() => db.close());

  Future<int> balance() async =>
      (await DriftAccountRepository(db).watchAll().first).single.balanceMinor;

  /// Adds income or an expense paid with cash.
  Future<void> enter(TransactionType type, int amount, {String? space}) async {
    final transactions = DriftTransactionRepository(db);
    final category = (await transactions.watchCategories().first)
        .where((c) => c.type == type)
        .firstOrNull;
    await transactions.save(
      TransactionDraft(
        type: type,
        amountMinor: amount,
        accountId: cash,
        categoryId: category?.id,
        spaceId: space,
        occurredAt: day,
      ),
    );
  }

  test('quantities parse, format and price exactly', () {
    expect(Quantity.parse('1.25'), 1250);
    expect(Quantity.parse('.5'), 500);
    for (final bad in ['', '.', '0', '1.2345', 'x']) {
      expect(Quantity.parse(bad), isNull, reason: bad);
    }
    expect(Quantity.format(1250), '1.25');
    expect(Quantity.format(2000), '2');
    expect(Quantity.cost(333, 10000), 3330);
    expect(Quantity.cost(1, 500), 1);
  });

  group('bazar', () {
    late DriftShoppingRepository shopping;
    late String home, office;

    setUp(() async {
      shopping = DriftShoppingRepository(db);
      await shopping.createSpace('Home');
      await shopping.createSpace('Office');
      [_, home, office] = [
        for (final s in await shopping.watchSpaces(day).first) s.id,
      ];
    });

    ShoppingItem item(int quantity, int? price, {String? id}) => ShoppingItem(
      id: id,
      name: 'Rice',
      quantityMilli: quantity,
      unit: ShoppingUnit.kg,
      unitPriceMinor: price,
    );

    Future<List<int>> left() async => [
      for (final s in await shopping.watchSpaces(day).first) s.balanceMinor,
    ];

    test('a space keeps its name, colour and picture', () async {
      Future<List<Object?>> saved() async {
        final s = (await shopping.watchSpaces(day).first)[1];
        return [s.name, s.color, s.avatar, s.photoName];
      }

      expect(await saved(), ['Home', null, null, null]);
      await shopping.updateSpace(
        home,
        name: 'Basha',
        color: 'rose',
        avatar: 'photo:a.jpg',
      );
      expect(await saved(), ['Basha', 'rose', 'photo:a.jpg', 'a.jpg']);
      expect(await db.photoNames(), {'a.jpg'});
      await shopping.updateSpace(home, name: 'B', color: null, avatar: 'home');
      expect(await saved(), ['B', null, 'home', null]);
      expect(await db.photoNames(), isEmpty);
    });

    test('only Personal is limited to its own money', () async {
      const income = TransactionType.income, expense = TransactionType.expense;
      final accounts = DriftAccountRepository(db);
      await accounts.create(
        name: 'Bank',
        type: AccountType.bank,
        openingBalanceMinor: 9000,
      );
      // Money that was already in the accounts belongs to Personal.
      expect(await left(), [9000, 0, 0]);
      final short = throwsA(isA<NotEnoughMoney>());
      await expectLater(enter(expense, 9001), short);
      await enter(expense, 5000, space: home);
      expect(await left(), [9000, -5000, 0]);
      await enter(income, 5000, space: home);
      final bazar = await shopping.openDay(office, day);
      await shopping.saveItem(bazar, item(1000, 700));
      expect(await left(), [9000, 0, -700]);
      await shopping.deleteList(bazar);

      await enter(expense, 8000);
      final personal = (await shopping.watchSpaces(day).first).first.id;
      final list = await shopping.openDay(personal, day);
      await expectLater(shopping.saveItem(list, item(1000, 1001)), short);
      expect(await shopping.watchItems(list).first, isEmpty);
      await shopping.saveItem(list, item(1000, 600));
      expect(await left(), [400, 0, 0]);

      // Editing counts only the difference.
      final id = (await shopping.watchItems(list).first).single.id!;
      await expectLater(
        shopping.saveItem(list, item(1000, 1001, id: id)),
        short,
      );
      await shopping.saveItem(list, item(1000, 1000, id: id));
      expect(await left(), [0, 0, 0]);

      final total = [
        for (final a in await accounts.watchAll().first) a.balanceMinor,
      ].reduce((a, b) => a + b);
      expect(total, 0);
    });

    test('leftover bazar money is returned out of the income', () async {
      const returned = TransactionType.returned;
      await enter(TransactionType.income, 200000, space: home);
      final list = await shopping.openDay(home, day);
      await shopping.saveItem(list, item(1000, 150000));
      expect(await left(), [0, 50000, 0]);
      await expectLater(
        enter(returned, 50001, space: home),
        throwsA(isA<NotEnoughMoney>()),
      );
      await enter(returned, 50000, space: home);
      expect(await left(), [0, 0, 0]);
      final accounts = await DriftAccountRepository(db).watchAll().first;
      expect(accounts.single.balanceMinor, 0);

      final transactions = DriftTransactionRepository(db);
      final month = await transactions.watchMonth(day).first;
      expect((month.incomeMinor, month.expenseMinor), (150000, 150000));
      final report = MonthReport(day, await transactions.watchAll().first);
      expect((report.incomeMinor, report.expenseMinor), (150000, 150000));
    });

    test('an overspent space can still reduce its spending', () async {
      await enter(TransactionType.income, 1000, space: home);
      final list = await shopping.openDay(home, day);
      await shopping.saveItem(list, item(1000, 1000));
      final id = (await shopping.watchItems(list).first).single.id!;
      final transactions = DriftTransactionRepository(db);
      final income = (await transactions.watchAll().first).firstWhere(
        (e) => e.type == TransactionType.income,
      );
      await transactions.delete(income.id);
      expect(await left(), [0, -1000, 0]);
      await shopping.saveItem(list, item(1000, 400, id: id));
      expect(await left(), [0, -400, 0]);
    });

    test('totals stay separate by space, day and month', () async {
      await enter(TransactionType.income, 100000, space: home);
      await enter(TransactionType.income, 100000, space: office);
      final today = await shopping.openDay(home, day);
      expect(await shopping.openDay(home, DateTime(2026, 5, 10, 18)), today);
      await shopping.saveItem(today, item(2500, 8000));
      await shopping.saveItem(today, item(1000, null));
      await shopping.saveItem(
        await shopping.openDay(home, DateTime(2026, 5, 31)),
        item(333, 10000),
      );
      await shopping.saveItem(
        await shopping.openDay(home, DateTime(2026, 6)),
        item(1000, 700),
      );
      await shopping.saveItem(
        await shopping.openDay(office, day),
        item(1000, 900),
      );
      final spaces = await shopping.watchSpaces(day).first;
      expect(
        [for (final s in spaces) (s.todayMinor, s.monthMinor)],
        [(0, 0), (20000, 23330), (900, 900)],
      );
      final month = await shopping.watchMonth(home, day).first;
      expect([for (final l in month) l.totalMinor], [3330, 20000]);
      expect((month.last.boughtCount, month.last.itemCount), (1, 2));
    });

    test('a day can have several lists', () async {
      await enter(TransactionType.income, 100000, space: home);
      final first = await shopping.openDay(home, day);
      final evening = await shopping.createList(home, day, name: ' Evening ');
      final third = await shopping.createList(home, day);
      expect(await shopping.openDay(home, day), first);
      await shopping.saveItem(first, item(1000, 700));
      await shopping.saveItem(evening, item(1000, 300));
      Future<List<Object?>> lists() async => [
        for (final l in await shopping.listsOn(home, day))
          (l.name, l.totalMinor),
      ];
      expect(await lists(), [(null, 700), ('Evening', 300), ('List 3', 0)]);
      expect((await shopping.watchSpaces(day).first)[1].todayMinor, 1000);

      final sameName = throwsA(isA<ArgumentError>());
      await expectLater(
        shopping.createList(home, day, name: 'Evening'),
        sameName,
      );
      await expectLater(shopping.renameList(third, 'Evening'), sameName);
      await expectLater(shopping.renameList(third, ''), sameName);
      await shopping.renameList(evening, 'Night');
      final notes = [
        for (final e in await DriftTransactionRepository(db).watchAll().first)
          if (e.type == TransactionType.expense) e.note,
      ];
      expect(notes, unorderedEquals(['Bazar', 'Night']));

      // The first list of another day needs no name.
      await shopping.createList(home, DateTime(2026, 5, 9));
      await shopping.deleteList(first);
      expect(await lists(), [('Night', 300), ('List 3', 0)]);
      expect(await shopping.openDay(home, day), evening);
    });

    testWidgets('bazar of any length prints', (tester) async {
      final bought = item(1000, 700);
      ShoppingList list(String? name) => ShoppingList(
        id: 'l',
        spaceId: 's',
        spaceName: 'Home',
        day: day,
        totalMinor: 700,
        itemCount: 1,
        boughtCount: 1,
        name: name,
      );
      expect(
        bazarPageCount([
          (list(null), [bought, item(1000, null)]),
        ]),
        1,
      );
      expect(
        bazarPageCount([
          (list(null), List.filled(40, bought)),
          (list('Evening'), List.filled(40, bought)),
        ]),
        4,
      );
      Future<Uint8List> bill(BillFormat format, int items) async =>
          (await tester.runAsync(
            () => buildBazarBill([
              (list('Evening'), List.filled(items, bought)),
            ], format),
          ))!;
      final pdf = await bill(BillFormat.pdf, 1);
      expect(String.fromCharCodes(pdf.take(4)), '%PDF');

      // A picture is only as long as its list, however long that is.
      final short = img.decodePng(await bill(BillFormat.png, 1))!;
      final long = img.decodeJpg(await bill(BillFormat.jpg, 60))!;
      expect(short.height, lessThan(short.width));
      expect(long.width, short.width);
      expect(long.height, greaterThan(5000));
    });

    test('the balance follows the bought items', () async {
      final accounts = DriftAccountRepository(db);
      await accounts.create(
        name: 'bKash',
        type: AccountType.mobileWallet,
        openingBalanceMinor: 0,
      );
      final wallet = (await accounts.watchAll().first).last.id;
      await enter(TransactionType.income, 20000, space: home);
      await enter(TransactionType.income, 1000, space: office);
      Future<List<int>> balances() async => [
        for (final a in await accounts.watchAll().first) a.balanceMinor,
      ];
      final list = await shopping.openDay(home, day);
      await shopping.saveItem(list, item(1000, null));
      expect(await balances(), [21000, 0]);
      final id = (await shopping.watchItems(list).first).single.id!;
      await shopping.saveItem(list, item(1000, 5000, id: id));
      expect(await balances(), [16000, 0]);
      await shopping.saveItem(list, item(2000, 5000, id: id));
      expect(await balances(), [11000, 0]);
      final entry = (await DriftTransactionRepository(
        db,
      ).watchAll().first).firstWhere((e) => e.type == TransactionType.expense);
      expect(
        (entry.spaceName, entry.categoryName, entry.shoppingListId),
        ('Home', 'Groceries', list),
      );

      // The next list in this space is paid from the same account.
      await shopping.payFrom(list, wallet);
      expect(await balances(), [21000, -10000]);
      final next = await shopping.openDay(home, DateTime(2026, 5, 11));
      await shopping.saveItem(next, item(1000, 700));
      final other = await shopping.openDay(office, day);
      await shopping.saveItem(other, item(1000, 300));
      expect(await balances(), [20700, -10700]);

      await shopping.deleteItem(list, id);
      expect(await balances(), [20700, -700]);
      expect((await shopping.watchList(list).first)!.isRecorded, isFalse);
      await shopping.deleteList(next);
      expect(await balances(), [20700, 0]);
    });

    test('a deleted space hands its money to Personal', () async {
      await enter(TransactionType.income, 8000, space: home);
      final list = await shopping.openDay(home, day);
      await shopping.saveItem(list, item(1000, 5000));
      await shopping.deleteSpace(home);
      expect(await balance(), 3000);
      expect(await left(), [3000, 0]);
      final spaces = await shopping.watchSpaces(day).first;
      expect(
        [for (final s in spaces) (s.name, s.isDefault, s.monthMinor)],
        [('Personal', true, 5000), ('Office', false, 0)],
      );
      await expectLater(
        shopping.deleteSpace(spaces.first.id),
        throwsStateError,
      );
    });
  });

  test('month-end bills keep their day', () {
    const monthly = BillRepeat.monthly;
    final feb = monthly.next(DateTime(2027, 1, 31), 31)!;
    expect(feb, DateTime(2027, 2, 28));
    expect(monthly.next(feb, 31), DateTime(2027, 3, 31));
    expect(monthly.next(DateTime(2026, 12, 5), 5), DateTime(2027, 1, 5));
    expect(
      BillRepeat.yearly.next(DateTime(2028, 2, 29), 29),
      DateTime(2029, 2, 28),
    );
    expect(
      BillRepeat.weekly.next(DateTime(2026, 5, 28), 28),
      DateTime(2026, 6, 4),
    );
  });

  test('paying moves the bill on, and one-time bills finish', () async {
    final bills = DriftBillRepository(db);
    await enter(TransactionType.income, 10000);
    Bill bill(BillRepeat repeat, DateTime due) => Bill(
      name: 'Net',
      amountMinor: 1000,
      repeat: repeat,
      dueAt: due,
      remind: true,
    );
    await bills.save(bill(BillRepeat.monthly, DateTime(2027, 1, 31)));
    Future<Bill> current() async => (await bills.watchAll().first).single;
    Future<void> pay() async =>
        bills.pay((await current()).id!, amountMinor: 1200, accountId: cash);
    await pay();
    expect((await current()).dueAt, DateTime(2027, 2, 28));
    await bills.save((await current()).copyWith(name: 'Internet'));
    await pay();
    expect((await current()).dueAt, DateTime(2027, 3, 31));
    expect(await balance(), 7600);

    await bills.delete((await current()).id!);
    await bills.save(bill(BillRepeat.once, day));
    await pay();
    expect(await bills.watchAll().first, isEmpty);
  });

  test('goals never go below zero or touch balances', () async {
    final goals = DriftGoalRepository(db);
    await goals.create(name: 'Eid', targetMinor: 1000);
    final id = (await goals.watchAll().first).single.id;
    await goals.add(id, 700);
    await goals.add(id, -200);
    await expectLater(goals.add(id, -501), throwsArgumentError);
    expect((await goals.watchAll().first).single.savedMinor, 500);
    expect(await balance(), 0);
  });

  test('reminders arrive at the chosen time', () {
    final due = buildReminders(
      [
        Bill(
          name: 'Net',
          amountMinor: 1000,
          repeat: BillRepeat.monthly,
          dueAt: DateTime(2026, 5, 11),
          remind: true,
        ),
      ],
      [],
      day,
      dueMinute: 8 * 60 + 15,
    );
    expect(
      [for (final r in due) r.at],
      [DateTime(2026, 5, 10, 8, 15), DateTime(2026, 5, 11, 8, 15)],
    );
  });

  test('reminders skip past times, muted bills and settled debts', () {
    Bill bill(String name, DateTime due, {bool remind = true}) => Bill(
      id: name,
      name: name,
      amountMinor: 1000,
      repeat: BillRepeat.monthly,
      dueAt: due,
      remind: remind,
    );
    Debt debt(int repaid) => Debt(
      id: '$repaid',
      person: 'Rahim',
      direction: DebtDirection.lent,
      principalMinor: 500,
      repaidMinor: repaid,
      note: '',
      dueAt: DateTime(2026, 5, 12),
    );
    final reminders = buildReminders(
      [
        bill('Net', DateTime(2026, 5, 11)),
        bill('Muted', DateTime(2026, 5, 20), remind: false),
      ],
      [debt(0), debt(500)],
      DateTime(2026, 5, 10, 10),
    );
    expect(
      [for (final r in reminders) (r.at, r.title)],
      [
        (DateTime(2026, 5, 11, 9), 'Net is due today'),
        (DateTime(2026, 5, 12, 9), 'Rahim should pay you today'),
      ],
    );
  });
}
