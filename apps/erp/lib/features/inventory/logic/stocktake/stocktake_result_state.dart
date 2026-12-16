import 'package:equatable/equatable.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';

enum StocktakeResultLoadStatus { loading, error, ready }

class StocktakeResultState extends Equatable {
  const StocktakeResultState({
    this.status = StocktakeResultLoadStatus.loading,
    this.session,
    this.errorMessage,
    this.errorIsNetwork = false,
  });

  final StocktakeResultLoadStatus status;
  final StocktakeSession? session;
  final String? errorMessage;
  final bool errorIsNetwork;

  @override
  List<Object?> get props => [status, session, errorMessage, errorIsNetwork];
}
