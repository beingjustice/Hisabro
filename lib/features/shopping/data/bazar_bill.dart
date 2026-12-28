import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/documents/paper.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/money/money.dart';
import '../domain/shopping.dart';

/// Lists of one day in one space, with their items.
typedef Bazar = List<(ShoppingList, List<ShoppingItem>)>;

enum BillFormat {
  pdf('application/pdf'),
  png('image/png'),
  jpg('image/jpeg');

  const BillFormat(this.mimeType);
  final String mimeType;
}

Future<Uint8List> buildBazarBill(Bazar bazar, BillFormat format) =>
    format == BillFormat.pdf
    ? buildPdf('Hisabro bazar', _layout(bazar, Paper.a4))
    : buildPicture(
        _layout(bazar, Paper.roll).single,
        isJpg: format == BillFormat.jpg,
      );

@visibleForTesting
int bazarPageCount(Bazar bazar) => _layout(bazar, Paper.a4).length;

List<Paper> _layout(Bazar bazar, Paper Function() newPaper) {
  final pages = [newPaper()];
  Paper page() => pages.last;
  final left = page().margin;
  final width = page().contentWidth;
  const size = 11.5;
  const padding = 8.0;

  /// Starts a new page when [height] does not fit. Returns whether it did.
  bool reserve(double height) {
    if (page().fits(height)) return false;
    pages.add(newPaper());
    return true;
  }

  /// Draws the cells of one row and returns the height of the item's name.
  double row(
    String number,
    String item,
    String quantity,
    String price,
    String total, {
    Color? color,
    bool isHead = false,
  }) {
    double cell(
      String value,
      double from,
      double to, {
      TextAlign align = TextAlign.right,
      Color? own,
      bool isBold = false,
      int maxLines = 1,
    }) => page().text(
      value,
      left: left + padding + from * (width - 2 * padding),
      width: (to - from) * (width - 2 * padding),
      size: size,
      color: color ?? own ?? PaperInk.text,
      isBold: isHead || isBold,
      align: align,
      maxLines: maxLines,
    );
    cell(number, 0, .07, align: TextAlign.left, own: PaperInk.muted);
    cell(quantity, .41, .59);
    cell(price, .6, .78);
    cell(total, .79, 1, isBold: true);
    return cell(item, .07, .4, align: TextAlign.left, maxLines: 3);
  }

  void head() {
    page()
      ..rect(left, page().y, width, 27, PaperInk.brand, radius: 6)
      ..y += 5;
    row(
      '#',
      'Item'.tr,
      'Quantity'.tr,
      'Price'.tr,
      'Total'.tr,
      color: Colors.white,
      isHead: true,
    );
    page().y += 29;
  }

  final first = bazar.first.$1;
  page().letterhead('Bazar bill'.tr);
  final facts = [
    ('Space'.tr, first.spaceName.trName),
    ('Date'.tr, formatDate('EEE, d MMM yyyy', first.day)),
    if (bazar.length == 1 && first.name != null) ('List name'.tr, first.name!),
  ];
  for (final (label, value) in facts) {
    page()
      ..text(label, width: 90, size: size, color: PaperInk.muted)
      ..text(
        value,
        left: left + 90,
        width: width - 90,
        size: size,
        isBold: true,
      )
      ..y += 19;
  }
  page().y += 10;

  for (final (list, items) in bazar) {
    reserve(110);
    if (bazar.length > 1) {
      page()
        ..text(
          list.name ?? 'Bazar'.tr,
          width: width * .6,
          size: 13.5,
          isBold: true,
        )
        ..text(
          Money.format(list.totalMinor),
          left: left + width * .6,
          width: width * .4 - padding,
          size: 13.5,
          isBold: true,
          align: TextAlign.right,
        )
        ..y += 24;
    }
    head();
    for (final (index, i) in items.indexed) {
      // Room for a name of three lines.
      if (reserve(62)) head();
      final height = row(
        '${index + 1}'.localDigits,
        i.name,
        '${Quantity.format(i.quantityMilli).localDigits} ${i.unit.label}',
        i.isBought ? Money.format(i.unitPriceMinor!) : '—',
        i.isBought ? Money.format(i.totalMinor) : '—',
        color: i.isBought ? null : PaperInk.muted,
      );
      page()
        ..y += height + 5
        ..rect(left, page().y, width, 1, PaperInk.line)
        ..y += 7;
    }
    page().y += bazar.length > 1 ? 16 : 6;
  }

  reserve(62);
  final open = bazar.expand((b) => b.$2).where((i) => !i.isBought).length;
  page()
    ..rect(
      left + width * .4,
      page().y,
      width * .6,
      38,
      PaperInk.tint,
      radius: 8,
    )
    ..y += 7
    ..text(
      bazar.length > 1 ? 'Whole day'.tr : 'Total'.tr,
      left: left + width * .4 + 12,
      width: width * .25,
      size: 17,
      isBold: true,
    )
    ..text(
      Money.format(bazar.fold(0, (sum, b) => sum + b.$1.totalMinor)),
      left: left + width * .6,
      width: width * .4 - padding,
      size: 17,
      color: PaperInk.accent,
      isBold: true,
      align: TextAlign.right,
    );
  if (open > 0) {
    page().text(
      'Still to buy: {count}'.trArgs({'count': open}),
      width: width * .38,
      size: 10.5,
      color: PaperInk.muted,
    );
  }
  page().y += 38;
  return pages;
}
