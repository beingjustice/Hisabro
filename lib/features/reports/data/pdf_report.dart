import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../transactions/domain/transaction_entry.dart';
import '../domain/month_report.dart';
import '../../../core/l10n/l10n.dart';

const _size = Size(595, 842);
const _margin = 40.0;
const _scale = 2.5;
const _ink = Color(0xFF1C1E21);
const _muted = Color(0xFF666B72);
const _accent = Color(0xFF1F6F5C);
const _line = Color(0xFFE8EAED);

/// Pages are drawn by Flutter and embedded as images, because the PDF package
/// cannot shape Bangla text correctly in names and notes.
Future<Uint8List> buildPdfReport(MonthReport report) async {
  final document = pw.Document(title: 'Hisabro report');
  for (final page in _layout(report)) {
    final image = pw.MemoryImage(await page.toPng());
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Image(image, fit: pw.BoxFit.fill),
      ),
    );
  }
  return document.save();
}

@visibleForTesting
int pdfPageCount(MonthReport report) => _layout(report).length;

class _Page {
  final _recorder = ui.PictureRecorder();
  late final _canvas = Canvas(_recorder)
    ..scale(_scale)
    ..drawRect(Offset.zero & _size, Paint()..color = Colors.white);
  double y = _margin;

  bool fits(double height) => y + height <= _size.height - _margin;

  void text(
    String value, {
    double left = _margin,
    double width = 515,
    double size = 10,
    Color color = _ink,
    FontWeight weight = FontWeight.w400,
    TextAlign align = TextAlign.left,
  }) {
    TextPainter(
        text: TextSpan(
          text: value,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontFamilyFallback: AppTheme.fontFallback,
            fontSize: size,
            color: color,
            fontWeight: weight,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
        textAlign: align,
        maxLines: 1,
        ellipsis: '…',
      )
      ..layout(minWidth: width, maxWidth: width)
      ..paint(_canvas, Offset(left, y))
      ..dispose();
  }

  void rect(
    double left,
    double top,
    double width,
    double height,
    Color color,
  ) => _canvas.drawRect(
    Rect.fromLTWH(left, top, width, height),
    Paint()..color = color,
  );

  Future<Uint8List> toPng() async {
    final picture = _recorder.endRecording();
    final image = await picture.toImage(
      (_size.width * _scale).round(),
      (_size.height * _scale).round(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    return data!.buffer.asUint8List();
  }
}

List<_Page> _layout(MonthReport report) {
  final pages = [_Page()];
  _Page page() => pages.last;

  /// Starts a new page when [height] does not fit. Returns whether it did.
  bool reserve(double height) {
    if (page().fits(height)) return false;
    pages.add(_Page());
    return true;
  }

  page()
    ..text('Hisabro', size: 11, color: _accent, weight: FontWeight.w600)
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
    final left = _margin + i * 172;
    page()
      ..text(label.tr, left: left, width: 160, color: _muted)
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
        ..rect(170, page().y + 2, 270 * c.minor / largest, 9, _accent)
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
      ..text('Date'.tr, width: 50, color: _muted)
      ..text('Details'.tr, left: 95, width: 140, color: _muted)
      ..text('Account'.tr, left: 240, width: 80, color: _muted)
      ..text('Note'.tr, left: 325, width: 130, color: _muted)
      ..text(
        'Amount'.tr,
        left: 460,
        width: 95,
        color: _muted,
        align: TextAlign.right,
      )
      ..y += 16
      ..rect(_margin, page().y, 515, 1, _line)
      ..y += 5;
  }

  reserve(80);
  page()
    ..text('Transactions'.tr, size: 13, weight: FontWeight.w600)
    ..y += 24;
  if (report.entries.isEmpty) {
    page().text('Nothing recorded this month.'.tr, color: _muted);
    return pages;
  }
  header();
  for (final TransactionEntry e in report.entries) {
    if (reserve(18)) header();
    page()
      ..text(formatDate('d MMM', e.occurredAt), width: 54)
      ..text(describeEntry(e), left: 95, width: 140)
      ..text(e.accountName.trName, left: 240, width: 80)
      ..text(e.note.trName, left: 325, width: 130, color: _muted)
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
