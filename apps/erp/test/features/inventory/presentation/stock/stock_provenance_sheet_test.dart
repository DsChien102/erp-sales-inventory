import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/presentation/stock/stock_provenance_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/t7f1_samples.dart';

Future<void> _openProvenance(
  WidgetTester tester, {
  required StockDetail detail,
  VoidCallback? onOpenReceipt,
  VoidCallback? onOpenStockCard,
  List<String>? pushed,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: ElevatedButton(
            onPressed: () {
              final r = GoRouter.of(context);
              StockProvenanceSheet.show(
                context: context,
                detail: detail,
                onOpenReceipt: onOpenReceipt ??
                    () => r.push('/warehouse/receipts/${detail.latestMovement!.intentId}'),
                onOpenStockCard: onOpenStockCard ??
                    () => r.push('/warehouse/reports/stock/${detail.productId}?back=stock'),
              );
            },
            child: const Text('Mở sheet nguồn'),
          ),
        ),
      ),
      GoRoute(
        path: '/warehouse/receipts/:id',
        builder: (_, state) {
          pushed?.add(state.uri.toString());
          return const Scaffold(body: Text('Chi tiết phiếu nhận'));
        },
      ),
      GoRoute(
        path: '/warehouse/reports/stock/:id',
        builder: (_, state) {
          pushed?.add(state.uri.toString());
          return const Scaffold(body: Text('Thẻ kho'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Mở sheet nguồn'));
  await tester.pumpAndSettle();
}

void main() {
  group('StockProvenanceSheet (390x844)', () {
    testWidgets('provenance_receipt_row', (tester) async {
      final pushed = <String>[];
      await _openProvenance(
        tester,
        detail: t7f2Details['nob']!,
        pushed: pushed,
      );

      expect(find.text('Nguồn và thời điểm cập nhật'), findsOneWidget);
      expect(find.text('Nobivac DHPPi · Kho chính'), findsOneWidget);
      expect(find.text('Nhận hàng gần nhất'), findsOneWidget);
      expect(find.text('01/12/2026 · +35 hộp'), findsOneWidget);
      final receiptRow = find.byKey(const Key('provenance_open_receipt'));
      expect(receiptRow, findsOneWidget);

      await tester.tap(receiptRow);
      await tester.pumpAndSettle();
      expect(find.byType(StockProvenanceSheet), findsNothing);
      expect(find.text('Chi tiết phiếu nhận'), findsOneWidget);
      expect(pushed, contains('/warehouse/receipts/gr-261201-01'));
    });

    testWidgets('provenance_sale_row_not_tappable', (tester) async {
      await _openProvenance(tester, detail: t7f2Details['rc']!);

      expect(find.text('Xuất bán gần nhất'), findsOneWidget);
      expect(find.byKey(const Key('provenance_open_receipt')), findsNothing);
      expect(find.text('Mở phiếu nhận'), findsNothing);
    });

    testWidgets('provenance_stock_card_button', (tester) async {
      final pushed = <String>[];
      await _openProvenance(
        tester,
        detail: t7f2Details['nob']!,
        pushed: pushed,
      );

      await tester.tap(find.text('Xem thẻ kho và lịch sử'));
      await tester.pumpAndSettle();
      expect(find.byType(StockProvenanceSheet), findsNothing);
      expect(pushed, contains('/warehouse/reports/stock/nob?back=stock'));
    });
  });
}
