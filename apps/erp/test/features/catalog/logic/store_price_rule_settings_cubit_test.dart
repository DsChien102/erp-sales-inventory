import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_price_repository.dart';
import 'package:erp/features/catalog/logic/store_price_rule_settings_cubit.dart';
import 'package:erp/features/catalog/logic/store_price_rule_settings_state.dart';
import 'package:flutter_test/flutter_test.dart';

final class _MockProductPriceRepository extends Fake implements ProductPriceRepository {
  _MockProductPriceRepository({
    this.onGetStorePriceRule,
    this.onSetStorePriceRule,
  });

  final Future<StorePriceRuleDto?> Function()? onGetStorePriceRule;
  final Future<StorePriceRuleDto> Function({
    required String name,
    required double listMarkupRatio,
    required double floorMarkupRatio,
    StorePriceRuleStatus status,
  })? onSetStorePriceRule;

  @override
  Future<StorePriceRuleDto?> getStorePriceRule() async {
    if (onGetStorePriceRule != null) {
      return onGetStorePriceRule!();
    }
    return const StorePriceRuleDto(
      id: 'rule-1',
      tenantId: 'tenant-1',
      name: 'Khung giá cửa hàng',
      calculationType: StorePriceCalculationType.markup,
      listMarkupRatio: 0.3,
      floorMarkupRatio: 0.15,
      status: StorePriceRuleStatus.active,
    );
  }

  @override
  Future<StorePriceRuleDto> setStorePriceRule({
    required String name,
    required double listMarkupRatio,
    required double floorMarkupRatio,
    StorePriceRuleStatus status = StorePriceRuleStatus.active,
  }) async {
    if (onSetStorePriceRule != null) {
      return onSetStorePriceRule!(
        name: name,
        listMarkupRatio: listMarkupRatio,
        floorMarkupRatio: floorMarkupRatio,
        status: status,
      );
    }
    throw UnimplementedError();
  }
}

void main() {
  group('StorePriceRuleSettingsCubit', () {
    test('1. saveRule trả câu lỗi khi floor > list, giữ rule và status loaded (Q23)', () async {
      final repo = _MockProductPriceRepository(
        onSetStorePriceRule: ({
          required name,
          required listMarkupRatio,
          required floorMarkupRatio,
          status = StorePriceRuleStatus.active,
        }) async {
          throw const AppException(CatalogErrorCodes.floorGreaterThanList);
        },
      );

      final cubit = StorePriceRuleSettingsCubit(productPriceRepository: repo);
      await cubit.loadRule();
      final existingRule = cubit.state.rule;

      final error = await cubit.saveRule(
        listMarkupRatio: 0.1,
        floorMarkupRatio: 0.2,
      );

      expect(error, 'Giá sàn không được lớn hơn giá niêm yết.');
      expect(cubit.state.status, StoreRuleLoadStatus.loaded);
      expect(cubit.state.rule, existingRule);
      expect(cubit.state.isSaving, isFalse);
    });

    test('2. saveRule thành công cập nhật rule và trả null', () async {
      const updatedRule = StorePriceRuleDto(
        tenantId: 'tenant-1',
        id: 'rule-1',
        name: 'Khung giá cửa hàng',
        calculationType: StorePriceCalculationType.markup,
        listMarkupRatio: 0.35,
        floorMarkupRatio: 0.20,
        status: StorePriceRuleStatus.active,
      );

      final repo = _MockProductPriceRepository(
        onSetStorePriceRule: ({
          required name,
          required listMarkupRatio,
          required floorMarkupRatio,
          status = StorePriceRuleStatus.active,
        }) async {
          return updatedRule;
        },
      );

      final cubit = StorePriceRuleSettingsCubit(productPriceRepository: repo);

      final error = await cubit.saveRule(
        listMarkupRatio: 0.35,
        floorMarkupRatio: 0.20,
      );

      expect(error, isNull);
      expect(cubit.state.status, StoreRuleLoadStatus.loaded);
      expect(cubit.state.rule, updatedRule);
    });

    test('3. loadRule lỗi lần đầu → failure, rule null (Q23)', () async {
      final repo = _MockProductPriceRepository(
        onGetStorePriceRule: () async {
          throw const AppException(AppErrorCode.network);
        },
      );

      final cubit = StorePriceRuleSettingsCubit(productPriceRepository: repo);
      await cubit.loadRule();

      expect(cubit.state.status, StoreRuleLoadStatus.failure);
      expect(cubit.state.rule, isNull);
      expect(cubit.state.loadError, isNotNull);
      expect(cubit.state.loadErrorRetryable, isTrue);
    });
  });
}
