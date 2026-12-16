import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_cost_rules.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_line_rules.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_header_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_review_narrow.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_review_wide.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/dot_money_input_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Bước 3 rà soát nhận hàng: rẽ khổ web ≥ 1024 / iPhone < 1024 (Q11, Q14, Q16).
class ReceiptReviewPage extends StatefulWidget {
  const ReceiptReviewPage({super.key, required this.onSuccess});

  final ValueChanged<RecordReceiptResult> onSuccess;

  @override
  State<ReceiptReviewPage> createState() => _ReceiptReviewPageState();
}

class _ReceiptReviewPageState extends State<ReceiptReviewPage> {
  late final TextEditingController _freightController;
  late final TextEditingController _discountController;
  bool _redirectScheduled = false;

  @override
  void initState() {
    super.initState();
    final draft = context.read<ReceiptDraftCubit>().state.draft;
    _freightController = TextEditingController(
      text: draft.freightVnd > 0
          ? MoneyFormatter.formatMinorPlain(draft.freightVnd)
          : '0',
    );
    _discountController = TextEditingController(
      text: draft.discountVnd > 0
          ? MoneyFormatter.formatMinorPlain(draft.discountVnd)
          : '0',
    );
  }

  @override
  void dispose() {
    _freightController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ReceiptDraftCubit>();
    final state = cubit.state;

    if (state.status == ReceiptDraftStatus.ready) {
      if (state.draft.supplier == null) {
        if (!_redirectScheduled) {
          _redirectScheduled = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) context.go('/warehouse/receipts/new');
          });
        }
        return const SizedBox.shrink();
      }
      final knownLots = state.options?.lots ?? const [];
      final hasInvalid = state.draft.lines.isEmpty ||
          state.draft.lines.any(
            (l) => lineInvalidReason(l, knownLots: knownLots) != null,
          );
      if (hasInvalid) {
        if (!_redirectScheduled) {
          _redirectScheduled = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            cubit.openLines();
            context.go('/warehouse/receipts/new/lines');
          });
        }
        return const SizedBox.shrink();
      }
    }

    final inputs = [
      for (final l in state.draft.lines)
        ReceiptCostLineInput(
          paidQty: l.paidQuantity,
          freeQty: l.freeQty,
          rate: l.unit.rate,
          unitPriceVnd: l.unitPriceVnd,
          tierPercent:
              l.hint?.kind == ProgramKind.tierDiscount ? l.tierPercent : null,
          lotQuantities: [for (final lot in l.lots) lot.quantity],
        ),
    ];
    final breakdown = computeReceiptCost(
      inputs,
      freightVnd: state.draft.freightVnd,
      discountVnd: state.draft.discountVnd,
    );

    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));

    return BlocListener<ReceiptDraftCubit, ReceiptDraftState>(
      listenWhen: (prev, next) => prev.result == null && next.result != null,
      listener: (context, next) {
        if (next.result != null) {
          widget.onSuccess(next.result!);
        }
      },
      child: wide
          ? ReceiptReviewWide(
              state: state,
              breakdown: breakdown,
              freightController: _freightController,
              discountController: _discountController,
              onFreightChanged: (v) => cubit.setFreightVnd(parseDotMoney(v)),
              onDiscountChanged: (v) => cubit.setDiscountVnd(parseDotMoney(v)),
              onCrumb: () => leaveReceiptFlow(context, toTab: true),
              onEditLines: () => context.pop(),
              onBack: () => context.pop(),
              onSubmit: cubit.submit,
            )
          : ReceiptReviewNarrow(
              state: state,
              breakdown: breakdown,
              freightController: _freightController,
              discountController: _discountController,
              onFreightChanged: (v) => cubit.setFreightVnd(parseDotMoney(v)),
              onDiscountChanged: (v) => cubit.setDiscountVnd(parseDotMoney(v)),
              onBack: () => context.pop(),
              onSubmit: cubit.submit,
            ),
    );
  }
}
