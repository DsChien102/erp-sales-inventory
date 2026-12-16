import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_list_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_list_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f4_samples.dart';

void main() {
  group('ReceiptListCubit', () {
    test('load_all_once_no_supplier_param', () async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      final cubit = ReceiptListCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.load();

      expect(repo.listCallCount, 1);
      expect(repo.lastListSupplierId, isNull);
      expect(repo.lastListLimit, 200);
      expect(repo.formOptionsCallCount, 0);
      expect(cubit.state.status, ReceiptListStatus.ready);
      expect(cubit.state.openCount, 5);
    });

    test('suppliers_in_first_seen_order_with_counts', () async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      final cubit = ReceiptListCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state.suppliers, [
        (id: kSupAv, name: 'Công ty TNHH Thú y An Việt', count: 2),
        (id: kSupMd, name: 'Đại lý Thuốc thú y Minh Dũng', count: 1),
        (id: kSupPn, name: 'Công ty CP Dược thú y Phương Nam', count: 1),
        (id: kSupLe, name: 'Mua lẻ / khác', count: 1),
      ]);
    });

    test('set_supplier_filters_client_side', () async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      final cubit = ReceiptListCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.load();
      cubit.setSupplier(kSupAv);

      expect(repo.listCallCount, 1);
      expect(cubit.state.visible.length, 2);
      expect(cubit.state.openCount, 5);
      expect(cubit.state.selectedSupplierName, 'Công ty TNHH Thú y An Việt');
    });

    test('search_no_doc_supplier', () async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      final cubit = ReceiptListCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.load();

      cubit.setQuery('1128');
      expect(cubit.state.visible.map((e) => e.receiptNo), ['PN-261128-02']);

      cubit.setQuery('minh dung');
      expect(cubit.state.visible.map((e) => e.receiptNo), ['PN-261128-02']);

      cubit.setQuery('0001498');
      expect(cubit.state.visible.map((e) => e.receiptNo), ['PN-261201-01']);

      cubit.clearFilters();
      expect(cubit.state.visible.length, 5);
      expect(cubit.state.supplierId, isNull);
      expect(cubit.state.query, '');
    });

    test('initial_supplier_preselected', () async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      final cubit = ReceiptListCubit(
        repository: repo,
        initialSupplierId: kSupAv,
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state.visible.length, 2);
      expect(cubit.state.selectedSupplierName, 'Công ty TNHH Thú y An Việt');
      expect(repo.formOptionsCallCount, 0);
    });

    test('supplier_without_receipts_fetches_name', () async {
      const emptySupId = '00000000-0000-4000-8000-000000000199';
      final repo = FakeGoodsReceiptRepository(
        rows: t7f4Receipts.where((r) => r.supplierId != kSupPn).toList(),
      );
      addTearDown(repo.dispose);
      final cubit = ReceiptListCubit(
        repository: repo,
        initialSupplierId: kSupPn,
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(repo.formOptionsCallCount, 1);
      expect(
        cubit.state.supplierNameFallback,
        'Công ty CP Dược thú y Phương Nam',
      );
      expect(
        cubit.state.selectedSupplierName,
        'Công ty CP Dược thú y Phương Nam',
      );
      expect(cubit.state.suppliers.last, (
        id: kSupPn,
        name: 'Công ty CP Dược thú y Phương Nam',
        count: 0,
      ));

      // Error in formOptions => fallback null, page still ready
      final errRepo = FakeGoodsReceiptRepository(
        rows: t7f4Receipts,
        formOptionsError: const AppException(AppErrorCode.network),
      );
      addTearDown(errRepo.dispose);
      final cubit2 = ReceiptListCubit(
        repository: errRepo,
        initialSupplierId: emptySupId,
      );
      addTearDown(cubit2.close);
      await cubit2.load();
      expect(cubit2.state.status, ReceiptListStatus.ready);
      expect(cubit2.state.supplierNameFallback, isNull);
    });

    test('empty_status', () async {
      final repo = FakeGoodsReceiptRepository(rows: const []);
      addTearDown(repo.dispose);
      final cubit = ReceiptListCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.load();
      expect(cubit.state.status, ReceiptListStatus.empty);
    });

    test('load_error', () async {
      final repo = FakeGoodsReceiptRepository(
        listError: const AppException(AppErrorCode.network),
      );
      addTearDown(repo.dispose);
      final cubit = ReceiptListCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.load();
      expect(cubit.state.status, ReceiptListStatus.loadError);
    });

    test('recorded_triggers_refresh_keeping_view', () async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      final cubit = ReceiptListCubit(
        repository: repo,
        initialSupplierId: kSupAv,
      );
      addTearDown(cubit.close);

      await cubit.load();
      cubit.setQuery('261201');

      final emittedStatuses = <ReceiptListStatus>[];
      final sub = cubit.stream.listen((s) => emittedStatuses.add(s.status));
      addTearDown(sub.cancel);

      repo.rows = [t7f4NewRowPn02, ...t7f4Receipts];
      repo.emitRecorded(kReceiptPn02);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(repo.listCallCount, 2);
      expect(emittedStatuses, isNot(contains(ReceiptListStatus.loading)));
      expect(cubit.state.supplierId, kSupAv);
      expect(cubit.state.query, '261201');
      expect(cubit.state.visible.first.receiptNo, 'PN-261201-02');
    });

    test('close_cancels_subscription', () async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      final cubit = ReceiptListCubit(repository: repo);
      await cubit.load();
      await cubit.close();

      repo.emitRecorded(kReceiptPn02);
      await Future<void>.delayed(Duration.zero);
      expect(repo.listCallCount, 1);
    });
  });
}
