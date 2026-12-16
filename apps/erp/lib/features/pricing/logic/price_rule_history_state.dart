import 'package:equatable/equatable.dart';

import '../data/models.dart';
import 'price_rule_history_filter.dart';

enum PriceRuleHistoryStatus { loading, loaded, noPermission, error }

final class PriceRuleHistoryState extends Equatable {
  const PriceRuleHistoryState({
    required this.status,
    this.rule,
    this.items = const [],
    this.truncated = false,
    this.filter = const PriceRuleHistoryFilter(),
    this.message,
  });

  final PriceRuleHistoryStatus status;
  final CustomerPriceRuleDetailDto? rule;
  final List<CustomerPriceRuleActivityDto> items;
  final bool truncated;
  final PriceRuleHistoryFilter filter;
  final String? message;

  PriceRuleHistoryState copyWith({
    PriceRuleHistoryStatus? status,
    CustomerPriceRuleDetailDto? rule,
    List<CustomerPriceRuleActivityDto>? items,
    bool? truncated,
    PriceRuleHistoryFilter? filter,
    String? message,
    bool clearMessage = false,
  }) {
    return PriceRuleHistoryState(
      status: status ?? this.status,
      rule: rule ?? this.rule,
      items: items ?? this.items,
      truncated: truncated ?? this.truncated,
      filter: filter ?? this.filter,
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [status, rule, items, truncated, filter, message];
}
