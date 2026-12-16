import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_cancel_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../../../support/t5f6_sample_detail.dart';

Widget _host(
  WidgetTester tester, {
  required Size size,
  required Future<String?> Function(String reasonText) onConfirm,
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: Scaffold(
      body: Builder(
        builder: (ctx) => ElevatedButton(
          key: const Key('open_cancel'),
          onPressed: () => showSalesOrderCancelDialog(
            ctx,
            vm: t5f6OrderO2(),
            onConfirm: onConfirm,
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async => loadInterFont());

  testWidgets('cancel narrow layout', (tester) async {
    await tester.pumpWidget(
      _host(tester, size: const Size(390, 844), onConfirm: (_) async => null),
    );
    await tester.tap(find.byKey(const Key('open_cancel')));
    await tester.pumpAndSettle();

    expect(find.text('Hủy đơn DH-000129?'), findsOneWidget);
    expect(find.text('+9 đơn vị · 3 mặt hàng'), findsOneWidget);
    expect(find.text('−441.000đ'), findsOneWidget);
    expect(find.byKey(const Key('chip_cancel_reason_0')), findsOneWidget);
    expect(find.byKey(const Key('chip_cancel_reason_1')), findsOneWidget);
    expect(find.byKey(const Key('chip_cancel_reason_2')), findsOneWidget);
    expect(find.byKey(const Key('input_cancel_reason')), findsNothing);
  });

  testWidgets('cancel wide layout', (tester) async {
    await tester.pumpWidget(
      _host(tester, size: const Size(1280, 800), onConfirm: (_) async => null),
    );
    await tester.tap(find.byKey(const Key('open_cancel')));
    await tester.pumpAndSettle();

    expect(find.text('Hủy đơn hàng?'), findsOneWidget);
    expect(find.text('Hoàn lại 9 đơn vị · 3 mặt hàng'), findsOneWidget);
    expect(find.text('Giảm 441.000đ'), findsOneWidget);
  });

  testWidgets('cancel sends chip label', (tester) async {
    String? sent;
    await tester.pumpWidget(
      _host(
        tester,
        size: const Size(1280, 800),
        onConfirm: (r) async {
          sent = r;
          return null;
        },
      ),
    );
    await tester.tap(find.byKey(const Key('open_cancel')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('chip_cancel_reason_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_cancel_sheet_confirm')));
    await tester.pumpAndSettle();
    expect(sent, 'Tạo trùng đơn');
  });

  testWidgets('cancel other text', (tester) async {
    String? sent;
    await tester.pumpWidget(
      _host(
        tester,
        size: const Size(390, 844),
        onConfirm: (r) async {
          sent = r;
          return null;
        },
      ),
    );
    await tester.tap(find.byKey(const Key('open_cancel')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('chip_cancel_reason_2')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('input_cancel_reason')),
      '  Khách đặt nhầm  ',
    );
    await tester.tap(find.byKey(const Key('btn_cancel_sheet_confirm')));
    await tester.pumpAndSettle();
    expect(sent, 'Khách đặt nhầm');
  });

  testWidgets('cancel error shows banner', (tester) async {
    await tester.pumpWidget(
      _host(
        tester,
        size: const Size(1280, 800),
        onConfirm: (_) async => 'Đơn đã có phiếu đổi/trả nên không thể hủy.',
      ),
    );
    await tester.tap(find.byKey(const Key('open_cancel')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_cancel_sheet_confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_sg10_cancel_error')), findsOneWidget);
    expect(
      find.text('Đơn đã có phiếu đổi/trả nên không thể hủy.'),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('cancel submitting locks', (tester) async {
    final completer = Completer<String?>();
    await tester.pumpWidget(
      _host(
        tester,
        size: const Size(1280, 800),
        onConfirm: (_) => completer.future,
      ),
    );
    await tester.tap(find.byKey(const Key('open_cancel')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_cancel_sheet_confirm')));
    await tester.pump();
    expect(find.text('Đang hủy...'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    expect(find.text('Đang hủy...'), findsOneWidget);

    completer.complete(null);
    await tester.pumpAndSettle();
    expect(find.text('Hủy đơn hàng?'), findsNothing);
  });
}
