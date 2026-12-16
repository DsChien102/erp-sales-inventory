import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_view.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_pdf_runner.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_top_toast.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_pdf.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_result_dialog.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_result_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// SCR-047: Kết quả kiểm kê — web mở hộp 960 trên tab Kiểm kê, iPhone mở trang biên lai (Q1, Q12, Q16).
class StocktakeResultPage extends StatefulWidget {
  const StocktakeResultPage({
    super.key,
    required this.sessionId,
    this.finished = false,
    required this.onBackToList,
    required this.onViewStock,
  });

  final String sessionId;
  final bool finished;
  final VoidCallback onBackToList;
  final VoidCallback onViewStock;

  @override
  State<StocktakeResultPage> createState() => _StocktakeResultPageState();
}

class _StocktakeResultPageState extends State<StocktakeResultPage> {
  late final StocktakeResultCubit _cubit;
  bool _toastShown = false;
  InventoryTopToastHandle? _toastHandle;

  StocktakeRepository _resolveRepo(BuildContext context) {
    try {
      return context.read<StocktakeRepository>();
    } catch (_) {
      return getIt<StocktakeRepository>();
    }
  }

  @override
  void initState() {
    super.initState();
    _cubit = StocktakeResultCubit(
      repository: _resolveRepo(context),
      sessionId: widget.sessionId,
    )..load();
  }

  @override
  void dispose() {
    _toastHandle?.dismiss();
    _cubit.close();
    super.dispose();
  }

  void _maybeShowToast(StocktakeResultState state, bool isDialog) {
    if (!widget.finished || !isDialog || _toastShown) return;
    final session = state.session;
    if (state.status != StocktakeResultLoadStatus.ready || session == null) {
      return;
    }
    _toastShown = true;
    final toast = stocktakeResultToast(session);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _toastHandle = showInventoryTopToast(
        context,
        message: toast.text,
        type: toast.type,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = InventorySubrouteScope.maybeOf(context)?.isDialog == true;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<StocktakeResultCubit, StocktakeResultState>(
        listener: (ctx, state) => _maybeShowToast(state, isDialog),
        builder: (context, state) {
          _maybeShowToast(state, isDialog);
          if (isDialog) {
            return StocktakeResultDialog(
              state: state,
              onRetry: _cubit.load,
              onClose: widget.onBackToList,
              onViewStock: widget.onViewStock,
              onPrint: state.session != null
                  ? () async {
                      final session = state.session!;
                      final bytes = await buildStocktakePdf(session);
                      if (!context.mounted) return;
                      await ReceiptPdfRunner.print(
                        context: context,
                        bytes: bytes,
                        name: session.code,
                      );
                    }
                  : null,
            );
          }
          return StocktakeResultNarrow(
            state: state,
            onRetry: _cubit.load,
            onBackToList: widget.onBackToList,
            onViewStock: widget.onViewStock,
          );
        },
      ),
    );
  }
}
