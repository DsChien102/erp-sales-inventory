import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/app_exception.dart';
import '../../data/hub/warehouse_hub_repository.dart';
import 'warehouse_hub_state.dart';

class WarehouseHubCubit extends Cubit<WarehouseHubState> {
  WarehouseHubCubit({
    required WarehouseHubRepository repository,
  })  : _repository = repository,
        super(
          repository.lastSummary != null
              ? WarehouseHubLoaded(summary: repository.lastSummary!)
              : const WarehouseHubLoading(),
        );

  final WarehouseHubRepository _repository;

  Future<void> load() async {
    emit(const WarehouseHubLoading());
    await _fetch(keepOnError: false);
  }

  Future<void> refresh() async {
    final hasLoaded = state is WarehouseHubLoaded;
    await _fetch(keepOnError: hasLoaded);
  }

  Future<void> _fetch({required bool keepOnError}) async {
    try {
      final summary = await _repository.getSummary();
      if (isClosed) return;
      emit(WarehouseHubLoaded(summary: summary));
    } on AppException catch (e) {
      if (isClosed) return;
      if (!keepOnError) {
        emit(WarehouseHubError(e.userMessage()));
      }
    } catch (_) {
      if (isClosed) return;
      if (!keepOnError) {
        emit(const WarehouseHubError('Không tải được dữ liệu. Thử lại.'));
      }
    }
  }
}
