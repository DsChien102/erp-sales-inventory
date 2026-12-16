import 'package:c45_design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../data/customer_price_rule_repository.dart';
import '../data/models.dart';
import '../data/pricing_errors.dart';
import 'price_rule_history_filter.dart';
import 'price_rule_history_state.dart';
import 'price_rule_history_view.dart';
import 'pricing_error_messages.dart';

const int kPriceRuleHistoryCap = 1000;
const int _kPageLimit = 100;

class PriceRuleHistoryCubit extends Cubit<PriceRuleHistoryState> {
  PriceRuleHistoryCubit({
    required this.ruleId,
    required this.repository,
    DateTime Function() now = DateTime.now,
  })  : _now = now,
        super(const PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loading,
        ));

  final String ruleId;
  final CustomerPriceRuleRepository repository;
  final DateTime Function() _now;

  List<CustomerPriceRuleActivityDto> get visible =>
      priceRuleHistoryApply(state.items, state.filter, now: _now());

  Map<PriceRuleHistoryQuick, int> get quickCounts =>
      priceRuleHistoryQuickCounts(state.items, state.filter, now: _now());

  Future<void> load() async {
    emit(
      PriceRuleHistoryState(
        status: PriceRuleHistoryStatus.loading,
        rule: state.rule,
        filter: state.filter,
      ),
    );

    try {
      final results = await Future.wait<Object?>([
        repository.getDetail(
          ruleId: ruleId,
          businessDate: VDateTime.currentBusinessDate(),
        ),
        _loadAllPages(),
      ]);
      if (isClosed) return;
      final detail = results[0] as CustomerPriceRuleDetailDto;
      final (:items, :truncated) =
          results[1] as ({List<CustomerPriceRuleActivityDto> items, bool truncated});

      emit(
        PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.loaded,
          rule: detail,
          items: List.unmodifiable(items),
          truncated: truncated,
          filter: state.filter,
        ),
      );
    } on AppException catch (e) {
      if (isClosed) return;
      if (e.code == PricingErrorCodes.noPermission) {
        emit(
          PriceRuleHistoryState(
            status: PriceRuleHistoryStatus.noPermission,
            rule: state.rule,
            filter: state.filter,
          ),
        );
        return;
      }
      emit(
        PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.error,
          rule: state.rule,
          filter: state.filter,
          message: pricingErrorMessage(
            e,
            fallback: 'Không thể tải lịch sử. Vui lòng thử lại.',
            overrides: const {
              PricingErrorCodes.notFound: 'Không tìm thấy giá riêng này.',
            },
          ),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        PriceRuleHistoryState(
          status: PriceRuleHistoryStatus.error,
          rule: state.rule,
          filter: state.filter,
          message: 'Đã xảy ra lỗi không xác định',
        ),
      );
    }
  }

  Future<({List<CustomerPriceRuleActivityDto> items, bool truncated})>
  _loadAllPages() async {
    final all = <CustomerPriceRuleActivityDto>[];
    String? cursor;
    var truncated = false;

    while (all.length < kPriceRuleHistoryCap) {
      final page = await repository.getHistory(
        ruleId: ruleId,
        cursor: cursor,
        limit: _kPageLimit,
      );
      if (isClosed) break;

      if (page.items.isEmpty) {
        break;
      }

      final remaining = kPriceRuleHistoryCap - all.length;
      if (page.items.length >= remaining) {
        all.addAll(page.items.take(remaining));
        truncated = page.nextCursor != null || page.items.length > remaining;
        break;
      }

      all.addAll(page.items);
      final next = page.nextCursor;
      if (next == null || next == cursor) {
        break;
      }
      cursor = next;
    }

    return (items: all, truncated: truncated);
  }

  Future<void> retry() => load();

  void setQuick(PriceRuleHistoryQuick quick) {
    emit(state.copyWith(filter: state.filter.copyWith(quick: quick)));
  }

  void applyAdvanced({
    required PriceRuleHistoryType type,
    required PriceRuleHistoryTime time,
  }) {
    emit(state.copyWith(filter: state.filter.copyWith(type: type, time: time)));
  }

  void clearType() {
    emit(
      state.copyWith(
        filter: state.filter.copyWith(type: PriceRuleHistoryType.all),
      ),
    );
  }

  void clearTime() {
    emit(
      state.copyWith(
        filter: state.filter.copyWith(time: PriceRuleHistoryTime.all),
      ),
    );
  }

  void clearAdvanced() {
    emit(
      state.copyWith(
        filter: state.filter.copyWith(
          type: PriceRuleHistoryType.all,
          time: PriceRuleHistoryTime.all,
        ),
      ),
    );
  }

  void setQuery(String query) {
    emit(state.copyWith(filter: state.filter.copyWith(query: query)));
  }

  void toggleOrder() {
    emit(
      state.copyWith(
        filter: state.filter.copyWith(newestFirst: !state.filter.newestFirst),
      ),
    );
  }

  void resetAll() {
    emit(
      state.copyWith(
        filter: state.filter.copyWith(
          quick: PriceRuleHistoryQuick.all,
          type: PriceRuleHistoryType.all,
          time: PriceRuleHistoryTime.all,
          query: '',
        ),
      ),
    );
  }
}
