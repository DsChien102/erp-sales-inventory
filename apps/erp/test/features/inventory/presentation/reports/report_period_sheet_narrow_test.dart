import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/reports/report_period_sheet_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 12, 1);

Future<ReportPeriod?> _openSheet(
  WidgetTester tester, {
  ReportPeriod? current,
  ReportPeriodInitialMode initialMode = ReportPeriodInitialMode.auto,
}) async {
  ReportPeriod? result;
  var completed = false;
  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await showReportPeriodSheetNarrow(
                context,
                current: current ?? ReportPeriod.thisMonth(_today),
                today: _today,
                initialMode: initialMode,
              );
              completed = true;
            },
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  expect(completed, isFalse);
  return result;
}

void main() {
  testWidgets('tap_this_month_pops', (tester) async {
    ReportPeriod? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showReportPeriodSheetNarrow(
                  context,
                  current: ReportPeriod.lastMonth(_today),
                  today: _today,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tháng này'));
    await tester.pumpAndSettle();

    expect(result, ReportPeriod.thisMonth(_today));
  });

  testWidgets('custom_shows_dates_group', (tester) async {
    await _openSheet(tester);
    await tester.tap(find.text('Tùy chọn'));
    await tester.pumpAndSettle();

    expect(find.text('Từ ngày'), findsOneWidget);
    expect(find.text('Đến ngày'), findsOneWidget);
    expect(find.widgetWithText(VButton, 'Áp dụng'), findsOneWidget);
  });

  testWidgets('custom_error_red_group', (tester) async {
    await _openSheet(
      tester,
      current: ReportPeriod(
        from: DateTime(2026, 11, 20),
        to: DateTime(2026, 11, 10),
      ),
      initialMode: ReportPeriodInitialMode.custom,
    );

    expect(find.text('Ngày bắt đầu phải trước ngày kết thúc'), findsOneWidget);
    final group = tester.widget<Container>(
      find
          .descendant(
            of: find.byKey(const Key('report_period_sheet_dates_group')),
            matching: find.byType(Container),
          )
          .first,
    );
    final deco = group.decoration! as BoxDecoration;
    final ctx = tester.element(find.byKey(const Key('report_period_sheet_dates_group')));
    expect((deco.border! as Border).top.color, ctx.vColors.danger);

    final applyBtn = tester.widget<VButton>(
      find.widgetWithText(VButton, 'Áp dụng'),
    );
    expect(applyBtn.onPressed, isNull);
  });

  testWidgets('close_button_pops_null', (tester) async {
    ReportPeriod? result = ReportPeriod.thisMonth(_today);
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showReportPeriodSheetNarrow(
                  context,
                  current: ReportPeriod.thisMonth(_today),
                  today: _today,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });
}
