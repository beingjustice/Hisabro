// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Account _$AccountFromJson(Map<String, dynamic> json) => _Account(
  id: json['id'] as String,
  name: json['name'] as String,
  type: $enumDecode(_$AccountTypeEnumMap, json['type']),
  openingBalanceMinor: (json['openingBalanceMinor'] as num).toInt(),
  balanceMinor: (json['balanceMinor'] as num).toInt(),
);

Map<String, dynamic> _$AccountToJson(_Account instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'type': _$AccountTypeEnumMap[instance.type]!,
  'openingBalanceMinor': instance.openingBalanceMinor,
  'balanceMinor': instance.balanceMinor,
};

const _$AccountTypeEnumMap = {
  AccountType.cash: 'cash',
  AccountType.bank: 'bank',
  AccountType.mobileWallet: 'mobileWallet',
  AccountType.card: 'card',
};
