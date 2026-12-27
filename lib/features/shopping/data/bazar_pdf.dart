import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/documents/pdf_sheet.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money.dart';
import '../domain/shopping.dart';

/// Lists of one day in one space, with their items.
typedef Bazar = List<(ShoppingList, List<ShoppingItem>)>;

Future<Uint8List> buildBazarPdf(Bazar bazar) =>
    buildPdf('Hisabro bazar', _layout(bazar));

@visibleForTesting
int bazarPageCount(Bazar bazar) => _layout(bazar).length;

List<PdfSheet> _layout(Bazar bazar) {
  final pages = [PdfSheet()];
  PdfSheet page() => pages.last;

  /// Starts a new page when [height] does not fit. Returns whether it did.
  bool reserve(double height) {
    if (page().fits(height)) return false;
    pages.add(PdfSheet());
    return true;
  }

  void row(
    String item,
    String quantity,
    String price,
    String total, {
    Color color = PdfInk.text,
    FontWeight weight = FontWeight.w400,
  }) => page()
    ..text(item, width: 215, size: 11, color: color, weight: weight)
    ..text(quantity, left: 260, width: 90, size: 11, color: color)
    ..text(
      price,
      left: 355,
      width: 95,
      size: 11,
      color: color,
      align: TextAlign.right,
    )
    ..text(
      total,
      left: 455,
      width: 100,
      size: 11,
      color: color,
      weight: weight,
      align: TextAlign.right,
    );

  void line() => page()
    ..rect(PdfSheet.margin, page().y, 515, 1, PdfInk.line)
    ..y += 6;

  void header() {
    row('Item'.tr, 'Quantity'.tr, 'Price'.tr, 'Total'.tr, color: PdfInk.muted);
    page().y += 18;
    line();
  }

  final first = bazar.first.$1;
  page()
    ..text('Hisabro', size: 11, color: PdfInk.accent, weight: FontWeight.w600)
    ..y += 18
    ..text(
      '${'Bazar'.tr} · ${formatDate('EEE, d MMM yyyy', first.day)}',
      size: 22,
      weight: FontWeight.w600,
    )
    ..y += 32
    ..text(first.spaceName.trName, size: 12, color: PdfInk.muted)
    ..y += 34;
  for (final (list, items) in bazar) {
    reserve(90);
    if (list.name ?? (bazar.length > 1 ? 'Bazar'.tr : null) case final name?) {
      page()
        ..text(name, size: 14, weight: FontWeight.w600)
        ..y += 24;
    }
    header();
    for (final i in items) {
      if (reserve(22)) header();
      row(
        i.name,
        '${Quantity.format(i.quantityMilli).localDigits} ${i.unit.label}',
        i.isBought ? Money.format(i.unitPriceMinor!) : '—',
        i.isBought ? Money.format(i.totalMinor) : '—',
      );
      page().y += 22;
    }
    reserve(40);
    line();
    row(
      'Total'.tr,
      '',
      '',
      Money.format(list.totalMinor),
      weight: FontWeight.w600,
    );
    page().y += 40;
  }
  if (bazar.length > 1) {
    reserve(30);
    page()
      ..text('Whole day'.tr, size: 14, weight: FontWeight.w600)
      ..text(
        Money.format(bazar.fold(0, (sum, b) => sum + b.$1.totalMinor)),
        left: 355,
        width: 200,
        size: 14,
        weight: FontWeight.w600,
        align: TextAlign.right,
      );
  }
  return pages;
}
