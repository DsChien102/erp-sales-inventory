import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(body: child),
    );
  }

  group('InventoryFlowPage', () {
    testWidgets('flow_head_crumb_title_steps', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        wrap(
          InventoryFlowPage(
            crumb: 'Kho · Nhận hàng',
            onCrumb: () {},
            title: 'Lập phiếu nhận',
            headTrailing: const InventoryFlowSteps(
              labels: ['Thông tin phiếu', 'Hàng thực nhận', 'Rà soát'],
              current: 0,
            ),
            width: 720,
            body: const Text('Body'),
          ),
        ),
      );

      expect(find.text('Kho · Nhận hàng'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is VIcon && w.icon == VIcons.chevronLeft,
        ),
        findsOneWidget,
      );
      expect(find.text('Lập phiếu nhận'), findsOneWidget);
      expect(find.text('Thông tin phiếu'), findsOneWidget);
      expect(find.text('Hàng thực nhận'), findsOneWidget);
      expect(find.text('Rà soát'), findsOneWidget);
    });

    testWidgets('flow_center_720', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        wrap(
          InventoryFlowPage(
            crumb: 'Kho · Nhận hàng',
            onCrumb: () {},
            title: 'Lập phiếu nhận',
            width: 720,
            body: Container(
              key: const Key('body_box'),
              height: 100,
              color: Colors.red,
            ),
          ),
        ),
      );

      final box = tester.getSize(find.byKey(const Key('body_box')));
      expect(box.width, 720);
      final topLeft = tester.getTopLeft(find.byKey(const Key('body_box')));
      expect(topLeft.dx, (1280 - 720) / 2);
    });

    testWidgets('flow_wide_fills', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        wrap(
          InventoryFlowPage(
            crumb: 'Kho · Nhận hàng',
            onCrumb: () {},
            title: 'Lập phiếu nhận',
            width: null,
            body: Container(
              key: const Key('body_box'),
              height: 100,
              color: Colors.red,
            ),
          ),
        ),
      );

      final box = tester.getSize(find.byKey(const Key('body_box')));
      expect(box.width, 1280 - 64);
    });

    testWidgets('footer_leading_left', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        wrap(
          InventoryFlowFooter(
            leading: const Text('Hủy phiên', key: Key('footer_leading')),
            reason: 'Còn 7 mặt hàng chưa đếm',
            actions: [
              VButton(label: 'Nộp kết quả đếm', onPressed: () {}),
            ],
          ),
        ),
      );

      final leadingRect = tester.getRect(find.byKey(const Key('footer_leading')));
      final reasonRect = tester.getRect(find.text('Còn 7 mặt hàng chưa đếm'));
      expect(leadingRect.left, 32);
      expect(reasonRect.right, lessThan(1280 - 32));
      expect(leadingRect.right, lessThan(reasonRect.left));
    });

    testWidgets('flow_footer_sticky', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        wrap(
          InventoryFlowPage(
            crumb: 'Kho · Nhận hàng',
            onCrumb: () {},
            title: 'Lập phiếu nhận',
            width: 720,
            body: const SizedBox(height: 3000, child: Text('Tall')),
            footer: InventoryFlowFooter(
              reason: 'Lý do',
              actions: [
                VButton(
                  label: 'Huỷ',
                  variant: VButtonVariant.secondary,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      final rect = tester.getRect(find.byType(InventoryFlowFooter));
      expect(rect.bottom, 800);
    });

    testWidgets('flow_footer_reason_right', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        wrap(
          InventoryFlowPage(
            crumb: 'Kho · Nhận hàng',
            onCrumb: () {},
            title: 'Lập phiếu nhận',
            body: const SizedBox.shrink(),
            footer: InventoryFlowFooter(
              reason: 'Chọn nhà cung cấp để tiếp tục',
              actions: [
                VButton(
                  label: 'Huỷ',
                  variant: VButtonVariant.secondary,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      final reasonText = tester.widget<Text>(
        find.text('Chọn nhà cung cấp để tiếp tục'),
      );
      expect(reasonText.textAlign, TextAlign.right);
    });

    testWidgets('flow_steps_done_on_todo', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        wrap(
          const InventoryFlowSteps(
            labels: ['Thông tin phiếu', 'Hàng thực nhận', 'Rà soát'],
            current: 1,
          ),
        ),
      );

      expect(
        find.byWidgetPredicate(
          (w) => w is VIcon && w.icon == VIcons.check,
        ),
        findsOneWidget,
      );
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('flow_scroll_body_false_bounded', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      late BoxConstraints captured;
      await tester.pumpWidget(
        wrap(
          InventoryFlowPage(
            crumb: 'Kho · Nhận hàng',
            onCrumb: () {},
            title: 'Lập phiếu nhận',
            scrollBody: false,
            body: LayoutBuilder(
              builder: (context, constraints) {
                captured = constraints;
                return const SizedBox.shrink();
              },
            ),
            footer: InventoryFlowFooter(
              actions: [
                VButton(label: 'OK', onPressed: () {}),
              ],
            ),
          ),
        ),
      );

      expect(captured.maxHeight.isFinite, isTrue);
    });

    testWidgets('flow_crumb_tap', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      var tapped = false;
      await tester.pumpWidget(
        wrap(
          InventoryFlowPage(
            crumb: 'Kho · Nhận hàng',
            onCrumb: () => tapped = true,
            title: 'Lập phiếu nhận',
            body: const SizedBox.shrink(),
          ),
        ),
      );

      await tester.tap(find.text('Kho · Nhận hàng'));
      expect(tapped, isTrue);
    });

    testWidgets('flow_footer_warning', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        wrap(
          InventoryFlowPage(
            crumb: 'Kho · Kiểm kê',
            onCrumb: () {},
            title: 'Tạo phiên kiểm kê',
            body: const SizedBox.shrink(),
            footer: InventoryFlowFooter(
              reason: 'Sẽ đếm 10 mặt hàng',
              warning: 'Không mở được phiên. Kiểm tra kết nối rồi thử lại.',
              actions: [
                VButton(label: 'Huỷ', variant: VButtonVariant.secondary, onPressed: () {}),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Sẽ đếm 10 mặt hàng'), findsNothing);
      final warnText = tester.widget<Text>(
        find.text('Không mở được phiên. Kiểm tra kết nối rồi thử lại.'),
      );
      final ctx = tester.element(
        find.text('Không mở được phiên. Kiểm tra kết nối rồi thử lại.'),
      );
      expect(warnText.style?.fontWeight, FontWeight.w600);
      expect(warnText.style?.color, ctx.vColors.warning);
      expect(
        find.byWidgetPredicate(
          (w) => w is VIcon && w.icon == VIcons.warning && w.size == 18,
        ),
        findsOneWidget,
      );
    });

    testWidgets('flow_page_title_trailing_after_title', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        wrap(
          InventoryFlowPage(
            crumb: 'Kho · Chương trình nhà cung cấp',
            onCrumb: () {},
            title: 'Tích luỹ Royal Canin Q4',
            titleTrailing: const Text('Đang chạy', key: Key('title_badge')),
            body: const Text('Body'),
          ),
        ),
      );

      final titleRect = tester.getRect(find.text('Tích luỹ Royal Canin Q4'));
      final badgeRect = tester.getRect(find.byKey(const Key('title_badge')));
      expect(badgeRect.left, greaterThanOrEqualTo(titleRect.right + 12));
    });
  });
}
