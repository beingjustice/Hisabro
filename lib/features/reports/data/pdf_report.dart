import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/documents/pdf_sheet.dart';
import '../../../core/money/money.dart';
import '../../transactions/domain/transaction_entry.dart';
import '../domain/month_report.dart';
import '../../../core/l10n/l10n.dart';

Future<Uint8List> buildPdfReport(MonthReport report) =>
    buildPdf('Hisabro report', _layout(report));

@visibleForTesting
int pdfPageCount(MonthReport report) => _layout(report).length;

List<PdfSheet> _layout(MonthReport report) {
  final pages = [PdfSheet()];
  PdfSheet page() => pages.last;

  /// Starts a new page when [height] does not fit. Returns whether it did.
  bool reserve(double height) {
    if (page().fits(height)) return false;
    pages.add(PdfSheet());
    return true;
  }

  page()
    ..text('Hisabro', size: 11, color: PdfInk.accent, weight: FontWeight.w600)
    ..y += 18
    ..text(
      formatDate('MMMM yyyy', report.month),
      size: 22,
      weight: FontWeight.w600,
    )
    ..y += 44;
  for (final (i, (label, minor)) in [
    ('Income', report.incomeMinor),
    ('Spent', report.expenseMinor),
    ('Left', report.netMinor),
  ].indexed) {
    final left = PdfSheet.margin + i * 172;
    page()
      ..text(label.tr, left: left, width: 160, color: PdfInk.muted)
      ..y += 14
      ..text(
        Money.format(minor),
        left: left,
        width: 160,
        size: 16,
        weight: FontWeight.w600,
      )
      ..y -= 14;
  }
  page().y += 56;

  if (report.categories.isNotEmpty) {
    page()
      ..text('Spending by category'.tr, size: 13, weight: FontWeight.w600)
      ..y += 24;
    final largest = report.categories.first.minor;
    for (final c in report.categories) {
      reserve(20);
      page()
        ..text(c.name, width: 120)
        ..rect(170, page().y + 2, 270 * c.minor / largest, 9, PdfInk.accent)
        ..text(
          Money.format(c.minor),
          left: 455,
          width: 100,
          align: TextAlign.right,
        )
        ..y += 20;
    }
    page().y += 20;
  }

  void header() {
    page()
      ..text('Date'.tr, width: 50, color: PdfInk.muted)
      ..text('Details'.tr, left: 95, width: 140, color: PdfInk.muted)
      ..text('Account'.tr, left: 240, width: 80, color: PdfInk.muted)
      ..text('Note'.tr, left: 325, width: 130, color: PdfInk.muted)
      ..text(
        'Amount'.tr,
        left: 460,
        width: 95,
        color: PdfInk.muted,
        align: TextAlign.right,
      )
      ..y += 16
      ..rect(PdfSheet.margin, page().y, 515, 1, PdfInk.line)
      ..y += 5;
  }

  reserve(80);
  page()
    ..text('Transactions'.tr, size: 13, weight: FontWeight.w600)
    ..y += 24;
  if (report.entries.isEmpty) {
    page().text('Nothing recorded this month.'.tr, color: PdfInk.muted);
    return pages;
  }
  header();
  for (final TransactionEntry e in report.entries) {
    if (reserve(18)) header();
    page()
      ..text(formatDate('d MMM', e.occurredAt), width: 54)
      ..text(describeEntry(e), left: 95, width: 140)
      ..text(e.accountName.trName, left: 240, width: 80)
      ..text(e.note.trName, left: 325, width: 130, color: PdfInk.muted)
      ..text(
        Money.format(signedMinor(e)),
        left: 460,
        width: 95,
        align: TextAlign.right,
      )
      ..y += 18;
  }
  return pages;
}
