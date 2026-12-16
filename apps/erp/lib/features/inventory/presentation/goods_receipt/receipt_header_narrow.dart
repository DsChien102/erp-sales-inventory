import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';

/// Bước 1 lập phiếu trên iPhone < 1024 (Q6 — `mReceiptHeader`, `receipt-mobile.js:38-54`).
class ReceiptHeaderNarrow extends StatelessWidget {
  const ReceiptHeaderNarrow({
    super.key,
    required this.state,
    required this.searchController,
    required this.docController,
    required this.query,
    required this.supplierError,
    required this.onQueryChanged,
    required this.onSelectSupplier,
    required this.onDocChanged,
    required this.onRetry,
    required this.onClose,
    required this.onContinue,
  });

  final ReceiptDraftState state;
  final TextEditingController searchController;
  final TextEditingController docController;
  final String query;
  final String? supplierError;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<ReceiptSupplierOption> onSelectSupplier;
  final ValueChanged<String> onDocChanged;
  final VoidCallback onRetry;
  final VoidCallback onClose;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final closeBtn = IconButton(
      tooltip: 'Đóng',
      onPressed: onClose,
      icon: VIcon(icon: VIcons.close, size: 20, color: colors.textPrimary),
    );

    if (state.status == ReceiptDraftStatus.loading) {
      return ReceiptFlowScaffold(
        title: 'Nhận hàng',
        leading: closeBtn,
        body: const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16), // proto receipt-header loading: lề 16
            child: InventoryLoading(),
          ),
        ),
      );
    }

    if (state.status == ReceiptDraftStatus.loadFailed) {
      return ReceiptFlowScaffold(
        title: 'Nhận hàng',
        leading: closeBtn,
        body: Center(
          child: InventoryEmpty(
            title: 'Không thể tải dữ liệu',
            description: 'Vui lòng kiểm tra lại kết nối và thử lại.',
            actionLabel: 'Thử lại',
            onAction: onRetry,
          ),
        ),
      );
    }

    final selected = state.draft.supplier;
    final allSuppliers = state.options?.suppliers ?? const [];
    final list = recentSuppliers(
      allSuppliers,
      query: query,
      selectedId: selected?.id,
    );
    final trimmed = query.trim();

    return ReceiptFlowScaffold(
      title: 'Nhận hàng',
      leading: closeBtn,
      step: 0,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), // t7.css:1777
        children: [
          KeyedSubtree(
            key: const Key('supplier_search_field'),
            child: ReceiptSearchBox(
              hintText: 'Tìm nhà cung cấp',
              controller: searchController,
              onChanged: onQueryChanged,
            ),
          ),
          ReceiptSectionHeader(
            title: trimmed.isNotEmpty ? 'Kết quả' : 'Gần đây',
          ),
          if (supplierError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), // t7.css:1805
              child: Text(
                supplierError!,
                style: VTypography.caption.copyWith(
                  fontSize: 12,
                  height: 16 / 12, // t7.css:1805
                  fontWeight: FontWeight.w600,
                  color: colors.danger,
                ),
              ),
            ),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Không tìm thấy nhà cung cấp phù hợp.',
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 18 / 13,
                  color: colors.textSecondary,
                ),
              ),
            )
          else
            ReceiptGroupedCard(
              invalid: supplierError != null,
              children: [
                for (final s in list)
                  _NarrowSupplierRow(
                    supplier: s,
                    selected: s.id == selected?.id,
                    onTap: () => onSelectSupplier(s),
                  ),
              ],
            ),
          const ReceiptSectionHeader(title: 'Chứng từ'),
          ReceiptFlowField(
            fieldKey: const Key('receipt_doc_no'),
            label: 'Số hoá đơn / phiếu giao',
            controller: docController,
            hintText: 'VD: HĐ 0001523',
            maxLength: 60,
            description: 'Số hoá đơn hoặc phiếu giao hàng từ nhà cung cấp (nếu có).',
            onChanged: onDocChanged,
          ),
        ],
      ),
      bottom: ReceiptBottomBar(
        children: [
          VButton(
            label: 'Tiếp tục',
            variant: VButtonVariant.primary,
            fullWidth: true,
            onPressed: onContinue,
          ),
        ],
      ),
    );
  }
}

class _NarrowSupplierRow extends StatelessWidget {
  const _NarrowSupplierRow({
    required this.supplier,
    required this.selected,
    required this.onTap,
  });

  final ReceiptSupplierOption supplier;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          color: selected ? colors.surfaceBrand : null, // t7.css:1794
          constraints: const BoxConstraints(minHeight: 52), // t7.css:1791
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10), // t7.css:1791
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      supplier.name,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15,
                        height: 20 / 15, // t7.css:1797
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2), // t7.css:1796
                    Text(
                      supplierSubtitle(supplier, narrow: true),
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13, // t7.css:1798
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(right: 8), // t7.css:1800
                  child: VIcon(
                    icon: VIcons.check,
                    size: 20, // t7.css:1800
                    color: colors.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
