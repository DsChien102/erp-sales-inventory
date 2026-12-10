import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_price_repository.dart';
import 'package:erp/features/catalog/logic/product_price_bands_cubit.dart';
import 'package:erp/features/catalog/logic/product_price_bands_state.dart';
import 'package:flutter_test/flutter_test.dart';

final class _MockProductPriceRepository extends Fake implements ProductPriceRepository {
  _MockProductPriceRepository({required this.onListUnitPriceBands});

  final Future<ProductUnitPriceBandsDto> Function(String productId) onListUnitPriceBands;

  @override
  Future<ProductUnitPriceBandsDto> listUnitPriceBands(String productId) {
    return onListUnitPriceBands(productId);
  }
}

void main() {
  group('ProductPriceBandsCubit (H14)', () {
    test('1. missing base unit emits ProductPriceBandsMissingBaseUnit', () async {
      final repo = _MockProductPriceRepository(
        onListUnitPriceBands: (productId) async {
          throw const AppException(CatalogErrorCodes.missingBaseUnit);
        },
      );

      final cubit = ProductPriceBandsCubit(
        productPriceRepository: repo,
        productId: 'prod-1',
      );

      await cubit.loadPriceBands();

      expect(cubit.state, isA<ProductPriceBandsMissingBaseUnit>());
    });

    test('2. other error emits ProductPriceBandsFailure with catalog message', () async {
      final repo = _MockProductPriceRepository(
        onListUnitPriceBands: (productId) async {
          throw const AppException(
            AppErrorCode.noPermission,
            serverMessage: 'Permission denied',
          );
        },
      );

      final cubit = ProductPriceBandsCubit(
        productPriceRepository: repo,
        productId: 'prod-1',
      );

      await cubit.loadPriceBands();

      expect(cubit.state, isA<ProductPriceBandsFailure>());
      final failure = cubit.state as ProductPriceBandsFailure;
      expect(failure.error, 'Bạn không có quyền thực hiện thao tác này.');
      expect(failure.canRetry, isFalse); // review N2
    });

    test('3. network error keeps canRetry', () async {
      final cubit = ProductPriceBandsCubit(
        productPriceRepository: _MockProductPriceRepository(
          onListUnitPriceBands: (_) async => throw Exception('x'),
        ),
        productId: 'prod-1',
      );
      await cubit.loadPriceBands();
      expect((cubit.state as ProductPriceBandsFailure).canRetry, isTrue);
    });

    test('4. silent reload keeps Loaded until new data (review N1)', () async {
      var n = 0;
      final cubit = ProductPriceBandsCubit(
        productPriceRepository: _MockProductPriceRepository(
          onListUnitPriceBands: (_) async => ProductUnitPriceBandsDto(
            productId: 'prod-1',
            baseUnitName: 'hộp',
            basePrice: (++n).toDouble(),
            rows: const [],
          ),
        ),
        productId: 'prod-1',
      );
      await cubit.loadPriceBands();
      final states = <ProductPriceBandsState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.loadPriceBands(silent: true);
      await Future<void>.delayed(Duration.zero);
      expect(states, hasLength(1));
      expect(states.single, isA<ProductPriceBandsLoaded>());
      await cubit.loadPriceBands(); // không silent → vẫn qua Loading
      await Future<void>.delayed(Duration.zero);
      expect(states[1], isA<ProductPriceBandsLoading>());
      await sub.cancel();
    });
  });
}
