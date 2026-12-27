import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../theme/app_theme.dart';

const _size = Size(595, 842);
const _scale = 2.5;

abstract final class PdfInk {
  static const text = Color(0xFF1C1E21);
  static const muted = Color(0xFF666B72);
  static const accent = Color(0xFF1F6F5C);
  static const line = Color(0xFFE8EAED);
}

/// Pages are drawn by Flutter and embedded as images, because the PDF package
/// cannot shape Bangla text correctly in names and notes.
Future<Uint8List> buildPdf(String title, List<PdfSheet> pages) async {
  final document = pw.Document(title: title);
  for (final page in pages) {
    final image = pw.MemoryImage(await page._toPng());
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

/// One A4 page, filled from the top. [y] is where the next thing goes.
class PdfSheet {
  static const margin = 40.0;

  final _recorder = ui.PictureRecorder();
  late final _canvas = Canvas(_recorder)
    ..scale(_scale)
    ..drawRect(Offset.zero & _size, Paint()..color = Colors.white);
  double y = margin;

  bool fits(double height) => y + height <= _size.height - margin;

  void text(
    String value, {
    double left = margin,
    double width = 515,
    double size = 10,
    Color color = PdfInk.text,
    FontWeight weight = FontWeight.w400,
    TextAlign align = TextAlign.left,
  }) {
    final painter = TextPainter(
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
    )..layout(minWidth: width, maxWidth: width);
    // Bangla and Latin letters of one row stand on the same line.
    final baseline = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    painter
      ..paint(_canvas, Offset(left, y + size * 1.1 - baseline))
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

  Future<Uint8List> _toPng() async {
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
