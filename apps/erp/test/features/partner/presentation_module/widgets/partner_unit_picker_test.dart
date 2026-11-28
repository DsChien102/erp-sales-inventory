import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/presentation/data/vn_administrative_unit.dart';
import 'package:erp/features/partner/presentation/data/vn_administrative_units_loader.dart';
import 'package:erp/features/partner/presentation/widgets/form/partner_unit_picker_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<VnAdministrativeUnit> units;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    units = await VnAdministrativeUnitsLoader.load();
  });

  test('provinces sort Vietnamese-aware', () {
    final sorted = sortUnitsVietnamese(units).map((u) => u.fullName).toList();
    expect(
      sorted.indexOf('Thành phố Đà Nẵng'),
      lessThan(sorted.indexOf('Thành phố Hà Nội')),
    );
    expect(
      sorted.indexOf('Tỉnh Điện Biên'),
      lessThan(sorted.indexOf('Tỉnh Gia Lai')),
    );
  });

  testWidgets(
    '390: tabs, ward tab disabled until a province, selected row has check',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showPartnerUnitPicker(
                  context: context,
                  units: units,
                  province: 'Thành phố Cần Thơ',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Tỉnh / thành phố'), findsOneWidget);
      expect(find.text('Xã / phường'), findsOneWidget);
      expect(find.byIcon(VIcons.check.value), findsOneWidget);
    },
  );

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets('${size.width.toInt()}: ward step is disabled until a province is chosen', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showPartnerUnitPicker(context: context, units: units),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Xã / phường'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('list_wards')), findsNothing);

      await tester.tap(find.text('Thành phố Cần Thơ'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('list_wards')), findsOneWidget);
    });
  }

  testWidgets(
    '1280: picker dialog has exactly one close button and a two-column grid',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showPartnerUnitPicker(
                  context: context,
                  units: units,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Đóng'), findsOneWidget);
      final sorted = sortUnitsVietnamese(units);
      final firstPos = tester.getTopLeft(find.text(sorted[0].fullName));
      final secondPos = tester.getTopLeft(find.text(sorted[1].fullName));
      expect(firstPos.dy, equals(secondPos.dy));
      expect(secondPos.dx, greaterThan(firstPos.dx));
    },
  );

  testWidgets('search folds accents and shows the empty message', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showPartnerUnitPicker(
                context: context,
                units: units,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('input_unit_search')),
      'can tho',
    );
    await tester.pumpAndSettle();
    expect(find.text('Thành phố Cần Thơ'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('input_unit_search')),
      'sai gon',
    );
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy tỉnh / thành phố'), findsOneWidget);
  });
}
