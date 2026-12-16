import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/logic/costing/cost_overview_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class CostOverviewCubit extends Cubit<CostOverviewState> {
  CostOverviewCubit(
    this._repo, {
    SupplierProgramRepository? programs,
  })  : _programsRepo = programs,
        super(const CostOverviewState());

  final CostingRepository _repo;
  final SupplierProgramRepository? _programsRepo;
  static const _uuid = Uuid();

  Future<void> load() async {
    emit(
      state.copyWith(
        status: CostOverviewStatus.loading,
        programsStatus: _programsRepo != null ? CostProgramsStatus.loading : null,
        clearMessage: true,
      ),
    );
    final programsFuture = _fetchPrograms();
    try {
      final data = await _repo.overview();
      final programsResult = await programsFuture;
      if (isClosed) return;
      emit(
        state.copyWith(
          status: CostOverviewStatus.ready,
          data: data,
          programs: programsResult.rows,
          programsStatus: programsResult.status,
        ),
      );
    } catch (e) {
      await programsFuture;
      if (isClosed) return;
      final appEx = AppException.from(e);
      if (appEx.code == InventoryErrorCode.permissionDenied) {
        emit(state.copyWith(status: CostOverviewStatus.denied));
        return;
      }
      emit(
        state.copyWith(
          status: CostOverviewStatus.error,
          message: inventoryErrorMessage(
            appEx,
            fallback: 'Không tải được dữ liệu giá vốn.',
          ),
        ),
      );
    }
  }

  Future<void> reloadPrograms() async {
    if (_programsRepo == null) return;
    emit(state.copyWith(programsStatus: CostProgramsStatus.loading));
    final result = await _fetchPrograms();
    if (isClosed) return;
    emit(
      state.copyWith(
        programs: result.rows,
        programsStatus: result.status,
      ),
    );
  }

  Future<({List<ProgramRow> rows, CostProgramsStatus status})>
      _fetchPrograms() async {
    final repo = _programsRepo;
    if (repo == null) {
      return (rows: const <ProgramRow>[], status: CostProgramsStatus.ready);
    }
    try {
      final rows = await repo.list();
      return (rows: rows, status: CostProgramsStatus.ready);
    } catch (_) {
      return (rows: const <ProgramRow>[], status: CostProgramsStatus.error);
    }
  }

  void selectFilter(CostRunFilter filter) {
    emit(state.copyWith(filter: filter));
  }

  Future<bool> changeMethod(CostMethod method) async {
    if (state.savingMethod) return false;
    emit(state.copyWith(savingMethod: true, clearMessage: true));
    try {
      await _repo.setPolicy(idempotencyKey: _uuid.v4(), method: method);
      if (isClosed) return false;
      final fresh = await _repo.overview();
      if (isClosed) return true;
      emit(
        state.copyWith(
          status: CostOverviewStatus.ready,
          data: fresh,
          savingMethod: false,
        ),
      );
      return true;
    } catch (e) {
      if (isClosed) return false;
      final appEx = AppException.from(e);
      if (appEx.code == InventoryErrorCode.permissionDenied) {
        emit(
          state.copyWith(
            status: CostOverviewStatus.denied,
            savingMethod: false,
          ),
        );
        return false;
      }
      final msg = inventoryErrorMessage(
        appEx,
        fallback: 'Không đổi được phương pháp giá vốn.',
      );
      emit(state.copyWith(savingMethod: false, message: msg));
      if (appEx.code == InventoryErrorCode.costPolicyLocked) {
        try {
          final fresh = await _repo.overview();
          if (!isClosed) {
            emit(
              state.copyWith(
                status: CostOverviewStatus.ready,
                data: fresh,
              ),
            );
          }
        } catch (_) {}
      }
      return false;
    }
  }
}
