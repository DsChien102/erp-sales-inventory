import 'package:equatable/equatable.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/vietqr/vietqr_payload.dart';
import 'package:erp/features/iam/data/models/payment_account.dart';
import 'package:erp/features/iam/data/payment_account_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum SalesTransferAccountStatus { loading, ready, missing, failure }

final class SalesTransferAccountState extends Equatable {
  const SalesTransferAccountState(this.status, {this.account});

  final SalesTransferAccountStatus status;
  final PaymentAccount? account;

  @override
  List<Object?> get props => [status, account];
}

/// Tài khoản nhận tiền cho khung QR ở Thanh toán / Quyết toán đổi trả.
/// Lỗi ở đây chỉ làm mất mã QR, không chặn bán hàng.
final class SalesTransferAccountCubit extends Cubit<SalesTransferAccountState> {
  SalesTransferAccountCubit({
    required PaymentAccountRepository repository,
    required this.canSetUp,
  }) : _repository = repository,
       super(const SalesTransferAccountState(SalesTransferAccountStatus.loading));

  final PaymentAccountRepository _repository;

  /// Chỉ Chủ được sửa tài khoản nhận tiền.
  final bool canSetUp;

  Future<void> load() async {
    emit(const SalesTransferAccountState(SalesTransferAccountStatus.loading));
    try {
      final account = await _repository.get();
      if (isClosed) return;
      emit(
        account == null
            ? const SalesTransferAccountState(SalesTransferAccountStatus.missing)
            : SalesTransferAccountState(SalesTransferAccountStatus.ready, account: account),
      );
    } on AppException {
      if (isClosed) return;
      emit(const SalesTransferAccountState(SalesTransferAccountStatus.failure));
    }
  }
}

/// Nội dung chuyển khoản lúc thanh toán: đơn chưa có mã nên dùng SĐT khách.
String checkoutTransferContent({required bool isWalkIn, String? phone}) {
  if (isWalkIn) return 'Thanh toan khach le';
  final digits = (phone ?? '').replaceAll(RegExp('[^0-9]'), '');
  return digits.isEmpty
      ? 'Thanh toan don hang'
      : VietQrPayload.sanitizeContent('Thanh toan $digits');
}

/// Đổi/trả đã có mã đơn. Quá 25 ký tự thì chỉ giữ mã, không cắt cụt mã.
String returnTransferContent(String orderNumber) {
  final full = 'Thanh toan $orderNumber';
  return VietQrPayload.sanitizeContent(
    full.length <= VietQrPayload.maxContentLength ? full : orderNumber,
  );
}
