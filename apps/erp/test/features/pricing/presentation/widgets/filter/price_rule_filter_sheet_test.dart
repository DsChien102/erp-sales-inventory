import 'dart:ui' show Tristate;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/data/pricing_errors.dart';
import 'package:erp/features/pricing/logic/price_rule_filter_preview_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_list_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:erp/features/pricing/presentation/widgets/filter/price_rule_filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_customer_price_rule_repository.dart';

void main() {
  void setPhoneSize(WidgetTester tester, {Size size = const Size(390, 844)}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Future<Future<PriceRuleAdvancedFilter?>> openSheet(
    WidgetTester tester, {
    required PriceRuleFilterPreviewCubit Function() createPreview,
    double textScale = 1.0,
  }) async {
    late Future<PriceRuleAdvancedFilter?> resultFuture;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              key: const Key('open_sheet'),
              onPressed: () {
                resultFuture = PriceRuleFilterSheet.show(
                  context,
                  createPreview: createPreview,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open_sheet')));
    await tester.pumpAndSettle();
    return resultFuture;
  }

  testWidgets('head, groups, default selections', (tester) async {
    setPhoneSize(tester);
    final repo = _CountingFakeRepository();

    await openSheet(
      tester,
      createPreview: () => PriceRuleFilterPreviewCubit(
        repository: repo,
        base: const PriceRuleFilterBase(
          quick: CustomerPriceRuleQuickFilter.all,
          applied: PriceRuleAdvancedFilter.empty,
          appliedCount: 24,
        ),
      ),
    );

    expect(find.byKey(const Key('price_rule_filter_sheet')), findsOneWidget);
    expect(find.text('Đặt lại'), findsOneWidget);
    expect(find.text('Bộ lọc'), findsOneWidget);
    expect(find.byKey(const Key('btn_price_rule_filter_close')), findsOneWidget);

    // 'Đặt lại' disabled / faded when draft is empty.
    final resetInk = tester.widget<InkWell>(
      find.byKey(const Key('btn_price_rule_filter_reset')),
    );
    expect(resetInk.onTap, isNull);

    expect(find.text('Trạng thái'), findsOneWidget);
    expect(find.text('Cảnh báo'), findsOneWidget);
    expect(find.text('Nguồn tạo'), findsOneWidget);
    expect(find.text('Thời gian cập nhật'), findsOneWidget);

    expect(find.text('Chưa hiệu lực'), findsOneWidget);
    expect(find.text('Nhập Excel'), findsNothing);
    expect(find.text('Mọi lúc'), findsOneWidget);

    final timeAllSem = tester.getSemantics(
      find.byKey(const ValueKey('price_rule_filter_updatedWithin_all')),
    );
    expect(timeAllSem.flagsCollection.isSelected, Tristate.isTrue);

    expect(find.text('Xem 24 giá riêng'), findsOneWidget);
  });

  testWidgets('select updates count after debounce', (tester) async {
    setPhoneSize(tester);
    final repo = _CountingFakeRepository();

    await openSheet(
      tester,
      createPreview: () => PriceRuleFilterPreviewCubit(
        repository: repo,
        base: const PriceRuleFilterBase(
          quick: CustomerPriceRuleQuickFilter.all,
          applied: PriceRuleAdvancedFilter.empty,
          appliedCount: 24,
        ),
      ),
    );

    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_status_disabled')),
    );
    await tester.pump();
    expect(find.text('Xem 24 giá riêng'), findsOneWidget);

    final resetInk = tester.widget<InkWell>(
      find.byKey(const Key('btn_price_rule_filter_reset')),
    );
    expect(resetInk.onTap, isNotNull);

    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.text('Xem 1 giá riêng'), findsOneWidget);
  });

  testWidgets('status single choice across two rows', (tester) async {
    setPhoneSize(tester);
    final repo = _CountingFakeRepository();

    await openSheet(
      tester,
      createPreview: () => PriceRuleFilterPreviewCubit(
        repository: repo,
        base: const PriceRuleFilterBase(
          quick: CustomerPriceRuleQuickFilter.all,
          applied: PriceRuleAdvancedFilter.empty,
          appliedCount: 24,
        ),
      ),
    );

    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_status_disabled')),
    );
    await tester.pump();
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('price_rule_filter_status_disabled')),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );

    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_status_notYetEffective')),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('price_rule_filter_status_disabled')),
          )
          .flagsCollection
          .isSelected,
      Tristate.isFalse,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(
              const ValueKey('price_rule_filter_status_notYetEffective'),
            ),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
  });

  testWidgets('reset clears draft, keeps sheet open', (tester) async {
    setPhoneSize(tester);
    final listRepo = _CountingFakeRepository();
    final listCubit = PriceRuleListCubit(repository: listRepo);
    addTearDown(listCubit.close);
    await listCubit.fetchRules(isRefresh: true);
    final listCallsBefore = listRepo.searchCalls;

    final previewRepo = _CountingFakeRepository();
    await openSheet(
      tester,
      createPreview: () => PriceRuleFilterPreviewCubit(
        repository: previewRepo,
        base: const PriceRuleFilterBase(
          quick: CustomerPriceRuleQuickFilter.all,
          applied: PriceRuleAdvancedFilter.empty,
          appliedCount: 24,
        ),
      ),
    );

    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_status_disabled')),
    );
    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_source_manual')),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_price_rule_filter_reset')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('price_rule_filter_sheet')), findsOneWidget);
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('price_rule_filter_status_all')),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('price_rule_filter_source_all')),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('price_rule_filter_updatedWithin_all')),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(listRepo.searchCalls, listCallsBefore);
  });

  testWidgets('apply pops draft', (tester) async {
    setPhoneSize(tester);
    final repo = _CountingFakeRepository();

    final future = await openSheet(
      tester,
      createPreview: () => PriceRuleFilterPreviewCubit(
        repository: repo,
        base: const PriceRuleFilterBase(
          quick: CustomerPriceRuleQuickFilter.all,
          applied: PriceRuleAdvancedFilter.empty,
          appliedCount: 24,
        ),
      ),
    );

    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_status_disabled')),
    );
    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_source_manual')),
    );
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pumpAndSettle();

    expect(find.text('Xem 1 giá riêng'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_price_rule_filter_apply')));
    await tester.pumpAndSettle();

    expect(
      await future,
      const PriceRuleAdvancedFilter(
        status: CustomerPriceRuleDerivedStatus.disabled,
        source: CustomerPriceRuleSourceType.manual,
      ),
    );
  });

  testWidgets('close, drag, scrim discard', (tester) async {
    setPhoneSize(tester);
    final listRepo = _CountingFakeRepository();
    final listCubit = PriceRuleListCubit(repository: listRepo);
    addTearDown(listCubit.close);
    await listCubit.fetchRules(isRefresh: true);
    final calls0 = listRepo.searchCalls;

    // 1. Close button
    final f1 = await openSheet(
      tester,
      createPreview: () => PriceRuleFilterPreviewCubit(
        repository: _CountingFakeRepository(),
        base: const PriceRuleFilterBase(
          quick: CustomerPriceRuleQuickFilter.all,
          applied: PriceRuleAdvancedFilter.empty,
          appliedCount: 24,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('btn_price_rule_filter_close')));
    await tester.pumpAndSettle();
    expect(await f1, isNull);
    expect(listRepo.searchCalls, calls0);

    // 2. Drag down
    final f2 = await openSheet(
      tester,
      createPreview: () => PriceRuleFilterPreviewCubit(
        repository: _CountingFakeRepository(),
        base: const PriceRuleFilterBase(
          quick: CustomerPriceRuleQuickFilter.all,
          applied: PriceRuleAdvancedFilter.empty,
          appliedCount: 24,
        ),
      ),
    );
    await tester.drag(
      find.byKey(const Key('price_rule_filter_sheet')),
      const Offset(0, 600),
    );
    await tester.pumpAndSettle();
    expect(await f2, isNull);
    expect(listRepo.searchCalls, calls0);

    // 3. Tap scrim
    final f3 = await openSheet(
      tester,
      createPreview: () => PriceRuleFilterPreviewCubit(
        repository: _CountingFakeRepository(),
        base: const PriceRuleFilterBase(
          quick: CustomerPriceRuleQuickFilter.all,
          applied: PriceRuleAdvancedFilter.empty,
          appliedCount: 24,
        ),
      ),
    );
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(await f3, isNull);
    expect(listRepo.searchCalls, calls0);
  });

  testWidgets('count error shows Xem kết quả', (tester) async {
    setPhoneSize(tester);
    final repo = _ErrorRepository();

    await openSheet(
      tester,
      createPreview: () => PriceRuleFilterPreviewCubit(
        repository: repo,
        base: const PriceRuleFilterBase(
          quick: CustomerPriceRuleQuickFilter.all,
          applied: PriceRuleAdvancedFilter.empty,
          appliedCount: 24,
        ),
      ),
    );

    await tester.tap(
      find.byKey(const ValueKey('price_rule_filter_status_disabled')),
    );
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pumpAndSettle();

    expect(find.text('Xem kết quả'), findsOneWidget);
    final applyBtn = tester.widget<VButton>(
      find.byKey(const Key('btn_price_rule_filter_apply')),
    );
    expect(applyBtn.onPressed, isNotNull);
  });

  testWidgets('text scale 2.0 at 320 no overflow, body scrolls', (
    tester,
  ) async {
    setPhoneSize(tester, size: const Size(320, 640));
    final repo = _CountingFakeRepository();

    await openSheet(
      tester,
      textScale: 2.0,
      createPreview: () => PriceRuleFilterPreviewCubit(
        repository: repo,
        base: const PriceRuleFilterBase(
          quick: CustomerPriceRuleQuickFilter.all,
          applied: PriceRuleAdvancedFilter.empty,
          appliedCount: 24,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byKey(const Key('price_rule_filter_sheet')),
        matching: find.byType(SingleChildScrollView),
      ),
      findsOneWidget,
    );
  });
}

final class _CountingFakeRepository extends FakeCustomerPriceRuleRepository {
  @override
  Future<CustomerPriceRuleSearchResultDto> search({
    required DateTime businessDate,
    String? q,
    CustomerPriceRuleQuickFilter quickFilter = CustomerPriceRuleQuickFilter.all,
    List<CustomerPriceRuleDerivedStatus> statuses = const [],
    List<CustomerPriceRuleSourceType> sources = const [],
    String? customerId,
    String? productId,
    String? cursor,
    int limit = 20,
    PriceRuleSortOption sort = PriceRuleSortOption.updatedAtDesc,
    PriceRuleUpdatedWithin? updatedWithin,
  }) async {
    calls.add(FakePricingCall('search', {'statuses': statuses}));
    final total = statuses.contains(CustomerPriceRuleDerivedStatus.disabled)
        ? 1
        : 24;
    return CustomerPriceRuleSearchResultDto(
      page: const CursorPageDto(items: [], hasMore: false),
      availableActions: const [],
      totalCount: total,
    );
  }
}

final class _ErrorRepository extends FakeCustomerPriceRuleRepository {
  @override
  Future<CustomerPriceRuleSearchResultDto> search({
    required DateTime businessDate,
    String? q,
    CustomerPriceRuleQuickFilter quickFilter = CustomerPriceRuleQuickFilter.all,
    List<CustomerPriceRuleDerivedStatus> statuses = const [],
    List<CustomerPriceRuleSourceType> sources = const [],
    String? customerId,
    String? productId,
    String? cursor,
    int limit = 20,
    PriceRuleSortOption sort = PriceRuleSortOption.updatedAtDesc,
    PriceRuleUpdatedWithin? updatedWithin,
  }) async {
    throw const AppException(PricingErrorCodes.systemError);
  }
}
