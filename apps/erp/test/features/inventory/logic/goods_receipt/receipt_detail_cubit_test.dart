import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_detail_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_detail_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f4_samples.dart';

void main() {
  group('ReceiptDetailCubit', () {
    test('detail_context_invalid_is_not_found', () async {
      final repo = FakeGoodsReceiptRepository(
        detailError: const AppException(InventoryErrorCode.contextInvalid),
      );
      addTearDown(repo.dispose);
      final cubit = ReceiptDetailCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.load(kReceiptPn01);
      expect(cubit.state.status, ReceiptDetailStatus.notFound);
    });

    test('detail_not_found_code', () async {
      final repo = FakeGoodsReceiptRepository(
        detailError: const AppException(AppErrorCode.notFound),
      );
      addTearDown(repo.dispose);
      final cubit = ReceiptDetailCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.load(kReceiptPn01);
      expect(cubit.state.status, ReceiptDetailStatus.notFound);
    });

    test('detail_network_error_is_load_error', () async {
      final repo = FakeGoodsReceiptRepository(
        detailError: const AppException(AppErrorCode.network),
      );
      addTearDown(repo.dispose);
      final cubit = ReceiptDetailCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.load(kReceiptPn01);
      expect(cubit.state.status, ReceiptDetailStatus.loadError);
    });

    test('detail_bad_uuid_no_rpc', () async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      final cubit = ReceiptDetailCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.load('abc');
      expect(cubit.state.status, ReceiptDetailStatus.notFound);
      expect(repo.getCallCount, 0);
    });

    test('detail_retry_reloads_same_id', () async {
      final repo = FakeGoodsReceiptRepository(
        detailError: const AppException(AppErrorCode.network),
      );
      addTearDown(repo.dispose);
      final cubit = ReceiptDetailCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.load(kReceiptPn01);
      expect(cubit.state.status, ReceiptDetailStatus.loadError);

      repo.detailError = null;
      await cubit.retry();
      expect(repo.getCallCount, 2);
      expect(repo.lastGetId, kReceiptPn01);
      expect(cubit.state.status, ReceiptDetailStatus.ready);
      expect(cubit.state.receipt, t7f4DetailPn01);
    });
  });
}
