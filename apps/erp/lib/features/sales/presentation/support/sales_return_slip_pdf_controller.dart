import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_detail_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../widgets/common/sales_toast.dart';
import 'sales_pdf_runner.dart';
import 'sales_slip_pdf_generator.dart';

enum SalesReturnSlipAction { print, share }

typedef ReturnSlipPdfGenerator = Future<Uint8List> Function(
  SalesReturnExchangeDetailState state,
);

typedef ReturnSlipPrintRunner = Future<void> Function({
  required BuildContext context,
  required Uint8List bytes,
  required String name,
});

typedef ReturnSlipShareRunner = Future<void> Function({
  required BuildContext context,
  required Uint8List bytes,
  required String filename,
});

/// Bộ điều khiển sinh / in / chia sẻ PDF phiếu đổi/trả (T5-F8 Q16).
///
/// - Nhớ future bytes theo `(returnExchangeId, version)` để dựng một lần.
/// - Lỗi thì quên future để lần sau thử lại được.
/// - Chống bấm hai lần qua [busy].
/// - Toast lỗi luôn thân thiện, không lộ exception thô.
class SalesReturnSlipPdfController extends ChangeNotifier {
  SalesReturnSlipPdfController({
    required SalesReturnExchangeDetailState state,
    ReturnSlipPdfGenerator? generate,
    @visibleForTesting ReturnSlipPrintRunner? printPdf,
    @visibleForTesting ReturnSlipShareRunner? sharePdf,
  }) : _state = state,
       _generate = generate ?? _defaultGenerate,
       _print = printPdf ?? SalesPdfRunner.print,
       _share = sharePdf ?? SalesPdfRunner.share;

  SalesReturnExchangeDetailState _state;
  final ReturnSlipPdfGenerator _generate;
  final ReturnSlipPrintRunner _print;
  final ReturnSlipShareRunner _share;

  String? _cacheKey;
  Future<Uint8List>? _cachedBytes;
  SalesReturnSlipAction? _busy;
  bool _disposed = false;

  SalesReturnExchangeDetailState get state => _state;
  SalesReturnSlipAction? get busy => _busy;

  String get fileName {
    final ref = _state.detail?.referenceNumber ?? '';
    return SalesSlipPdfGenerator.sanitizeFileName(ref);
  }

  void updateState(SalesReturnExchangeDetailState next) {
    final oldDetail = _state.detail;
    final newDetail = next.detail;
    final oldKey = oldDetail == null ? null : '${oldDetail.returnExchangeId}:${oldDetail.version}';
    final newKey = newDetail == null ? null : '${newDetail.returnExchangeId}:${newDetail.version}';
    _state = next;
    if (oldKey != newKey) {
      _cacheKey = null;
      _cachedBytes = null;
    }
  }

  Future<Uint8List> bytes() {
    final detail = _state.detail;
    if (detail == null) {
      return Future.error(StateError('Missing return exchange detail'));
    }
    final key = '${detail.returnExchangeId}:${detail.version}';
    if (_cacheKey == key && _cachedBytes != null) {
      return _cachedBytes!;
    }
    _cacheKey = key;
    final future = _generate(_state);
    _cachedBytes = future;
    future.then(
      (_) {},
      onError: (Object _) {
        if (_cacheKey == key && identical(_cachedBytes, future)) {
          _cacheKey = null;
          _cachedBytes = null;
        }
      },
    );
    return future;
  }

  void resetCache() {
    _cacheKey = null;
    _cachedBytes = null;
    _safeNotify();
  }

  Future<bool> run(BuildContext context, SalesReturnSlipAction action) async {
    if (_busy != null) return false;
    final detail = _state.detail;
    if (detail == null) {
      showSalesToast(
        context,
        title: 'Chưa có dữ liệu phiếu',
        message: 'Không thể in/chia sẻ khi thiếu chi tiết.',
        type: VToastType.warning,
      );
      return false;
    }

    _busy = action;
    _safeNotify();
    try {
      final pdfBytes = await bytes();
      if (!context.mounted) return false;
      final name = fileName;
      if (action == SalesReturnSlipAction.print) {
        await _print(context: context, bytes: pdfBytes, name: name);
      } else {
        await _share(context: context, bytes: pdfBytes, filename: name);
      }
      return true;
    } catch (_) {
      if (context.mounted) {
        showSalesToast(
          context,
          title: 'Xuất PDF thất bại',
          message: 'Không tạo được file PDF. Vui lòng thử lại.',
          type: VToastType.danger,
        );
      }
      return false;
    } finally {
      _busy = null;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  static Future<Uint8List> _defaultGenerate(SalesReturnExchangeDetailState state) {
    final detail = state.detail!;
    return SalesSlipPdfGenerator.generateReturnExchange(
      detail: detail,
      orderNumber: state.orderNumber,
      customerDisplayName: state.customerLabel,
      storeName: state.storeDisplayName.isNotEmpty ? state.storeDisplayName : null,
      storeCode: state.storeCode.isNotEmpty ? state.storeCode : null,
      customerPhoneNumber: state.customerPhone.isNotEmpty ? state.customerPhone : null,
    );
  }
}
