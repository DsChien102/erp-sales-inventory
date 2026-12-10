// T2-F6 Task 7 — golden SP-14…SP-20 (docs/refactor/plans/T2/img/T2-F6).
// Cập nhật: flutter test test/features/catalog/presentation/golden/t2_f6_settings_golden_test.dart --update-goldens
import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/data/custom_field_repository.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_price_repository.dart';
import 'package:erp/features/catalog/presentation/pages/settings/product_settings_cubits.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../../support/catalog_router_harness.dart';

class _GoldenCfRepo extends Fake implements CustomFieldRepository {
  _GoldenCfRepo({
    this.view = _defaultView,
    this.pendingLoad,
  });

  final CustomFieldConfigViewDto view;
  final Completer<CustomFieldConfigViewDto>? pendingLoad;

  @override
  Future<CustomFieldConfigViewDto> listConfig() {
    if (pendingLoad != null) return pendingLoad!.future;
    return Future.value(view);
  }
}

class _GoldenPriceRepo extends Fake implements ProductPriceRepository {
  _GoldenPriceRepo({
    StorePriceRuleDto? rule,
    bool emptyRule = false,
    this.loadError,
    this.pendingRule,
    this.historyResult,
    this.historyError,
    this.pendingHistory,
  }) : rule = emptyRule ? null : (rule ?? _defaultRule);

  final StorePriceRuleDto? rule;
  final Object? loadError;
  final Completer<StorePriceRuleDto?>? pendingRule;
  final StorePriceRuleChangeHistoryResultDto? historyResult;
  final Object? historyError;
  final Completer<StorePriceRuleChangeHistoryResultDto>? pendingHistory;

  @override
  Future<StorePriceRuleDto?> getStorePriceRule() {
    if (pendingRule != null) return pendingRule!.future;
    if (loadError != null) return Future.error(loadError!);
    return Future.value(rule);
  }

  @override
  Future<StorePriceRuleChangeHistoryResultDto> getStorePriceRuleHistory({
    int limit = 50,
    int offset = 0,
  }) {
    if (pendingHistory != null) return pendingHistory!.future;
    if (historyError != null) return Future.error(historyError!);
    return Future.value(
      historyResult ??
          StorePriceRuleChangeHistoryResultDto(
            totalCount: 2,
            items: [
              StorePriceRuleChangeHistoryEntryDto(
                id: 'h1',
                occurredAt: DateTime.utc(2026, 11, 15, 3, 30),
                actorDisplayName: 'Lan Anh',
                summary: 'Cập nhật khung giá',
                listMarkupBefore: 0.25,
                listMarkupAfter: 0.28,
                floorMarkupBefore: 0.12,
                floorMarkupAfter: 0.14,
                isCurrent: true,
              ),
              StorePriceRuleChangeHistoryEntryDto(
                id: 'h2',
                occurredAt: DateTime.utc(2026, 10, 20, 2, 0),
                actorDisplayName: 'Minh Tuấn',
                summary: 'Thiết lập khung giá',
                listMarkupBefore: null,
                listMarkupAfter: 0.25,
                floorMarkupBefore: null,
                floorMarkupAfter: 0.12,
                isCurrent: false,
              ),
            ],
          ),
    );
  }
}

const _defaultView = CustomFieldConfigViewDto(
  groups: [
    CustomFieldGroupConfigDto(
      groupId: 'g1',
      name: 'Thông tin dược',
      iconKey: '💊',
      sortOrder: 0,
      status: CustomFieldConfigStatus.active,
      fieldCount: 4,
      requiredFieldCount: 1,
      fields: [
        CustomFieldDefinitionDto(
          fieldId: 'f1',
          groupId: 'g1',
          name: 'Dạng bào chế',
          fieldType: CustomFieldType.singleSelect,
          options: [
            CustomFieldSelectOptionDto(
              optionId: '11111111-1111-1111-1111-111111111111',
              label: 'Viên nén',
              sortOrder: 0,
              isActive: true,
            ),
            CustomFieldSelectOptionDto(
              optionId: '22222222-2222-2222-2222-222222222222',
              label: 'Siro',
              sortOrder: 1,
              isActive: true,
            ),
          ],
          isRequired: true,
          isSearchable: true,
          isFilterable: true,
          displayOnList: true,
          sortOrder: 0,
          status: CustomFieldConfigStatus.active,
          hasProductValues: true,
        ),
        CustomFieldDefinitionDto(
          fieldId: 'f2',
          groupId: 'g1',
          name: 'Hàm lượng (mg)',
          fieldType: CustomFieldType.number,
          isRequired: false,
          isSearchable: false,
          isFilterable: false,
          displayOnList: true,
          sortOrder: 1,
          status: CustomFieldConfigStatus.active,
          hasProductValues: false,
        ),
        CustomFieldDefinitionDto(
          fieldId: 'f3',
          groupId: 'g1',
          name: 'Kê đơn',
          fieldType: CustomFieldType.boolean,
          isRequired: false,
          isSearchable: false,
          isFilterable: true,
          displayOnList: false,
          sortOrder: 2,
          status: CustomFieldConfigStatus.active,
          hasProductValues: false,
        ),
        CustomFieldDefinitionDto(
          fieldId: 'f4',
          groupId: 'g1',
          name: 'Ghi chú cũ',
          fieldType: CustomFieldType.text,
          isRequired: false,
          isSearchable: false,
          isFilterable: false,
          displayOnList: false,
          sortOrder: 3,
          status: CustomFieldConfigStatus.inactive,
          hasProductValues: false,
        ),
      ],
    ),
    CustomFieldGroupConfigDto(
      groupId: 'g2',
      name: 'Dinh dưỡng',
      iconKey: '🥛',
      sortOrder: 1,
      status: CustomFieldConfigStatus.active,
      fieldCount: 3,
      requiredFieldCount: 0,
      fields: [],
    ),
    CustomFieldGroupConfigDto(
      groupId: 'g3',
      name: 'Quy cách cũ',
      iconKey: '📦',
      sortOrder: 2,
      status: CustomFieldConfigStatus.inactive,
      fieldCount: 2,
      requiredFieldCount: 1,
      fields: [],
    ),
  ],
);

const _inactiveGroupView = CustomFieldConfigViewDto(
  groups: [
    CustomFieldGroupConfigDto(
      groupId: 'g1',
      name: 'Thông tin dược',
      iconKey: '💊',
      sortOrder: 0,
      status: CustomFieldConfigStatus.inactive,
      fieldCount: 4,
      requiredFieldCount: 1,
      fields: [],
    ),
  ],
);

final _defaultRule = StorePriceRuleDto(
  id: 'r1',
  tenantId: 't1',
  name: 'Khung giá cửa hàng',
  status: StorePriceRuleStatus.active,
  calculationType: StorePriceCalculationType.markup,
  listMarkupRatio: 0.28,
  floorMarkupRatio: 0.14,
  updatedAt: DateTime.utc(2026, 11, 15, 3, 30),
);

/// Như `_defaultView` nhưng "Dạng bào chế" chưa có dữ liệu sản phẩm — khớp ca
/// prototype `upsert-field__edit` / `__select` (ô kiểu không khoá).
CustomFieldConfigViewDto _viewF1Unlocked() {
  return CustomFieldConfigViewDto(
    groups: [
      for (final g in _defaultView.groups)
        CustomFieldGroupConfigDto(
          groupId: g.groupId,
          name: g.name,
          iconKey: g.iconKey,
          sortOrder: g.sortOrder,
          status: g.status,
          fieldCount: g.fieldCount,
          requiredFieldCount: g.requiredFieldCount,
          fields: [
            for (final f in g.fields)
              f.fieldId != 'f1'
                  ? f
                  : CustomFieldDefinitionDto(
                      fieldId: f.fieldId,
                      groupId: f.groupId,
                      name: f.name,
                      fieldType: f.fieldType,
                      options: f.options,
                      isRequired: f.isRequired,
                      isSearchable: f.isSearchable,
                      isFilterable: f.isFilterable,
                      displayOnList: f.displayOnList,
                      sortOrder: f.sortOrder,
                      status: f.status,
                      hasProductValues: false,
                    ),
          ],
        ),
    ],
  );
}

Future<void> _capture(
  WidgetTester tester, {
  required String name,
  required int width,
  required String location,
  CustomFieldRepository? cfRepo,
  ProductPriceRepository? priceRepo,
  bool settle = true,
  Future<void> Function()? act,
}) async {
  final height = width >= 840 ? 800 : 844;
  await pumpCatalogApp(
    tester,
    size: Size(width.toDouble(), height.toDouble()),
    location: '/more',
  );

  getIt.unregister<CustomFieldRepository>();
  getIt.registerSingleton<CustomFieldRepository>(cfRepo ?? _GoldenCfRepo());
  getIt.unregister<ProductPriceRepository>();
  getIt.registerSingleton<ProductPriceRepository>(
    priceRepo ?? _GoldenPriceRepo(),
  );

  appRouter.go(location);
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  if (act != null) {
    await act();
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }

  debugDisableShadows = false;
  try {
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '${repoRoot()}/docs/refactor/plans/T2/img/T2-F6/flutter-$name-$width.png',
      ),
    );
  } finally {
    debugDisableShadows = true;
  }
}

void main() {
  setUpAll(() async {
    await loadInterFont();
  });

  setUp(() async {
    await setUpCatalogRouterTest();
  });

  tearDown(() async {
    productSettingsCubits.reset();
    await tearDownCatalogRouterTest();
  });

  for (final w in [390, 1280]) {
    testWidgets('golden settings__default $w', (tester) async {
      await _capture(
        tester,
        name: 'settings__default',
        width: w,
        location: '/more/product-settings',
      );
    });

    testWidgets('golden cf-groups__loaded $w', (tester) async {
      await _capture(
        tester,
        name: 'cf-groups__loaded',
        width: w,
        location: '/more/product-settings/custom-fields',
      );
    });

    testWidgets('golden cf-groups__empty $w', (tester) async {
      await _capture(
        tester,
        name: 'cf-groups__empty',
        width: w,
        location: '/more/product-settings/custom-fields',
        cfRepo: _GoldenCfRepo(view: const CustomFieldConfigViewDto(groups: [])),
      );
    });

    testWidgets('golden cf-groups__loading $w', (tester) async {
      await _capture(
        tester,
        name: 'cf-groups__loading',
        width: w,
        location: '/more/product-settings/custom-fields',
        cfRepo: _GoldenCfRepo(pendingLoad: Completer<CustomFieldConfigViewDto>()),
        settle: false,
      );
    });

    testWidgets('golden cf-group__loaded $w', (tester) async {
      await _capture(
        tester,
        name: 'cf-group__loaded',
        width: w,
        location: '/more/product-settings/custom-fields/g1',
      );
    });

    testWidgets('golden cf-group__empty $w', (tester) async {
      await _capture(
        tester,
        name: 'cf-group__empty',
        width: w,
        location: '/more/product-settings/custom-fields/g2',
      );
    });

    testWidgets('golden cf-group__inactive $w', (tester) async {
      await _capture(
        tester,
        name: 'cf-group__inactive',
        width: w,
        location: '/more/product-settings/custom-fields/g1',
        cfRepo: _GoldenCfRepo(view: _inactiveGroupView),
      );
    });

    testWidgets('golden upsert-group__create $w', (tester) async {
      await _capture(
        tester,
        name: 'upsert-group__create',
        width: w,
        location: '/more/product-settings/custom-fields/upsert-group',
      );
    });

    testWidgets('golden upsert-group__edit $w', (tester) async {
      await _capture(
        tester,
        name: 'upsert-group__edit',
        width: w,
        location: '/more/product-settings/custom-fields/g1/edit',
      );
    });

    testWidgets('golden upsert-group__deactivate $w', (tester) async {
      await _capture(
        tester,
        name: 'upsert-group__deactivate',
        width: w,
        location: '/more/product-settings/custom-fields/g1/edit',
        act: () async {
          await tester.tap(find.byType(VSwitch));
        },
      );
    });

    testWidgets('golden upsert-group__leave $w', (tester) async {
      await _capture(
        tester,
        name: 'upsert-group__leave',
        width: w,
        location: '/more/product-settings/custom-fields/upsert-group',
        act: () async {
          await tester.enterText(find.byType(TextField).first, 'Nhóm mới');
          await tester.pump();
          await tester.tap(find.text('Huỷ'));
        },
      );
    });

    testWidgets('golden upsert-field__create $w', (tester) async {
      await _capture(
        tester,
        name: 'upsert-field__create',
        width: w,
        location: '/more/product-settings/custom-fields/g1/upsert-field',
      );
    });

    testWidgets('golden upsert-field__edit $w', (tester) async {
      await _capture(
        tester,
        name: 'upsert-field__edit',
        width: w,
        cfRepo: _GoldenCfRepo(view: _viewF1Unlocked()),
        location: '/more/product-settings/custom-fields/g1/upsert-field?fieldId=f1',
      );
    });

    testWidgets('golden upsert-field__select $w', (tester) async {
      await _capture(
        tester,
        name: 'upsert-field__select',
        width: w,
        cfRepo: _GoldenCfRepo(view: _viewF1Unlocked()),
        location: '/more/product-settings/custom-fields/g1/upsert-field?fieldId=f1',
      );
    });

    testWidgets('golden upsert-field__locked $w', (tester) async {
      await _capture(
        tester,
        name: 'upsert-field__locked',
        width: w,
        location: '/more/product-settings/custom-fields/g1/upsert-field?fieldId=f1',
      );
    });

    testWidgets('golden upsert-field__required-confirm $w', (tester) async {
      await _capture(
        tester,
        name: 'upsert-field__required-confirm',
        width: w,
        location: '/more/product-settings/custom-fields/g1/upsert-field?fieldId=f2',
        act: () async {
          await tester.tap(find.byKey(const Key('prop_required')));
        },
      );
    });

    testWidgets('golden upsert-field__deactivate $w', (tester) async {
      await _capture(
        tester,
        name: 'upsert-field__deactivate',
        width: w,
        location: '/more/product-settings/custom-fields/g1/upsert-field?fieldId=f2',
        act: () async {
          await tester.ensureVisible(find.byType(VSwitch).last);
          await tester.pumpAndSettle();
          await tester.tap(find.byType(VSwitch).last);
        },
      );
    });

    testWidgets('golden store-rule__default $w', (tester) async {
      await _capture(
        tester,
        name: 'store-rule__default',
        width: w,
        location: '/more/product-settings/store-price-rule',
      );
    });

    testWidgets('golden store-rule__empty $w', (tester) async {
      await _capture(
        tester,
        name: 'store-rule__empty',
        width: w,
        location: '/more/product-settings/store-price-rule',
        priceRepo: _GoldenPriceRepo(emptyRule: true),
      );
    });

    testWidgets('golden store-rule__loading $w', (tester) async {
      await _capture(
        tester,
        name: 'store-rule__loading',
        width: w,
        location: '/more/product-settings/store-price-rule',
        priceRepo: _GoldenPriceRepo(pendingRule: Completer<StorePriceRuleDto?>()),
        settle: false,
      );
    });

    testWidgets('golden store-rule__error $w', (tester) async {
      await _capture(
        tester,
        name: 'store-rule__error',
        width: w,
        location: '/more/product-settings/store-price-rule',
        priceRepo: _GoldenPriceRepo(
          loadError: const AppException(AppErrorCode.network),
        ),
      );
    });

    testWidgets('golden store-rule-edit__default $w', (tester) async {
      await _capture(
        tester,
        name: 'store-rule-edit__default',
        width: w,
        location: '/more/product-settings/store-price-rule/edit',
      );
    });

    testWidgets('golden store-rule-edit__error $w', (tester) async {
      await _capture(
        tester,
        name: 'store-rule-edit__error',
        width: w,
        location: '/more/product-settings/store-price-rule/edit',
        act: () async {
          await tester.enterText(
            find.byKey(const Key('input_floor_markup')),
            '35,0',
          );
        },
      );
    });

    testWidgets('golden store-rule-edit__confirm $w', (tester) async {
      await _capture(
        tester,
        name: 'store-rule-edit__confirm',
        width: w,
        location: '/more/product-settings/store-price-rule/edit',
        act: () async {
          await tester.enterText(
            find.byKey(const Key('input_list_markup')),
            '30,0',
          );
          await tester.pump();
          await tester.tap(find.text('Lưu thay đổi'));
        },
      );
    });

    testWidgets('golden store-rule-history__loaded $w', (tester) async {
      await _capture(
        tester,
        name: 'store-rule-history__loaded',
        width: w,
        location: '/more/product-settings/store-price-rule/history',
      );
    });

    testWidgets('golden store-rule-history__empty $w', (tester) async {
      await _capture(
        tester,
        name: 'store-rule-history__empty',
        width: w,
        location: '/more/product-settings/store-price-rule/history',
        priceRepo: _GoldenPriceRepo(
          historyResult: const StorePriceRuleChangeHistoryResultDto(
            items: [],
            totalCount: 0,
          ),
        ),
      );
    });

    testWidgets('golden store-rule-history__loading $w', (tester) async {
      await _capture(
        tester,
        name: 'store-rule-history__loading',
        width: w,
        location: '/more/product-settings/store-price-rule/history',
        priceRepo: _GoldenPriceRepo(
          pendingHistory: Completer<StorePriceRuleChangeHistoryResultDto>(),
        ),
        settle: false,
      );
    });

    testWidgets('golden store-rule-history__error $w', (tester) async {
      await _capture(
        tester,
        name: 'store-rule-history__error',
        width: w,
        location: '/more/product-settings/store-price-rule/history',
        priceRepo: _GoldenPriceRepo(
          historyError: const AppException(AppErrorCode.network),
        ),
      );
    });
  }

  // 6 ca 900
  for (final entry in [
    ('cf-group__loaded', '/more/product-settings/custom-fields/g1'),
    ('cf-groups__loaded', '/more/product-settings/custom-fields'),
    ('settings__default', '/more/product-settings'),
    ('store-rule-edit__default', '/more/product-settings/store-price-rule/edit'),
    (
      'store-rule-history__loaded',
      '/more/product-settings/store-price-rule/history',
    ),
    (
      'upsert-field__select',
      '/more/product-settings/custom-fields/g1/upsert-field?fieldId=f1',
    ),
  ]) {
    testWidgets('golden ${entry.$1} 900', (tester) async {
      await _capture(
        tester,
        name: entry.$1,
        width: 900,
        location: entry.$2,
        cfRepo: entry.$1 == 'upsert-field__select'
            ? _GoldenCfRepo(view: _viewF1Unlocked())
            : null,
      );
    });
  }
}
