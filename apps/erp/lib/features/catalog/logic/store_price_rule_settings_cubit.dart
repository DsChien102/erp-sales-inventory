import 'package:erp/core/errors/app_exception.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models.dart';
import '../data/product_price_repository.dart';
import 'catalog_error_messages.dart';
import 'store_price_rule_settings_state.dart';

class StorePriceRuleSettingsCubit extends Cubit<StorePriceRuleSettingsState> {
  StorePriceRuleSettingsCubit({
    required ProductPriceRepository productPriceRepository,
  }) : _productPriceRepository = productPriceRepository,
       super(const StorePriceRuleSettingsState());

  final ProductPriceRepository _productPriceRepository;

  Future<void> loadRule() async {
    emit(
      state.copyWith(
        status: StoreRuleLoadStatus.loading,
        clearLoadError: true,
      ),
    );
    try {
      final rule = await _productPriceRepository.getStorePriceRule();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: StoreRuleLoadStatus.loaded,
          rule: rule,
          clearRule: rule == null,
          clearLoadError: true,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: StoreRuleLoadStatus.failure,
          loadError: catalogErrorMessage(e),
          loadErrorRetryable: !(e is AppException && e.isNoPermission),
        ),
      );
    }
  }

  Future<String?> saveRule({
    required double listMarkupRatio,
    required double floorMarkupRatio,
  }) async {
    final previousRule = state.rule;
    emit(state.copyWith(isSaving: true));
    try {
      final rule = await _productPriceRepository.setStorePriceRule(
        name: previousRule?.name ?? 'Khung giá cửa hàng',
        listMarkupRatio: listMarkupRatio,
        floorMarkupRatio: floorMarkupRatio,
        status: previousRule?.status ?? StorePriceRuleStatus.active,
      );
      if (isClosed) return null;
      emit(
        state.copyWith(
          status: StoreRuleLoadStatus.loaded,
          rule: rule,
          isSaving: false,
          clearLoadError: true,
        ),
      );
      return null;
    } catch (e) {
      if (isClosed) return catalogErrorMessage(e);
      emit(state.copyWith(isSaving: false));
      return catalogErrorMessage(e);
    }
  }
}
