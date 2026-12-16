import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_session_state.dart';
import 'package:erp/features/sales/presentation/widgets/return_exchange/sales_return_create_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/return_exchange/sales_return_create_wide.dart';
import 'package:erp/features/sales/presentation/widgets/sales_exchange_product_picker_sheet.dart';
import 'package:erp/features/sales/presentation/widgets/sales_return_discard_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t5f7_sample_returns.dart';

Widget _wrap(Widget child, {Size size = const Size(390, 844)}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(size: size),
      child: child,
    ),
  );
}

void main() {
  testWidgets('after-returns shows bought and remaining (narrow)', (tester) async {
    final state = T5f7Samples.createState(
      prior: {'l1': 1, 'l3': 1},
      qty: {'l2': 2},
    );
    await tester.pumpWidget(
      _wrap(
        SalesReturnCreateNarrow(
          state: state,
          showProceedBar: true,
          onBack: () {},
          onReload: () {},
          onReturnQuantityChanged: (_, _) {},
          onExchangeQuantityChanged: (_, _) {},
          onAddExchangePressed: () {},
          onProceed: () {},
        ),
      ),
    );

    expect(find.textContaining('Mua 2 · Còn trả 1'), findsOneWidget);
    expect(find.textContaining('Mua 6 · Còn trả 6'), findsOneWidget);
    expect(find.textContaining('Mua 1 · Đã trả hết'), findsOneWidget);
  });

  testWidgets('after-returns shows bought and remaining (wide)', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = T5f7Samples.createState(
      prior: {'l1': 1, 'l3': 1},
      qty: {'l2': 2},
    );
    await tester.pumpWidget(
      _wrap(
        SalesReturnCreateWide(
          state: state,
          onBack: () {},
          onReload: () {},
          onReturnQuantityChanged: (_, _) {},
          onExchangeQuantityChanged: (_, _) {},
          searchProducts: (_) async => const [],
          onAddExchangeProduct: (_) {},
          onProceed: () {},
        ),
        size: const Size(1280, 800),
      ),
    );

    expect(find.text('Còn trả 1'), findsOneWidget);
    expect(find.text('Còn trả 6'), findsOneWidget);
    expect(find.text('Đã trả hết'), findsOneWidget);
  });

  testWidgets('fully returned row disabled and plus disabled at max', (tester) async {
    final changes = <(String, int)>[];
    final state = T5f7Samples.createState(
      prior: {'l1': 1, 'l3': 1},
      qty: {'l1': 1},
    );
    await tester.pumpWidget(
      _wrap(
        SalesReturnCreateNarrow(
          state: state,
          showProceedBar: true,
          onBack: () {},
          onReload: () {},
          onReturnQuantityChanged: (id, qty) => changes.add((id, qty)),
          onExchangeQuantityChanged: (_, _) {},
          onAddExchangePressed: () {},
          onProceed: () {},
        ),
      ),
    );

    final incL1 = tester.widget<InkWell>(find.byKey(const Key('btn_qty_inc_l1')));
    expect(incL1.onTap, isNull);

    final incL3 = tester.widget<InkWell>(find.byKey(const Key('btn_qty_inc_l3')));
    expect(incL3.onTap, isNull);

    await tester.tap(find.byKey(const Key('btn_qty_inc_l3')), warnIfMissed: false);
    expect(changes, isEmpty);
  });

  testWidgets('stale banner is info with retry', (tester) async {
    var reloaded = false;
    final state = T5f7Samples.createState(
      status: SalesReturnExchangeSessionStatus.stale,
      qty: {'l1': 1},
      withExchange: true,
      screenError: 'Giá món đổi đã thay đổi. Đã cập nhật giá mới, vui lòng kiểm tra lại.',
    );
    await tester.pumpWidget(
      _wrap(
        SalesReturnCreateNarrow(
          state: state,
          showProceedBar: true,
          onBack: () {},
          onReload: () => reloaded = true,
          onReturnQuantityChanged: (_, _) {},
          onExchangeQuantityChanged: (_, _) {},
          onAddExchangePressed: () {},
          onProceed: () {},
        ),
      ),
    );

    final banner = tester.widget<VBanner>(find.byKey(const Key('wgt_sg11_screen_error')));
    expect(banner.status, VBannerStatus.info);
    await tester.tap(find.byKey(const Key('btn_sg11_retry')));
    expect(reloaded, isTrue);
  });

  testWidgets('blocked shows lock and reload', (tester) async {
    var reloaded = false;
    final state = T5f7Samples.createState(
      status: SalesReturnExchangeSessionStatus.blocked,
      blockers: const [
        SalesBlockerDto(
          code: 'PENDING_RETURN',
          message: 'Đơn đang có phiếu đổi/trả chưa hoàn tất.',
        ),
      ],
    );
    await tester.pumpWidget(
      _wrap(
        SalesReturnCreateNarrow(
          state: state,
          showProceedBar: false,
          onBack: () {},
          onReload: () => reloaded = true,
          onReturnQuantityChanged: (_, _) {},
          onExchangeQuantityChanged: (_, _) {},
          onAddExchangePressed: () {},
          onProceed: () {},
        ),
      ),
    );

    expect(find.byKey(const Key('wgt_sg11_blocked')), findsOneWidget);
    expect(find.text('Không thể đổi/trả đơn DH-000130'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_sg11_reload')));
    expect(reloaded, isTrue);
  });

  testWidgets('web exchange delete removes line', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    (String, int)? deleted;
    final state = T5f7Samples.createState(qty: {'l1': 1}, withExchange: true);
    await tester.pumpWidget(
      _wrap(
        SalesReturnCreateWide(
          state: state,
          onBack: () {},
          onReload: () {},
          onReturnQuantityChanged: (_, _) {},
          onExchangeQuantityChanged: (id, qty) => deleted = (id, qty),
          searchProducts: (_) async => const [],
          onAddExchangeProduct: (_) {},
          onProceed: () {},
        ),
        size: const Size(1280, 800),
      ),
    );

    await tester.tap(find.byKey(const Key('btn_exchange_delete_u-fl-tube')));
    expect(deleted, ('u-fl-tube', 0));
  });

  testWidgets('web discard is dialog 420', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(1280, 800)),
          child: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showSalesReturnDiscardDialog(context);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_return_discard_confirm')));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('saving disables controls', (tester) async {
    final state = T5f7Samples.createState(
      status: SalesReturnExchangeSessionStatus.saving,
      qty: {'l1': 1},
      withExchange: true,
    );
    await tester.pumpWidget(
      _wrap(
        SalesReturnCreateNarrow(
          state: state,
          showProceedBar: true,
          onBack: () {},
          onReload: () {},
          onReturnQuantityChanged: (_, _) {},
          onExchangeQuantityChanged: (_, _) {},
          onAddExchangePressed: () {},
          onProceed: () {},
        ),
      ),
    );

    expect(find.text('Đang lưu...'), findsOneWidget);
    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_sg11_proceed_settle'))).onPressed,
      isNull,
    );
    expect(
      tester.widget<InkWell>(find.byKey(const Key('btn_add_exchange_product'))).onTap,
      isNull,
    );
  });

  testWidgets('picker sheet uses injectible search — no demo rows', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: VButton(
              label: 'open',
              onPressed: () => showSalesExchangeProductPickerSheet(
                context,
                searchProducts: (_) async => const [],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('input_exchange_product_search')), findsOneWidget);
    expect(find.byKey(const Key('wgt_exchange_picker_empty')), findsOneWidget);
    expect(find.textContaining('AD3EC'), findsNothing);
    expect(find.byKey(const Key('btn_select_exchange_p_ad3ec_5l')), findsNothing);
  });
}
