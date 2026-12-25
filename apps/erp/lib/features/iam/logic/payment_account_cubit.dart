import 'package:equatable/equatable.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/payment_account.dart';
import '../data/payment_account_repository.dart';

enum PaymentAccountStatus { loading, ready, failure }

final class PaymentAccountState extends Equatable {
  const PaymentAccountState({
    this.status = PaymentAccountStatus.loading,
    this.account,
    this.saving = false,
    this.errorMessage,
  });

  final PaymentAccountStatus status;
  final PaymentAccount? account;
  final bool saving;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, account, saving, errorMessage];
}

enum PaymentAccountSaveResult { saved, stateChanged, failed }

final class PaymentAccountCubit extends Cubit<PaymentAccountState> {
  PaymentAccountCubit({required PaymentAccountRepository repository})
    : _repository = repository,
      super(const PaymentAccountState());

  final PaymentAccountRepository _repository;

  Future<void> load() async {
    emit(const PaymentAccountState());
    try {
      final account = await _repository.get();
      if (isClosed) return;
      emit(PaymentAccountState(status: PaymentAccountStatus.ready, account: account));
    } on AppException catch (e) {
      if (isClosed) return;
      emit(
        PaymentAccountState(
          status: PaymentAccountStatus.failure,
          errorMessage: e.userMessage(),
        ),
      );
    }
  }

  Future<PaymentAccountSaveResult> save({
    required String bankBin,
    required String accountNumber,
    required String accountName,
  }) async {
    if (state.saving) return PaymentAccountSaveResult.failed;
    final current = state.account;
    emit(
      PaymentAccountState(
        status: PaymentAccountStatus.ready,
        account: current,
        saving: true,
      ),
    );
    try {
      final saved = await _repository.save(
        bankBin: bankBin,
        accountNumber: accountNumber,
        accountName: accountName,
        expectedVersion: current?.version ?? 0,
      );
      if (!isClosed) {
        emit(PaymentAccountState(status: PaymentAccountStatus.ready, account: saved));
      }
      return PaymentAccountSaveResult.saved;
    } on AppException catch (e) {
      if (!isClosed) {
        emit(
          PaymentAccountState(
            status: PaymentAccountStatus.ready,
            account: current,
            errorMessage: e.userMessage(),
          ),
        );
      }
      return e.isStateChanged
          ? PaymentAccountSaveResult.stateChanged
          : PaymentAccountSaveResult.failed;
    }
  }
}
