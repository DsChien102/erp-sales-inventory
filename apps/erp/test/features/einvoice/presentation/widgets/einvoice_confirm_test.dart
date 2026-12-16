import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/presentation/widgets/settings/einvoice_confirm.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../features/receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;

void main() {
  setUpAll(loadInterFont);
  Future<void> pumpHost(
    WidgetTester tester, {
    required Size size,
    required Future<bool> Function(BuildContext context) openConfirm,
    void Function(bool result)? onResult,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                final res = await openConfirm(context);
                onResult?.call(res);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('narrow shows centered sheet with danger first', (tester) async {
    bool? result;
    await pumpHost(
      tester,
      size: const Size(390, 844),
      openConfirm: (c) => showDisconnectProviderConfirm(
        c,
        ProviderConnectionStatus.connected,
      ),
      onResult: (r) => result = r,
    );

    final confirmRect = tester.getRect(find.byKey(const Key('btn_disconnect_confirm')));
    final keepRect = tester.getRect(find.byKey(const Key('btn_disconnect_keep')));
    expect(confirmRect.top, lessThan(keepRect.top));
    expect(find.text('Giữ kết nối'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_disconnect_confirm')));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('wide shows 440 dialog with keep left', (tester) async {
    bool? result;
    await pumpHost(
      tester,
      size: const Size(1280, 800),
      openConfirm: (c) => showDisconnectProviderConfirm(
        c,
        ProviderConnectionStatus.connected,
      ),
      onResult: (r) => result = r,
    );

    final dialogRect = tester.getRect(find.byKey(const Key('wgt_e01_u01_fr08_01')));
    expect(dialogRect.width, 440);

    final keepRect = tester.getRect(find.byKey(const Key('btn_disconnect_keep')));
    final confirmRect = tester.getRect(find.byKey(const Key('btn_disconnect_confirm')));
    expect(keepRect.left, lessThan(confirmRect.left));

    await tester.tap(find.byKey(const Key('btn_disconnect_keep')));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('escape and barrier cancel', (tester) async {
    bool? lastResult;
    await pumpHost(
      tester,
      size: const Size(1280, 800),
      openConfirm: (c) => showDisconnectProviderConfirm(
        c,
        ProviderConnectionStatus.connected,
      ),
      onResult: (r) => lastResult = r,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(lastResult, isFalse);

    lastResult = null;
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(lastResult, isFalse);
  });

  testWidgets('keep label Hủy when not connected', (tester) async {
    await pumpHost(
      tester,
      size: const Size(390, 844),
      openConfirm: (c) => showDisconnectProviderConfirm(
        c,
        ProviderConnectionStatus.checkRequired,
      ),
    );

    expect(find.text('Hủy'), findsOneWidget);
    expect(find.text('Giữ kết nối'), findsNothing);
  });

  testWidgets('leave confirm copy', (tester) async {
    await pumpHost(
      tester,
      size: const Size(1280, 800),
      openConfirm: showEInvoiceLeaveConfirm,
    );

    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    expect(
      find.text(
        'Thay đổi vừa chọn chưa được lưu. Bỏ thay đổi sẽ giữ nguyên thiết lập đang dùng.',
      ),
      findsOneWidget,
    );
    expect(find.text('Bỏ thay đổi'), findsOneWidget);
    expect(find.text('Tiếp tục sửa'), findsOneWidget);
  });
}
