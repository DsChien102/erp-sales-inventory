import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/return_exchange_repository.dart';
import 'package:erp/features/sales/data/sales_cancellation_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/data/sales_payment_repository.dart';
import 'package:erp/features/sales/data/sales_receipt_repository.dart';
import 'package:erp/features/sales/presentation/pages/sales_order_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../iam/support/iam_test_session.dart';
import '../../receivable/presentation/receivable_test_harness.dart' show loadInterFont;
import '../support/fake_return_exchange_repository.dart';
import '../support/fake_sales_cancellation_repository.dart';
import '../support/fake_sales_order_repository.dart';
import '../support/fake_sales_payment_repository.dart';
import '../support/fake_sales_receipt_repository.dart';

void main() {
  setUpAll(() async {
    await loadInterFont();
  });

  setUp(() async {
    await GetIt.instance.reset();
    final detail = _sampleDetail();
    GetIt.instance.registerSingleton<SalesOrderRepository>(_OrderRepo(detail));
    GetIt.instance.registerSingleton<SalesReceiptRepository>(
      FakeSalesReceiptRepository(),
    );
    GetIt.instance.registerSingleton<SalesPaymentRepository>(
      _PaymentRepo(detail),
    );
    GetIt.instance.registerSingleton<SalesCancellationRepository>(
      FakeSalesCancellationRepository(),
    );
    GetIt.instance.registerSingleton<ReturnExchangeRepository>(
      FakeReturnExchangeRepository(),
    );
    GetIt.instance.registerSingleton<SessionController>(
      testSessionController(
        tenantId: 'tenant-demo',
        userId: 'user-demo',
        activeStoreId: 'store-1',
      ),
    );
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('back without stack goes to orders', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/sales/orders/order-1',
      routes: [
        GoRoute(
          path: '/orders',
          builder: (_, _) => const Scaffold(
            key: Key('stub_orders_page'),
            body: Text('Danh sách đơn hàng'),
          ),
        ),
        GoRoute(
          path: '/sales/orders/:orderId',
          builder: (_, state) => SalesOrderDetailPage(
            orderId: state.pathParameters['orderId']!,
          ),
        ),
        GoRoute(
          path: '/sales/orders/:orderId/returns/new',
          builder: (_, _) => const Scaffold(body: Text('Tạo đổi/trả')),
        ),
        GoRoute(
          path: '/sales/orders/:orderId/returns/:rid/detail',
          builder: (_, _) => const Scaffold(body: Text('Chi tiết đổi/trả')),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: VTheme.lightTheme,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg08_order_detail_page')), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_order_detail_back')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('stub_orders_page')), findsOneWidget);
  });
}

SalesOrderDetailDto _sampleDetail() {
  final at = DateTime.utc(2026, 11, 22, 3, 32);
  return SalesOrderDetailDto(
    order: const SalesOrderDto(
      salesOrderId: 'order-1',
      orderNumber: 'DH-000130',
      version: 1,
      lifecycleStatus: SalesOrderLifecycleStatus.completed,
      lockStatus: SalesOrderLockStatus.unlocked,
      total: MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
    ),
    committedAt: at,
    store: const StoreSnapshotDto(
      storeId: 'store-1',
      storeCode: 'HCM-01',
      displayName: 'Cửa hàng 1',
    ),
    seller: const ActorSnapshotDto(actorId: 'u1', displayName: 'Phạm Thu Hà'),
    customer: const CustomerSnapshotDto(
      customerId: 'c2',
      displayName: 'Nguyễn Văn Hùng',
      phoneNumber: '0912345678',
    ),
    lines: const [
      SalesOrderLineDto(
        lineId: 'l1',
        product: ProductSnapshotDto(
          productId: 'p1',
          sku: 'AMOX',
          displayName: 'Amoxicillin 500mg',
        ),
        unit: ProductUnitSnapshotDto(
          productUnitId: 'u1',
          unitCode: 'BOX',
          unitName: 'Hộp',
        ),
        quantity: QuantityDto(quantityMicros: 2 * QuantityDto.scale),
        unitPrice: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
        lineTotal: MoneyDto(amountMinor: 250000, currencyCode: 'VND'),
      ),
    ],
    currentReceiptId: 'receipt-1',
  );
}

final class _OrderRepo extends FakeSalesOrderRepository {
  _OrderRepo(this.detail);
  final SalesOrderDetailDto detail;

  @override
  SalesOrderDetailDto? get detailResult => detail;

  @override
  SalesOrderTimelineDto? get timelineResult => SalesOrderTimelineDto(
        salesOrderId: detail.order.salesOrderId,
        entries: const [],
      );

  @override
  SalesOrderReturnSummaryDto? get returnSummaryResult =>
      SalesOrderReturnSummaryDto(
        salesOrderId: detail.order.salesOrderId,
        returns: const [],
      );

  @override
  AvailablePostSaleActionsDto? get actionsResult =>
      const AvailablePostSaleActionsDto(
        canCancel: false,
        canReturnExchange: true,
      );
}

final class _PaymentRepo extends FakeSalesPaymentRepository {
  _PaymentRepo(this.detail);
  final SalesOrderDetailDto detail;

  @override
  SalesOrderPaymentSummaryDto? get summaryResult => SalesOrderPaymentSummaryDto(
        status: SalesSettlementStatus.paid,
        orderTotal: detail.order.total,
        paidTotal: detail.order.total,
        outstandingTotal: const MoneyDto(amountMinor: 0, currencyCode: 'VND'),
      );
}
