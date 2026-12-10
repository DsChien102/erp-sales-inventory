import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/presentation.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_control_center_narrow.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_pcc_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pcc_fixtures.dart';

const _product = ProductListItemModel(
  id: 'p1',
  name: 'Amoxicillin 500mg',
  businessStatus: ProductBusinessStatus.active,
  readinessStatus: ProductReadinessStatus.ready,
);

Future<void> _pump(
  WidgetTester tester,
  ProductControlCenterDto dto, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  var open = false;
  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: StatefulBuilder(
        builder: (context, setState) => ProductControlCenterNarrow(
          state: pccLoaded(dto),
          product: _product,
          dangerOpen: open,
          onToggleDanger: () => setState(() => open = !open),
          onBack: () {},
          actions: ProductPccActions(
            openProfile: () {},
            openImages: () {},
            openUnits: () {},
            openStock: () {},
            openBasePrice: () {},
            openPriceBands: () {},
            openGroup: (_) {},
            openNote: () {},
            openHistory: () {},
            openChecklist: () {},
            deactivate: () {},
            reactivate: () {},
            delete: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('hero, groups, values, chevrons', (tester) async {
    await _pump(tester, pccDto());

    for (final text in [
      'Giá niêm yết: 125,000 đ',
      'Tồn (hộp): 24',
      'Thông tin',
      'AMX500',
      '3 ảnh',
      'hộp',
      '4/4',
      'Đã điền',
      'Giá & tồn kho',
      '80,000 đ',
      '125,000 đ',
      'Sàn 110,000 đ · Khung giá mặc định',
      '24 hộp',
      '20/11',
      'Cập nhật khung giá',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Sẵn sàng bán'), findsOneWidget);
    expect(find.text('Sửa'), findsNothing);
    expect(
      find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.chevronRight),
      findsNWidgets(9),
    );
  });

  testWidgets('missing values in danger', (tester) async {
    await _pump(
      tester,
      pccDto(baseUnit: null, basePrice: null, band: null, blockers: ['missing_base_unit']),
    );

    expect(find.text('Thiếu'), findsNWidgets(3));
    final danger = tester.element(find.text('Thiếu').first).vColors.danger;
    for (final text in tester.widgetList<Text>(find.text('Thiếu'))) {
      expect(text.style?.color, danger);
    }
  });

  testWidgets('advanced collapsed by default', (tester) async {
    await _pump(tester, pccDto());
    expect(find.text('Ngừng kinh doanh'), findsNothing);

    await tester.ensureVisible(find.text('Nâng cao'));
    await tester.tap(find.text('Nâng cao'));
    await tester.pumpAndSettle();
    expect(find.text('Ngừng kinh doanh'), findsOneWidget);
    expect(find.text('Xoá sản phẩm'), findsOneWidget);
  });

  testWidgets('text scale 2 at 320 no overflow', (tester) async {
    await _pump(
      tester,
      pccDto(blockers: ['missing_price'], groups: [pccGroup(filled: 1, missing: true)]),
      size: const Size(320, 640),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
