import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_calc_hero.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_inset_group.dart';
import 'package:erp/features/inventory/presentation/reports/widgets/report_narrow_top.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  testWidgets('report_narrow_top_shows_period_and_as_of', (tester) async {
    var tapped = false;
    final today = DateTime(2026, 12, 1, 9, 41);
    final period = ReportPeriod.lastMonth(today);
    await tester.pumpWidget(_wrap(
      ReportNarrowTop(
        period: period,
        today: today,
        asOf: today,
        onPickPeriod: () => tapped = true,
      ),
    ));

    expect(find.text('Tháng 11/2026'), findsOneWidget);
    expect(find.text('01/11 – 30/11/2026 · đến 01/12'), findsOneWidget);
    await tester.tap(find.byKey(const Key('report_narrow_period_pill')));
    expect(tapped, isTrue);
  });

  testWidgets('report_narrow_top_without_as_of_shows_range_only',
      (tester) async {
    final today = DateTime(2026, 12, 1, 9, 41);
    final period = ReportPeriod.lastMonth(today);
    await tester.pumpWidget(_wrap(
      ReportNarrowTop(
        period: period,
        today: today,
        onPickPeriod: () {},
      ),
    ));
    expect(find.text('01/11 – 30/11/2026'), findsOneWidget);
  });

  testWidgets('report_calc_hero_renders_negative_danger_and_badge',
      (tester) async {
    final danger = VColorScheme.light.danger;
    await tester.pumpWidget(_wrap(
      ReportCalcHero(
        label: 'Lãi sau hao hụt',
        value: '−100.000đ',
        valueColor: danger,
        lines: const [
          ReportCalcLine(label: 'Doanh thu thuần', value: '500.000đ'),
          ReportCalcLine(
            label: '= Lãi gộp',
            value: '+50.000đ',
            badgeText: '10,0%',
            isSum: true,
          ),
        ],
      ),
    ));

    final bigText = tester.widget<Text>(find.text('−100.000đ'));
    expect(bigText.style?.color, danger);
    expect(bigText.style?.fontWeight, FontWeight.w700);
    expect(find.text('10,0%'), findsOneWidget);
  });

  testWidgets('report_inset_group_renders_header_and_tap', (tester) async {
    var tapped = false;
    final danger = VColorScheme.light.danger;
    await tester.pumpWidget(_wrap(
      ReportInsetGroup(
        title: 'Theo sản phẩm',
        count: 1,
        rows: [
          ReportInsetRow(
            title: const Text('Nobivac DHPPi'),
            subtitles: const [Text('DT 7.280.000đ')],
            trailingValue: '−12.000đ',
            trailingColor: danger,
            trailingSub: '−0,2%',
            onTap: () => tapped = true,
          ),
        ],
      ),
    ));

    expect(find.text('Theo sản phẩm'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    final val = tester.widget<Text>(find.text('−12.000đ'));
    expect(val.style?.color, danger);
    await tester.tap(find.text('Nobivac DHPPi'));
    expect(tapped, isTrue);
  });
}
