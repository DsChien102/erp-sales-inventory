import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_header_narrow.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_header_wide.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Thoát luồng lập phiếu (Q17): hỏi xác nhận nếu nháp bẩn, rồi rời về tab hoặc nơi gọi.
Future<void> leaveReceiptFlow(
  BuildContext context, {
  required bool toTab,
  VoidCallback? onBeforeLeave,
}) async {
  final cubit = context.read<ReceiptDraftCubit>();

  void performLeave() {
    onBeforeLeave?.call();
    if (toTab) {
      context.go('/warehouse/receipts');
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/warehouse/receipts');
    }
  }

  if (!cubit.isDirty) {
    performLeave();
    return;
  }

  await showVAdaptiveSheet<void>(
    context: context,
    title: 'Bỏ phiếu đang lập?',
    child: Builder(
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(VSpacing.space4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Thông tin và các dòng hàng đã nhập sẽ mất.',
                style: VTypography.bodyDefault,
              ),
              const SizedBox(height: VSpacing.space4),
              VButton(
                variant: VButtonVariant.primary,
                tone: VComponentTone.danger,
                label: 'Bỏ phiếu',
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  performLeave();
                },
              ),
              const SizedBox(height: VSpacing.space2),
              VButton(
                variant: VButtonVariant.secondary,
                label: 'Ở lại',
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// Bước 1 lập phiếu nhận: rẽ khổ web ≥ 1024 / iPhone < 1024 (Q6, Q7, Q16, Q17).
class ReceiptHeaderPage extends StatefulWidget {
  const ReceiptHeaderPage({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  State<ReceiptHeaderPage> createState() => _ReceiptHeaderPageState();
}

class _ReceiptHeaderPageState extends State<ReceiptHeaderPage> {
  final TextEditingController _searchController = TextEditingController();
  late final TextEditingController _docController;
  String _query = '';
  String? _supplierError;
  bool _isDiscarding = false;

  @override
  void initState() {
    super.initState();
    final initialDoc = context.read<ReceiptDraftCubit>().state.draft.docNo;
    _docController = TextEditingController(text: initialDoc);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _docController.dispose();
    super.dispose();
  }

  void _onContinueNarrow() {
    final cubit = context.read<ReceiptDraftCubit>();
    if (cubit.state.draft.supplier == null) {
      setState(() {
        _supplierError = 'Chọn nhà cung cấp trong danh sách.';
      });
      return;
    }
    setState(() => _supplierError = null);
    widget.onContinue();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ReceiptDraftCubit>();
    final state = cubit.state;
    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));

    return PopScope(
      canPop: _isDiscarding || !cubit.isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          leaveReceiptFlow(
            context,
            toTab: false,
            onBeforeLeave: () {
              if (mounted) setState(() => _isDiscarding = true);
            },
          );
        }
      },
      child: wide
          ? ReceiptHeaderWide(
              state: state,
              searchController: _searchController,
              docController: _docController,
              query: _query,
              onQueryChanged: (v) => setState(() => _query = v),
              onClearQuery: () {
                _searchController.clear();
                setState(() => _query = '');
              },
              onSelectSupplier: (s) {
                setState(() => _supplierError = null);
                cubit.selectSupplier(s);
              },
              onDocChanged: cubit.setDocNo,
              onRetry: cubit.load,
              onCrumb: () => leaveReceiptFlow(
                context,
                toTab: true,
                onBeforeLeave: () {
                  if (mounted) setState(() => _isDiscarding = true);
                },
              ),
              onCancel: () => leaveReceiptFlow(
                context,
                toTab: false,
                onBeforeLeave: () {
                  if (mounted) setState(() => _isDiscarding = true);
                },
              ),
              onContinue: () {
                cubit.openLines();
                widget.onContinue();
              },
            )
          : ReceiptHeaderNarrow(
              state: state,
              searchController: _searchController,
              docController: _docController,
              query: _query,
              supplierError: _supplierError,
              onQueryChanged: (v) => setState(() => _query = v),
              onSelectSupplier: (s) {
                setState(() => _supplierError = null);
                cubit.selectSupplier(s);
              },
              onDocChanged: cubit.setDocNo,
              onRetry: cubit.load,
              onClose: () => leaveReceiptFlow(
                context,
                toTab: false,
                onBeforeLeave: () {
                  if (mounted) setState(() => _isDiscarding = true);
                },
              ),
              onContinue: _onContinueNarrow,
            ),
    );
  }
}
