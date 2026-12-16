import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_header_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_lines_narrow.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_lines_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Bước 2 lập phiếu nhận: rẽ khổ web ≥ 1024 / iPhone < 1024 (Q8–Q10, Q14, Q16).
class ReceiptLinesPage extends StatefulWidget {
  const ReceiptLinesPage({
    super.key,
    required this.onEditLine,
    required this.onContinue,
  });

  final ValueChanged<String> onEditLine;
  final VoidCallback onContinue;

  @override
  State<ReceiptLinesPage> createState() => _ReceiptLinesPageState();
}

class _ReceiptLinesPageState extends State<ReceiptLinesPage> {
  bool _redirectScheduled = false;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ReceiptDraftCubit>();
    final state = cubit.state;

    if (state.status == ReceiptDraftStatus.ready &&
        state.draft.supplier == null) {
      if (!_redirectScheduled) {
        _redirectScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.go('/warehouse/receipts/new');
        });
      }
      return const SizedBox.shrink();
    }

    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));
    if (!wide) {
      return ReceiptLinesNarrow(
        state: state,
        onBack: () => context.pop(),
        onEditLine: widget.onEditLine,
        onContinue: () async {
          await cubit.prepareReview();
          if (context.mounted) widget.onContinue();
        },
      );
    }

    return ReceiptLinesWide(
      state: state,
      onCrumb: () => leaveReceiptFlow(context, toTab: true),
      onBack: () => context.pop(),
      onContinue: () async {
        await cubit.prepareReview();
        if (context.mounted) widget.onContinue();
      },
    );
  }
}
