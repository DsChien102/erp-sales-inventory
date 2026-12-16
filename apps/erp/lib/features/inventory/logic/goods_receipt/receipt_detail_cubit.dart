import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_detail_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReceiptDetailCubit extends Cubit<ReceiptDetailState> {
  ReceiptDetailCubit({
    required GoodsReceiptRepository repository,
  })  : _repository = repository,
        super(const ReceiptDetailState());

  static final _uuidRegex = RegExp(
    r'^[0-9a-f]{8}-([0-9a-f]{4}-){3}[0-9a-f]{12}$',
    caseSensitive: false,
  );

  final GoodsReceiptRepository _repository;
  String? _lastId;

  Future<void> load(String receiptId) async {
    _lastId = receiptId;
    if (!_uuidRegex.hasMatch(receiptId)) {
      emit(state.copyWith(status: ReceiptDetailStatus.notFound));
      return;
    }
    emit(state.copyWith(status: ReceiptDetailStatus.loading));
    try {
      final detail = await _repository.get(receiptId);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ReceiptDetailStatus.ready,
          receipt: detail,
        ),
      );
    } on AppException catch (e) {
      if (isClosed) return;
      if (e.code == InventoryErrorCode.contextInvalid ||
          e.code == AppErrorCode.notFound ||
          e.code == 'RECEIPT_NOT_FOUND') {
        emit(state.copyWith(status: ReceiptDetailStatus.notFound));
      } else {
        emit(state.copyWith(status: ReceiptDetailStatus.loadError));
      }
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(status: ReceiptDetailStatus.loadError));
    }
  }

  Future<void> retry() async {
    final id = _lastId;
    if (id == null) return;
    await load(id);
  }
}
