import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

abstract final class PaperInk {
  static const text = Color(0xFF1C1E21);
  static const muted = Color(0xFF666B72);
  static const accent = Color(0xFF1F6F5C);
  static const line = Color(0xFFE1E5E4);
  static const tint = Color(0xFFEAF3F0);

  /// The colours of the app icon.
  static const brand = Color(0xFF0F4A3C);
  static const gold = Color(0xFFFFC857);
}

/// Pages are drawn by Flutter and embedded as images, because the PDF package
/// cannot shape Bangla text correctly in names and notes.
Future<Uint8List> buildPdf(String title, List<Paper> pages) async {
  final document = pw.Document(title: title);
  for (final (i, page) in pages.indexed) {
    page._footer(
      pages.length > 1 ? '${i + 1}/${pages.length}'.localDigits : null,
    );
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

/// A picture of [paper] that ends where its content does.
Future<Uint8List> buildPicture(Paper paper, {required bool isJpg}) async {
  paper.y += 14;
  paper._footer(null);
  final pixels = await paper._pixels();
  return compute(isJpg ? _encodeJpg : _encodePng, pixels);
}

typedef _Pixels = ({int width, int height, Uint8List rgba});

img.Image _picture(_Pixels p) => img.Image.fromBytes(
  width: p.width,
  height: p.height,
  bytes: p.rgba.buffer,
  numChannels: 4,
).convert(numChannels: 3);

Uint8List _encodePng(_Pixels p) => img.encodePng(_picture(p));
Uint8List _encodeJpg(_Pixels p) => img.encodeJpg(_picture(p), quality: 92);

/// A sheet filled from the top. [y] is where the next thing goes.
class Paper {
  /// One A4 page.
  Paper.a4() : width = 595, _height = 842, margin = 40, _scale = 2.5;

  /// As wide as a phone and as long as what is put on it.
  Paper.roll() : width = 460, _height = null, margin = 24, _scale = 3;

  final double width;
  final double? _height;
  final double margin;
  final double _scale;

  double get contentWidth => width - 2 * margin;

  final _recorder = ui.PictureRecorder();
  late final _canvas = Canvas(_recorder);
  late double y = margin;

  bool fits(double height) =>
      _height == null || y + height <= _height - margin - 14;

  /// Draws [value] and returns the height of its lines.
  double text(
    String value, {
    double? left,
    double? width,
    double size = 10,
    Color color = PaperInk.text,
    bool isBold = false,
    TextAlign align = TextAlign.left,
    int maxLines = 1,
  }) {
    final space = width ?? contentWidth;
    final lineHeight = size * 1.45;
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: 'Anek',
          fontFamilyFallback: const [
            AppTheme.fontFamily,
            ...AppTheme.fontFallback,
          ],
          fontSize: size,
          wordSpacing: size * .1,
          color: color,
          fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
          fontFeatures: const [ui.FontFeature.tabularFigures()],
        ),
      ),
      // Every line is equally high, whichever font its letters come from.
      strutStyle: StrutStyle(
        fontFamily: 'Anek',
        fontSize: size,
        height: 1.45,
        forceStrutHeight: true,
      ),
      textDirection: ui.TextDirection.ltr,
      textAlign: align,
      maxLines: maxLines,
      ellipsis: '…',
    )..layout(minWidth: space, maxWidth: space);
    final lines = painter.computeLineMetrics().length;
    // Bangla and Latin letters of one row stand on the same line.
    final baseline = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    painter
      ..paint(_canvas, Offset(left ?? margin, y + size * 1.1 - baseline))
      ..dispose();
    return lines * lineHeight;
  }

  void rect(
    double left,
    double top,
    double width,
    double height,
    Color color, {
    double radius = 0,
  }) => _canvas.drawRRect(
    RRect.fromLTRBR(
      left,
      top,
      left + width,
      top + height,
      Radius.circular(radius),
    ),
    Paint()..color = color,
  );

  /// The logo and name of the app, with [title] across from them.
  void letterhead(String title) {
    const size = 38.0;
    rect(margin, y, size, size, PaperInk.brand, radius: 10);
    // The launcher mark, which is drawn on a field of 108.
    void bar(double l, double t, double w, double h, Color c, double r) => rect(
      margin + (l - 21) * size / 66,
      y + (t - 21) * size / 66,
      w * size / 66,
      h * size / 66,
      c,
      radius: r * size / 66,
    );
    bar(42, 53, 24, 10, PaperInk.gold, 0);
    bar(34, 39, 12, 38, Colors.white, 6);
    bar(62, 31, 12, 46, Colors.white, 6);
    y += 6;
    text('Hisabro', left: margin + size + 10, size: 19, isBold: true);
    text(
      title,
      left: margin + 140,
      width: contentWidth - 140,
      size: 19,
      color: PaperInk.accent,
      isBold: true,
      align: TextAlign.right,
    );
    y += size + 10;
    rect(margin, y, contentWidth, 2, PaperInk.brand);
    y += 18;
  }

  void _footer(String? page) {
    if (_height != null) y = _height - margin;
    text(
      'Made with Hisabro'.tr,
      size: 9,
      color: PaperInk.muted,
      align: page == null ? TextAlign.center : TextAlign.left,
    );
    if (page != null) {
      text(page, size: 9, color: PaperInk.muted, align: TextAlign.right);
    }
    if (_height == null) y += 13 + margin * .7;
  }

  ui.Size get _pixelSize =>
      ui.Size(width * _scale, (_height ?? y) * _scale).ceil();

  Future<Uint8List> _toPng() async {
    final content = _recorder.endRecording();
    final image = await _part(content, 0, _pixelSize.height.toInt());
    content.dispose();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  /// Drawn in strips, because phones limit how long one image may be.
  Future<_Pixels> _pixels() async {
    const strip = 2000;
    final content = _recorder.endRecording();
    final height = _pixelSize.height.toInt();
    final bytes = BytesBuilder(copy: false);
    for (var top = 0; top < height; top += strip) {
      final image = await _part(
        content,
        top,
        top + strip > height ? height - top : strip,
      );
      final data = await image.toByteData();
      image.dispose();
      bytes.add(data!.buffer.asUint8List());
    }
    content.dispose();
    return (
      width: _pixelSize.width.toInt(),
      height: height,
      rgba: bytes.takeBytes(),
    );
  }

  Future<ui.Image> _part(ui.Picture content, int top, int height) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawColor(Colors.white, BlendMode.src)
      ..translate(0, -top.toDouble())
      ..scale(_scale)
      ..drawPicture(content);
    final picture = recorder.endRecording();
    final image = await picture.toImage(_pixelSize.width.toInt(), height);
    picture.dispose();
    return image;
  }
}

extension on ui.Size {
  ui.Size ceil() => ui.Size(width.ceilToDouble(), height.ceilToDouble());
}
