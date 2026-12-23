import 'dart:typed_data';

import 'package:excel/excel.dart';

import '../domain/month_report.dart';
import '../../../core/l10n/l10n.dart';

Uint8List buildExcelReport(MonthReport report) {
  final book = Excel.createExcel();
  final summary = 'Summary'.tr;
  final list = 'Transactions'.tr;
  book.rename(book.getDefaultSheet()!, summary);
  TextCellValue text(String value) => TextCellValue(value);
  DoubleCellValue money(int minor) => DoubleCellValue(minor / 100);

  void add(String sheet, List<CellValue?> row) => book.appendRow(sheet, row);
  add(summary, [text(formatDate('MMMM yyyy', report.month))]);
  add(summary, [text('Income (BDT)'.tr), money(report.incomeMinor)]);
  add(summary, [text('Spent (BDT)'.tr), money(report.expenseMinor)]);
  add(summary, [text('Left (BDT)'.tr), money(report.netMinor)]);
  add(summary, [text('')]);
  add(summary, [text('Category'.tr), text('Spent (BDT)'.tr)]);
  for (final c in report.categories) {
    add(summary, [text(c.name), money(c.minor)]);
  }

  add(list, [
    for (final title in const [
      'Date',
      'Type',
      'Details',
      'Account',
      'Note',
      'Amount (BDT)',
    ])
      text(title.tr),
  ]);
  for (final e in report.entries) {
    add(list, [
      DateCellValue(
        year: e.occurredAt.year,
        month: e.occurredAt.month,
        day: e.occurredAt.day,
      ),
      text(e.type.label),
      text(describeEntry(e)),
      text(e.accountName.trName),
      text(e.note.trName),
      money(signedMinor(e)),
    ]);
  }
  book[summary].setColumnWidth(0, 24);
  book[summary].setColumnWidth(1, 16);
  for (final (i, width) in const [12.0, 12.0, 22.0, 16.0, 32.0, 16.0].indexed) {
    book[list].setColumnWidth(i, width);
  }
  return Uint8List.fromList(book.encode()!);
}
