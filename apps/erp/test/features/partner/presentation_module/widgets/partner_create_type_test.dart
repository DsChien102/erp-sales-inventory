import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/presentation/widgets/list/partner_create_type_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child, {Size size = const Size(390, 844)}) {
    return MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('390: create type sheet rows pop person / organization', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    PartnerType? result;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await showPartnerCreateType(context);
            },
            child: const Text('Tạo'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tạo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('partner_create_person')));
    await tester.pumpAndSettle();
    expect(result, PartnerType.person);

    await tester.tap(find.text('Tạo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('partner_create_organization')));
    await tester.pumpAndSettle();
    expect(result, PartnerType.organization);
  });

  testWidgets(
    '1280: create type dialog defaults to person, Tiếp tục returns it, Hủy returns null',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      PartnerType? result = PartnerType.organization;
      await tester.pumpWidget(
        wrap(
          size: const Size(1280, 800),
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showPartnerCreateType(context);
              },
              child: const Text('Tạo'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tạo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      expect(result, PartnerType.person);

      await tester.tap(find.text('Tạo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(result, isNull);
    },
  );

  testWidgets('1280: arrow keys move the create type selection', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    PartnerType? result;
    await tester.pumpWidget(
      wrap(
        size: const Size(1280, 800),
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await showPartnerCreateType(context);
            },
            child: const Text('Tạo'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tạo'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    expect(result, PartnerType.organization);
  });

  Future<List<PartnerType?>> openWide(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final results = <PartnerType?>[];
    await tester.pumpWidget(
      wrap(
        size: const Size(1280, 800),
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              results.add(await showPartnerCreateType(context));
            },
            child: const Text('Tạo'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Tạo'));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('1280: Enter confirms once; a second Enter while closing does not pop the page', (
    tester,
  ) async {
    final results = await openWide(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(results, [PartnerType.organization]);
    expect(find.text('Tạo'), findsOneWidget);
  });

  testWidgets('1280: Enter on a focused Hủy cancels instead of continuing', (tester) async {
    final results = await openWide(tester);
    Focus.of(tester.element(find.text('Hủy'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(results, [null]);
  });
}
