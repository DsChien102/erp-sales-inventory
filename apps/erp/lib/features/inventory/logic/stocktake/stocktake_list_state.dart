import 'package:equatable/equatable.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';

enum StocktakeListStatus { loading, ready, loadError }

class StocktakeListState extends Equatable {
  const StocktakeListState({
    this.status = StocktakeListStatus.loading,
    this.all = const [],
    this.visible = const [],
    this.query = '',
    this.errorMessage,
    this.errorIsNetwork = false,
  });

  final StocktakeListStatus status;
  final List<StocktakeListRow> all;
  final List<StocktakeListRow> visible;
  final String query;
  final String? errorMessage;
  final bool errorIsNetwork;

  StocktakeListState copyWith({
    StocktakeListStatus? status,
    List<StocktakeListRow>? all,
    List<StocktakeListRow>? visible,
    String? query,
    String? errorMessage,
    bool? errorIsNetwork,
    bool clearError = false,
  }) {
    return StocktakeListState(
      status: status ?? this.status,
      all: all ?? this.all,
      visible: visible ?? this.visible,
      query: query ?? this.query,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorIsNetwork: clearError ? false : (errorIsNetwork ?? this.errorIsNetwork),
    );
  }

  @override
  List<Object?> get props => [
    status,
    all,
    visible,
    query,
    errorMessage,
    errorIsNetwork,
  ];
}
