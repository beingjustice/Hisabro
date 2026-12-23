// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TxCategory _$TxCategoryFromJson(Map<String, dynamic> json) => _TxCategory(
  id: json['id'] as String,
  name: json['name'] as String,
  type: $enumDecode(_$TransactionTypeEnumMap, json['type']),
  iconKey: json['iconKey'] as String,
);

Map<String, dynamic> _$TxCategoryToJson(_TxCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$TransactionTypeEnumMap[instance.type]!,
      'iconKey': instance.iconKey,
    };

const _$TransactionTypeEnumMap = {
  TransactionType.expense: 'expense',
  TransactionType.income: 'income',
  TransactionType.transfer: 'transfer',
  TransactionType.moneyIn: 'moneyIn',
  TransactionType.moneyOut: 'moneyOut',
  TransactionType.returned: 'returned',
};

_TransactionEntry _$TransactionEntryFromJson(Map<String, dynamic> json) =>
    _TransactionEntry(
      id: json['id'] as String,
      type: $enumDecode(_$TransactionTypeEnumMap, json['type']),
      amountMinor: (json['amountMinor'] as num).toInt(),
      accountId: json['accountId'] as String,
      accountName: json['accountName'] as String,
      toAccountId: json['toAccountId'] as String?,
      toAccountName: json['toAccountName'] as String?,
      categoryId: json['categoryId'] as String?,
      categoryName: json['categoryName'] as String?,
      categoryIconKey: json['categoryIconKey'] as String?,
      debtId: json['debtId'] as String?,
      spaceId: json['spaceId'] as String?,
      spaceName: json['spaceName'] as String?,
      person: json['person'] as String?,
      shoppingListId: json['shoppingListId'] as String?,
      receiptName: json['receiptName'] as String?,
      note: json['note'] as String,
      occurredAt: DateTime.parse(json['occurredAt'] as String),
    );

Map<String, dynamic> _$TransactionEntryToJson(_TransactionEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$TransactionTypeEnumMap[instance.type]!,
      'amountMinor': instance.amountMinor,
      'accountId': instance.accountId,
      'accountName': instance.accountName,
      'toAccountId': instance.toAccountId,
      'toAccountName': instance.toAccountName,
      'categoryId': instance.categoryId,
      'categoryName': instance.categoryName,
      'categoryIconKey': instance.categoryIconKey,
      'debtId': instance.debtId,
      'spaceId': instance.spaceId,
      'spaceName': instance.spaceName,
      'person': instance.person,
      'shoppingListId': instance.shoppingListId,
      'receiptName': instance.receiptName,
      'note': instance.note,
      'occurredAt': instance.occurredAt.toIso8601String(),
    };
