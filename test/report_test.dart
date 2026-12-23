import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/features/receipts/receipt_store.dart';
import 'package:hisabro/features/reports/data/excel_report.dart';
import 'package:hisabro/features/reports/data/pdf_report.dart';
import 'package:hisabro/features/reports/domain/month_report.dart';
import 'package:hisabro/features/transactions/domain/transaction_entry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  TransactionEntry entry(
    TransactionType type,
    int amount, {
    String? category,
    DateTime? at,
  }) => TransactionEntry(
    id: '$type$amount$at',
    type: type,
    amountMinor: amount,
    accountId: 'a',
    accountName: 'Cash',
    toAccountName: type == TransactionType.transfer ? 'Bank' : null,
    categoryId: category,
    categoryName: category,
    note: 'বাজার খরচ',
    occurredAt: at ?? DateTime(2026, 5, 10),
  );

  final report = MonthReport(DateTime(2026, 5), [
    entry(TransactionType.income, 500000, category: 'Salary'),
    entry(TransactionType.expense, 1050, category: 'Food'),
    entry(TransactionType.expense, 3000, category: 'Rent'),
    entry(TransactionType.expense, 2500, category: 'Food'),
    entry(TransactionType.transfer, 9900),
    entry(TransactionType.moneyOut, 7700),
    entry(TransactionType.expense, 1, at: DateTime(2026, 4, 30, 23, 59)),
    entry(TransactionType.expense, 1, at: DateTime(2026, 6)),
  ]);

  test('counts only income and spending of the month', () {
    expect(report.entries, hasLength(6));
    expect(report.incomeMinor, 500000);
    expect(report.expenseMinor, 6550);
    expect(report.netMinor, 493450);
    expect(report.categories, [
      (name: 'Food', minor: 3550),
      (name: 'Rent', minor: 3000),
    ]);
  });

  test('Excel file opens again with the same figures', () {
    final book = Excel.decodeBytes(buildExcelReport(report));
    expect(book.tables.keys, unorderedEquals(['Summary', 'Transactions']));
    final rows = book['Transactions'].rows;
    expect(rows, hasLength(7));
    expect('${rows[1][4]!.value}', 'বাজার খরচ');
    final amounts = [
      for (final r in rows.skip(1)) double.parse('${r[5]!.value}'),
    ];
    expect(amounts, unorderedEquals([5000, -10.5, -30, -25, 99, -77]));
    expect('${book['Summary'].rows[2][1]!.value}', '65.5');
  });

  test('PDF is valid and long months continue on new pages', () async {
    expect(pdfPageCount(report), 1);
    final long = MonthReport(DateTime(2026, 5), [
      for (var i = 1; i <= 90; i++)
        entry(TransactionType.expense, i, category: 'Food'),
    ]);
    expect(pdfPageCount(long), 3);
    final bytes = await buildPdfReport(report);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(5000));
  });

  test('receipts are copied in and removed', () async {
    final folder = await Directory.systemTemp.createTemp('hisabro_receipts');
    addTearDown(() => folder.delete(recursive: true));
    final source = await File('${folder.path}/photo.JPG').writeAsBytes([1, 2]);
    final store = ReceiptStore(folder);
    final name = await store.add(source.path);
    expect(name, endsWith('.jpg'));
    await source.delete();
    expect(await store.file(name).readAsBytes(), [1, 2]);
    await store.remove(name);
    await store.remove(name);
    expect(await store.file(name).exists(), isFalse);
  });
}
