import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child, {EdgeInsets padding = EdgeInsets.zero}) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: MediaQuery(
        data: MediaQueryData(padding: padding),
        child: Scaffold(body: child),
      ),
    );
  }

  group('Receipt mobile blocks', () {
    testWidgets('step_bar_states', (tester) async {
      await tester.pumpWidget(wrap(const ReceiptStepBar(step: 1)));

      expect(find.text('Nhà cung cấp'), findsOneWidget);
      expect(find.text('Hàng nhận'), findsOneWidget);
      expect(find.text('Rà soát'), findsOneWidget);

      // Step 1 (index 0) is done -> check icon
      expect(
        find.byWidgetPredicate(
          (w) => w is VIcon && w.icon == VIcons.check,
        ),
        findsOneWidget,
      );

      // Step 2 (index 1) is current -> semantics label
      expect(
        find.bySemanticsLabel('Bước 2: Hàng nhận'),
        findsOneWidget,
      );
    });

    testWidgets('bottom_bar_safe_area', (tester) async {
      await tester.pumpWidget(
        wrap(
          ReceiptBottomBar(
            children: [
              VButton(
                label: 'Tiếp tục',
                variant: VButtonVariant.primary,
                onPressed: () {},
              ),
            ],
          ),
          padding: const EdgeInsets.only(bottom: 34),
        ),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(ReceiptBottomBar),
          matching: find.byType(Container),
        ).first,
      );
      expect(container.padding, const EdgeInsets.fromLTRB(16, 12, 16, 12 + 34));
    });

    testWidgets('flow_field_error_and_desc', (tester) async {
      final controller = TextEditingController(text: '22');
      await tester.pumpWidget(
        wrap(
          ReceiptFlowField(
            label: 'Trong đó hàng tặng',
            controller: controller,
            suffix: 'tuýp',
            description: 'Không tính tiền. Không có thì bỏ trống.',
            errorText: 'Hàng tặng phải nhỏ hơn số lượng nhận',
          ),
        ),
      );

      expect(find.text('Hàng tặng phải nhỏ hơn số lượng nhận'), findsOneWidget);
      expect(find.text('Không tính tiền. Không có thì bỏ trống.'), findsNothing);
    });
  });
}
