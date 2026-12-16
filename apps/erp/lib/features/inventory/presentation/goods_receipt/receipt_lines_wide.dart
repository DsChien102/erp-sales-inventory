import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_draft_paper.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_line_drawer.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Bước 2 lập phiếu trên web ≥ 1024 (Q10 — `webReceiptLinesPage`, `receipt-lines-web.js:59-71`).
class ReceiptLinesWide extends StatefulWidget {
  const ReceiptLinesWide({
    super.key,
    required this.state,
    required this.onCrumb,
    required this.onBack,
    required this.onContinue,
  });

  final ReceiptDraftState state;
  final VoidCallback onCrumb;
  final VoidCallback onBack;
  final Future<void> Function() onContinue;

  @override
  State<ReceiptLinesWide> createState() => _ReceiptLinesWideState();
}

class _ReceiptLinesWideState extends State<ReceiptLinesWide> {
  final FocusNode _addSearchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onHardwareKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onHardwareKey);
    _addSearchFocus.dispose();
    super.dispose();
  }

  bool _onHardwareKey(KeyEvent event) {
    if (!mounted) return false;
    if (event is! KeyDownEvent) return false;
    if (event.character == '/' ||
        event.logicalKey == LogicalKeyboardKey.slash) {
      final primaryFocus = FocusManager.instance.primaryFocus;
      final inOtherInput = primaryFocus != null &&
          primaryFocus != _addSearchFocus &&
          primaryFocus.context?.findAncestorWidgetOfExactType<TextField>() !=
              null;
      if (!inOtherInput) {
        _addSearchFocus.requestFocus();
        return true;
      }
    }
    return false;
  }

  void _pickProduct(ReceiptProductOption product) {
    final cubit = context.read<ReceiptDraftCubit>();
    final key = cubit.addProduct(product.id, product.baseUnit.id);
    cubit.selectLine(key);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReceiptDraftCubit>();
    final knownLots = widget.state.options?.lots ?? const [];
    final reason = linesFooterReason(widget.state.draft.lines, knownLots);

    return InventoryFlowPage(
        crumb: 'Kho · Nhận hàng',
        onCrumb: widget.onCrumb,
        title: 'Lập phiếu nhận',
        headTrailing: const InventoryFlowSteps(
          labels: ['Thông tin phiếu', 'Hàng thực nhận', 'Rà soát'],
          current: 1,
        ),
        width: null,
        scrollBody: false,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: ReceiptDraftPaper(
                      state: widget.state,
                      addSearchFocus: _addSearchFocus,
                      onSelectLine: cubit.selectLine,
                      onPickProduct: _pickProduct,
                    ),
                  ),
                ),
                const SizedBox(width: 16), // t7.css:1231
                SizedBox(
                  width: 360, // t7.css:1231
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: constraints.maxHeight),
                    child: ReceiptLineDrawer(state: widget.state),
                  ),
                ),
              ],
            );
          },
        ),
        footer: InventoryFlowFooter(
          reason: reason ?? '',
          actions: [
            VButton(
              label: 'Quay lại',
              variant: VButtonVariant.secondary,
              onPressed: widget.onBack,
            ),
            VButton(
              label: 'Tiếp tục: Rà soát',
              variant: VButtonVariant.primary,
              onPressed: reason == null ? widget.onContinue : null,
            ),
          ],
        ),
      );
  }
}
