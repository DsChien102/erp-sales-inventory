import 'package:equatable/equatable.dart';

enum PriceRulePickStatus { loading, loaded, failed }

/// Trạng thái chung cho cubit chọn khách / sản phẩm / đơn vị (T4-F4 Q7).
final class PriceRulePickState<T> extends Equatable {
  const PriceRulePickState({
    this.status = PriceRulePickStatus.loading,
    this.items = const [],
    this.query = '',
  });

  final PriceRulePickStatus status;
  final List<T> items;
  final String query;

  PriceRulePickState<T> copyWith({
    PriceRulePickStatus? status,
    List<T>? items,
    String? query,
  }) => PriceRulePickState<T>(
    status: status ?? this.status,
    items: items ?? this.items,
    query: query ?? this.query,
  );

  @override
  List<Object?> get props => [status, items, query];
}
