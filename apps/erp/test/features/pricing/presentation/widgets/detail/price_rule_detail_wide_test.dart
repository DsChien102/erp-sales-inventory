import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_detail_state.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:erp/features/pricing/presentation/widgets/detail/price_rule_detail_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

CustomerPriceRuleDetailDto _sampleWideDetail({
  CustomerPriceRuleStatus persistedStatus = CustomerPriceRuleStatus.active,
  CustomerPriceRuleDerivedStatus derivedStatus =
      CustomerPriceRuleDerivedStatus.applying,
  int priceMinor = 105000,
  int? listMinor = 125000,
  int? floorMinor = 98000,
  bool floorPriceHidden = false,
  List<String> warningCodes = const [],
  List<String> issueCodes = const [],
  DateTime? disabledAt,
  String? disabledByName,
  String? disabledReason,
  List<String> availableActions = const ['edit', 'disable', 'history'],
}) {
  final from = DateTime.utc(2026, 7, 1);
  return CustomerPriceRuleDetailDto(
    id: 'r1',
    customer: const CustomerRefDto(
      customerId: 'c1',
      displayName: 'Công ty TNHH Thú y An Phát',
      phone: '0283 812 4567',
      status: 'active',
    ),
    productUnit: const ProductUnitRefDto(
      productId: 'p1',
      productName: 'Amoxicillin 500mg',
      productUnitId: 'u1',
      unitName: 'Hộp',
      sellableStatus: 'active',
    ),
    price: MoneyDto(amountMinor: priceMinor, currencyCode: 'VND'),
    effectivePeriod: EffectivePeriodDto(effectiveFrom: from),
    ruleType: CustomerPriceRuleType.specialPrice,
    sourceType: CustomerPriceRuleSourceType.manual,
    persistedStatus: persistedStatus,
    derivedStatus: derivedStatus,
    validationOutcome: RuleValidationOutcomeDto(
      outcome: warningCodes.isNotEmpty ? 'warning' : 'valid',
      warningCodes: warningCodes,
      blockingCodes: const [],
      floorPriceHidden: floorPriceHidden,
      listPrice: listMinor == null
          ? null
          : MoneyDto(amountMinor: listMinor, currencyCode: 'VND'),
      floorPrice: floorPriceHidden || floorMinor == null
          ? null
          : MoneyDto(amountMinor: floorMinor, currencyCode: 'VND'),
    ),
    referenceHealth: CustomerPriceRuleReferenceHealthDto(
      customerState: CustomerPriceRuleReferenceState.valid,
      productUnitState: CustomerPriceRuleReferenceState.valid,
      priceBandState: CustomerPriceRulePriceBandState.current,
      issueCodes: issueCodes,
      usedStoredPriceBandSnapshot: false,
    ),
    sourceTrace: const CustomerPriceRuleSourceTraceDto(hidden: false),
    createdBy: 'u1',
    createdAt: from,
    updatedBy: 'u1',
    updatedAt: from,
    version: 3,
    availableActions: availableActions,
    disabledAt: disabledAt,
    disabledBy: disabledAt == null ? null : 'u2',
    disabledByName: disabledByName,
    disabledReason: disabledReason,
    serverToday: DateTime.utc(2026, 12, 4),
  );
}

List<CustomerPriceRuleActivityDto> _wideActivities() => [
  CustomerPriceRuleActivityDto(
    id: 'a5',
    activityType: CustomerPriceRuleActivityType.updated,
    actor: const CustomerPriceRuleActivityActorDto(
      actorId: 'u1',
      displayName: 'Nguyễn Thị Lan',
      isSystemActor: false,
    ),
    sourceType: CustomerPriceRuleSourceType.manual,
    oldValue: const {'rule_price_minor': 110000},
    newValue: const {'rule_price_minor': 105000},
    reason: 'Theo hợp đồng đại lý Q4',
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
    sensitiveValuesHidden: false,
    createdAt: DateTime.utc(2026, 10, 5, 3, 21),
  ),
];

Future<void> _pumpWide(
  WidgetTester tester, {
  required PriceRuleDetailState state,
  Size size = const Size(1280, 800),
  double textScale = 1.0,
  VoidCallback? onBack,
  VoidCallback? onRetry,
  VoidCallback? onEdit,
  VoidCallback? onHistory,
  VoidCallback? onDisable,
  VoidCallback? onReenable,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: PricingSubrouteScope(
        isDialog: true,
        maxWidth: 760,
        child: Scaffold(
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: PriceRuleDetailWide(
                state: state,
                onBack: onBack ?? () {},
                onRetry: onRetry ?? () {},
                onEdit: onEdit ?? () {},
                onHistory: onHistory ?? () {},
                onDisable: onDisable ?? () {},
                onReenable: onReenable ?? () {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('applying layout', (tester) async {
    await _pumpWide(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleWideDetail(),
        recentActivities: _wideActivities(),
      ),
    );

    expect(find.byKey(const Key('price_rule_detail_wide')), findsOneWidget);
    expect(find.text('Chi tiết giá riêng'), findsOneWidget);
    expect(find.text('Công ty TNHH Thú y An Phát'), findsWidgets);
    expect(find.text('105.000đ'), findsOneWidget);
    expect(find.text('/ Hộp'), findsOneWidget);
    expect(find.text('Amoxicillin 500mg · Hộp'), findsOneWidget);
    expect(find.text('Đang áp dụng'), findsOneWidget);
    expect(find.text('Thông tin giá'), findsOneWidget);
    expect(find.text('Hiệu lực & nguồn'), findsOneWidget);
    expect(find.text('Thông tin áp dụng'), findsOneWidget);
    expect(find.text('Lịch sử gần đây'), findsOneWidget);
    expect(find.text('Chênh lệch'), findsOneWidget);
    expect(find.text('−20.000đ (−16,0%)'), findsOneWidget);
    expect(find.text('05/10/2026 10:21'), findsOneWidget);
    expect(find.text('Nguyễn Thị Lan · Tạo thủ công'), findsOneWidget);
    expect(find.text('Giá đổi từ 110.000đ → 105.000đ'), findsOneWidget);
  });

  testWidgets('footer by actions', (tester) async {
    await _pumpWide(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleWideDetail(
          availableActions: const ['edit', 'disable', 'history'],
        ),
      ),
    );
    final histRect = tester.getRect(
      find.byKey(const Key('btn_price_rule_detail_history_footer')),
    );
    final disRect = tester.getRect(
      find.byKey(const Key('btn_price_rule_disable')),
    );
    final editRect = tester.getRect(
      find.byKey(const Key('btn_price_rule_detail_edit')),
    );
    expect(histRect.right, lessThan(disRect.left));
    expect(disRect.right, lessThan(editRect.left));

    await _pumpWide(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleWideDetail(
          availableActions: const ['edit', 'reenable', 'history'],
        ),
      ),
    );
    expect(find.byKey(const Key('btn_price_rule_reenable')), findsOneWidget);
    expect(find.byKey(const Key('btn_price_rule_detail_edit')), findsOneWidget);
    expect(find.byKey(const Key('btn_price_rule_disable')), findsNothing);

    await _pumpWide(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleWideDetail(availableActions: const []),
      ),
    );
    expect(
      find.byKey(const Key('btn_price_rule_detail_history_footer')),
      findsNothing,
    );
    expect(find.byKey(const Key('btn_price_rule_detail_edit')), findsNothing);
    expect(find.byKey(const Key('btn_price_rule_disable')), findsNothing);
    expect(find.byKey(const Key('btn_price_rule_reenable')), findsNothing);
  });

  testWidgets('disabled banner and info', (tester) async {
    await _pumpWide(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleWideDetail(
          persistedStatus: CustomerPriceRuleStatus.disabled,
          derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
          disabledAt: DateTime.utc(2026, 9, 2, 9, 40),
          disabledByName: 'Trần Minh Đức',
          disabledReason: 'Khách tạm ngưng nhập hàng',
          availableActions: const ['edit', 'reenable', 'history'],
        ),
      ),
    );
    expect(find.byType(VBanner), findsOneWidget);
    expect(find.text('Giá riêng đã tắt'), findsOneWidget);
    expect(find.text('Thông tin tắt'), findsOneWidget);
    expect(find.text('Trần Minh Đức'), findsOneWidget);
  });

  testWidgets('floor texts', (tester) async {
    await _pumpWide(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleWideDetail(floorPriceHidden: true, floorMinor: null),
      ),
    );
    expect(find.text('Ẩn theo quyền'), findsOneWidget);

    await _pumpWide(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleWideDetail(floorPriceHidden: false, floorMinor: null),
      ),
    );
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Ẩn theo quyền'), findsNothing);
  });

  testWidgets('no history permission', (tester) async {
    await _pumpWide(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleWideDetail(availableActions: const ['edit', 'disable']),
      ),
    );
    expect(find.text('Lịch sử gần đây'), findsNothing);
    expect(find.byKey(const Key('btn_price_rule_detail_history')), findsNothing);
    expect(
      find.byKey(const Key('btn_price_rule_detail_history_footer')),
      findsNothing,
    );
  });

  testWidgets('states centered', (tester) async {
    await _pumpWide(tester, state: const PriceRuleDetailLoading());
    expect(find.byKey(const Key('price_rule_detail_skeleton')), findsOneWidget);
    expect(find.text('Công ty TNHH Thú y An Phát'), findsNothing);
    expect(find.byKey(const Key('btn_price_rule_detail_edit')), findsNothing);

    await _pumpWide(tester, state: const PriceRuleDetailNotFound());
    expect(find.text('Không tìm thấy'), findsOneWidget);
    expect(find.text('Về danh sách'), findsNothing);

    var retryCalled = 0;
    await _pumpWide(
      tester,
      state: const PriceRuleDetailError(message: 'Lỗi tải'),
      onRetry: () => retryCalled++,
    );
    await tester.tap(find.byKey(const Key('btn_price_rule_detail_retry')));
    expect(retryCalled, 1);
  });

  testWidgets('close calls onBack', (tester) async {
    var backCalled = 0;
    await _pumpWide(
      tester,
      state: PriceRuleDetailLoaded(rule: _sampleWideDetail()),
      onBack: () => backCalled++,
    );
    await tester.tap(find.bySemanticsLabel('Đóng'));
    expect(backCalled, 1);
  });

  testWidgets('fits 840 and text 1.3', (tester) async {
    await _pumpWide(
      tester,
      size: const Size(840, 800),
      textScale: 1.3,
      state: PriceRuleDetailLoaded(
        rule: _sampleWideDetail(),
        recentActivities: _wideActivities(),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
