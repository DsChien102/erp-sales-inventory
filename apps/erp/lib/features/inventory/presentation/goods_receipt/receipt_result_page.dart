import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_detail_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_detail_state.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_pdf.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_pdf_runner.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_result_dialog.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_result_narrow.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReceiptResultPage extends StatefulWidget {
  const ReceiptResultPage({
    super.key,
    required this.result,
  });

  final RecordReceiptResult result;

  @override
  State<ReceiptResultPage> createState() => _ReceiptResultPageState();
}

class _ReceiptResultPageState extends State<ReceiptResultPage> {
  late final ReceiptDetailCubit _cubit;
  bool _toastShown = false;
  InventoryTopToastHandle? _toastHandle;

  GoodsReceiptRepository _resolveRepo(BuildContext context) {
    try {
      return context.read<GoodsReceiptRepository>();
    } catch (_) {
      return getIt<GoodsReceiptRepository>();
    }
  }

  @override
  void initState() {
    super.initState();
    _cubit = ReceiptDetailCubit(repository: _resolveRepo(context))
      ..load(widget.result.receiptId);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isDialog = InventorySubrouteScope.maybeOf(context)?.isDialog == true;
    if (isDialog && !_toastShown) {
      _toastShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _toastHandle = showInventoryTopToast(
          context,
          message:
              'Đã ghi nhận phiếu ${widget.result.receiptNo} · tồn kho đã tăng',
        );
      });
    }
  }

  @override
  void dispose() {
    _toastHandle?.dismiss();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = InventorySubrouteScope.maybeOf(context)?.isDialog == true;

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<ReceiptDetailCubit, ReceiptDetailState>(
        builder: (context, detailState) {
          if (isDialog) {
            return ReceiptResultDialog(
              result: widget.result,
              detailState: detailState,
              onRetry: () => _cubit.retry(),
              onClose: () => Navigator.of(context).maybePop(),
              onPrint: detailState.receipt != null
                  ? () async {
                      final detail = detailState.receipt!;
                      final bytes = await buildReceiptPdf(detail);
                      if (!context.mounted) return;
                      await ReceiptPdfRunner.print(
                        context: context,
                        bytes: bytes,
                        name: detail.header.receiptNo,
                      );
                    }
                  : null,
            );
          }
          return ReceiptResultNarrow(result: widget.result);
        },
      ),
    );
  }
}
