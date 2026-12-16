import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:erp/features/pricing/presentation/widgets/form/price_rule_form_prompts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host({
  required VoidCallback Function(BuildContext) onTrigger,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(1280, 800),
        textScaler: TextScaler.linear(textScale),
      ),
      child: PricingSubrouteScope(
        isDialog: true,
        maxWidth: 640,
        child: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: onTrigger(context),
              child: const Text('OPEN'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  Future<void> setWebSize(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('opens unlimited on min month', (tester) async {
    await setWebSize(tester);
    await tester.pumpWidget(
      _host(
        onTrigger: (ctx) => () {
          pickPriceRuleEffectiveTo(
            ctx,
            current: null,
            minDate: DateTime.utc(2026, 11, 22),
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('price_rule_effective_to_dialog')),
      findsOneWidget,
    );
    expect(find.text('Không giới hạn'), findsOneWidget);
    expect(find.text('Tháng 11, 2026'), findsOneWidget);
    for (final wd in const ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN']) {
      expect(find.text(wd), findsOneWidget);
    }

    // Ngày 21 bị disable (opacity .45), ngày 22 bấm được
    final day21Finder = find.byKey(const ValueKey('price_rule_cal_2026-11-21'));
    final day21Opacity = tester.widget<Opacity>(
      find.ancestor(of: day21Finder, matching: find.byType(Opacity)).first,
    );
    expect(day21Opacity.opacity, closeTo(0.45, 0.01));

    final day22Finder = find.byKey(const ValueKey('price_rule_cal_2026-11-22'));
    expect(day22Finder, findsOneWidget);
  });

  testWidgets('pick day then done', (tester) async {
    await setWebSize(tester);
    ({bool unlimited, DateTime? date})? result;
    await tester.pumpWidget(
      _host(
        onTrigger: (ctx) => () async {
          result = await pickPriceRuleEffectiveTo(
            ctx,
            current: null,
            minDate: DateTime.utc(2026, 11, 22),
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('price_rule_cal_2026-11-30')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_price_rule_effective_done')));
    await tester.pumpAndSettle();

    expect(result?.unlimited, isFalse);
    expect(result?.date, DateTime.utc(2026, 11, 30));
  });

  testWidgets('unlimited clears day', (tester) async {
    await setWebSize(tester);
    ({bool unlimited, DateTime? date})? result;
    await tester.pumpWidget(
      _host(
        onTrigger: (ctx) => () async {
          result = await pickPriceRuleEffectiveTo(
            ctx,
            current: DateTime.utc(2026, 12, 31),
            minDate: DateTime.utc(2026, 11, 22),
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(find.text('Tháng 12, 2026'), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('btn_price_rule_effective_unlimited')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_price_rule_effective_done')));
    await tester.pumpAndSettle();

    expect(result?.unlimited, isTrue);
    expect(result?.date, isNull);
  });

  testWidgets('prev month disabled before min', (tester) async {
    await setWebSize(tester);
    await tester.pumpWidget(
      _host(
        onTrigger: (ctx) => () {
          pickPriceRuleEffectiveTo(
            ctx,
            current: null,
            minDate: DateTime.utc(2026, 11, 22),
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    final prevBtn = find.bySemanticsLabel('Tháng trước');
    await tester.tap(prevBtn);
    await tester.pump();
    // Vẫn ở Tháng 11, 2026
    expect(find.text('Tháng 11, 2026'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Tháng sau'));
    await tester.pump();
    expect(find.text('Tháng 12, 2026'), findsOneWidget);
  });

  testWidgets('cancel, close, esc return null', (tester) async {
    await setWebSize(tester);
    ({bool unlimited, DateTime? date})? result = (
      unlimited: false,
      date: DateTime.utc(2026, 11, 22),
    );
    await tester.pumpWidget(
      _host(
        onTrigger: (ctx) => () async {
          result = await pickPriceRuleEffectiveTo(
            ctx,
            current: null,
            minDate: DateTime.utc(2026, 11, 22),
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(result, isNull);

    result = (unlimited: false, date: DateTime.utc(2026, 11, 22));
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Đóng'));
    await tester.pumpAndSettle();
    expect(result, isNull);

    result = (unlimited: false, date: DateTime.utc(2026, 11, 22));
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('text scale 1.3 no overflow', (tester) async {
    await setWebSize(tester);
    await tester.pumpWidget(
      _host(
        textScale: 1.3,
        onTrigger: (ctx) => () {
          pickPriceRuleEffectiveTo(
            ctx,
            current: null,
            minDate: DateTime.utc(2026, 11, 22),
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
