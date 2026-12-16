import 'dart:async';
import 'dart:typed_data';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_detail_state.dart';
import 'package:erp/features/sales/presentation/support/sales_return_exchange_mapper.dart';
import 'package:erp/features/sales/presentation/support/sales_return_slip_pdf_controller.dart';
import 'package:erp/features/sales/presentation/widgets/return_detail/sales_return_slip_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t5f8_sample_slips.dart';

SalesReturnExchangeDetailState _sampleState() {
  final dto = t5f8CollectSlip();
  return SalesReturnExchangeDetailState(
    orderId: 'o1',
    returnExchangeId: 'r2',
    detail: SalesReturnExchangeMapper.toDetailVm(dto),
    orderDetail: t5f8SampleOrderDetail(),
    status: SalesReturnExchangeDetailStatus.loaded,
  );
}

void main() {
  testWidgets('dialog 900 with rail meta', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = _sampleState();
    final controller = SalesReturnSlipPdfController(
      state: state,
      generate: (_) async => Uint8List.fromList([1]),
      printPdf: ({required context, required bytes, required name}) async {},
      sharePdf: ({required context, required bytes, required filename}) async {},
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const Key('open'),
              onPressed: () => showSalesReturnSlipDialog(
                context,
                state: state,
                controller: controller,
                preview: (_) => const Text('fake-a5'),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg16b_slip_dialog')), findsOneWidget);
    expect(find.text('Số phiếu'), findsOneWidget);
    expect(find.text('DT-000014'), findsOneWidget);
    expect(find.text('Đơn hàng'), findsOneWidget);
    expect(find.text('DH-000130'), findsOneWidget);
    expect(find.text('Ngày xác nhận'), findsOneWidget);
    expect(find.text('Khách hàng'), findsOneWidget);
    expect(find.text('Nguyễn Văn Hùng'), findsOneWidget);
  });

  testWidgets('buttons disabled while generating', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final gate = Completer<Uint8List>();
    final state = _sampleState();
    final controller = SalesReturnSlipPdfController(
      state: state,
      generate: (_) => gate.future,
      printPdf: ({required context, required bytes, required name}) async {},
      sharePdf: ({required context, required bytes, required filename}) async {},
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const Key('open'),
              onPressed: () => showSalesReturnSlipDialog(
                context,
                state: state,
                controller: controller,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pump();
    await tester.pump();

    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_slip_dialog_print'))).enabled,
      isFalse,
    );
    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_slip_dialog_share'))).enabled,
      isFalse,
    );

    gate.complete(Uint8List.fromList([1]));
    await tester.pump();
  });

  testWidgets('error retry rebuilds', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var attempts = 0;
    final state = _sampleState();
    final controller = SalesReturnSlipPdfController(
      state: state,
      generate: (_) async {
        attempts++;
        if (attempts == 1) throw Exception('boom');
        return Uint8List.fromList([1]);
      },
      printPdf: ({required context, required bytes, required name}) async {},
      sharePdf: ({required context, required bytes, required filename}) async {},
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const Key('open'),
              onPressed: () => showSalesReturnSlipDialog(
                context,
                state: state,
                controller: controller,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pump();
    await tester.pump();

    expect(find.text('Không tải được phiếu đổi/trả để xem trước.'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    await tester.pump();

    expect(attempts, 2);
  });

  testWidgets('close pops dialog only', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = _sampleState();
    final controller = SalesReturnSlipPdfController(
      state: state,
      generate: (_) async => Uint8List.fromList([1]),
      printPdf: ({required context, required bytes, required name}) async {},
      sharePdf: ({required context, required bytes, required filename}) async {},
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const Key('open'),
              onPressed: () => showSalesReturnSlipDialog(
                context,
                state: state,
                controller: controller,
                preview: (_) => const Text('fake-a5'),
              ),
              child: const Text('detail-640-behind'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_slip_dialog_close')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg16b_slip_dialog')), findsNothing);
    expect(find.text('detail-640-behind'), findsOneWidget);
  });

  testWidgets('failure toast visible above slip dialog', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = _sampleState();
    final controller = SalesReturnSlipPdfController(
      state: state,
      generate: (_) async => throw Exception('raw-secret'),
      printPdf: ({required context, required bytes, required name}) async {},
      sharePdf: ({required context, required bytes, required filename}) async {},
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const Key('open'),
              onPressed: () => showSalesReturnSlipDialog(
                context,
                state: state,
                controller: controller,
                preview: (_) => const Text('fake-a5'),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_slip_dialog_print')));
    await tester.pumpAndSettle();

    expect(
      find.text('Không tạo được file PDF. Vui lòng thử lại.').hitTestable(),
      findsOneWidget,
    );
    expect(find.textContaining('raw-secret'), findsNothing);
  });
}
