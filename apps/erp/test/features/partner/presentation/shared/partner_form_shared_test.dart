import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/presentation/shared/partner_alert_dialog.dart';
import 'package:erp/features/partner/presentation/shared/partner_form_layout.dart';
import 'package:erp/features/partner/presentation/shared/partner_narrow_bar.dart';
import 'package:erp/features/partner/presentation/shared/partner_web_crumb_header.dart';
import 'package:erp/features/partner/presentation/widgets/form/partner_form_footer.dart';
import 'package:erp/features/partner/presentation/widgets/form/partner_save_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PartnerNarrowBar renders title, subtitle and back button', (
    tester,
  ) async {
    var backed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: PartnerNarrowBar(
            title: 'Tạo cá nhân',
            subtitle: 'Loại hồ sơ: Cá nhân',
            onBack: () => backed = true,
          ),
        ),
      ),
    );

    expect(find.text('Tạo cá nhân'), findsOneWidget);
    expect(find.text('Loại hồ sơ: Cá nhân'), findsOneWidget);
    await tester.tap(find.byTooltip('Quay lại'));
    expect(backed, isTrue);
  });

  testWidgets('PartnerWebCrumbHeader renders crumb and triggers callback', (
    tester,
  ) async {
    var crumbed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PartnerWebCrumbHeader(
            crumb: 'KH & NCC',
            onCrumb: () => crumbed = true,
            title: const Text('Tạo cá nhân'),
          ),
        ),
      ),
    );

    expect(find.text('KH & NCC'), findsOneWidget);
    expect(find.text('Tạo cá nhân'), findsOneWidget);
    await tester.tap(find.text('KH & NCC'));
    expect(crumbed, isTrue);
  });

  testWidgets('showPartnerAlertDialog renders tone icon, lines and actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showPartnerAlertDialog<void>(
                context: context,
                icon: VIcons.warning,
                tone: PartnerTone.warning,
                title: 'Rời khỏi màn hình?',
                lines: const ['Những thay đổi chưa lưu sẽ bị mất.'],
                actions: (dialogContext) => [
                  VButton(
                    label: 'Ở lại chỉnh sửa',
                    variant: VButtonVariant.secondary,
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                ],
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Rời khỏi màn hình?'), findsOneWidget);
    expect(find.text('Những thay đổi chưa lưu sẽ bị mất.'), findsOneWidget);
    expect(find.text('Ở lại chỉnh sửa'), findsOneWidget);
  });

  testWidgets('840x900: grid falls back to one column, no overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(840, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PartnerFormWideLayout(
            main: const [
              PartnerWideCard(
                number: 3,
                title: 'Thông tin cá nhân',
                tag: PartnerFormTagKind.required,
                child: PartnerFieldGrid(
                  children: [
                    SizedBox(key: Key('c0'), height: 44),
                    SizedBox(key: Key('c1'), height: 44),
                  ],
                ),
              ),
            ],
            side: PartnerSaveSummary(
              checks: const [PartnerSaveCheck('Vai trò giao dịch', true)],
              primary: VButton(label: 'Lưu & Xem', onPressed: () {}),
              secondary: VButton(
                label: 'Hủy',
                variant: VButtonVariant.tertiary,
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final dy0 = tester.getTopLeft(find.byKey(const Key('c0'))).dy;
    final dy1 = tester.getTopLeft(find.byKey(const Key('c1'))).dy;
    expect(dy1, greaterThan(dy0));
  });

  for (final width in [1280.0, 1440.0, 1100.0, 840.0]) {
    testWidgets('${width.toInt()}: summary column sits 24 right of the cards, no overlap (R1)', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PartnerFormWideLayout(
              main: const [
                PartnerWideCard(
                  key: Key('card'),
                  number: 1,
                  title: 'Loại hồ sơ',
                ),
              ],
              side: PartnerSaveSummary(
                key: const Key('summary'),
                checks: const [PartnerSaveCheck('Vai trò giao dịch', true)],
                primary: VButton(label: 'Lưu & Xem', onPressed: () {}),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final card = tester.getRect(find.byKey(const Key('card')));
      final summary = tester.getRect(find.byKey(const Key('summary')));
      expect(summary.left - card.right, moreOrLessEquals(24, epsilon: 0.5));
      expect(summary.width, 300);
      final rightInset = width - 64 > 1100 ? (width - 1100) / 2 : 32.0;
      expect(width - summary.right, moreOrLessEquals(rightInset, epsilon: 0.5));
      expect(card.left, moreOrLessEquals(rightInset, epsilon: 0.5));
    });
  }

  testWidgets('320 at text scale 2.0 does not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2.0),
          ),
          child: Scaffold(
            body: Column(
              children: [
                PartnerNarrowBar(
                  title: 'Chỉnh sửa tổ chức',
                  subtitle: 'Loại hồ sơ: Tổ chức',
                  onBack: () {},
                ),
                const Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: PartnerFormGroup(
                      title: 'Thông tin tổ chức',
                      tag: PartnerFormTagKind.required,
                      child: Text('Nội dung'),
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: PartnerFormFooter(
              need: 'Cần có để lưu: vai trò, tên tổ chức, SĐT chính',
              primaryLabel: 'Lưu & Xem',
              secondaryLabel: 'Hủy',
              onPrimary: null,
              onSecondary: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
