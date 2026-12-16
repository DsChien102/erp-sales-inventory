import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_detail_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_detail_state.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_detail_dialog.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_detail_narrow.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_pdf.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_pdf_runner.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReceiptDetailPage extends StatelessWidget {
  const ReceiptDetailPage({
    super.key,
    required this.receiptId,
    this.initialNo,
  });

  final String receiptId;
  final String? initialNo;

  GoodsReceiptRepository _resolveRepo(BuildContext context) {
    try {
      return context.read<GoodsReceiptRepository>();
    } catch (_) {
      return getIt<GoodsReceiptRepository>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(receiptId),
      create: (c) => ReceiptDetailCubit(
        repository: _resolveRepo(c),
      )..load(receiptId),
      child: _ReceiptDetailView(initialNo: initialNo),
    );
  }
}

class _ReceiptDetailView extends StatelessWidget {
  const _ReceiptDetailView({this.initialNo});

  final String? initialNo;

  @override
  Widget build(BuildContext context) {
    final isDialog = InventorySubrouteScope.maybeOf(context)?.isDialog == true;

    return BlocBuilder<ReceiptDetailCubit, ReceiptDetailState>(
      builder: (context, state) {
        Future<void> handlePrint() async {
          final detail = state.receipt;
          if (detail == null) return;
          final bytes = await buildReceiptPdf(detail);
          if (!context.mounted) return;
          await ReceiptPdfRunner.print(
            context: context,
            bytes: bytes,
            name: detail.header.receiptNo,
          );
        }

        Future<void> handleShare() async {
          final detail = state.receipt;
          if (detail == null) return;
          final bytes = await buildReceiptPdf(detail);
          if (!context.mounted) return;
          await ReceiptPdfRunner.share(
            context: context,
            bytes: bytes,
            filename: '${detail.header.receiptNo}.pdf',
          );
        }

        if (isDialog) {
          return ReceiptDetailDialog(
            state: state,
            initialNo: initialNo,
            onRetry: () => context.read<ReceiptDetailCubit>().retry(),
            onClose: () => Navigator.of(context).maybePop(),
            onPrint: state.receipt != null ? handlePrint : null,
          );
        }
        return ReceiptDetailNarrow(
          state: state,
          initialNo: initialNo,
          onRetry: () => context.read<ReceiptDetailCubit>().retry(),
          onPrint: state.receipt != null ? handlePrint : null,
          onShare: state.receipt != null ? handleShare : null,
        );
      },
    );
  }
}
