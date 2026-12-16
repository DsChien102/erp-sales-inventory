import 'dart:ui' as ui;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_choice_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('InventoryChoiceTile', () {
    testWidgets('choice_tile_states', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        wrap(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InventoryChoiceTile(
                key: const Key('normal'),
                title: 'Thường',
                subtitle: 'Mô tả thường',
                selected: false,
                onTap: () {},
              ),
              InventoryChoiceTile(
                key: const Key('selected'),
                title: 'Đang chọn',
                subtitle: 'Mô tả chọn',
                selected: true,
                onTap: () {},
              ),
              InventoryChoiceTile(
                key: const Key('invalid'),
                title: 'Lỗi',
                selected: false,
                invalid: true,
                onTap: () {},
              ),
            ],
          ),
        ),
      );

      final ctx = tester.element(find.byKey(const Key('normal')));
      final colors = ctx.vColors;

      Container containerOf(Key key) => tester.widget<Container>(
        find.descendant(of: find.byKey(key), matching: find.byType(Container)).first,
      );

      final normalDec = containerOf(const Key('normal')).decoration as BoxDecoration;
      expect((normalDec.border as Border).top.color, colors.borderDefault);
      expect(normalDec.color, colors.surface);

      final selectedDec = containerOf(const Key('selected')).decoration as BoxDecoration;
      expect((selectedDec.border as Border).top.color, colors.primary);
      expect(selectedDec.color, colors.surfaceBrand);

      // Radio border width 5 when selected
      final radioSelected = tester.widget<Container>(
        find.descendant(
          of: find.byKey(const Key('selected')),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).shape == BoxShape.circle,
          ),
        ),
      );
      expect(((radioSelected.decoration as BoxDecoration).border as Border).top.width, 5);

      final invalidDec = containerOf(const Key('invalid')).decoration as BoxDecoration;
      expect((invalidDec.border as Border).top.color, colors.danger);

      final semantics = tester.getSemantics(find.byKey(const Key('selected')));
      expect(semantics.flagsCollection.isSelected, ui.Tristate.isTrue);
    });

    testWidgets('choice_tile_equal_height_row', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 720,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: InventoryChoiceTile(
                      key: const Key('t1'),
                      title: 'Ngắn',
                      subtitle: '1 dòng',
                      selected: true,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InventoryChoiceTile(
                      key: const Key('t2'),
                      title: 'Trung bình',
                      subtitle: 'Một dòng mô tả',
                      selected: false,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InventoryChoiceTile(
                      key: const Key('t3'),
                      title: 'Dài hơn nhiều',
                      subtitle:
                          'Mô tả rất dài để xuống nhiều dòng trong ô chọn hẹp này',
                      selected: false,
                      onTap: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final h1 = tester.getSize(find.byKey(const Key('t1'))).height;
      final h2 = tester.getSize(find.byKey(const Key('t2'))).height;
      final h3 = tester.getSize(find.byKey(const Key('t3'))).height;
      expect(h1, equals(h3));
      expect(h2, equals(h3));
      expect(h3, greaterThan(60));
    });
  });
}
