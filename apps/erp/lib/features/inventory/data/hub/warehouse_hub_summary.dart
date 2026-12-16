import 'package:equatable/equatable.dart';

class WarehouseAttention extends Equatable {
  const WarehouseAttention({
    required this.count,
    required this.text,
  });

  final int count;
  final String text;

  @override
  List<Object?> get props => [count, text];
}

class WarehouseHubSummary extends Equatable {
  const WarehouseHubSummary({
    required this.activated,
    this.problems,
    this.openStocktakes = 0,
    this.programsReached = 0,
    this.costPeriodToClose,
    this.costRunsPending = 0,
    this.costRunsTodo = 0,
    this.warehouseName = '',
    this.productCount,
    this.asOf,
  });

  final bool activated;
  final WarehouseAttention? problems;
  final int openStocktakes;
  final int programsReached;
  final DateTime? costPeriodToClose;
  final int costRunsPending;
  final int costRunsTodo;
  final String warehouseName;
  final int? productCount;
  final DateTime? asOf;

  @override
  List<Object?> get props => [
        activated,
        problems,
        openStocktakes,
        programsReached,
        costPeriodToClose,
        costRunsPending,
        costRunsTodo,
        warehouseName,
        productCount,
        asOf,
      ];
}
