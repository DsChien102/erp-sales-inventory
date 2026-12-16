import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/data/reports/reports_repository.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/reports/movement_detail_page.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/movement_meter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

MovementDetail _sampleMovement({
  bool lotTracked = true,
  String? lotCode = 'DH2509',
  num delta = -13,
  num before = 68,
  num after = 55,
  int? valueAmount = -2392000,
  MovementSource? source,
}) =>
    MovementDetail(
      movementId: 'm1',
      product: StockCardProduct(
        productId: lotTracked ? 'nob' : 'amx',
        name: lotTracked ? 'Nobivac DHPPi' : 'Amox 500',
        code: 'SP-000184',
        uom: 'hộp',
        isLotTracked: lotTracked,
      ),
      lotCode: lotCode,
      movementKind: delta < 0 ? 'SALE' : 'RECEIPT',
      intentType: delta < 0 ? 'SALES_ORDER' : 'GOODS_RECEIPT',
      quantityDelta: delta,
      beforeQty: before,
      afterQty: after,
      businessDate: DateTime(2026, 11, 25),
      recordedAt: DateTime(2026, 11, 25, 15, 22),
      actorName: 'Lê Quốc Bảo',
      valueAmount: valueAmount,
      source: source ??
          const MovementSource(
            kind: 'RECEIPT',
            docCode: 'PN-261128-02',
            receiptId: 'r1',
          ),
    );

class _FakeReportsRepository implements ReportsRepository {
  _FakeReportsRepository({this.onDetail});

  Future<MovementDetail> Function(String id)? onDetail;

  @override
  Future<MovementDetail> movementDetail(String movementId) async {
    if (onDetail != null) return onDetail!(movementId);
    return _sampleMovement();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pumpMovement(
  WidgetTester tester, {
  required Size size,
  required bool isDialog,
  required _FakeReportsRepository repo,
  VoidCallback? onBack,
  ValueChanged<String>? onPush,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/warehouse/movements/m1',
    routes: [
      GoRoute(
        path: '/warehouse/movements/:id',
        builder: (_, state) => RepositoryProvider<ReportsRepository>.value(
          value: repo,
          child: InventorySubrouteScope(
            isDialog: isDialog,
            maxWidth: 640,
            child: Scaffold(
              body: Center(
                child: MovementDetailPage(
                  movementId: state.pathParameters['id']!,
                  onBack: onBack,
                ),
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/warehouse/receipts/:id',
        builder: (_, state) {
          onPush?.call(state.uri.toString());
          return Scaffold(body: Text('RECEIPT:${state.pathParameters['id']}'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
  );
  await tester.pump();
}

void main() {
  group('Web dialog MovementDetail (640)', () {
    testWidgets('hero_before_after_pill_and_three_steps', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpMovement(
        tester,
        size: const Size(1280, 800),
        isDialog: true,
        repo: repo,
      );
      await tester.pumpAndSettle();

      expect(find.text('68'), findsOneWidget);
      expect(find.text('−13 hộp'), findsOneWidget);
      expect(find.text('55'), findsOneWidget);
      expect(find.text('hộp · Lô DH2509'), findsOneWidget);
      expect(find.text('NGUỒN'), findsOneWidget);
      expect(find.text('Giao dịch nguồn được hoàn tất'), findsOneWidget);
      expect(find.text('Đã ghi nhận kho'), findsOneWidget);
      expect(find.text('Tồn giảm 13 hộp'), findsOneWidget);
      expect(find.text('Số dư sau biến động: 55 hộp'), findsOneWidget);
    });

    testWidgets('dl_rows_value_dropped_when_null', (tester) async {
      final repo = _FakeReportsRepository(
        onDetail: (_) async => _sampleMovement(valueAmount: null),
      );
      await _pumpMovement(
        tester,
        size: const Size(1280, 800),
        isDialog: true,
        repo: repo,
      );
      await tester.pumpAndSettle();

      expect(find.text('Ngày nghiệp vụ'), findsOneWidget);
      expect(find.text('Ngày ghi nhận'), findsOneWidget);
      expect(find.text('Người thực hiện'), findsOneWidget);
      expect(find.text('Tác động giá trị'), findsNothing);
    });

    testWidgets('open_source_hidden_when_route_null', (tester) async {
      final repo = _FakeReportsRepository(
        onDetail: (_) async => _sampleMovement(
          source: const MovementSource(kind: 'OTHER', docCode: 'KHAC-1'),
        ),
      );
      await _pumpMovement(
        tester,
        size: const Size(1280, 800),
        isDialog: true,
        repo: repo,
      );
      await tester.pumpAndSettle();

      expect(find.text('Mở phiếu gốc'), findsNothing);
    });

    testWidgets('open_source_pushes_route', (tester) async {
      String? pushed;
      final repo = _FakeReportsRepository();
      await _pumpMovement(
        tester,
        size: const Size(1280, 800),
        isDialog: true,
        repo: repo,
        onPush: (loc) => pushed = loc,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mở phiếu gốc'));
      await tester.pumpAndSettle();
      expect(pushed, '/warehouse/receipts/r1');
    });

    testWidgets('close_calls_back', (tester) async {
      var closed = false;
      final repo = _FakeReportsRepository();
      await _pumpMovement(
        tester,
        size: const Size(1280, 800),
        isDialog: true,
        repo: repo,
        onBack: () => closed = true,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Đóng'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
    });

    testWidgets('loading_frame_and_error_retry', (tester) async {
      var fail = true;
      final repo = _FakeReportsRepository(
        onDetail: (_) async {
          if (fail) throw const AppException('NET', serverMessage: 'Lỗi mạng');
          return _sampleMovement();
        },
      );
      await _pumpMovement(
        tester,
        size: const Size(1280, 800),
        isDialog: true,
        repo: repo,
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Không tải được chi tiết biến động.'),
        findsOneWidget,
      );
      fail = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('68'), findsOneWidget);
    });
  });

  group('iPhone MovementDetail (390)', () {
    testWidgets('card_signed_qty_success_when_in_and_meter_present', (tester) async {
      final repo = _FakeReportsRepository(
        onDetail: (_) async => _sampleMovement(
          delta: 30,
          before: 55,
          after: 85,
          valueAmount: 5640000,
        ),
      );
      await _pumpMovement(
        tester,
        size: const Size(390, 844),
        isDialog: false,
        repo: repo,
      );
      await tester.pumpAndSettle();

      final ctx = tester.element(find.byType(MovementDetailPage));
      final qtyText = tester.widget<Text>(find.text('+30 hộp'));
      expect(qtyText.style?.color, ctx.vColors.success);
      expect(find.byType(MovementMeter), findsOneWidget);
    });

    testWidgets('group_no_lot_row_when_untracked', (tester) async {
      final repo = _FakeReportsRepository(
        onDetail: (_) async =>
            _sampleMovement(lotTracked: false, lotCode: null),
      );
      await _pumpMovement(
        tester,
        size: const Size(390, 844),
        isDialog: false,
        repo: repo,
      );
      await tester.pumpAndSettle();

      expect(find.text('Lô'), findsNothing);
      expect(find.text('Amox 500'), findsOneWidget);
    });

    testWidgets('link_row_opens_source_and_hidden_when_null', (tester) async {
      String? pushed;
      final repo = _FakeReportsRepository();
      await _pumpMovement(
        tester,
        size: const Size(390, 844),
        isDialog: false,
        repo: repo,
        onPush: (loc) => pushed = loc,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mở phiếu gốc'));
      await tester.pumpAndSettle();
      expect(pushed, '/warehouse/receipts/r1');
    });

    testWidgets('link_hidden_when_route_null', (tester) async {
      final repo = _FakeReportsRepository(
        onDetail: (_) async => _sampleMovement(
          source: const MovementSource(kind: 'OTHER', docCode: 'KHAC-1'),
        ),
      );
      await _pumpMovement(
        tester,
        size: const Size(390, 844),
        isDialog: false,
        repo: repo,
      );
      await tester.pumpAndSettle();

      expect(find.text('Mở phiếu gốc'), findsNothing);
    });
  });
}
