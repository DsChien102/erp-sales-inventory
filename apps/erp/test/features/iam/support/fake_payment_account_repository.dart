import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/iam/data/models/payment_account.dart';
import 'package:erp/features/iam/data/payment_account_repository.dart';

const samplePaymentAccount = PaymentAccount(
  bankBin: '970436',
  accountNumber: '0071001234567',
  accountName: 'MOSAIC RETAIL DEMO',
  version: 1,
);

class FakePaymentAccountRepository implements PaymentAccountRepository {
  FakePaymentAccountRepository({this.account, this.getError, this.saveError});

  PaymentAccount? account;
  AppException? getError;
  AppException? saveError;
  int getCalls = 0;
  final saveVersions = <int>[];

  @override
  Future<PaymentAccount?> get() async {
    getCalls++;
    if (getError != null) throw getError!;
    return account;
  }

  @override
  Future<PaymentAccount> save({
    required String bankBin,
    required String accountNumber,
    required String accountName,
    required int expectedVersion,
  }) async {
    saveVersions.add(expectedVersion);
    if (saveError != null) throw saveError!;
    return account = PaymentAccount(
      bankBin: bankBin,
      accountNumber: accountNumber,
      accountName: accountName,
      version: expectedVersion + 1,
    );
  }
}
