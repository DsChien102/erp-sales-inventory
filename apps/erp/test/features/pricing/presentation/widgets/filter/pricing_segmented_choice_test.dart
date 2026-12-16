import 'dart:ui' show Tristate;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/presentation/widgets/filter/pricing_segmented_choice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child, {double width = 390, double textScale = 1.0}) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      builder: (context, w) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: w!,
      ),
      home: Scaffold(
        body: Center(
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
  }

  testWidgets('narrow fills width, selected brand', (tester) async {
    CustomerPriceRuleDerivedStatus? tapped;
    await tester.pumpWidget(
      wrap(
        PricingSegmentedChoice<CustomerPriceRuleDerivedStatus?>(
          style: PricingSegmentStyle.narrow,
          selected: CustomerPriceRuleDerivedStatus.applying,
          onChanged: (v) => tapped = v,
          options: const [
            (null, 'Tất cả'),
            (CustomerPriceRuleDerivedStatus.applying, 'Đang áp dụng'),
            (CustomerPriceRuleDerivedStatus.notYetEffective, 'Chưa hiệu lực'),
          ],
          optionKeyBuilder: (v) =>
              ValueKey('price_rule_filter_status_${v?.name ?? 'all'}'),
        ),
        width: 358,
      ),
    );

    final allRect = tester.getRect(
      find.byKey(const ValueKey('price_rule_filter_status_all')),
    );
    final applyingRect = tester.getRect(
      find.byKey(const ValueKey('price_rule_filter_status_applying')),
    );
    final notYetRect = tester.getRect(
      find.byKey(const ValueKey('price_rule_filter_status_notYetEffective')),
    );

    const expectedWidth = (358 - 6 - 4) / 3;
    expect(allRect.width, closeTo(expectedWidth, 1.0));
    expect(applyingRect.width, closeTo(expectedWidth, 1.0));
    expect(notYetRect.width, closeTo(expectedWidth, 1.0));

    final colors = tester
        .element(
          find.byType(PricingSegmentedChoice<CustomerPriceRuleDerivedStatus?>),
        )
        .vColors;
    final applyingText = tester.widget<Text>(find.text('Đang áp dụng'));
    expect(applyingText.style?.color, colors.textBrand);

    final applyingContainer = tester.widget<Container>(
      find.descendant(
        of: find.byKey(const ValueKey('price_rule_filter_status_applying')),
        matching: find.byType(Container),
      ),
    );
    final deco = applyingContainer.decoration! as BoxDecoration;
    expect(deco.color, colors.surface);

    final semantics = tester.getSemantics(
      find.byKey(const ValueKey('price_rule_filter_status_applying')),
    );
    expect(semantics.flagsCollection.isSelected, Tristate.isTrue);

    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_status_notYetEffective')),
    );
    expect(tapped, CustomerPriceRuleDerivedStatus.notYetEffective);
  });

  testWidgets('selected outside options lights none', (tester) async {
    await tester.pumpWidget(
      wrap(
        PricingSegmentedChoice<CustomerPriceRuleDerivedStatus?>(
          style: PricingSegmentStyle.narrow,
          selected: null,
          onChanged: (_) {},
          options: const [
            (CustomerPriceRuleDerivedStatus.disabled, 'Đã tắt'),
            (CustomerPriceRuleDerivedStatus.expired, 'Hết hiệu lực'),
            (CustomerPriceRuleDerivedStatus.needsReview, 'Cần kiểm tra'),
          ],
          optionKeyBuilder: (v) =>
              ValueKey('price_rule_filter_status_${v?.name ?? 'all'}'),
        ),
        width: 358,
      ),
    );

    for (final name in ['disabled', 'expired', 'needsReview']) {
      final sem = tester.getSemantics(
        find.byKey(ValueKey('price_rule_filter_status_$name')),
      );
      expect(sem.flagsCollection.isSelected, Tristate.isFalse);
    }
  });

  testWidgets('wide wraps to content', (tester) async {
    await tester.pumpWidget(
      wrap(
        Align(
          alignment: Alignment.centerLeft,
          child: PricingSegmentedChoice<CustomerPriceRuleDerivedStatus?>(
            style: PricingSegmentStyle.wide,
            selected: CustomerPriceRuleDerivedStatus.disabled,
            onChanged: (_) {},
            options: const [
              (null, 'Tất cả'),
              (CustomerPriceRuleDerivedStatus.applying, 'Đang áp dụng'),
              (CustomerPriceRuleDerivedStatus.notYetEffective, 'Chưa hiệu lực'),
              (CustomerPriceRuleDerivedStatus.disabled, 'Đã tắt'),
              (CustomerPriceRuleDerivedStatus.expired, 'Hết hiệu lực'),
              (CustomerPriceRuleDerivedStatus.needsReview, 'Cần kiểm tra'),
            ],
            optionKeyBuilder: (v) =>
                ValueKey('price_rule_filter_status_${v?.name ?? 'all'}'),
          ),
        ),
        width: 476,
      ),
    );

    expect(tester.takeException(), isNull);

    final firstRect = tester.getRect(
      find.byKey(const ValueKey('price_rule_filter_status_all')),
    );
    final lastRect = tester.getRect(
      find.byKey(const ValueKey('price_rule_filter_status_needsReview')),
    );
    expect(firstRect.height, closeTo(30, 0.5));
    expect(lastRect.top, greaterThan(firstRect.top));
  });

  testWidgets('narrow text scale 2.0 no overflow', (tester) async {
    await tester.pumpWidget(
      wrap(
        PricingSegmentedChoice<CustomerPriceRuleDerivedStatus?>(
          style: PricingSegmentStyle.narrow,
          selected: CustomerPriceRuleDerivedStatus.notYetEffective,
          onChanged: (_) {},
          options: const [
            (null, 'Tất cả'),
            (CustomerPriceRuleDerivedStatus.applying, 'Đang áp dụng'),
            (CustomerPriceRuleDerivedStatus.notYetEffective, 'Chưa hiệu lực'),
          ],
        ),
        width: 320,
        textScale: 2.0,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Chưa hiệu lực'), findsOneWidget);
  });
}
