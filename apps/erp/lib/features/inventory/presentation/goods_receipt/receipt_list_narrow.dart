import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_list_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_list_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Sổ nhận hàng trên iPhone (Q13 — `mobileReceiptList`, `receipt.js:132-160`).
class ReceiptListNarrow extends StatelessWidget {
  const ReceiptListNarrow({
    super.key,
    required this.searchController,
    required this.searchFocusNode,
  });

  final TextEditingController searchController;
  final FocusNode searchFocusNode;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return BlocBuilder<ReceiptListCubit, ReceiptListState>(
      builder: (context, state) {
        final cubit = context.read<ReceiptListCubit>();
        final subtitle = state.supplierId != null
            ? 'Nhà cung cấp: ${state.selectedSupplierName ?? ''}'
            : null;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: VAppBar(
            title: 'Phiếu nhận hàng',
            subtitle: subtitle,
            leading: IconButton(
              tooltip: 'Quay về Kho',
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  context.go('/warehouse');
                }
              },
              icon: VIcon(
                icon: VIcons.arrowLeft,
                size: 20,
                color: colors.textPrimary,
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 4), // t7.css:1747
                child: Material(
                  color: colors.primary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => context.push('/warehouse/receipts/new'),
                    child: Tooltip(
                      message: 'Nhận hàng',
                      child: Semantics(
                        button: true,
                        label: 'Nhận hàng',
                        child: SizedBox.square(
                          dimension: 40, // t7.css:1747
                          child: Center(
                            child: VIcon(
                              icon: VIcons.add,
                              size: 22, // t7.css:1747
                              color: colors.surface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              _SearchBand(
                controller: searchController,
                focusNode: searchFocusNode,
                onChanged: cubit.setQuery,
                onClear: () {
                  searchController.clear();
                  cubit.setQuery('');
                },
              ),
              Expanded(
                child: _Body(
                  state: state,
                  onRetry: cubit.load,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SearchBand extends StatefulWidget {
  const _SearchBand({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  State<_SearchBand> createState() => _SearchBandState();
}

class _SearchBandState extends State<_SearchBand> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(_SearchBand oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocus);
      widget.focusNode.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() {
    if (mounted) setState(() => _focused = widget.focusNode.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ), // t7.css:1748
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Container(
        height: 40, // t7.css:1749
        padding: const EdgeInsets.fromLTRB(12, 0, 2, 0), // t7.css:1749
        decoration: BoxDecoration(
          color: _focused ? colors.surface : VColors.neutral150, // t7.css:1749-1750
          border: Border.all(
            color: _focused ? colors.primary : Colors.transparent,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            VIcon(
              icon: VIcons.search,
              size: 18, // t7.css:1749
              color: colors.textSecondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                onChanged: widget.onChanged,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14,
                  height: 20 / 14, // t7.css:1751
                  fontWeight: FontWeight.w500,
                  color: colors.textPrimary,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: 'Số phiếu, chứng từ, nhà cung cấp',
                  hintStyle: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w500,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: widget.controller,
              builder: (context, value, _) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return SizedBox.square(
                  dimension: 36, // t7.css:1753
                  child: IconButton(
                    tooltip: 'Xóa tìm kiếm',
                    padding: EdgeInsets.zero,
                    onPressed: widget.onClear,
                    icon: VIcon(
                      icon: VIcons.close,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.state,
    required this.onRetry,
  });

  final ReceiptListState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    if (state.status == ReceiptListStatus.loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 32), // t7.css:1766
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      );
    }

    if (state.status == ReceiptListStatus.loadError) {
      return _MessageBlock(
        text: 'Không tải được danh sách phiếu nhận.',
        action: VButton(
          label: 'Thử lại',
          size: VButtonSize.small,
          variant: VButtonVariant.primary,
          onPressed: onRetry,
        ),
      );
    }

    if (state.status == ReceiptListStatus.empty) {
      return const _MessageBlock(text: 'Chưa có phiếu nhận hàng nào.');
    }

    final visible = state.visible;
    if (visible.isEmpty) {
      return const _MessageBlock(text: 'Không tìm thấy phiếu nhận phù hợp.');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32), // t7.css:1754
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8), // t7.css:1755
            child: Text(
              '${visible.length} phiếu · mới nhất trước',
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 16 / 12, // t7.css:1755
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: colors.surface, // t7.css:1756
              border: Border(
                top: BorderSide(color: colors.borderDefault),
                bottom: BorderSide(color: colors.borderDefault),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < visible.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: 68), // t7.css:1758
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: colors.borderDefault,
                      ),
                    ),
                  _ReceiptMobileRow(row: visible[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBlock extends StatelessWidget {
  const _MessageBlock({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 32,
      ), // t7.css:1766
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: VTypography.bodyDefault.copyWith(
              fontSize: 14,
              height: 20 / 14, // t7.css:1767
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: 8), // t7.css:1766
            action!,
          ],
        ],
      ),
    );
  }
}

class _ReceiptMobileRow extends StatelessWidget {
  const _ReceiptMobileRow({required this.row});

  final ReceiptListRow row;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final box = receiptDateBox(row.businessDate);

    return InkWell(
      key: Key('receipt_row_${row.receiptId}'),
      onTap: () => context.push(
        '/warehouse/receipts/${Uri.encodeComponent(row.receiptId)}',
        extra: row.receiptNo,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ), // t7.css:1757
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40, // t7.css:1759
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: VColors.neutral150,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    box.day,
                    style: VTypography.bodyDefault.copyWith(
                      fontFamily: VTypography.monoFontFamily,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      fontSize: 17,
                      height: 20 / 17, // t7.css:1760
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    box.month,
                    style: VTypography.caption.copyWith(
                      fontSize: 11,
                      height: 14 / 11, // t7.css:1761
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12), // t7.css:1757
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shortSupplierName(row.supplierName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 15,
                      height: 20 / 15, // t7.css:1763
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 1), // t7.css:1762
                  Text(
                    row.receiptNo,
                    style: VTypography.bodySmall.copyWith(
                      fontFamily: VTypography.monoFontFamily,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      fontSize: 13,
                      height: 18 / 13, // t7.css:1764
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${receiptLotsLabel(row.lineCount, row.lotCount)} · ${row.createdByName}',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 18 / 13, // t7.css:1764
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${MoneyFormatter.formatMinorPlain(row.landedTotalVnd)} đ',
              style: VTypography.bodyDefault.copyWith(
                fontFamily: VTypography.monoFontFamily,
                fontFeatures: const [FontFeature.tabularFigures()],
                fontSize: 15,
                height: 20 / 15, // t7.css:1765
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
