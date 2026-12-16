import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_line_editor_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Bước 2a chi tiết dòng hàng: iPhone < 1024 → trang sửa; web ≥ 1024 → chọn dòng + về bước 2 (Q14, Q16).
class ReceiptLineEditorPage extends StatefulWidget {
  const ReceiptLineEditorPage({
    super.key,
    required this.lineKey,
    required this.onDone,
  });

  final String lineKey;
  final VoidCallback onDone;

  @override
  State<ReceiptLineEditorPage> createState() => _ReceiptLineEditorPageState();
}

class _ReceiptLineEditorPageState extends State<ReceiptLineEditorPage> {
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
    if (wide) {
      if (!_redirectScheduled) {
        _redirectScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          cubit.selectLine(widget.lineKey);
          context.go('/warehouse/receipts/new/lines');
        });
      }
      return const SizedBox.shrink();
    }

    final line =
        state.draft.lines.where((l) => l.key == widget.lineKey).firstOrNull;
    if (line == null) {
      final isCurrent = ModalRoute.of(context)?.isCurrent ?? false;
      if (isCurrent && !_redirectScheduled) {
        _redirectScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onDone();
        });
      }
      return const SizedBox.shrink();
    }

    return ReceiptLineEditorNarrow(
      state: state,
      line: line,
      onDone: widget.onDone,
    );
  }
}
