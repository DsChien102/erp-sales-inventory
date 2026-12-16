import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/customer_price_rule_repository.dart';
import '../data/models.dart';
import 'price_rule_list_filters.dart';
import 'price_rule_list_query.dart';

/// Ngữ cảnh danh sách tại thời điểm mở sheet bộ lọc iPhone (Q5).
final class PriceRuleFilterBase extends Equatable {
  const PriceRuleFilterBase({
    this.query,
    required this.quick,
    required this.applied,
    this.appliedCount,
  });

  final String? query;
  final CustomerPriceRuleQuickFilter quick;
  final PriceRuleAdvancedFilter applied;
  final int? appliedCount;

  @override
  List<Object?> get props => [query, quick, applied, appliedCount];
}

/// Trạng thái đếm xem trước bộ lọc iPhone (Q5).
final class PriceRuleFilterPreviewState extends Equatable {
  const PriceRuleFilterPreviewState({
    required this.draft,
    this.count,
    this.failed = false,
  });

  final PriceRuleAdvancedFilter draft;
  final int? count;
  final bool failed;

  @override
  List<Object?> get props => [draft, count, failed];
}

/// Cubit đếm trước số giá riêng khớp nháp bộ lọc trên sheet iPhone (Q5).
final class PriceRuleFilterPreviewCubit
    extends Cubit<PriceRuleFilterPreviewState> {
  PriceRuleFilterPreviewCubit({
    required CustomerPriceRuleRepository repository,
    required PriceRuleFilterBase base,
    Duration debounce = const Duration(milliseconds: 250),
  }) : _repository = repository,
       _base = base,
       _debounce = debounce,
       super(
         PriceRuleFilterPreviewState(
           draft: base.applied,
           count: base.appliedCount,
         ),
       ) {
    if (base.appliedCount == null) {
      unawaited(_fetchCount(base.applied, seq: ++_seq));
    }
  }

  final CustomerPriceRuleRepository _repository;
  final PriceRuleFilterBase _base;
  final Duration _debounce;

  Timer? _timer;
  int _seq = 0;

  void select(PriceRuleAdvancedFilter draft) {
    if (isClosed) return;
    _timer?.cancel();
    _timer = null;

    final seq = ++_seq;
    if (draft == _base.applied && _base.appliedCount != null) {
      emit(
        PriceRuleFilterPreviewState(
          draft: draft,
          count: _base.appliedCount,
          failed: false,
        ),
      );
      return;
    }

    emit(
      PriceRuleFilterPreviewState(
        draft: draft,
        count: state.count,
        failed: false,
      ),
    );
    _timer = Timer(_debounce, () {
      unawaited(_fetchCount(draft, seq: seq));
    });
  }

  void reset() => select(PriceRuleAdvancedFilter.empty);

  Future<void> _fetchCount(
    PriceRuleAdvancedFilter draft, {
    required int seq,
  }) async {
    if (isClosed || seq != _seq) return;
    final nextQuick = quickAfterAdvanced(
      quick: _base.quick,
      previous: _base.applied,
      next: draft,
    );
    final params = priceRuleSearchParams(
      query: _base.query,
      quick: nextQuick,
      advanced: draft,
      sort: PriceRuleSortOption.updatedAtDesc,
    );
    try {
      final result = await _repository.search(
        businessDate: VDateTime.currentBusinessDate(),
        q: params.q,
        quickFilter: params.quickFilter,
        statuses: params.statuses,
        sources: params.sources,
        cursor: null,
        limit: 1,
        sort: params.sort,
        updatedWithin: params.updatedWithin,
      );
      if (isClosed || seq != _seq) return;
      emit(
        PriceRuleFilterPreviewState(
          draft: state.draft,
          count: result.totalCount,
          failed: false,
        ),
      );
    } catch (_) {
      if (isClosed || seq != _seq) return;
      emit(
        PriceRuleFilterPreviewState(
          draft: state.draft,
          count: null,
          failed: true,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _timer = null;
    return super.close();
  }
}
