import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_view.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_search_field.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_fields.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_rulers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f1_samples.dart';

Widget _wrap(Widget child, {Size size = const Size(1280, 800)}) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: size.width,
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  group('Policy rulers & shared widgets', () {
    testWidgets('track_ruler_amox', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 512,
            child: ThresholdTrackRuler(
              available: 41,
              threshold: 20,
              target: 60,
              targetValid: true,
              uom: 'hộp',
            ),
          ),
        ),
      );

      expect(find.text('Ngưỡng 20'), findsOneWidget);
      expect(find.text('Mục tiêu 60'), findsOneWidget);
      expect(find.text('Khả dụng 41'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('69 hộp'), findsOneWidget);

      final trackRect = tester.getRect(find.byKey(const Key('policy_track_bar')));
      final tickRect = tester.getRect(find.byKey(const Key('policy_track_threshold_tick')));
      final expectedX = trackRect.left + (20 / 69) * trackRect.width;
      expect(tickRect.center.dx, closeTo(expectedX, 2.0));
    });

    testWidgets('track_ruler_target_invalid_hides_target', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 512,
            child: ThresholdTrackRuler(
              available: 41,
              threshold: 20,
              target: 10,
              targetValid: false,
              uom: 'hộp',
            ),
          ),
        ),
      );

      expect(find.textContaining('Mục tiêu'), findsNothing);
      expect(find.text('Ngưỡng 20'), findsOneWidget);
    });

    testWidgets('track_ruler_no_threshold', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 512,
            child: ThresholdTrackRuler(
              available: 11,
              threshold: null,
              target: null,
              targetValid: true,
              uom: 'chai',
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('policy_track_low_zone')), findsNothing);
      expect(find.textContaining('Ngưỡng'), findsNothing);
      expect(find.text('Khả dụng 11'), findsOneWidget);
    });

    testWidgets('dot_ruler_legend', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 330,
            child: ThresholdDotRuler(
              available: 41,
              thresholdText: '20',
              targetText: '60',
              targetValid: true,
              factor: 1.25,
            ),
          ),
        ),
      );

      expect(find.text('Dưới ngưỡng'), findsOneWidget);
      expect(find.text('Khả dụng'), findsOneWidget);
      expect(find.text('Mục tiêu'), findsOneWidget);
      expect(find.text('41'), findsOneWidget);
    });

    testWidgets('row_meter_low_color', (tester) async {
      final ctx = tester.element(
        await () async {
          await tester.pumpWidget(
            _wrap(
              const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ThresholdRowMeter(
                    key: Key('amx_meter'),
                    available: 41,
                    threshold: 50,
                    target: 80,
                  ),
                  ThresholdRowMeter(
                    key: Key('nob_meter'),
                    available: 120,
                    threshold: 30,
                    target: 80,
                  ),
                ],
              ),
            ),
          );
          return find.byKey(const Key('amx_meter'));
        }(),
      );
      final colors = ctx.vColors;

      final amxFill = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byKey(const Key('amx_meter')),
          matching: find.byKey(const Key('row_meter_fill')),
        ),
      );
      final nobFill = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byKey(const Key('nob_meter')),
          matching: find.byKey(const Key('row_meter_fill')),
        ),
      );
      expect((amxFill.decoration as BoxDecoration).color, colors.warning);
      expect((nobFill.decoration as BoxDecoration).color, colors.primary);
    });

    testWidgets('expiry_ruler_labels', (tester) async {
      final nob = t7PolicyProducts().firstWhere((p) => p.productId == 'nob');
      final view = expiryRuler(lots: rulerLotsOf([nob]), days: 60, current: 60);

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 512,
            child: ExpiryTrackRuler(view: view, days: 60),
          ),
        ),
      );

      expect(find.text('DH2509'), findsOneWidget);
      expect(find.text('60 ngày'), findsOneWidget);
      expect(find.text('Hôm nay'), findsOneWidget);
      expect(find.text('90 ngày · 1 lô xa hơn'), findsOneWidget);

      final dot = tester.widget<Container>(find.byKey(const Key('expiry_lot_dot_DH2509')));
      final ctx = tester.element(find.byKey(const Key('expiry_lot_dot_DH2509')));
      expect((dot.decoration as BoxDecoration).color, ctx.vColors.warning);
    });

    testWidgets('number_field_error_color', (tester) async {
      final controller = TextEditingController(text: '10');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 160,
            child: PolicyNumberField(
              controller: controller,
              unit: 'hộp',
              error: true,
            ),
          ),
        ),
      );
      final box = tester.widget<Container>(find.byKey(const Key('policy_number_field_box')));
      final ctx = tester.element(find.byKey(const Key('policy_number_field_box')));
      final dec = box.decoration as BoxDecoration;
      expect((dec.border as Border).top.color, ctx.vColors.danger);
    });

    testWidgets('days_inline_error_bg', (tester) async {
      await tester.pumpWidget(
        _wrap(
          PolicyDaysInlineField(
            value: '0',
            onChanged: (_) {},
            error: true,
          ),
        ),
      );
      final box = tester.widget<Container>(find.byKey(const Key('policy_days_inline_box')));
      final dec = box.decoration as BoxDecoration;
      expect(dec.color, const Color(0xFFFBE8E8));
    });

    testWidgets('dialog_frame_layout', (tester) async {
      await tester.pumpWidget(
        _wrap(
          PolicyDialogFrame(
            title: 'Amox 500',
            subtitle: 'SP-000066',
            body: const [Text('Body')],
            footer: const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [Text('Lưu')],
            ),
            onClose: () {},
          ),
          size: const Size(560, 400),
        ),
      );

      final frameRect = tester.getRect(find.byType(PolicyDialogFrame));
      expect(frameRect.width, 560);
      expect(find.byTooltip('Đóng'), findsOneWidget);
      final headerPad = tester.widget<Padding>(
        find.byKey(const Key('policy_dialog_header_pad')),
      );
      expect(headerPad.padding, const EdgeInsets.fromLTRB(24, 18, 16, 12));
    });

    testWidgets('search_field_slash_hint', (tester) async {
      final controller = TextEditingController();
      final focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);

      await tester.pumpWidget(
        _wrap(
          WarehouseWebSearchField(
            controller: controller,
            focusNode: focus,
            hint: 'Tên, mã sản phẩm hoặc mã lô',
            onChanged: (_) {},
            onClear: controller.clear,
          ),
        ),
      );
      expect(find.text('/'), findsOneWidget);
      expect(find.byTooltip('Xóa tìm kiếm'), findsNothing);

      controller.text = 'wk';
      await tester.pumpWidget(
        _wrap(
          WarehouseWebSearchField(
            controller: controller,
            focusNode: focus,
            hint: 'Tên, mã sản phẩm hoặc mã lô',
            onChanged: (_) {},
            onClear: controller.clear,
          ),
        ),
      );
      expect(find.text('/'), findsNothing);
      expect(find.byTooltip('Xóa tìm kiếm'), findsOneWidget);
    });
  });
}
