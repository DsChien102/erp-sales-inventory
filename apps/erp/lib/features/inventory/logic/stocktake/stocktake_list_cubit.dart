import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/bloc/safe_emit.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_list_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StocktakeListCubit extends Cubit<StocktakeListState> with SafeEmit<StocktakeListState> {
  StocktakeListCubit({required StocktakeRepository repository})
    : _repository = repository,
      super(const StocktakeListState());

  final StocktakeRepository _repository;

  Future<void> load() async {
    if (state.all.isEmpty) {
      emit(state.copyWith(status: StocktakeListStatus.loading, clearError: true));
    }
    try {
      final rows = await _repository.list();
      _emitFiltered(
        status: StocktakeListStatus.ready,
        all: rows,
        query: state.query,
      );
    } catch (e) {
      final appError = AppException.from(e);
      emit(
        state.copyWith(
          status: StocktakeListStatus.loadError,
          errorIsNetwork: appError.code == AppErrorCode.network,
          errorMessage: inventoryErrorMessage(
            appError,
            fallback: appError.userMessage(),
          ),
        ),
      );
    }
  }

  void setQuery(String query) {
    _emitFiltered(
      status: state.status,
      all: state.all,
      query: query,
    );
  }

  void clearQuery() {
    _emitFiltered(
      status: state.status,
      all: state.all,
      query: '',
    );
  }

  void _emitFiltered({
    required StocktakeListStatus status,
    required List<StocktakeListRow> all,
    required String query,
  }) {
    final normalized = VTextNormalizer.normalizeForSearch(query.trim());
    final visible = all.where((row) {
      if (normalized.isEmpty) return true;
      final hay = VTextNormalizer.normalizeForSearch(
        '${row.code} ${row.scopeLabel} ${row.counterName}',
      );
      return hay.contains(normalized);
    }).toList(growable: false);

    emit(
      state.copyWith(
        status: status,
        all: all,
        visible: visible,
        query: query,
        clearError: true,
      ),
    );
  }
}
