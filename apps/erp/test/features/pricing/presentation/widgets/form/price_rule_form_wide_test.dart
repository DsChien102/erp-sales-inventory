import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/logic/price_rule_form_state.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:erp/features/pricing/presentation/widgets/form/price_rule_form_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Widget _wrapInSubroute(
  Widget child, {
  Size size = const Size(1280, 800),
  double textScale = 1.0,
}) {
  final router = GoRouter(
    initialLocation: '/x',
    routes: [
      GoRoute(
        path: '/x',
        pageBuilder: (context, state) => PricingSubroutePage<void>(
          key: state.pageKey,
          maxWidth: 640,
          maxHeightFactor: 0.92,
          child: child,
        ),
      ),
    ],
  );
  return MaterialApp.router(
    theme: VTheme.lightTheme,
    routerConfig: router,
    builder: (context, widget) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: widget!,
    ),
  );
}

PriceRuleFormEditing _wideForm({
  PriceRuleFormMode mode = PriceRuleFormMode.create,
  String? customerName = 'Công ty TNHH Thú y An Phát',
  String? productId = 'prod-1',
  String? productName = 'Amoxicillin 500mg',
  String? productUnitId = 'unit-1',
  String? productUnitName = 'Hộp',
  int? priceMinor = 105000,
  int? listMinor = 115741,
  int? floorMinor = 90741,
  bool floorHidden = false,
  String? conflictingRuleId,
  bool hasStateChanged = false,
  bool isDirty = true,
  String? note,
  String? updatedByName,
  DateTime? updatedAt,
}) {
  return PriceRuleFormEditing(
    mode: mode,
    customerId: customerName != null ? 'cust-uuid-999' : null,
    customerName: customerName,
    productId: productId,
    productName: productName,
    productUnitId: productUnitId,
    productUnitName: productUnitName,
    rulePriceMinor: priceMinor,
    effectiveFrom: DateTime.utc(2026, 11, 22),
    effectiveTo: null,
    listPriceMinor: listMinor,
    floorPriceMinor: floorMinor,
    floorPriceHidden: floorHidden,
    conflictingRuleId: conflictingRuleId,
    hasStateChanged: hasStateChanged,
    isDirty: isDirty,
    note: note,
    updatedByName: updatedByName,
    updatedAt: updatedAt,
  );
}

PriceRuleFormWide _buildWide(
  PriceRuleFormEditing form, {
  VoidCallback? onClose,
  VoidCallback? onCancel,
  VoidCallback? onSave,
  VoidCallback? onPickCustomer,
  VoidCallback? onPickProduct,
  VoidCallback? onPickUnit,
  VoidCallback? onPickFrom,
  VoidCallback? onPickTo,
  VoidCallback? onReload,
  ValueChanged<String>? onViewConflict,
}) {
  return PriceRuleFormWide(
    form: form,
    priceController: TextEditingController(
      text: form.rulePriceMinor != null ? '${form.rulePriceMinor}' : '',
    ),
    noteController: TextEditingController(text: form.note ?? ''),
    onClose: onClose ?? () {},
    onCancel: onCancel ?? () {},
    onSave: onSave ?? () {},
    onPickCustomer: onPickCustomer ?? () {},
    onPickProduct: onPickProduct ?? () {},
    onPickUnit: onPickUnit ?? () {},
    onPickFrom: onPickFrom ?? () {},
    onPickTo: onPickTo ?? () {},
    onReload: onReload ?? () {},
    onViewConflict: onViewConflict ?? (_) {},
    onPriceChanged: (_) {},
    onNoteChanged: (_) {},
  );
}

void main() {
  Future<void> setSize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('frame head, sections, two columns', (tester) async {
    await setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _wrapInSubroute(
        _buildWide(
          PriceRuleFormEditing(
            mode: PriceRuleFormMode.create,
            effectiveFrom: DateTime.utc(2026, 11, 22),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tạo giá riêng'), findsOneWidget);
    expect(tester.getSize(find.bySemanticsLabel('Đóng')), const Size(40, 40));
    expect(find.text('Thông tin áp dụng'), findsOneWidget);
    expect(find.text('Mức giá áp dụng'), findsOneWidget);
    expect(find.text('Thời gian hiệu lực'), findsOneWidget);

    final spRect = tester.getRect(
      find.byKey(const Key('btn_price_rule_pick_product')),
    );
    final dvRect = tester.getRect(
      find.byKey(const Key('btn_price_rule_pick_unit')),
    );
    expect(spRect.top, closeTo(dvRect.top, 1));
    expect(spRect.width, closeTo(dvRect.width, 1));

    final fromRect = tester.getRect(
      find.byKey(const Key('btn_price_rule_effective_from')),
    );
    final toRect = tester.getRect(
      find.byKey(const Key('btn_price_rule_effective_to')),
    );
    expect(fromRect.top, closeTo(toRect.top, 1));

    final priceRect = tester.getRect(
      find.byKey(const Key('price_rule_web_price_box')),
    );
    expect(priceRect.width, closeTo((640 - 48 - 16) / 2, 2));
  });

  testWidgets('unit disabled until product', (tester) async {
    await setSize(tester, const Size(1280, 800));
    var unitTapped = false;
    await tester.pumpWidget(
      _wrapInSubroute(
        _buildWide(
          PriceRuleFormEditing(
            mode: PriceRuleFormMode.create,
            effectiveFrom: DateTime.utc(2026, 11, 22),
          ),
          onPickUnit: () => unitTapped = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chọn sản phẩm trước'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_price_rule_pick_unit')));
    expect(unitTapped, isFalse);

    await tester.pumpWidget(
      _wrapInSubroute(
        _buildWide(
          _wideForm(productUnitId: null, productUnitName: null),
          onPickUnit: () => unitTapped = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chọn đơn vị bán...'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_price_rule_pick_unit')));
    expect(unitTapped, isTrue);
  });

  testWidgets('summary card tones', (tester) async {
    await setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(_wrapInSubroute(_buildWide(_wideForm())));
    await tester.pumpAndSettle();

    final listDiff = tester.widget<Text>(find.text('−10.741đ (−9,3%)'));
    final floorDiff = tester.widget<Text>(find.text('+14.259đ (+15,7%)'));
    final ctx = tester.element(find.text('−10.741đ (−9,3%)'));
    expect(listDiff.style?.color, ctx.vColors.textPrimary);
    expect(floorDiff.style?.color, ctx.vColors.primary);

    await tester.pumpWidget(
      _wrapInSubroute(_buildWide(_wideForm(priceMinor: 85000))),
    );
    await tester.pumpAndSettle();

    final belowDiff = tester.widget<Text>(find.text('−5.741đ (−6,3%)'));
    final ctx2 = tester.element(find.text('−5.741đ (−6,3%)'));
    expect(belowDiff.style?.color, ctx2.vColors.danger);
    expect(find.text('Giá riêng thấp hơn giá sàn'), findsOneWidget);
  });

  testWidgets('long value stacks', (tester) async {
    await setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _wrapInSubroute(
        _buildWide(
          _wideForm(priceMinor: 2147483647, listMinor: 100000, floorMinor: 90000),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final labelRect = tester.getRect(find.text('So với giá hiện tại'));
    final valRect = tester.getRect(find.textContaining('+2.147.383.647đ'));
    expect(valRect.top, greaterThan(labelRect.top));
  });

  testWidgets('edit: identity card without uuid, last updated card', (
    tester,
  ) async {
    await setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _wrapInSubroute(
        _buildWide(
          _wideForm(
            mode: PriceRuleFormMode.edit,
            isDirty: false,
            updatedByName: 'Nguyễn Thị Lan',
            updatedAt: DateTime(2026, 10, 5, 10, 21),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sửa giá riêng'), findsOneWidget);
    expect(find.text('Công ty TNHH Thú y An Phát'), findsNWidgets(2));
    expect(find.text('Amoxicillin 500mg'), findsOneWidget);
    expect(find.text('cust-uuid-999'), findsNothing);
    expect(find.text('Cập nhật gần nhất'), findsOneWidget);
    expect(find.text('Cập nhật bởi: Nguyễn Thị Lan'), findsOneWidget);
  });

  testWidgets('stale banner with reload', (tester) async {
    await setSize(tester, const Size(1280, 800));
    var reloaded = false;
    await tester.pumpWidget(
      _wrapInSubroute(
        _buildWide(
          _wideForm(mode: PriceRuleFormMode.edit, hasStateChanged: true),
          onReload: () => reloaded = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dữ liệu đã thay đổi'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_price_rule_form_reload')));
    expect(reloaded, isTrue);

    final saveBtn = tester.widget<VButton>(
      find.byKey(const Key('btn_price_rule_form_save')),
    );
    expect(saveBtn.onPressed, isNull);
  });

  testWidgets('conflict banner link', (tester) async {
    await setSize(tester, const Size(1280, 800));
    String? viewed;
    await tester.pumpWidget(
      _wrapInSubroute(
        _buildWide(
          _wideForm(conflictingRuleId: 'rA'),
          onViewConflict: (id) => viewed = id,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Xem giá riêng hiện có >'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_price_rule_view_conflict')));
    expect(viewed, 'rA');
  });

  testWidgets('footer right aligned 40 high', (tester) async {
    await setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(_wrapInSubroute(_buildWide(_wideForm())));
    await tester.pumpAndSettle();

    final frameRect = tester.getRect(
      find.byKey(const Key('price_rule_form_wide')),
    );
    final cancelRect = tester.getRect(
      find.byKey(const Key('btn_price_rule_form_cancel')),
    );
    final saveRect = tester.getRect(
      find.byKey(const Key('btn_price_rule_form_save')),
    );
    expect(cancelRect.height, closeTo(40, 1));
    expect(saveRect.height, closeTo(40, 1));
    expect(saveRect.right, closeTo(frameRect.right - 24, 1));
  });

  testWidgets('no permission blocked in dialog', (tester) async {
    await setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _wrapInSubroute(
        PriceRuleFormBlockedWide(
          title: 'Tạo giá riêng',
          icon: VIcons.lock,
          heading: 'Bạn không có quyền tạo giá riêng',
          description: 'Liên hệ quản trị viên nếu bạn cần quyền tạo giá riêng.',
          onClose: () {},
          actions: [VButton(label: 'Đóng', onPressed: () {})],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bạn không có quyền tạo giá riêng'), findsOneWidget);
    expect(find.text('Đóng'), findsOneWidget);
    expect(find.byKey(const Key('btn_price_rule_form_save')), findsNothing);
    expect(find.byKey(const Key('btn_price_rule_form_cancel')), findsNothing);
  });

  testWidgets('loading skeleton web', (tester) async {
    await setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _wrapInSubroute(
        PriceRuleFormSkeletonWide(title: 'Sửa giá riêng', onClose: () {}),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('price_rule_form_skeleton')), findsOneWidget);
    final saveBtn = tester.widget<VButton>(
      find.byKey(const Key('btn_price_rule_form_save')),
    );
    expect(saveBtn.onPressed, isNull);
  });

  testWidgets('body scrolls, frame fits 840 x 600', (tester) async {
    await setSize(tester, const Size(840, 600));
    await tester.pumpWidget(
      _wrapInSubroute(
        _buildWide(
          _wideForm(
            conflictingRuleId: 'rA',
            priceMinor: 85000,
            hasStateChanged: true,
          ),
        ),
        size: const Size(840, 600),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('btn_price_rule_form_save')), findsOneWidget);
  });

  testWidgets('text scale 1.3 no overflow', (tester) async {
    await setSize(tester, const Size(840, 800));
    await tester.pumpWidget(
      _wrapInSubroute(
        _buildWide(_wideForm(priceMinor: 85000, conflictingRuleId: 'rA')),
        size: const Size(840, 800),
        textScale: 1.3,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
