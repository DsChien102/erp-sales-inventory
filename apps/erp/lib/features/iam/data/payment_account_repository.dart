import 'package:erp/core/supabase/supabase_rpc.dart';

import 'models/payment_account.dart';

class PaymentAccountRepository {
  PaymentAccountRepository({
    required SupabaseRpc rpc,
    required Future<String> Function() tenantId,
  }) : _rpc = rpc,
       _tenantId = tenantId;

  final SupabaseRpc _rpc;
  final Future<String> Function() _tenantId;

  /// `null` khi tổ chức chưa cài tài khoản nhận tiền.
  Future<PaymentAccount?> get() async {
    final row = await _rpc.firstRow(
      'iam',
      'get_payment_account',
      params: {'p_tenant_id': await _tenantId()},
    );
    return _parse(row);
  }

  Future<PaymentAccount> save({
    required String bankBin,
    required String accountNumber,
    required String accountName,
    required int expectedVersion,
  }) async {
    final row = await _rpc.firstRow(
      'iam',
      'save_payment_account',
      params: {
        'p_tenant_id': await _tenantId(),
        'p_bank_bin': bankBin,
        'p_account_number': accountNumber,
        'p_account_name': accountName,
        'p_expected_version': expectedVersion,
      },
    );
    return _parse(row)!;
  }

  static PaymentAccount? _parse(Map<String, dynamic> row) {
    final account = row['account'];
    if (account is! Map) return null;
    return PaymentAccount.fromJson(Map<String, dynamic>.from(account));
  }
}
