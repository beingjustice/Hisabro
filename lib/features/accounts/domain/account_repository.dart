import 'account.dart';

abstract interface class AccountRepository {
  /// Accounts with their current balance, updated on every change.
  Stream<List<Account>> watchAll();

  Future<void> create({
    required String name,
    required AccountType type,
    required int openingBalanceMinor,
  });

  /// A new [balanceMinor] moves the opening balance, so the account shows that
  /// amount now. Null leaves the balance alone.
  Future<void> update(
    String id, {
    required String name,
    required AccountType type,
    int? balanceMinor,
  });
}
