import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:erp/features/einvoice/data/einvoice_configuration_repository.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/configuration_query_failure.dart';
import 'package:erp/features/einvoice/logic/einvoice_configuration_overview_state.dart';

final class EInvoiceConfigurationOverviewCubit extends Cubit<EInvoiceConfigurationOverviewState> {
  EInvoiceConfigurationOverviewCubit({
    required EInvoiceConfigurationRepository repository,
  })  : _repository = repository,
        super(const EInvoiceConfigurationOverviewInitial());

  final EInvoiceConfigurationRepository _repository;

  Future<void> load() async {
    emit(const EInvoiceConfigurationOverviewLoading());
    try {
      final loaded = await _fetch();
      if (isClosed) return;
      emit(loaded);
    } catch (error) {
      if (isClosed) return;
      emit(EInvoiceConfigurationOverviewError(mapConfigurationQueryFailure(error)));
    }
  }

  /// Tải lại mà không phát `Loading` khi đang `Loaded` (cột trái / HD-01 không nháy).
  /// Lỗi khi refresh sẽ giữ `Loaded` cũ.
  Future<void> refresh() async {
    if (state is! EInvoiceConfigurationOverviewLoaded) {
      await load();
      return;
    }
    try {
      final loaded = await _fetch();
      if (isClosed) return;
      emit(loaded);
    } catch (_) {
      // Giữ trạng thái Loaded cũ khi refresh lỗi.
    }
  }

  Future<EInvoiceConfigurationOverviewLoaded> _fetch() async {
    final readiness = await _repository.getConfigurationReadiness();
    final screen = await _repository.getConnectionScreen();
    final profile = await _repository.getIssuanceProfile();
    final templates =
        screen.connection.status == ProviderConnectionStatus.connected
            ? await _repository.listTemplates()
            : const <ProviderTemplateDto>[];
    final policy = await _repository.getAutomationPolicy();

    return EInvoiceConfigurationOverviewLoaded(
      readiness: readiness,
      connection: screen.connection,
      profile: profile,
      templates: templates,
      policy: policy,
    );
  }
}
