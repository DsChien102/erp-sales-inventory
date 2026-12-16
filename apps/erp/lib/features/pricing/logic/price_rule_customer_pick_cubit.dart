import 'dart:async';

import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'price_rule_pick_state.dart';

/// Cubit tìm & chọn khách hàng cho giá riêng (T4-F4 Q8).
final class PriceRuleCustomerPickCubit
    extends Cubit<PriceRulePickState<PartnerListItemDto>> {
  PriceRuleCustomerPickCubit({
    required PartnerRepository repository,
    Duration debounce = const Duration(milliseconds: 300),
  }) : _repository = repository,
       _debounce = debounce,
       super(const PriceRulePickState<PartnerListItemDto>());

  final PartnerRepository _repository;
  final Duration _debounce;

  Timer? _timer;
  int _seq = 0;
  bool _hasLoadedOnce = false;

  Future<void> load() => _fetch(state.query);

  void search(String q) {
    final normalized = q.trim();
    if (_hasLoadedOnce && normalized == state.query && _timer == null) {
      return;
    }
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      _timer = null;
      unawaited(_fetch(normalized));
    });
  }

  Future<void> retry() => _fetch(state.query);

  Future<void> _fetch(String query) async {
    _hasLoadedOnce = true;
    final seq = ++_seq;
    emit(
      state.copyWith(
        status: PriceRulePickStatus.loading,
        query: query,
      ),
    );
    try {
      final result = await _repository.search(
        query: query.isEmpty ? null : query,
        role: PartnerRoleType.customer,
        requireAnyRole: true,
        status: PartnerStatus.active,
        limit: 30,
      );
      if (isClosed || seq != _seq) return;
      emit(
        state.copyWith(
          status: PriceRulePickStatus.loaded,
          items: result.items,
          query: query,
        ),
      );
    } catch (_) {
      if (isClosed || seq != _seq) return;
      emit(
        state.copyWith(
          status: PriceRulePickStatus.failed,
          query: query,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
