import 'package:equatable/equatable.dart';

/// Tài khoản nhận tiền của tổ chức (`iam.tenant_payment_accounts`).
final class PaymentAccount extends Equatable {
  const PaymentAccount({
    required this.bankBin,
    required this.accountNumber,
    required this.accountName,
    required this.version,
  });

  factory PaymentAccount.fromJson(Map<String, dynamic> json) => PaymentAccount(
    bankBin: json['bank_bin'] as String,
    accountNumber: json['account_number'] as String,
    accountName: json['account_name'] as String,
    version: (json['version'] as num).toInt(),
  );

  final String bankBin;
  final String accountNumber;
  final String accountName;
  final int version;

  @override
  List<Object?> get props => [bankBin, accountNumber, accountName, version];
}
