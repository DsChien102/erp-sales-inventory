import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_list_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:erp/features/pricing/logic/price_rule_list_state.dart';
import 'package:erp/features/pricing/presentation/widgets/list/price_rule_list_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../../support/fake_customer_price_rule_repository.dart';
import '../../support/t4f1_sample_rules.dart';

PriceRuleListCubit _createStubCubit(
  PriceRuleListState initial, {
  FakeCustomerPriceRuleRepository? repo,
}) {
  final r = repo ?? FakeCustomerPriceRuleRepository();
  final cubit = PriceRuleListCubit(repository: r);
  // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
  cubit.emit(initial);
  return cubit;
}

void main() {
  setUpAll(loadInterFont);

  void setSize(WidgetTester tester, [Size size = const Size(390, 844)]) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget wrap(
    PriceRuleListCubit cubit, {
    TextEditingController? searchController,
    ScrollController? scrollController,
    ValueChanged<String>? onSearchChanged,
    ValueChanged<String>? onOpen,
    VoidCallback? onCreate,
    VoidCallback? onFilter,
    ValueChanged<PriceRuleSortOption>? onSortSelected,
    VoidCallback? onBack,
    VoidCallback? onClearQuery,
    double textScale = 1.0,
  }) {
    final sc = searchController ?? TextEditingController();
    final scroll = scrollController ?? ScrollController();
    return MaterialApp(
      theme: VTheme.lightTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: Scaffold(
        body: BlocProvider<PriceRuleListCubit>.value(
          value: cubit,
          child: PriceRuleListNarrow(
            searchController: sc,
            onSearchChanged: onSearchChanged ?? (_) {},
            scrollController: scroll,
            onOpen: onOpen ?? (_) {},
            onCreate: onCreate ?? () {},
            onFilter: onFilter ?? () {},
            onSortSelected: onSortSelected ?? (_) {},
            onBack: onBack ?? () {},
            onRefresh: () async {},
            onClearQuery: onClearQuery ?? () {},
          ),
        ),
      ),
    );
  }

  PriceRuleListLoaded sampleLoaded({
    bool hasReachedMax = true,
    bool canCreate = true,
    String? query,
    CustomerPriceRuleQuickFilter quickFilter = CustomerPriceRuleQuickFilter.all,
    PriceRuleAdvancedFilter advancedFilter = PriceRuleAdvancedFilter.empty,
    List<CustomerPriceRuleListItemDto>? items,
    int totalCount = 24,
    int? overallCount = 24,
  }) => PriceRuleListLoaded(
    items: items ?? t4f1SampleRules(),
    totalCount: totalCount,
    overallCount: overallCount,
    quickCounts: t4f1SampleQuickCounts,
    query: query,
    quickFilter: quickFilter,
    advancedFilter: advancedFilter,
    hasReachedMax: hasReachedMax,
    canCreate: canCreate,
  );

  testWidgets('header back, title, overall count', (tester) async {
    setSize(tester);
    final cubit = _createStubCubit(sampleLoaded());
    addTearDown(cubit.close);

    final router = GoRouter(
      initialLocation: '/pricing',
      routes: [
        GoRoute(
          path: '/more',
          builder: (_, _) => const Scaffold(body: Text('MORE_PAGE')),
        ),
        GoRoute(
          path: '/pricing',
          builder: (context, _) => Scaffold(
            body: BlocProvider<PriceRuleListCubit>.value(
              value: cubit,
              child: PriceRuleListNarrow(
                searchController: TextEditingController(),
                onSearchChanged: (_) {},
                scrollController: ScrollController(),
                onOpen: (_) {},
                onCreate: () {},
                onFilter: () {},
                onSortSelected: (_) {},
                onBack: () => Navigator.canPop(context)
                    ? context.pop()
                    : context.go('/more'),
                onRefresh: () async {},
                onClearQuery: () {},
              ),
            ),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_pricing_back_more')), findsOneWidget);
    expect(find.text('Giá riêng'), findsOneWidget);
    expect(find.text('24 giá riêng'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_pricing_back_more')));
    await tester.pumpAndSettle();
    expect(find.text('MORE_PAGE'), findsOneWidget);
  });

  testWidgets('chips show counts and select', (tester) async {
    setSize(tester);
    final cubit = _createStubCubit(sampleLoaded());
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    final applyingChip = find.byKey(
      const ValueKey('price_rule_quick_applying'),
    );
    expect(
      find.descendant(of: applyingChip, matching: find.text('Đang áp dụng')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: applyingChip, matching: find.text('15')),
      findsOneWidget,
    );

    await tester.tap(applyingChip);
    await tester.pumpAndSettle();
    expect(cubit.state.quickFilter, CustomerPriceRuleQuickFilter.applying);
  });

  testWidgets('row texts', (tester) async {
    setSize(tester);
    final cubit = _createStubCubit(sampleLoaded());
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    final r1 = find.byKey(const ValueKey('price_rule_row_r1'));
    expect(
      find.descendant(
        of: r1,
        matching: find.text('Công ty TNHH Thú y An Phát'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: r1, matching: find.text('Amoxicillin 500mg · Hộp')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: r1, matching: find.text('Đang áp dụng')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: r1, matching: find.text('Từ 01/07/2026')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: r1, matching: find.text('105.000đ')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: r1, matching: find.textContaining('125.000đ')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: r1, matching: find.textContaining('-16%')),
      findsOneWidget,
    );

    final r2 = find.byKey(const ValueKey('price_rule_row_r2'));
    expect(
      find.descendant(of: r2, matching: find.text('Dưới giá sàn')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: r2, matching: find.text('Đến 31/12/2026')),
      findsOneWidget,
    );
    final r2Price = tester.widget<Text>(
      find.descendant(of: r2, matching: find.text('78.000đ')),
    );
    expect(r2Price.style?.color, VColorScheme.light.danger);

    final r4 = find.byKey(const ValueKey('price_rule_row_r4'));
    final r4Opacities = tester
        .widgetList<Opacity>(find.descendant(of: r4, matching: find.byType(Opacity)))
        .map((o) => o.opacity)
        .toList();
    expect(r4Opacities, contains(0.6));

    // Cuộn xuống để thấy r6
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    final r6 = find.byKey(const ValueKey('price_rule_row_r6'));
    expect(
      find.descendant(of: r6, matching: find.text('Chưa có giá niêm yết')),
      findsOneWidget,
    );
  });

  testWidgets('active filter row and clear', (tester) async {
    setSize(tester);
    final repo = FakeCustomerPriceRuleRepository();
    final cubit = _createStubCubit(
      sampleLoaded(
        advancedFilter: const PriceRuleAdvancedFilter(
          status: CustomerPriceRuleDerivedStatus.disabled,
          source: CustomerPriceRuleSourceType.manual,
        ),
      ),
      repo: repo,
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    expect(find.textContaining('Đang lọc: '), findsOneWidget);
    expect(find.textContaining('Đã tắt · Tạo thủ công'), findsOneWidget);
    expect(find.text('Lọc · 2'), findsOneWidget);

    await tester.tap(find.text('Xóa lọc'));
    await tester.pumpAndSettle();
    expect(repo.searchCalls, 1);
    expect(cubit.state.advancedFilter.hasActiveFilters, isFalse);
  });

  testWidgets('sort menu right edge 374 on real page', (tester) async {
    // T4-F2 R1: t4.css:878 scrim đệm phải 16 ⇒ mép phải menu 390 − 16.
    setSize(tester);
    final cubit = _createStubCubit(sampleLoaded());
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_price_rule_sort')));
    await tester.pumpAndSettle();

    final menuRect = tester.getRect(
      find.byKey(const Key('price_rule_sort_menu')),
    );
    expect(menuRect.width, closeTo(268, 1.0));
    expect(menuRect.right, closeTo(374, 2.0));
  });

  testWidgets('meta shows n / total and sort label', (tester) async {
    setSize(tester);
    final cubit = _createStubCubit(sampleLoaded(hasReachedMax: false));
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pump();

    expect(find.textContaining('Hiển thị 7 / 24'), findsOneWidget);
    expect(find.text('Cập nhật gần nhất'), findsOneWidget);

    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    cubit.emit(sampleLoaded(hasReachedMax: true));
    await tester.pumpAndSettle();
    expect(find.text('Hiển thị 7'), findsOneWidget);
  });

  testWidgets('end note', (tester) async {
    setSize(tester);
    final cubit = _createStubCubit(sampleLoaded(hasReachedMax: true));
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Đã ở cuối danh sách'), findsOneWidget);
  });

  testWidgets('no-result has clear keyword', (tester) async {
    setSize(tester);
    final repo = FakeCustomerPriceRuleRepository();
    final cubit = _createStubCubit(
      sampleLoaded(items: const [], totalCount: 0, query: 'xyz'),
      repo: repo,
    );
    addTearDown(cubit.close);
    final sc = TextEditingController(text: 'xyz');
    addTearDown(sc.dispose);

    await tester.pumpWidget(
      wrap(
        cubit,
        searchController: sc,
        onClearQuery: () {
          sc.clear();
          cubit.search('');
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Không tìm thấy giá riêng'), findsOneWidget);
    expect(find.text('Xóa từ khóa'), findsOneWidget);

    await tester.tap(find.text('Xóa từ khóa'));
    await tester.pumpAndSettle();
    expect(sc.text, isEmpty);
    expect(repo.searchCalls, 1);
    expect(repo.calls.last.args['q'], isNull);
  });

  testWidgets('empty hides fab, shows add', (tester) async {
    setSize(tester);
    final cubit = _createStubCubit(
      sampleLoaded(items: const [], totalCount: 0, overallCount: 0),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    expect(find.byType(VButton), findsOneWidget);
    expect(find.text('Thêm giá riêng'), findsOneWidget);
    expect(find.byKey(const Key('btn_create_price_rule')), findsNothing);
  });

  testWidgets('initial error replaces tools', (tester) async {
    setSize(tester);
    final cubit = _createStubCubit(
      const PriceRuleListError(message: 'err', items: [], canCreate: true),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    expect(find.text('Không tải được danh sách'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    expect(find.byKey(const Key('input_price_rule_search')), findsNothing);
    expect(find.byKey(const Key('btn_create_price_rule')), findsNothing);
  });

  testWidgets('load more error tail', (tester) async {
    setSize(tester);
    final repo = FakeCustomerPriceRuleRepository();
    final cubit = _createStubCubit(
      PriceRuleListError(
        message: 'err',
        items: t4f1SampleRules(),
        totalCount: 24,
        overallCount: 24,
        quickCounts: t4f1SampleQuickCounts,
        canCreate: true,
      ),
      repo: repo,
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();

    expect(find.text('Không tải thêm được.'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    expect(repo.searchCalls, 0);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(repo.searchCalls, 1);
  });

  testWidgets('no permission keeps tools, no counts', (tester) async {
    setSize(tester);
    final cubit = _createStubCubit(const PriceRuleListNoPermission());
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    expect(find.text('Không có quyền truy cập'), findsOneWidget);
    expect(find.byKey(const Key('input_price_rule_search')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('price_rule_quick_all')),
        matching: find.text('24'),
      ),
      findsNothing,
    );
    expect(find.byKey(const Key('btn_create_price_rule')), findsNothing);
  });

  testWidgets('loading shows 7 skeleton rows', (tester) async {
    setSize(tester);
    final cubit = _createStubCubit(const PriceRuleListLoading(isFirstLoad: true));
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pump();

    expect(find.byType(VSkeletonScope), findsOneWidget);
    expect(find.byKey(const ValueKey('price_rule_skeleton_row_0')), findsOneWidget);
    expect(find.byKey(const ValueKey('price_rule_skeleton_row_6')), findsOneWidget);
  });

  // Review R2: làm mới (Loading isFirstLoad) giữ số trên chip, không nhấp nháy.
  testWidgets('counts kept while refreshing', (tester) async {
    setSize(tester);
    final cubit = _createStubCubit(
      const PriceRuleListLoading(
        isFirstLoad: true,
        query: 'an',
        quickCounts: t4f1SampleQuickCounts,
        overallCount: 24,
      ),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pump();

    expect(find.byType(VSkeletonScope), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('24 giá riêng'), findsOneWidget);
  });

  testWidgets('text scale 2.0 at 320 has no overflow', (tester) async {
    setSize(tester, const Size(320, 844));
    final cubit = _createStubCubit(
      sampleLoaded(
        advancedFilter: const PriceRuleAdvancedFilter(
          status: CustomerPriceRuleDerivedStatus.disabled,
        ),
      ),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit, textScale: 2.0));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
