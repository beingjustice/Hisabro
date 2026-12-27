import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/l10n/l10n.dart';

part 'shopping.freezed.dart';

enum ShoppingUnit {
  kg('kg'),
  piece('pcs'),
  litre('litre'),
  dozen('dozen'),
  packet('packet');

  const ShoppingUnit(this._label);
  final String _label;
  String get label => _label.tr;
}

/// Quantities are held in thousandths, so 1.25 kg is 1250.
abstract final class Quantity {
  static final _pattern = RegExp(r'^\d{0,5}(\.\d{0,3})?$');

  static int? parse(String input) {
    final text = input.trim().latinDigits;
    if (!_pattern.hasMatch(text)) return null;
    final parts = text.split('.');
    final whole = parts[0].isEmpty ? 0 : int.parse(parts[0]);
    final fraction = parts.length == 2 ? parts[1].padRight(3, '0') : '000';
    final milli = whole * 1000 + int.parse(fraction);
    return milli > 0 ? milli : null;
  }

  static String format(int milli) {
    final fraction = (milli % 1000).toString().padLeft(3, '0');
    final trimmed = fraction.replaceFirst(RegExp(r'0+$'), '');
    return trimmed.isEmpty ? '${milli ~/ 1000}' : '${milli ~/ 1000}.$trimmed';
  }

  /// Price of [milli] units at [unitPriceMinor] each, rounded to one poisha.
  /// The repository's SQL uses the same formula.
  static int cost(int milli, int unitPriceMinor) =>
      (milli * unitPriceMinor + 500) ~/ 1000;
}

/// A part of the user's life with its own money, such as home or office.
@freezed
abstract class ShoppingSpace with _$ShoppingSpace {
  const ShoppingSpace._();

  const factory ShoppingSpace({
    required String id,
    required String name,
    required bool isDefault,

    /// Money left to spend. Negative when more was spent than came in.
    required int balanceMinor,

    /// Spending, bazar included.
    required int todayMinor,
    required int monthMinor,

    /// The name of an accent colour. Null for the usual one.
    String? color,

    /// The key of a picture, or [photoPrefix] and a file name. Null for the
    /// usual one.
    String? avatar,
  }) = _ShoppingSpace;

  static const photoPrefix = 'photo:';

  /// The file name of the user's own picture.
  String? get photoName => avatar != null && avatar!.startsWith(photoPrefix)
      ? avatar!.substring(photoPrefix.length)
      : null;
}

/// Shopping on one day in one space. A day can have several lists.
@freezed
abstract class ShoppingList with _$ShoppingList {
  const ShoppingList._();

  const factory ShoppingList({
    required String id,
    required String spaceId,
    required String spaceName,
    required DateTime day,
    required int totalMinor,
    required int itemCount,
    required int boughtCount,

    /// Account the bought items were paid from; null while nothing is bought.
    String? accountId,

    /// Tells apart the lists of one day. The usual list of a day has none.
    String? name,
  }) = _ShoppingList;

  bool get isRecorded => accountId != null;
}

@freezed
abstract class ShoppingItem with _$ShoppingItem {
  const ShoppingItem._();

  const factory ShoppingItem({
    String? id,
    required String name,
    required int quantityMilli,
    required ShoppingUnit unit,

    /// Null until the item is bought.
    int? unitPriceMinor,
  }) = _ShoppingItem;

  bool get isBought => unitPriceMinor != null;
  int get totalMinor => Quantity.cost(quantityMilli, unitPriceMinor ?? 0);
}

abstract interface class ShoppingRepository {
  Stream<List<ShoppingSpace>> watchSpaces(DateTime now);
  Future<void> createSpace(String name, {String? color, String? avatar});
  Future<void> updateSpace(
    String id, {
    required String name,
    required String? color,
    required String? avatar,
  });

  /// Removes the space and its lists. Its income and expenses move to the
  /// default space, which itself cannot be deleted.
  Future<void> deleteSpace(String id);

  Stream<List<ShoppingList>> watchMonth(String spaceId, DateTime month);
  Stream<ShoppingList?> watchList(String listId);
  Stream<List<ShoppingItem>> watchItems(String listId);

  /// The lists of one day, oldest first.
  Future<List<ShoppingList>> listsOn(String spaceId, DateTime day);
  Future<List<ShoppingItem>> items(String listId);

  /// Returns the id of the space's list for that day, creating it if needed.
  /// When the day has several, the one without a name comes first.
  Future<String> openDay(String spaceId, DateTime day);

  /// Adds a list, also when the day has one already, and returns its id.
  /// Without a [name], a further list of a day is given a number.
  Future<String> createList(String spaceId, DateTime day, {String name = ''});

  /// An empty [name] is only possible for one list of a day.
  Future<void> renameList(String listId, String name);

  Future<void> saveItem(String listId, ShoppingItem item);
  Future<void> deleteItem(String listId, String itemId);

  /// Changes the account the list's expense is paid from. The expense itself
  /// follows the bought total on its own.
  Future<void> payFrom(String listId, String accountId);

  /// Removes the list, its items and its recorded expense.
  Future<void> deleteList(String listId);
}
