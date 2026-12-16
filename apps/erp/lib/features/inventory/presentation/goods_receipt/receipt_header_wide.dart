import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_choice_tile.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Bước 1 lập phiếu trên web ≥ 1024 (Q7 — `webReceiptHeaderPage`, `receipt-new-web.js:24-51`).
class ReceiptHeaderWide extends StatelessWidget {
  const ReceiptHeaderWide({
    super.key,
    required this.state,
    required this.searchController,
    required this.docController,
    required this.query,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onSelectSupplier,
    required this.onDocChanged,
    required this.onRetry,
    required this.onCrumb,
    required this.onCancel,
    required this.onContinue,
  });

  final ReceiptDraftState state;
  final TextEditingController searchController;
  final TextEditingController docController;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final ValueChanged<ReceiptSupplierOption> onSelectSupplier;
  final ValueChanged<String> onDocChanged;
  final VoidCallback onRetry;
  final VoidCallback onCrumb;
  final VoidCallback onCancel;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final selected = state.draft.supplier;

    final Widget body;
    final String footerReason;
    final bool canContinue;

    if (state.status == ReceiptDraftStatus.loading) {
      body = _buildLoadingCard(colors);
      footerReason = '';
      canContinue = false;
    } else if (state.status == ReceiptDraftStatus.loadFailed) {
      body = _buildErrorCard(colors);
      footerReason = '';
      canContinue = false;
    } else {
      body = _buildFormCard(context, colors, selected);
      footerReason = selected == null ? 'Chọn nhà cung cấp để tiếp tục' : '';
      canContinue = selected != null;
    }

    return InventoryFlowPage(
      crumb: 'Kho · Nhận hàng',
      onCrumb: onCrumb,
      title: 'Lập phiếu nhận',
      headTrailing: const InventoryFlowSteps(
        labels: ['Thông tin phiếu', 'Hàng thực nhận', 'Rà soát'],
        current: 0,
      ),
      width: 720, // t7.css:1212
      body: body,
      footer: InventoryFlowFooter(
        reason: footerReason,
        actions: [
          VButton(
            label: 'Huỷ',
            variant: VButtonVariant.secondary,
            onPressed: onCancel,
          ),
          VButton(
            label: 'Tiếp tục: Hàng thực nhận',
            variant: VButtonVariant.primary,
            onPressed: canContinue ? onContinue : null,
          ),
        ],
      ),
    );
  }

  Widget _buildCardShell(VColorScheme colors, Widget child) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surface, // t7.css:573
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12), // t7.css:573
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _buildLoadingCard(VColorScheme colors) {
    return _buildCardShell(
      colors,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20), // t7.css:1192
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const VSkeleton(height: 22, width: 160, borderRadius: 6),
                const SizedBox(height: 10),
                const VSkeleton(height: 44, width: double.infinity, borderRadius: 8),
                const SizedBox(height: 10),
                for (var r = 0; r < 2; r++) ...[
                  if (r > 0) const SizedBox(height: 8),
                  const Row(
                    children: [
                      Expanded(child: VSkeleton(height: 64, borderRadius: 10)),
                      SizedBox(width: 8),
                      Expanded(child: VSkeleton(height: 64, borderRadius: 10)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)), // t7.css:1193
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VSkeleton(height: 22, width: 120, borderRadius: 6),
                SizedBox(height: 10),
                VSkeleton(height: 44, width: double.infinity, borderRadius: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(VColorScheme colors) {
    return _buildCardShell(
      colors,
      ReceiptCenterMessage(
        icon: VIcons.error,
        danger: true,
        title: 'Không thể tải dữ liệu',
        message: 'Vui lòng kiểm tra lại kết nối và thử lại.',
        action: VButton(
          label: 'Thử lại',
          variant: VButtonVariant.secondary,
          onPressed: onRetry,
        ),
      ),
    );
  }

  Widget _buildFormCard(
    BuildContext context,
    VColorScheme colors,
    ReceiptSupplierOption? selected,
  ) {
    final allSuppliers = state.options?.suppliers ?? const [];
    final list = recentSuppliers(
      allSuppliers,
      query: query,
      selectedId: selected?.id,
    );
    final trimmed = query.trim();

    return _buildCardShell(
      colors,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20), // t7.css:1192
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text.rich(
                  TextSpan(
                    text: 'Nhà cung cấp',
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14,
                      height: 22 / 14, // t7.css:1194
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                    children: [
                      TextSpan(
                        text: ' *',
                        style: TextStyle(color: colors.danger), // t7.css:1195
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10), // t7.css:1192
                _WideSupplierSearchBox(
                  controller: searchController,
                  query: query,
                  onChanged: onQueryChanged,
                  onClear: onClearQuery,
                ),
                const SizedBox(height: 14), // 10 + 4 (t7.css:1192, 1196)
                Text(
                  trimmed.isNotEmpty
                      ? 'Kết quả cho "$trimmed"'
                      : 'Nhập gần đây',
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12, // t7.css:1196
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10), // t7.css:1192
                if (list.isEmpty)
                  Text(
                    'Không tìm thấy nhà cung cấp phù hợp.',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 18 / 13,
                      color: colors.textSecondary,
                    ),
                  )
                else
                  for (var i = 0; i < list.length; i += 2) ...[
                    if (i > 0) const SizedBox(height: 8), // t7.css:1197
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _buildSupplierTile(
                              list[i],
                              selected: list[i].id == selected?.id,
                            ),
                          ),
                          const SizedBox(width: 8), // t7.css:1197
                          if (i + 1 < list.length)
                            Expanded(
                              child: _buildSupplierTile(
                                list[i + 1],
                                selected: list[i + 1].id == selected?.id,
                              ),
                            )
                          else
                            const Expanded(child: SizedBox.shrink()),
                        ],
                      ),
                    ),
                  ],
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)), // t7.css:1193
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Số chứng từ',
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 20 / 14, // t7.css:78
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                VTextField(
                  key: const Key('receipt_doc_no'),
                  controller: docController,
                  hintText: 'VD: HĐ 0001523',
                  inputFormatters: [LengthLimitingTextInputFormatter(60)],
                  onChanged: onDocChanged,
                ),
                const SizedBox(height: 8), // t7.css:310
                Text(
                  'Số hoá đơn hoặc phiếu giao hàng từ nhà cung cấp (nếu có).',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 20 / 13, // t7.css:310
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupplierTile(
    ReceiptSupplierOption supplier, {
    required bool selected,
  }) {
    final badge = supplierProgramBadge(supplier);
    return InventoryChoiceTile(
      title: supplier.name,
      subtitle: supplierSubtitle(supplier, narrow: false),
      trailing: badge == null
          ? null
          : Flexible(
              flex: 2,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: VBadge(
                  label: badge.label,
                  tone: badge.tone,
                  isSmall: true, // t7.css:121-124, 250
                ),
              ),
            ),
      selected: selected,
      onTap: () => onSelectSupplier(supplier),
    );
  }
}

class _WideSupplierSearchBox extends StatefulWidget {
  const _WideSupplierSearchBox({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  State<_WideSupplierSearchBox> createState() => _WideSupplierSearchBoxState();
}

class _WideSupplierSearchBoxState extends State<_WideSupplierSearchBox> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() => _focused = _focus.hasFocus);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      height: 44, // t7.css:536
      padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:536
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(
          color: _focused ? colors.primary : colors.borderInput, // t7.css:536
        ),
        borderRadius: BorderRadius.circular(VRadius.input), // t7.css:536
      ),
      child: Row(
        children: [
          VIcon(
            icon: VIcons.search,
            size: 20, // t7.css:537
            color: colors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: const Key('supplier_search_field'),
              controller: widget.controller,
              focusNode: _focus,
              onChanged: widget.onChanged,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 22 / 14, // t7.css:538
                color: colors.textPrimary,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: 'Tìm tên nhà cung cấp', // D1
                hintStyle: VTypography.bodyDefault.copyWith(
                  fontSize: 14,
                  height: 22 / 14,
                  color: colors.textMuted,
                ),
              ),
            ),
          ),
          if (widget.query.isNotEmpty)
            SizedBox(
              width: 28, // t7.css:629
              height: 28,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: 'Xóa tìm kiếm',
                onPressed: widget.onClear,
                icon: VIcon(
                  icon: VIcons.close,
                  size: 16,
                  color: colors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
