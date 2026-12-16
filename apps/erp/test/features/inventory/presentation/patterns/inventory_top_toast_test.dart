import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('showInventoryTopToast', () {
    testWidgets('top_toast_above_root_overlay_entry', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      late BuildContext hostContext;
      final blocker = OverlayEntry(
        builder: (_) => const ModalBarrier(
          dismissible: false,
          color: Colors.black54,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Builder(
            builder: (context) {
              hostContext = context;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );

      Overlay.of(hostContext, rootOverlay: true).insert(blocker);
      await tester.pump();

      final controller = showInventoryTopToast(
        hostContext,
        message: 'Đã ghi nhận phiếu PN-261201-02 · tồn kho đã tăng',
      );
      addTearDown(controller.dismiss);
      await tester.pump();

      final toastFinder = find.text(
        'Đã ghi nhận phiếu PN-261201-02 · tồn kho đã tăng',
      );
      expect(toastFinder, findsOneWidget);

      final toastCardFinder = find.descendant(
        of: find.byType(VToast),
        matching: find.byType(DecoratedBox),
      );
      final rect = tester.getRect(toastCardFinder.first);
      expect(rect.top, 12);
      expect(rect.width, 580);
      expect(rect.left, 350);
      expect(rect.right, 930);

      // Hit-testable above the ModalBarrier
      final closeFinder = find.byKey(const Key('inventory_top_toast_box'));
      expect(closeFinder.hitTestable(), findsOneWidget);

      controller.dismiss();
      blocker.remove();
      await tester.pump();
    });

    testWidgets('top_toast_auto_dismiss', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      late BuildContext hostContext;
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Builder(
            builder: (context) {
              hostContext = context;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );

      showInventoryTopToast(
        hostContext,
        message: 'Đã ghi nhận phiếu PN-261201-02 · tồn kho đã tăng',
      );
      await tester.pump();

      expect(
        find.text('Đã ghi nhận phiếu PN-261201-02 · tồn kho đã tăng'),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 4));
      await tester.pump();

      expect(
        find.text('Đã ghi nhận phiếu PN-261201-02 · tồn kho đã tăng'),
        findsNothing,
      );
    });

    testWidgets('toast_warning_type', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      late BuildContext hostContext;
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Builder(
            builder: (context) {
              hostContext = context;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );

      final handle = showInventoryTopToast(
        hostContext,
        message: 'Đã hủy phiên KK-261102-01 · không tạo điều chỉnh',
        type: VToastType.warning,
      );
      addTearDown(handle.dismiss);
      await tester.pump();

      final toast = tester.widget<VToast>(find.byType(VToast));
      expect(toast.type, VToastType.warning);
      expect(
        find.text('Đã hủy phiên KK-261102-01 · không tạo điều chỉnh'),
        findsOneWidget,
      );
      handle.dismiss();
      await tester.pump();
    });

    testWidgets('top_toast_close_button', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      late BuildContext hostContext;
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Builder(
            builder: (context) {
              hostContext = context;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );

      showInventoryTopToast(
        hostContext,
        message: 'Đã ghi nhận phiếu PN-261201-02 · tồn kho đã tăng',
      );
      await tester.pump();

      await tester.tap(
        find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.close),
      );
      await tester.pump();

      expect(
        find.text('Đã ghi nhận phiếu PN-261201-02 · tồn kho đã tăng'),
        findsNothing,
      );
    });

    testWidgets('toast_warning_type', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      late BuildContext hostContext;
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Builder(
            builder: (context) {
              hostContext = context;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      );

      final handle = showInventoryTopToast(
        hostContext,
        message: 'Đã hủy phiên KK-261102-01 · không tạo điều chỉnh',
        type: VToastType.warning,
      );
      addTearDown(handle.dismiss);
      await tester.pump();

      final toast = tester.widget<VToast>(find.byType(VToast));
      expect(toast.type, VToastType.warning);
      expect(
        find.text('Đã hủy phiên KK-261102-01 · không tạo điều chỉnh'),
        findsOneWidget,
      );
      handle.dismiss();
      await tester.pump();
    });
  });
}
