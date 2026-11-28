import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    '390: deactivate sheet reason counter and primary warning on the icon row; keeps deactivate_* keys',
    (tester) async {
      String? result = 'sentinel';
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showPartnerStatusConfirmSheet(
                    context,
                    kind: PartnerStatusConfirmKind.deactivate,
                    primaryOf: 'Công ty Minh Phát',
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e02_u01_fr05_01')), findsOneWidget);
      expect(find.byKey(const Key('deactivate_primary_contact_warning')), findsOneWidget);
      expect(find.text('0/200'), findsOneWidget);

      final warnBox = find.byKey(const Key('deactivate_primary_contact_warning'));
      final warnIcon = find.descendant(of: warnBox, matching: find.byType(VIcon));
      final warnText = find.descendant(of: warnBox, matching: find.textContaining('Công ty Minh Phát'));
      expect(
        (tester.getTopLeft(warnIcon).dy - tester.getTopLeft(warnText).dy).abs(),
        lessThanOrEqualTo(4),
      );

      await tester.enterText(find.byKey(const Key('deactivate_reason_input')), '  Tạm nghỉ  ');
      await tester.pumpAndSettle();
      expect(find.text('12/200'), findsOneWidget);

      await tester.tap(find.byKey(const Key('deactivate_confirm')));
      await tester.pumpAndSettle();
      expect(result, 'Tạm nghỉ');
    },
  );

  testWidgets('390: reactivate sheet keeps reactivate_* keys and returns empty reason', (
    tester,
  ) async {
    String? result = 'sentinel';
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showPartnerStatusConfirmSheet(
                  context,
                  kind: PartnerStatusConfirmKind.reactivate,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_e02_u01_fr03_01')), findsOneWidget);
    expect(find.byKey(const Key('reactivate_cancel')), findsOneWidget);
    expect(find.byKey(const Key('reactivate_confirm')), findsOneWidget);

    await tester.tap(find.byKey(const Key('reactivate_confirm')));
    await tester.pumpAndSettle();
    expect(result, '');
  });
}
