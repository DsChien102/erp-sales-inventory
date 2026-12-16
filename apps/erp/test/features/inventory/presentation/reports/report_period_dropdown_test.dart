import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/reports/report_period_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 12, 1);

Widget _wrap(Widget child) => MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 40, right: 40),
            child: child,
          ),
        ),
      ),
    );

void main() {
  testWidgets('dropdown_opens_under_button_right_aligned', (tester) async {
    await tester.pumpWidget(
      _wrap(
        ReportPeriodButton(
          period: ReportPeriod.thisMonth(_today),
          today: _today,
          onChanged: (_) {},
        ),
      ),
    );

    final btnFinder = find.byKey(const Key('report_period_button'));
    await tester.tap(btnFinder);
    await tester.pumpAndSettle();

    final panelFinder = find.byKey(const Key('report_period_panel'));
    expect(panelFinder, findsOneWidget);

    final btnRect = tester.getRect(btnFinder);
    final panelRect = tester.getRect(panelFinder);
    expect(panelRect.right, closeTo(btnRect.right, 1.0));
    expect(panelRect.top, closeTo(btnRect.bottom + 6, 1.0));
    expect(panelRect.width, closeTo(320, 1.0));
  });

  testWidgets('pick_last_month_applies_and_closes', (tester) async {
    ReportPeriod? picked;
    await tester.pumpWidget(
      _wrap(
        ReportPeriodButton(
          period: ReportPeriod.thisMonth(_today),
          today: _today,
          onChanged: (p) => picked = p,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('report_period_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tháng trước'));
    await tester.pumpAndSettle();

    expect(picked, ReportPeriod.lastMonth(_today));
    expect(find.byKey(const Key('report_period_panel')), findsNothing);
  });

  testWidgets('custom_invalid_disables_apply', (tester) async {
    ReportPeriod? picked;
    await tester.pumpWidget(
      _wrap(
        ReportPeriodButton(
          period: ReportPeriod.thisMonth(_today),
          today: _today,
          onChanged: (p) => picked = p,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('report_period_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tùy chọn'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byKey(const Key('report_period_panel'))).width,
        closeTo(360, 1.0));

    await tester.enterText(
      find.byKey(const Key('report_period_from_input')),
      '20/11/2026',
    );
    await tester.enterText(
      find.byKey(const Key('report_period_to_input')),
      '10/11/2026',
    );
    await tester.pump();

    expect(
      find.text('Ngày bắt đầu phải trước ngày kết thúc'),
      findsOneWidget,
    );

    final applyBtn = tester.widget<VButton>(
      find.widgetWithText(VButton, 'Áp dụng'),
    );
    expect(applyBtn.onPressed, isNull);
    expect(picked, isNull);
  });

  testWidgets('custom_apply', (tester) async {
    ReportPeriod? picked;
    await tester.pumpWidget(
      _wrap(
        ReportPeriodButton(
          period: ReportPeriod.thisMonth(_today),
          today: _today,
          onChanged: (p) => picked = p,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('report_period_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tùy chọn'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('report_period_from_input')),
      '01/11/2026',
    );
    await tester.enterText(
      find.byKey(const Key('report_period_to_input')),
      '15/11/2026',
    );
    await tester.pump();

    await tester.tap(find.widgetWithText(VButton, 'Áp dụng'));
    await tester.pumpAndSettle();

    expect(
      picked,
      ReportPeriod(from: DateTime(2026, 11, 1), to: DateTime(2026, 11, 15)),
    );
    expect(find.byKey(const Key('report_period_panel')), findsNothing);
  });

  testWidgets('escape_closes', (tester) async {
    await tester.pumpWidget(
      _wrap(
        ReportPeriodButton(
          period: ReportPeriod.thisMonth(_today),
          today: _today,
          onChanged: (_) {},
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('report_period_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('report_period_panel')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('report_period_panel')), findsNothing);
  });
}
