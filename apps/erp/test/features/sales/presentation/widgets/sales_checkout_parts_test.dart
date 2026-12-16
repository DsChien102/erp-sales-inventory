import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation/widgets/checkout/sales_percent_segment.dart';
import 'package:erp/features/sales/presentation/widgets/common/sales_toast.dart';
import 'package:erp/features/sales/presentation/widgets/web/sales_money_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('money field formats and reports', (tester) async {
    int? last;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return SalesWebMoneyField(
                key: const Key('money'),
                amountMinor: last ?? 0,
                onChanged: (v) => setState(() => last = v),
              );
            },
          ),
        ),
      ),
    );

    final input = find.descendant(
      of: find.byKey(const Key('money')),
      matching: find.byType(TextField),
    );
    await tester.enterText(input, '1200000');
    await tester.pump();
    expect(last, 1200000);
    expect(tester.widget<TextField>(input).controller!.text, '1.200.000');

    await tester.enterText(input, '12ab34');
    await tester.pump();
    expect(last, 1234);
    expect(tester.widget<TextField>(input).controller!.text, '1.234');

    await tester.enterText(input, '');
    await tester.pump();
    expect(last, 0);
    expect(tester.widget<TextField>(input).controller!.text, '');

    // Gõ từng phím sau khi xoá hết: số không bị nhân 10 vì "0" chèn lại (review T5-F4).
    final field = tester.widget<TextField>(input);
    for (final ch in '200000'.split('')) {
      final c = field.controller!;
      final off = c.selection.isValid ? c.selection.extentOffset : c.text.length;
      final text = c.text.substring(0, off) + ch + c.text.substring(off);
      c.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: off + 1));
      field.onChanged!(text);
      await tester.pump();
    }
    expect(last, 200000);
    expect(field.controller!.text, '200.000');
  });

  testWidgets('money field keeps caret on same value', (tester) async {
    var tick = 0;
    late StateSetter outerSetState;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              outerSetState = setState;
              return Column(
                children: [
                  Text('$tick'),
                  SalesWebMoneyField(
                    key: const Key('money'),
                    amountMinor: 1200000,
                    onChanged: (_) {},
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    final tf = tester.widget<TextField>(find.byType(TextField));
    tf.controller!.selection = const TextSelection.collapsed(offset: 3);
    outerSetState(() => tick = 1);
    await tester.pump();

    expect(tf.controller!.selection, const TextSelection.collapsed(offset: 3));
  });

  testWidgets('money field follows new amount', (tester) async {
    var amount = 100000;
    late StateSetter outerSetState;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              outerSetState = setState;
              return SalesWebMoneyField(
                key: const Key('money'),
                amountMinor: amount,
                onChanged: (_) {},
              );
            },
          ),
        ),
      ),
    );

    final tf = tester.widget<TextField>(find.byType(TextField));
    expect(tf.controller!.text, '100.000');

    outerSetState(() => amount = 441000);
    await tester.pump();
    expect(tf.controller!.text, '441.000');
  });

  testWidgets('percent segment walk in', (tester) async {
    final selected = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SalesPercentSegment(
            selectedIndex: 2,
            lowDisabled: true,
            onSelect: selected.add,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('btn_sg05_percent_0')));
    await tester.tap(find.byKey(const Key('btn_sg05_percent_50')));
    await tester.pump();
    expect(selected, isEmpty);

    await tester.tap(find.byKey(const Key('btn_sg05_percent_100')));
    await tester.pump();
    expect(selected, [100]);
  });

  testWidgets('toast onTap works on 390 and 1280', (tester) async {
    for (final size in const [Size(390, 844), Size(1280, 800)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      var tapped = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showSalesToast(
                  context,
                  title: 'Tiêu đề',
                  message: 'Nội dung',
                  type: VToastType.danger,
                  onTap: () => tapped++,
                ),
                child: const Text('show'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('show'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(VToast));
      await tester.pumpAndSettle();
      expect(tapped, 1, reason: 'size=$size');
    }
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });
}
