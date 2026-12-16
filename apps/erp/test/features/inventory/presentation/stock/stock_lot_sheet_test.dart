import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/presentation/stock/stock_lot_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f1_samples.dart';

Future<void> _openLotSheet(
  WidgetTester tester, {
  required StockLot lot,
  required String productName,
  required String uom,
  int? nearDays,
  VoidCallback? onAdjustExpired,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      home: Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () => StockLotSheet.show(
              context: context,
              lot: lot,
              productName: productName,
              uom: uom,
              nearDays: nearDays,
              today: DateTime(2026, 12, 1),
              onAdjustExpired: onAdjustExpired,
            ),
            child: const Text('Mở sheet lô'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở sheet lô'));
  await tester.pumpAndSettle();
}

void main() {
  group('StockLotSheet (390x844)', () {
    testWidgets('lot_sheet_near', (tester) async {
      final nob = t7f2Details['nob']!;
      await _openLotSheet(
        tester,
        lot: nob.lots.first, // DH2509
        productName: nob.name,
        uom: nob.uom,
        nearDays: 60,
      );

      expect(find.text('Lô DH2509'), findsOneWidget);
      expect(find.text('Nobivac DHPPi · HSD 30/12/2026'), findsOneWidget);
      final headline = tester.widget<Text>(find.text('Còn 29 ngày'));
      final colors = tester.element(find.text('Còn 29 ngày')).vColors;
      expect(headline.style?.color, colors.warning);
      expect(find.text('Cận hạn'), findsOneWidget);
      expect(find.text('Còn hạn'), findsOneWidget);
      expect(find.text('Cận hạn 31/10'), findsOneWidget);
      expect(find.text('Hết hạn 30/12'), findsOneWidget);
      expect(
        find.text('Hôm nay 01/12/2026 · vẫn đủ điều kiện bán theo chính sách hiện tại.'),
        findsOneWidget,
      );
      expect(find.text('50 hộp'), findsNWidgets(2));
      expect(find.text('Điều chỉnh lô hết hạn'), findsNothing);
    });

    testWidgets('lot_sheet_expired', (tester) async {
      final tylo = t7f2Details['tylo']!;
      var adjusted = false;
      await _openLotSheet(
        tester,
        lot: tylo.lots.first, // TY2408
        productName: tylo.name,
        uom: tylo.uom,
        nearDays: 30,
        onAdjustExpired: () => adjusted = true,
      );

      final headline = tester.widget<Text>(find.text('Đã hết hạn 31 ngày'));
      final colors = tester.element(find.text('Đã hết hạn 31 ngày')).vColors;
      expect(headline.style?.color, colors.danger);
      expect(find.byKey(const Key('lot_timeline_expired_segment')), findsOneWidget);
      expect(find.text('Đủ điều kiện bán'), findsOneWidget);
      final zeroSellable = tester.widget<Text>(find.text('0 lọ'));
      expect(zeroSellable.style?.color, colors.danger);

      await tester.tap(find.text('Điều chỉnh lô hết hạn'));
      await tester.pumpAndSettle();
      expect(find.byType(StockLotSheet), findsNothing);
      expect(adjusted, isTrue);
    });

    testWidgets('lot_sheet_no_expiry', (tester) async {
      const lot = StockLot(lotId: 'l-no', code: 'NOEXP', physical: 12);
      await _openLotSheet(
        tester,
        lot: lot,
        productName: 'Test SP',
        uom: 'chai',
        nearDays: 30,
      );

      expect(find.text('Lô NOEXP'), findsOneWidget);
      expect(find.text('Tồn vật lý'), findsOneWidget);
      expect(find.text('Đủ điều kiện bán'), findsOneWidget);
      expect(find.text('12 chai'), findsNWidgets(2));
      expect(find.textContaining('Hôm nay'), findsNothing);
    });
  });
}
