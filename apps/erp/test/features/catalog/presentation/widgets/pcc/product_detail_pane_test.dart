import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/presentation.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_detail_pane.dart';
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

Future<List<String>> _pump(
  WidgetTester tester,
  ProductControlCenterState state, {
  bool dangerOpen = false,
}) async {
  tester.view.physicalSize = const Size(560, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final log = <String>[];
  var open = dangerOpen;
  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      home: StatefulBuilder(
        builder: (context, setState) => ProductDetailPane(
          state: state,
          product: _product,
          dangerOpen: open,
          onToggleDanger: () => setState(() => open = !open),
          onClose: () => log.add('close'),
          actions: ProductPccActions(
            openProfile: () => log.add('profile'),
            openImages: () => log.add('images'),
            openUnits: () => log.add('units'),
            openStock: () => log.add('stock'),
            openBasePrice: () => log.add('basePrice'),
            openPriceBands: () => log.add('priceBands'),
            openGroup: (g) => log.add('group ${g.groupId}'),
            openNote: () => log.add('note'),
            openHistory: () => log.add('history'),
            openChecklist: () => log.add('checklist'),
            retry: () => log.add('retry'),
            deactivate: () => log.add('deactivate'),
            reactivate: () => log.add('reactivate'),
            delete: () => log.add('delete'),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return log;
}

double _y(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;

void main() {
  testWidgets('head shows thumb name badge facts close', (tester) async {
    final log = await _pump(tester, pccLoaded(pccDto()));

    expect(find.text('Amoxicillin 500mg'), findsOneWidget);
    expect(find.text('Sẵn sàng bán'), findsOneWidget);
    expect(find.text('Giá niêm yết: 125,000 đ'), findsOneWidget);
    expect(find.text('Tồn (hộp): 24'), findsOneWidget);
    await tester.tap(find.byTooltip('Đóng'));
    expect(log, ['close']);
  });

  testWidgets('groups and rows in order', (tester) async {
    await _pump(tester, pccLoaded(pccDto()));

    final order = [
      'Thông tin sản phẩm',
      'Hồ sơ sản phẩm',
      'Ảnh sản phẩm',
      'Đơn vị đo lường',
      'Thông tin dược',
      'Ghi chú',
      'Giá & tồn kho',
      'Giá cơ sở',
      'Khung giá',
      'Tồn kho',
      'Lịch sử thay đổi',
      'Nâng cao',
    ];
    final ys = [for (final t in order) _y(tester, t)];
    expect(ys, [...ys]..sort());
    expect(find.text('Xem tồn kho'), findsOneWidget);
    expect(find.text('Xem'), findsOneWidget);
    expect(find.text('4/4 trường đã điền'), findsOneWidget);
  });

  testWidgets('inactive badge and danger subtitle', (tester) async {
    final log = await _pump(tester, pccLoaded(pccDto(status: ProductBusinessStatus.inactive)));

    expect(find.text('Ngừng KD'), findsOneWidget);
    expect(find.text('Kinh doanh lại · Xoá sản phẩm'), findsOneWidget);
    expect(find.text('Kinh doanh lại'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('btn_product_lifecycle_danger_toggle')));
    await tester.tap(find.byKey(const Key('btn_product_lifecycle_danger_toggle')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Xoá sản phẩm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kinh doanh lại'));
    await tester.tap(find.text('Xoá sản phẩm'));
    expect(log, ['reactivate', 'delete']);
  });

  testWidgets('loading: no badge, skeleton, title from list', (tester) async {
    await _pump(
      tester,
      const ProductControlCenterState(status: ProductControlCenterStatus.loading),
    );

    expect(find.text('Amoxicillin 500mg'), findsOneWidget);
    expect(find.byType(VBadge), findsNothing);
    expect(find.byType(VSkeleton), findsNWidgets(10));
    expect(find.text('Hồ sơ sản phẩm'), findsNothing);
    expect(find.textContaining('Giá niêm yết'), findsNothing);
  });

  testWidgets('error: message and retry reloads', (tester) async {
    final log = await _pump(
      tester,
      const ProductControlCenterState(
        status: ProductControlCenterStatus.failure,
        errorMessage: 'Sản phẩm không tồn tại hoặc đã bị xoá.',
      ),
    );

    expect(find.text('Sản phẩm không tồn tại hoặc đã bị xoá.'), findsOneWidget);
    expect(find.byType(VBadge), findsNothing);
    expect(find.text('Nâng cao'), findsNothing);
    await tester.tap(find.text('Thử lại'));
    expect(log, ['retry']);
  });

  testWidgets('banner counts required only', (tester) async {
    await _pump(tester, pccLoaded(pccDto(images: 0, blockers: ['missing_image'])));
    expect(find.textContaining('Cần bổ sung'), findsNothing);

    await _pump(
      tester,
      pccLoaded(pccDto(blockers: ['missing_image', 'missing_price', 'missing_price_band'])),
    );
    expect(find.text('Cần bổ sung (2)'), findsOneWidget);
  });

  testWidgets('row tap and text button both open', (tester) async {
    final log = await _pump(tester, pccLoaded(pccDto()));

    await tester.tap(find.text('Ghi chú'));
    await tester.tap(find.text('Sửa').first);
    await tester.ensureVisible(find.text('Xem'));
    await tester.tap(find.text('Xem'));
    expect(log, ['note', 'profile', 'history']);
  });
}
