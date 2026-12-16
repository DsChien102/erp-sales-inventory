import 'dart:ui' show Tristate;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation/widgets/common/sales_pill_segment.dart';
import 'package:erp/features/sales/presentation/widgets/common/sales_stacked_prompt.dart';
import 'package:erp/features/sales/presentation/widgets/web/sales_form_dialog_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('frame keeps footer visible at 1024x600 with long body', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: SalesFormDialogFrame(
              width: 600,
              title: 'Tạo nhanh khách hàng',
              subtitle: 'Phụ đề',
              headerDivider: true,
              onClose: () {},
              body: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 30; i++)
                    SizedBox(height: 40, child: Text('Dòng $i')),
                ],
              ),
              footer: const Text('FOOTER_BTN'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final footerRect = tester.getRect(find.text('FOOTER_BTN'));
    expect(footerRect.bottom, lessThanOrEqualTo(600));
  });

  testWidgets('frame width is as given', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: SalesFormDialogFrame(
              key: const Key('test_frame'),
              width: 560,
              height: 620,
              title: 'Chọn khách hàng',
              onClose: () {},
              body: const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final rect = tester.getRect(find.byKey(const Key('test_frame')));
    expect(rect.width, 560);
    expect(rect.height, 620);
  });

  testWidgets('stacked prompt is 420 dialog when wide, bottom sheet when narrow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showSalesStackedPrompt<bool>(
                context,
                wide: true,
                semanticLabel: 'Xác nhận',
                builder: (_) => const SizedBox(
                  key: Key('prompt_body_wide'),
                  height: 80,
                  child: Text('Nội dung rộng'),
                ),
              ),
              child: const Text('OPEN_WIDE'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('OPEN_WIDE'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    final wideBox = tester.getRect(find.byKey(const Key('prompt_body_wide')));
    expect(wideBox.width, lessThanOrEqualTo(420));
    expect(wideBox.width, greaterThan(390));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showSalesStackedPrompt<bool>(
                context,
                wide: false,
                semanticLabel: 'Xác nhận',
                builder: (_) => const SizedBox(
                  key: Key('prompt_body_narrow'),
                  height: 80,
                  child: Text('Nội dung hẹp'),
                ),
              ),
              child: const Text('OPEN_NARROW'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('OPEN_NARROW'));
    await tester.pumpAndSettle();

    expect(find.byType(VBottomSheet), findsOneWidget);
    expect(find.byKey(const Key('prompt_body_narrow')), findsOneWidget);
  });

  testWidgets('segment reports tapped index and marks selected semantics', (
    tester,
  ) async {
    int? tapped;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: SalesPillSegment(
            items: const [
              SalesPillSegmentItem('Cá nhân', icon: VIcons.person),
              SalesPillSegmentItem('Tổ chức', icon: VIcons.store),
            ],
            selectedIndex: 0,
            onChanged: (i) => tapped = i,
            style: SalesPillSegmentStyle.outlined,
          ),
        ),
      ),
    );

    final handle = tester.ensureSemantics();
    final firstNode = tester.getSemantics(find.text('Cá nhân'));
    expect(firstNode.flagsCollection.isSelected, Tristate.isTrue);

    await tester.tap(find.text('Tổ chức'));
    await tester.pump();
    expect(tapped, 1);
    handle.dispose();
  });
}
