import 'package:erp/core/bloc/safe_emit.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StocktakeResultCubit extends Cubit<StocktakeResultState> with SafeEmit<StocktakeResultState> {
  StocktakeResultCubit({
    required StocktakeRepository repository,
    required this.sessionId,
  }) : _repository = repository,
       super(const StocktakeResultState());

  final StocktakeRepository _repository;
  final String sessionId;

  Future<void> load() async {
    emit(const StocktakeResultState(status: StocktakeResultLoadStatus.loading));
    try {
      final session = await _repository.get(sessionId);
      emit(
        StocktakeResultState(
          status: StocktakeResultLoadStatus.ready,
          session: session,
        ),
      );
    } catch (e) {
      final appError = AppException.from(e);
      emit(
        StocktakeResultState(
          status: StocktakeResultLoadStatus.error,
          errorMessage: inventoryErrorMessage(
            appError,
            fallback: appError.userMessage(),
          ),
          errorIsNetwork: appError.code == AppErrorCode.network,
        ),
      );
    }
  }
}
