import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_list_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_list_filters.dart';
import 'package:erp/features/pricing/logic/price_rule_list_state.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_list_page.dart';
import 'package:erp/features/pricing/presentation/widgets/list/price_rule_list_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../../support/fake_customer_price_rule_repository.dart';
import '../../support/t4f1_sample_rules.dart';

PriceRuleListCubit _createCubit(
  PriceRuleListState initial, {
  FakeCustomerPriceRuleRepository? repo,
}) {
  final cubit = PriceRuleListCubit(
    repository: repo ?? FakeCustomerPriceRuleRepository(),
  );
  // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
  cubit.emit(initial);
  return cubit;
}

void main() {
  setUpAll(loadInterFont);

  void setSize(WidgetTester tester, [Size size = const Size(1280, 800)]) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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

  Widget wrap(
    PriceRuleListCubit cubit, {
    TextEditingController? searchController,
    ScrollController? scrollController,
    ValueChanged<String>? onOpen,
    VoidCallback? onCreate,
    ValueChanged<PriceRuleAdvancedFilter>? onFilterApplied,
    ValueChanged<PriceRuleSortOption>? onSortSelected,
    VoidCallback? onClearQuery,
    VoidCallback? onBack,
    String? selectedId,
    double textScale = 1.0,
    double? leftRailWidth,
  }) {
    final content = BlocProvider<PriceRuleListCubit>.value(
      value: cubit,
      child: PriceRuleListWide(
        searchController: searchController ?? TextEditingController(),
        onSearchChanged: (_) {},
        scrollController: scrollController ?? ScrollController(),
        onOpen: onOpen ?? (_) {},
        onCreate: onCreate ?? () {},
        onFilterApplied: onFilterApplied ?? (_) {},
        onSortSelected: onSortSelected ?? (_) {},
        onClearQuery: onClearQuery ?? () {},
        onBack: onBack ?? () {},
        selectedId: selectedId,
      ),
    );
    return MaterialApp(
      theme: VTheme.lightTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: Scaffold(
        body: leftRailWidth == null
            ? content
            : Row(
                children: [
                  SizedBox(width: leftRailWidth),
                  Expanded(child: content),
                ],
              ),
      ),
    );
  }

  testWidgets('head, tabs with counts, tools', (tester) async {
    setSize(tester);
    final cubit = _createCubit(sampleLoaded());
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    expect(find.text('Giá riêng'), findsNWidgets(2));
    expect(find.text('24 giá riêng'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('btn_create_price_rule')),
        matching: find.text('Thêm giá riêng'),
      ),
      findsOneWidget,
    );
    final belowTab = find.byKey(const ValueKey('price_rule_quick_belowFloor'));
    expect(
      find.descendant(of: belowTab, matching: find.text('Dưới giá sàn')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: belowTab, matching: find.text('1')),
      findsOneWidget,
    );
    expect(find.text('Bộ lọc'), findsOneWidget);
    expect(find.text('Sắp xếp: Cập nhật gần nhất'), findsOneWidget);
  });

  testWidgets('table header and cells', (tester) async {
    setSize(tester);
    final cubit = _createCubit(sampleLoaded());
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    for (final h in [
      'Khách hàng',
      'Sản phẩm',
      'Giá riêng',
      'Giá niêm yết',
      'Hiệu lực',
      'Trạng thái',
    ]) {
      expect(find.text(h), findsWidgets);
    }

    final r1 = find.byKey(const ValueKey('price_rule_row_r1'));
    expect(
      find.descendant(of: r1, matching: find.text('Đơn vị: Hộp')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: r1,
        matching: find.text('01/07/2026 – Không giới hạn'),
      ),
      findsOneWidget,
    );

    final r2 = find.byKey(const ValueKey('price_rule_row_r2'));
    expect(
      find.descendant(of: r2, matching: find.text('Dưới giá sàn')),
      findsOneWidget,
    );

    final r6 = find.byKey(const ValueKey('price_rule_row_r6'));
    expect(find.descendant(of: r6, matching: find.text('—')), findsOneWidget);
  });

  testWidgets('foot always n / total', (tester) async {
    setSize(tester);
    final cubit = _createCubit(sampleLoaded(hasReachedMax: true));
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    expect(find.textContaining('Hiển thị 7 / 24 giá riêng'), findsOneWidget);
  });

  testWidgets('filter count badge', (tester) async {
    setSize(tester);
    final cubit = _createCubit(
      sampleLoaded(
        advancedFilter: const PriceRuleAdvancedFilter(
          status: CustomerPriceRuleDerivedStatus.disabled,
          source: CustomerPriceRuleSourceType.manual,
        ),
      ),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    final filterBtn = find.byKey(const Key('btn_price_rule_filter'));
    expect(
      find.descendant(of: filterBtn, matching: find.text('Bộ lọc')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: filterBtn, matching: find.text('2')),
      findsOneWidget,
    );
  });

  testWidgets('columns hide at 1024 and 840', (tester) async {
    setSize(tester, const Size(1024, 800));
    final cubit = _createCubit(sampleLoaded());
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit, leftRailWidth: 84));
    await tester.pumpAndSettle();

    expect(find.text('Hiệu lực'), findsNothing);
    expect(find.text('Giá niêm yết'), findsOneWidget);
    expect(tester.takeException(), isNull);

    setSize(tester, const Size(840, 800));
    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    expect(find.text('Hiệu lực'), findsNothing);
    expect(find.text('Giá niêm yết'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('enter on focused row opens', (tester) async {
    setSize(tester);
    final cubit = _createCubit(sampleLoaded());
    addTearDown(cubit.close);
    String? opened;

    await tester.pumpWidget(wrap(cubit, onOpen: (id) => opened = id));
    await tester.pumpAndSettle();

    final r1Focus = find.descendant(
      of: find.byKey(const ValueKey('price_rule_row_r1')),
      matching: find.byType(Focus),
    );
    final focusWidget = tester.widget<Focus>(r1Focus.first);
    focusWidget.focusNode?.requestFocus();
    // Nếu không có focusNode custom, dùng Focus.of trên element bên trong
    Focus.of(tester.element(find.text('Amoxicillin 500mg'))).requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(opened, 'r1');
  });

  testWidgets('selected row tinted', (tester) async {
    setSize(tester);
    final cubit = _createCubit(sampleLoaded());
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit, selectedId: 'r1'));
    await tester.pumpAndSettle();

    final r1 = find.byKey(const ValueKey('price_rule_row_r1'));
    final containers = tester
        .widgetList<DecoratedBox>(
          find.descendant(of: r1, matching: find.byType(DecoratedBox)),
        )
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .map((b) => b.color)
        .toList();
    expect(containers, contains(VColorScheme.light.surfaceBrand));
  });

  testWidgets('empty: only center add button', (tester) async {
    setSize(tester);
    final cubit = _createCubit(
      sampleLoaded(items: const [], totalCount: 0, overallCount: 0),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_create_price_rule')), findsNothing);
    expect(find.text('Thêm giá riêng'), findsOneWidget);
  });

  testWidgets('initial error inside card', (tester) async {
    setSize(tester);
    final cubit = _createCubit(
      const PriceRuleListError(message: 'err', items: [], canCreate: true),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();

    expect(find.text('Không tải được danh sách'), findsOneWidget);
    expect(find.byKey(const ValueKey('price_rule_quick_all')), findsNothing);
    expect(find.byKey(const Key('input_price_rule_search')), findsNothing);
  });

  testWidgets('load more error row', (tester) async {
    setSize(tester);
    final repo = FakeCustomerPriceRuleRepository();
    final cubit = _createCubit(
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

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();

    expect(find.text('Không tải thêm được.'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(repo.searchCalls, 1);
  });

  // Review R2: làm mới (Loading isFirstLoad) giữ số trên tab, không nhấp nháy.
  testWidgets('counts kept while refreshing', (tester) async {
    setSize(tester);
    final cubit = _createCubit(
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

    expect(find.text('15'), findsOneWidget);
    expect(find.text('24 giá riêng'), findsOneWidget);
  });

  // Review R1: nút sắp xếp sát mép phải thẻ (đệm 20 + viền 1) kể cả khi ô tìm bị kẹp 440;
  // ô tìm và khoảng trống chia 1 : 1 như `.t4w-search` / `.t4w-grow`.
  for (final width in [1280.0, 1600.0]) {
    testWidgets('sort button flush right at ${width.toInt()}', (tester) async {
      setSize(tester, Size(width, 800));
      final cubit = _createCubit(sampleLoaded());
      addTearDown(cubit.close);

      await tester.pumpWidget(wrap(cubit, leftRailWidth: 84));
      await tester.pumpAndSettle();

      final card = tester.getRect(find.byKey(const Key('pricing_wide_card')));
      final sort = tester.getRect(find.byKey(const Key('btn_price_rule_sort')));
      expect(sort.right, moreOrLessEquals(card.right - 1 - 20, epsilon: 0.5));

      final search = tester.getRect(
        find.byKey(const Key('input_price_rule_search')),
      );
      expect(search.width, lessThanOrEqualTo(440));
      if (width == 1280) {
        final filter = tester.getRect(
          find.byKey(const Key('btn_price_rule_filter')),
        );
        // khoảng trống giữa "Bộ lọc" và "Sắp xếp" = ô tìm + 8 (gap trước Sắp xếp)
        expect(
          sort.left - filter.right,
          moreOrLessEquals(search.width + 8, epsilon: 1),
        );
      }
    });
  }

  testWidgets('text scale 1.3 no overflow', (tester) async {
    setSize(tester);
    final cubit = _createCubit(sampleLoaded());
    addTearDown(cubit.close);

    await tester.pumpWidget(wrap(cubit, textScale: 1.3));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('back to Khác only below 1024', (tester) async {
    setSize(tester, const Size(900, 800));
    final cubit = _createCubit(sampleLoaded());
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
              child: PriceRuleListWide(
                searchController: TextEditingController(),
                onSearchChanged: (_) {},
                scrollController: ScrollController(),
                onOpen: (_) {},
                onCreate: () {},
                onFilterApplied: (_) {},
                onSortSelected: (_) {},
                onClearQuery: () {},
                onBack: () => Navigator.canPop(context)
                    ? context.pop()
                    : context.go('/more'),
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
    await tester.tap(find.byKey(const Key('btn_pricing_back_more')));
    await tester.pumpAndSettle();
    expect(find.text('MORE_PAGE'), findsOneWidget);

    // Ở 1280 không hiện "‹ Khác"
    setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(wrap(cubit));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('btn_pricing_back_more')), findsNothing);
  });

  testWidgets('apply same filter no search', (tester) async {
    setSize(tester, const Size(1280, 800));
    final repo = FakeCustomerPriceRuleRepository();
    final cubit = PriceRuleListCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.fetchRules(isRefresh: true);
    final beforeCalls = repo.searchCalls;

    await tester.pumpWidget(
      wrap(cubit, onFilterApplied: cubit.applyAdvancedFilter),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price_rule_filter_panel')), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_price_rule_filter_apply')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('price_rule_filter_panel')), findsNothing);
    expect(repo.searchCalls, beforeCalls);
  });

  testWidgets('layout switch closes panel', (tester) async {
    setSize(tester, const Size(1280, 800));
    await GetIt.instance.reset();
    final repo = FakeCustomerPriceRuleRepository();
    GetIt.instance.registerSingleton<CustomerPriceRuleRepository>(repo);
    addTearDown(() async => GetIt.instance.reset());

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: const PricingListPage(),
      ),
    );
    await tester.pumpAndSettle();
    final beforeCalls = repo.searchCalls;

    await tester.tap(find.byKey(const Key('btn_price_rule_filter')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('price_rule_filter_panel')), findsOneWidget);

    // Đổi kích thước sang 390 -> Narrow thay Wide, MenuAnchor bị huỷ, bảng đóng, không search
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('price_rule_filter_panel')), findsNothing);
    expect(repo.searchCalls, beforeCalls);
  });
}
