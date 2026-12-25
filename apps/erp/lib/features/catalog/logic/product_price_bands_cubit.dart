import 'package:erp/core/bloc/safe_emit.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/catalog_errors.dart';
import '../data/product_price_repository.dart';
import 'catalog_error_messages.dart';
import 'product_price_bands_state.dart';

class ProductPriceBandsCubit extends Cubit<ProductPriceBandsState> with SafeEmit<ProductPriceBandsState> {
  ProductPriceBandsCubit({
    required ProductPriceRepository productPriceRepository,
    required this.productId,
  }) : _productPriceRepository = productPriceRepository,
       super(ProductPriceBandsInitial());

  final ProductPriceRepository _productPriceRepository;
  final String productId;

  /// [silent]: đã có bảng thì giữ bảng cũ đến khi có kết quả mới (trở lại từ SP-13 — không co hộp
  /// về vòng quay rồi giãn lại, review N1). Lỗi vẫn thay bảng bằng câu lỗi.
  Future<void> loadPriceBands({bool silent = false}) async {
    if (!(silent && state is ProductPriceBandsLoaded)) emit(ProductPriceBandsLoading());
    try {
      final result = await _productPriceRepository.listUnitPriceBands(productId);
      emit(ProductPriceBandsLoaded(result));
    } on AppException catch (e) {
      if (e.code == CatalogErrorCodes.missingBaseUnit) {
        emit(ProductPriceBandsMissingBaseUnit());
        return;
      }
      // Không có quyền: thử lại vẫn lỗi y vậy → ẩn "Thử lại" (như SP-09 `unitsCanRetry`, review N2).
      emit(ProductPriceBandsFailure(catalogErrorMessage(e), canRetry: !e.isNoPermission));
    } catch (e) {
      emit(ProductPriceBandsFailure(catalogErrorMessage(e)));
    }
  }
}
