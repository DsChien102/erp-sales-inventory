import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/logic/partner_list_state.dart';
import 'package:erp/features/partner/presentation/widgets/list/partner_filter_dialog.dart';
import 'package:erp/features/partner/presentation/widgets/list/partner_filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child, {Size size = const Size(390, 844), double textScale = 1.0}) {
    return MediaQuery(
      data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale)),
      child: MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('each group has Tất cả and selection shows a check', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showPartnerFilter(
              context,
              const PartnerFilterSelection(role: PartnerRoleFilter.customer),
            ),
            child: const Text('Mở lọc'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở lọc'));
    await tester.pumpAndSettle();

    expect(find.text('Tất cả'), findsNWidgets(4));
    expect(find.byKey(const Key('partner_updated_time_filters')), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.check),
      findsNWidgets(4),
    );
  });

  testWidgets('no Tùy chọn chip', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showPartnerFilter(context, const PartnerFilterSelection()),
            child: const Text('Mở lọc'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở lọc'));
    await tester.pumpAndSettle();

    expect(find.text('Tùy chọn'), findsNothing);
  });

  testWidgets('Đặt lại clears all; Áp dụng returns the selection', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    PartnerFilterSelection? result;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await showPartnerFilter(
                context,
                const PartnerFilterSelection(
                  role: PartnerRoleFilter.customer,
                  partnerType: PartnerType.organization,
                ),
              );
            },
            child: const Text('Mở lọc'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở lọc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đặt lại'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 ngày gần đây'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Áp dụng'));
    await tester.pumpAndSettle();

    expect(
      result,
      const PartnerFilterSelection(updatedTime: PartnerUpdatedTimeFilter.last7Days),
    );
  });

  testWidgets('1280: filter dialog shows N đang chọn and one close button', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrap(
        size: const Size(1280, 800),
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showPartnerFilter(
              context,
              const PartnerFilterSelection(
                role: PartnerRoleFilter.customer,
                partnerType: PartnerType.person,
                status: PartnerStatus.active,
                updatedTime: PartnerUpdatedTimeFilter.last30Days,
              ),
            ),
            child: const Text('Mở lọc'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở lọc'));
    await tester.pumpAndSettle();

    expect(find.byType(PartnerFilterDialog), findsOneWidget);
    expect(find.text('4 đang chọn'), findsOneWidget);
    expect(find.byTooltip('Đóng'), findsOneWidget);
  });

  testWidgets('320 at text scale 2.0 filter sheet does not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrap(
        size: const Size(320, 640),
        textScale: 2.0,
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showPartnerFilter(context, const PartnerFilterSelection()),
            child: const Text('Mở lọc'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở lọc'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
