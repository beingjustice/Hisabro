import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/l10n/l10n.dart';

part 'account.freezed.dart';
part 'account.g.dart';

enum AccountType {
  cash('Cash'),
  bank('Bank'),
  mobileWallet('Mobile wallet'),
  card('Card');

  const AccountType(this._label);
  final String _label;
  String get label => _label.tr;
}

@freezed
abstract class Account with _$Account {
  const factory Account({
    required String id,
    required String name,
    required AccountType type,
    required int openingBalanceMinor,
    required int balanceMinor,
  }) = _Account;

  factory Account.fromJson(Map<String, dynamic> json) =>
      _$AccountFromJson(json);
}
