import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_detail_state.dart';
import 'package:erp/features/pricing/presentation/widgets/detail/price_rule_detail_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pricing_detail_dto_builder.dart';

CustomerPriceRuleDetailDto _sampleDetail({
  CustomerPriceRuleSourceType sourceType = CustomerPriceRuleSourceType.manual,
  CustomerPriceRuleStatus persistedStatus = CustomerPriceRuleStatus.active,
  CustomerPriceRuleDerivedStatus derivedStatus =
      CustomerPriceRuleDerivedStatus.applying,
  int priceMinor = 105000,
  int? listMinor = 125000,
  int? floorMinor = 98000,
  bool floorPriceHidden = false,
  List<String> warningCodes = const [],
  List<String> issueCodes = const [],
  DateTime? effectiveFrom,
  DateTime? effectiveTo,
  String? phone = '0283 812 4567',
  DateTime? disabledAt,
  String? disabledByName,
  String? disabledReason,
  List<String> availableActions = const ['edit', 'disable', 'history'],
}) {
  final from = effectiveFrom ?? DateTime.utc(2026, 7, 1);
  return CustomerPriceRuleDetailDto(
    id: 'r1',
    customer: CustomerRefDto(
      customerId: 'c1',
      displayName: 'Công ty TNHH Thú y An Phát',
      phone: phone,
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
    effectivePeriod: EffectivePeriodDto(
      effectiveFrom: from,
      effectiveTo: effectiveTo,
    ),
    ruleType: CustomerPriceRuleType.specialPrice,
    sourceType: sourceType,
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

List<CustomerPriceRuleActivityDto> _sampleActivities() => [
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
  CustomerPriceRuleActivityDto(
    id: 'a4',
    activityType: CustomerPriceRuleActivityType.reenabled,
    actor: const CustomerPriceRuleActivityActorDto(
      actorId: 'u2',
      displayName: 'Trần Minh Đức',
      isSystemActor: false,
    ),
    sourceType: CustomerPriceRuleSourceType.manual,
    oldValue: const {'rule_price_minor': 110000},
    newValue: const {'rule_price_minor': 110000},
    reason: '',
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
    sensitiveValuesHidden: false,
    createdAt: DateTime.utc(2026, 9, 18, 1, 5),
  ),
  CustomerPriceRuleActivityDto(
    id: 'a3',
    activityType: CustomerPriceRuleActivityType.disabled,
    actor: const CustomerPriceRuleActivityActorDto(
      actorId: 'u2',
      displayName: 'Trần Minh Đức',
      isSystemActor: false,
    ),
    sourceType: CustomerPriceRuleSourceType.manual,
    oldValue: const {'rule_price_minor': 110000},
    newValue: const {'rule_price_minor': 110000},
    reason: 'Khách tạm ngưng nhập hàng',
    sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
    sensitiveValuesHidden: false,
    createdAt: DateTime.utc(2026, 9, 2, 9, 40),
  ),
];

Future<void> _pumpNarrow(
  WidgetTester tester, {
  required PriceRuleDetailState state,
  Size size = const Size(390, 844),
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
      home: PriceRuleDetailNarrow(
        state: state,
        onBack: onBack ?? () {},
        onRetry: onRetry ?? () {},
        onEdit: onEdit ?? () {},
        onHistory: onHistory ?? () {},
        onDisable: onDisable ?? () {},
        onReenable: onReenable ?? () {},
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('applying layout', (tester) async {
    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleDetail(),
        recentActivities: _sampleActivities(),
      ),
    );

    expect(find.byKey(const Key('price_rule_detail_narrow')), findsOneWidget);
    expect(find.text('Giá riêng'), findsWidgets);
    expect(find.text('Sửa'), findsOneWidget);
    expect(find.text('Đang áp dụng'), findsOneWidget);
    expect(find.text('Tạo thủ công'), findsOneWidget);
    expect(find.text('Công ty TNHH Thú y An Phát'), findsOneWidget);
    expect(find.text('Amoxicillin 500mg · Hộp'), findsOneWidget);
    expect(find.text('0283 812 4567'), findsOneWidget);
    expect(find.text('105.000đ'), findsOneWidget);
    expect(find.text('125.000đ'), findsOneWidget);
    expect(find.text('−16,0%'), findsOneWidget);
    expect(find.text('98.000đ'), findsOneWidget);
    expect(find.text('Hiệu lực'), findsOneWidget);
    expect(find.text('Từ'), findsOneWidget);
    expect(find.text('01/07/2026'), findsOneWidget);
    expect(find.text('Không giới hạn'), findsOneWidget);
    expect(find.text('Sửa giá riêng'), findsOneWidget);
    expect(find.text('Bật lại giá riêng'), findsOneWidget);
    expect(find.text('Xem tất cả lịch sử'), findsOneWidget);
    expect(find.text('Nâng cao'), findsOneWidget);
    expect(find.byKey(const Key('btn_price_rule_disable')), findsNothing);
  });

  testWidgets('advanced opens disable', (tester) async {
    var disableCalled = 0;
    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleDetail(),
        recentActivities: _sampleActivities(),
      ),
      onDisable: () => disableCalled++,
    );

    await tester.ensureVisible(
      find.byKey(const Key('btn_price_rule_detail_advanced')),
    );
    await tester.tap(find.byKey(const Key('btn_price_rule_detail_advanced')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_price_rule_disable')), findsOneWidget);
    expect(
      find.text('Không áp dụng cho đơn hàng mới. Lịch sử vẫn được giữ.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const Key('btn_price_rule_disable')));
    await tester.tap(find.byKey(const Key('btn_price_rule_disable')));
    await tester.pump();
    expect(disableCalled, 1);
  });

  testWidgets('disabled shows info and footer', (tester) async {
    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleDetail(
          persistedStatus: CustomerPriceRuleStatus.disabled,
          derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
          disabledAt: DateTime.utc(2026, 9, 2, 9, 40),
          disabledByName: 'Trần Minh Đức',
          disabledReason: 'Khách tạm ngưng nhập hàng',
          availableActions: const ['edit', 'reenable', 'history'],
        ),
        recentActivities: _sampleActivities(),
      ),
    );

    expect(find.text('Thông tin tắt'), findsOneWidget);
    expect(find.text('Trần Minh Đức'), findsWidgets);
    expect(find.text('02/09/2026 16:40'), findsOneWidget);
    expect(find.text('Khách tạm ngưng nhập hàng'), findsWidgets);
    expect(find.byKey(const Key('btn_price_rule_reenable')), findsOneWidget);
    expect(find.byKey(const Key('btn_price_rule_detail_advanced')), findsNothing);
    expect(find.byKey(const Key('btn_price_rule_detail_edit')), findsOneWidget);
  });

  testWidgets('disabled no reason', (tester) async {
    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleDetail(
          persistedStatus: CustomerPriceRuleStatus.disabled,
          derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
          disabledAt: DateTime.utc(2026, 9, 2, 9, 40),
          disabledByName: null,
          disabledReason: null,
          availableActions: const ['edit', 'reenable', 'history'],
        ),
      ),
    );

    expect(find.text('Người tắt'), findsOneWidget);
    expect(find.text('—'), findsWidgets);
    expect(find.text('Không có'), findsOneWidget);
  });

  testWidgets('below floor and review', (tester) async {
    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleDetail(
          priceMinor: 92000,
          derivedStatus: CustomerPriceRuleDerivedStatus.needsReview,
          warningCodes: const ['below_floor_price'],
          issueCodes: const ['product_unit_reference_inactive'],
        ),
      ),
    );

    expect(find.text('Cần kiểm tra'), findsWidgets);
    expect(
      find.text('Giá riêng đang thấp hơn giá sàn hiện tại'),
      findsOneWidget,
    );
    expect(
      find.text('Đơn vị bán của sản phẩm đã ngừng sử dụng'),
      findsOneWidget,
    );
    expect(find.textContaining('product_unit'), findsNothing);

    final priceText = tester.widget<Text>(find.text('92.000đ'));
    expect(priceText.style?.color, VTheme.lightTheme.extension<VColorScheme>()!.danger);
  });

  testWidgets('floor hidden vs missing', (tester) async {
    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleDetail(floorPriceHidden: true, floorMinor: null),
      ),
    );
    expect(find.text('Ẩn'), findsOneWidget);
    expect(find.text('Ẩn theo quyền'), findsNothing);

    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleDetail(floorPriceHidden: false, floorMinor: null),
      ),
    );
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Ẩn theo quyền'), findsNothing);
  });

  testWidgets('actions follow availableActions', (tester) async {
    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleDetail(availableActions: const []),
      ),
    );
    expect(find.byKey(const Key('btn_price_rule_detail_edit')), findsNothing);
    expect(find.byKey(const Key('btn_price_rule_detail_advanced')), findsNothing);
    expect(find.byKey(const Key('btn_price_rule_reenable')), findsNothing);
    expect(find.text('Lịch sử gần đây'), findsNothing);
    expect(find.byKey(const Key('btn_price_rule_detail_history')), findsNothing);

    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleDetail(availableActions: const ['history']),
      ),
    );
    expect(find.text('Lịch sử gần đây'), findsOneWidget);
    expect(
      find.byKey(const Key('btn_price_rule_detail_history')),
      findsOneWidget,
    );
  });

  testWidgets('recent empty and failed', (tester) async {
    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleDetail(),
        recentActivities: const [],
        recentFailed: false,
      ),
    );
    expect(find.text('Chưa có hoạt động nào.'), findsOneWidget);

    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: _sampleDetail(),
        recentActivities: const [],
        recentFailed: true,
      ),
    );
    expect(find.text('Không tải được lịch sử gần đây.'), findsOneWidget);
    expect(
      find.byKey(const Key('btn_price_rule_detail_history')),
      findsOneWidget,
    );
  });

  testWidgets('states', (tester) async {
    await _pumpNarrow(tester, state: const PriceRuleDetailLoading());
    expect(find.byKey(const Key('price_rule_detail_skeleton')), findsOneWidget);
    expect(find.byKey(const Key('btn_price_rule_detail_edit')), findsNothing);

    var backCalled = 0;
    await _pumpNarrow(
      tester,
      state: const PriceRuleDetailNotFound(),
      onBack: () => backCalled++,
    );
    expect(find.text('Không tìm thấy'), findsOneWidget);
    await tester.tap(find.text('Về danh sách'));
    expect(backCalled, 1);

    await _pumpNarrow(tester, state: const PriceRuleDetailNoPermission());
    expect(find.text('Không có quyền truy cập'), findsOneWidget);

    var retryCalled = 0;
    await _pumpNarrow(
      tester,
      state: const PriceRuleDetailError(message: 'Lỗi tải'),
      onRetry: () => retryCalled++,
    );
    expect(find.text('Đã xảy ra lỗi'), findsOneWidget);
    expect(find.text('Lỗi tải'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_price_rule_detail_retry')));
    expect(retryCalled, 1);
  });

  testWidgets('today label stays inside', (tester) async {
    for (final period in [
      (from: DateTime.utc(2026, 12, 1), to: DateTime.utc(2027, 3, 31)), // 3%
      (from: DateTime.utc(2026, 3, 1), to: DateTime.utc(2026, 9, 30)), // 100%
    ]) {
      await _pumpNarrow(
        tester,
        state: PriceRuleDetailLoaded(
          rule: _sampleDetail(effectiveFrom: period.from, effectiveTo: period.to),
        ),
      );
      final markerRect = tester.getRect(
        find.byKey(const Key('price_rule_today_marker')),
      );
      final labelRect = tester.getRect(find.text('Hôm nay'));
      expect(labelRect.left, greaterThanOrEqualTo(markerRect.left - 1));
      expect(labelRect.right, lessThanOrEqualTo(markerRect.right + 1));
    }
  });

  testWidgets('narrow fits small screen', (tester) async {
    await _pumpNarrow(
      tester,
      size: const Size(320, 568),
      textScale: 1.3,
      state: PriceRuleDetailLoaded(
        rule: _sampleDetail(priceMinor: 1150000),
        recentActivities: _sampleActivities(),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('b3/h6/h7 ported', (tester) async {
    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: buildPricingDetailDto(
          sourceType: CustomerPriceRuleSourceType.excelImport,
        ),
      ),
    );
    expect(find.text('Nhập Excel'), findsOneWidget);

    await _pumpNarrow(
      tester,
      state: PriceRuleDetailLoaded(
        rule: buildPricingDetailDto(
          sourceType: CustomerPriceRuleSourceType.migration,
          persistedStatus: CustomerPriceRuleStatus.disabled,
          derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
          disabledAt: DateTime.utc(2026, 9, 2, 9, 40),
          disabledByName: null,
        ),
      ),
    );
    expect(find.text('Hệ thống'), findsOneWidget);
    expect(find.text('—'), findsWidgets);
  });
}
