import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/wide_layout.dart';
import '../../data/customer_price_rule_repository.dart';
import '../../data/models.dart';
import 'pricing_detail_page.dart';
import '../../logic/price_rule_filter_preview_cubit.dart';
import '../../logic/price_rule_list_cubit.dart';
import '../../logic/price_rule_list_state.dart';
import '../widgets/filter/price_rule_filter_sheet.dart';
import '../widgets/list/price_rule_list_narrow.dart';
import '../widgets/list/price_rule_list_wide.dart';

/// PR-01 — Danh sách & kiểm soát nhanh giá riêng (US-01).
class PricingListPage extends StatefulWidget {
  const PricingListPage({super.key});

  @override
  State<PricingListPage> createState() => _PricingListPageState();
}

class _PricingListPageState extends State<PricingListPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late final PriceRuleListCubit _cubit;
  Timer? _searchDebounce;
  String? _openedId;

  @override
  void initState() {
    super.initState();
    _cubit = PriceRuleListCubit(
      repository: GetIt.instance<CustomerPriceRuleRepository>(),
    )..fetchRules();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    _cubit.close();
    super.dispose();
  }

  void _onScroll() {
    if (_cubit.state is PriceRuleListError) return; // Q12
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _cubit.fetchRules();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      _cubit.search(value);
    });
  }

  void _onClearQuery() {
    _searchDebounce?.cancel();
    _searchController.clear();
    _cubit.search('');
  }

  void _onBack(BuildContext context) {
    if (Navigator.canPop(context)) {
      context.pop();
    } else {
      context.go('/more');
    }
  }

  Future<void> _openFilter(BuildContext context) async {
    final current = _cubit.state;
    final result = await PriceRuleFilterSheet.show(
      context,
      createPreview: () => PriceRuleFilterPreviewCubit(
        repository: GetIt.instance<CustomerPriceRuleRepository>(),
        base: PriceRuleFilterBase(
          query: current.query,
          quick: current.quickFilter,
          applied: current.advancedFilter,
          appliedCount: current is PriceRuleListLoaded
              ? current.totalCount
              : null,
        ),
      ),
    );
    if (result != null) {
      _cubit.applyAdvancedFilter(result);
    }
  }

  Future<void> _openAddFlow(BuildContext context) async {
    final created = await context.push<CustomerPriceRuleDetailDto>(
      '/pricing/new',
      extra: true,
    );
    if (!context.mounted) return;

    if (created != null) {
      await context.push(
        '/pricing/${created.id}',
        extra: PricingDetailArrival.created,
      );
      if (!context.mounted) return;
    }
    _cubit.refresh();
  }

  Future<void> _openDetail(BuildContext context, String ruleId) async {
    setState(() => _openedId = ruleId);
    await context.push('/pricing/$ruleId');
    if (!context.mounted) return;
    setState(() => _openedId = null);
    _cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWideLayout(context);
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        key: const Key('wgt_e02_u01_fr01_01'),
        body: wide
            ? PriceRuleListWide(
                searchController: _searchController,
                onSearchChanged: _onSearchChanged,
                scrollController: _scrollController,
                onOpen: (id) => _openDetail(context, id),
                onCreate: () => _openAddFlow(context),
                onFilterApplied: _cubit.applyAdvancedFilter,
                onSortSelected: _cubit.applySort,
                onClearQuery: _onClearQuery,
                onBack: () => _onBack(context),
                selectedId: _openedId,
              )
            : PriceRuleListNarrow(
                searchController: _searchController,
                onSearchChanged: _onSearchChanged,
                scrollController: _scrollController,
                onOpen: (id) => _openDetail(context, id),
                onCreate: () => _openAddFlow(context),
                onFilter: () => _openFilter(context),
                onSortSelected: _cubit.applySort,
                onBack: () => _onBack(context),
                onRefresh: _cubit.refresh,
                onClearQuery: _onClearQuery,
              ),
      ),
    );
  }
}
