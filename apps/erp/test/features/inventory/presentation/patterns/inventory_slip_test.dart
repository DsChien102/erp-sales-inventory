import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_cost_table.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_canvas_sheet.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_slip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';

void main() {
  testWidgets('slip_layout', (tester) async {
    useInventoryTestSurface(const Size(390, 844));
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: InventorySlip(
              icon: VIcons.check,
              title: 'Đã hoàn tất kiểm kê',
              desc: 'Điều chỉnh chênh lệch đã được ghi vào tồn kho.',
              amount: InventorySlipAmount(
                label: 'Giá trị điều chỉnh',
                value: '-265.500đ',
                caption: '2 dòng · Thiếu 2 · thừa 0 mặt hàng',
              ),
              middle: Text('Tồn kho đã đổi'),
              meta: [
                ('Phiên', 'KK-261201-01', true),
                ('Phạm vi', 'Toàn kho', false),
              ],
            ),
          ),
        ),
      ),
    );

    final circleBox = tester.getSize(find.byKey(const Key('inventory_slip_icon')));
    expect(circleBox, const Size(44, 44));

    final amountText = tester.widget<Text>(find.text('-265.500đ'));
    expect(amountText.style?.fontSize, 28);

    final metaContainer = tester.widget<Container>(
      find.byKey(const Key('inventory_slip_meta')),
    );
    final metaDeco = metaContainer.decoration! as BoxDecoration;
    expect(metaDeco.color, VColors.neutral50);

    expect(find.byType(InventorySlipCut), findsOneWidget);
  });

  testWidgets('canvas_sheet_head', (tester) async {
    useInventoryTestSurface(const Size(390, 844));
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => showInventoryCanvasSheet<void>(
                  context,
                  title: 'Mặt hàng khớp',
                  subtitle: '8 mặt hàng · Đếm được bằng số theo sổ',
                  child: const Text('Nội dung'),
                ),
                child: const Text('Mở'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();

    final titleWidget = tester.widget<Text>(find.text('Mặt hàng khớp'));
    expect(titleWidget.style?.fontSize, 20);

    final closeBtn = find.byKey(const Key('inventory_canvas_sheet_close'));
    expect(tester.getSize(closeBtn), const Size(36, 36));
    final closeMat = tester.widget<Material>(
      find.ancestor(of: find.byType(IconButton), matching: find.byType(Material)).first,
    );
    expect(closeMat.color, VColors.neutral200);
  });

  testWidgets('paper_head_caption', (tester) async {
    useInventoryTestSurface(const Size(1280, 800));
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: const Scaffold(
          body: ReceiptPaperHead(
            supplierName: 'Biên bản kiểm kê',
            caption: 'KK-261201-01',
            facts: [('Phạm vi', 'Toàn kho', false)],
          ),
        ),
      ),
    );

    final captionText = tester.widget<Text>(find.text('KK-261201-01'));
    expect(captionText.style?.fontSize, 12);
    expect(captionText.style?.fontFamily, VTypography.monoFontFamily);
  });

  testWidgets('center_message_warn', (tester) async {
    useInventoryTestSurface(const Size(1280, 800));
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: const Scaffold(
          body: ReceiptCenterMessage(
            icon: VIcons.lock,
            danger: false,
            warn: true,
            title: 'Phiên không còn hiệu lực',
            message: 'Phiên đã bị hủy.',
          ),
        ),
      ),
    );

    final iconBox = tester.widget<Container>(
      find.byKey(const Key('receipt_center_icon_box')),
    );
    final deco = iconBox.decoration! as BoxDecoration;
    expect(deco.color, VTheme.lightTheme.extension<VColorScheme>()!.warningBg);
  });
}
