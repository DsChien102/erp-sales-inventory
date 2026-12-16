import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_order_detail_view.dart';
import 'package:erp/features/sales/logic/sales_order_list_view.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_detail_vm.dart';
import 'package:flutter/material.dart';

import '../web/sales_confirm_dialog_frame.dart';

/// SG-10 Hủy đơn (Q20, Q21).
/// - Hẹp (< 1024): `showVBottomSheet` (sheet cảnh báo).
/// - Rộng (>= 1024): `showDialog(useRootNavigator: true)` + `SalesConfirmDialogFrame` 480.
///
/// `onConfirm` trả `null` khi thành công (đóng `true`); trả câu lỗi → hiện banner trong hộp.
Future<bool?> showSalesOrderCancelDialog(
  BuildContext context, {
  required SalesOrderDetailVm vm,
  required Future<String?> Function(String reasonText) onConfirm,
}) {
  final wide = ordersUseWebLayout(MediaQuery.sizeOf(context));
  if (wide) {
    return showDialog<bool>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      barrierColor: VColors.neutral900.withValues(alpha: 0.48),
      builder: (_) => _CancelDialogHost(
        wide: true,
        vm: vm,
        onConfirm: onConfirm,
      ),
    );
  }

  return showVBottomSheet<bool>(
    context: context,
    semanticLabel: 'Hủy đơn hàng',
    isDismissible: false,
    enableDrag: false,
    child: _CancelDialogHost(
      wide: false,
      vm: vm,
      onConfirm: onConfirm,
    ),
  );
}

class _CancelDialogHost extends StatefulWidget {
  const _CancelDialogHost({
    required this.wide,
    required this.vm,
    required this.onConfirm,
  });

  final bool wide;
  final SalesOrderDetailVm vm;
  final Future<String?> Function(String reasonText) onConfirm;

  @override
  State<_CancelDialogHost> createState() => _CancelDialogHostState();
}

class _CancelDialogHostState extends State<_CancelDialogHost> {
  final TextEditingController _controller = TextEditingController();
  int? _selectedChip;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (_submitting) return;
    Navigator.of(context).pop(false);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final reason = cancelReasonText(
      selectedChip: _selectedChip,
      otherText: _controller.text,
    );
    final err = await widget.onConfirm(reason);
    if (!mounted) return;
    if (err == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _submitting = false;
      _error = err.trim().isEmpty ? 'Vui lòng thử lại sau.' : err.trim();
    });
  }

  void _toggleChip(int index) {
    if (_submitting) return;
    setState(() {
      _selectedChip = _selectedChip == index ? null : index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final impact = cancelImpact(widget.vm.items, widget.vm.totalAmountMinor);
    return PopScope(
      canPop: !_submitting,
      child: widget.wide ? _buildWide(context, impact) : _buildNarrow(context, impact),
    );
  }

  Widget _buildWide(BuildContext context, SalesCancelImpact impact) {
    final colors = context.vColors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _dismiss,
      child: Center(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {},
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.all(16),
            child: SalesConfirmDialogFrame(
              width: 480, // t5.css:1302
              title: 'Hủy đơn hàng?',
              subtitle: 'Đơn ${widget.vm.orderNumber} sẽ chuyển sang Đã hủy và không thể mở lại.',
              onClose: _submitting ? null : _dismiss,
              bodyPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20), // t5.css:1310
              body: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Lý do hủy',
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _CancelReasonChips(
                    selected: _selectedChip,
                    disabled: _submitting,
                    onToggle: _toggleChip,
                  ),
                  if (_selectedChip == 2) ...[
                    const SizedBox(height: 8),
                    TextField(
                      key: const Key('input_cancel_reason'),
                      controller: _controller,
                      enabled: !_submitting,
                      decoration: InputDecoration(
                        hintText: 'Nhập lý do khác',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(VRadius.input),
                          borderSide: BorderSide(color: colors.borderDefault),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Không bắt buộc',
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Điều chỉnh dự kiến',
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _ImpactTile(
                            icon: VIcons.inventory,
                            label: 'Tồn kho',
                            text: impact.stockText,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ImpactTile(
                            icon: VIcons.accountBalanceWallet,
                            label: 'Công nợ',
                            text: impact.debtText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12), // t5.css:1534
                    VBanner(
                      key: const Key('wgt_sg10_cancel_error'),
                      status: VBannerStatus.warning,
                      title: 'Không thể hủy đơn',
                      message: _error!,
                    ),
                  ],
                ],
              ),
              actions: [
                SizedBox(
                  height: 40, // t5.css:1318
                  child: VButton(
                    key: const Key('btn_cancel_sheet_back'),
                    label: 'Quay lại',
                    variant: VButtonVariant.secondary,
                    onPressed: _submitting ? null : _dismiss,
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: VButton(
                    key: const Key('btn_cancel_sheet_confirm'),
                    label: _submitting ? 'Đang hủy...' : 'Hủy đơn hàng',
                    leading: VIcons.fileXCorner,
                    tone: VComponentTone.danger,
                    onPressed: _submitting ? null : _submit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNarrow(BuildContext context, SalesCancelImpact impact) {
    final colors = context.vColors;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ), // t5.css:1497
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44, // t5.css:1499
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.dangerBg,
                shape: BoxShape.circle,
              ),
              child: VIcon(
                icon: VIcons.fileXCorner,
                size: 22,
                color: colors.danger,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hủy đơn ${widget.vm.orderNumber}?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17, // t5.css:1500
              height: 22 / 17,
              fontWeight: FontWeight.w700,
              color: colors.danger,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Đơn sẽ chuyển sang Đã hủy và không thể mở lại.',
            textAlign: TextAlign.center,
            style: VTypography.bodySmall.copyWith(
              height: 18 / 13,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _NarrowTile(
                    label: 'Tồn kho',
                    value: '+${impact.qty} đơn vị · ${impact.itemCount} mặt hàng',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _NarrowTile(
                    label: 'Công nợ',
                    value: '−${MoneyFormatter.formatMinor(widget.vm.totalAmountMinor)}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
              children: [
                const TextSpan(text: 'Lý do hủy '),
                TextSpan(
                  text: '· Không bắt buộc',
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          _CancelReasonChips(
            selected: _selectedChip,
            disabled: _submitting,
            onToggle: _toggleChip,
          ),
          if (_selectedChip == 2) ...[
            const SizedBox(height: 8),
            TextField(
              key: const Key('input_cancel_reason'),
              controller: _controller,
              enabled: !_submitting,
              // `.t5hz-f textarea` (t5.css:2101): 2 dòng, chữ sm, đệm 8 / 12,
              // viền default bo 10.
              minLines: 2,
              maxLines: 2,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w400,
                color: colors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Nhập lý do khác',
                hintStyle: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w400,
                  color: colors.textMuted,
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: colors.borderDefault),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: colors.borderDefault),
                ),
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            VBanner(
              key: const Key('wgt_sg10_cancel_error'),
              status: VBannerStatus.warning,
              title: _error!,
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 10,
                child: SizedBox(
                  height: 44, // t5.css:1512
                  child: VButton(
                    key: const Key('btn_cancel_sheet_back'),
                    label: 'Quay lại',
                    variant: VButtonVariant.secondary,
                    fullWidth: true,
                    onPressed: _submitting ? null : _dismiss,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 16,
                child: SizedBox(
                  height: 44,
                  child: VButton(
                    key: const Key('btn_cancel_sheet_confirm'),
                    label: _submitting ? 'Đang hủy...' : 'Hủy đơn hàng',
                    tone: VComponentTone.danger,
                    fullWidth: true,
                    onPressed: _submitting ? null : _submit,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CancelReasonChips extends StatelessWidget {
  const _CancelReasonChips({
    required this.selected,
    required this.disabled,
    required this.onToggle,
  });

  final int? selected;
  final bool disabled;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < kCancelReasonChips.length; i++)
          Semantics(
            inMutuallyExclusiveGroup: true,
            selected: selected == i,
            button: true,
            child: Opacity(
              opacity: disabled ? 0.5 : 1.0, // t5.css:1532
              child: InkWell(
                key: Key('chip_cancel_reason_$i'),
                borderRadius: BorderRadius.circular(VRadius.pill),
                onTap: disabled ? null : () => onToggle(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ), // t5.css:1530
                  decoration: BoxDecoration(
                    color: selected == i ? colors.surfaceBrand : colors.surface,
                    borderRadius: BorderRadius.circular(VRadius.pill),
                    border: Border.all(
                      color: selected == i ? colors.primary : colors.borderStrong,
                    ),
                  ),
                  child: Text(
                    kCancelReasonChips[i],
                    style: VTypography.bodySmall.copyWith(
                      height: 20 / 13,
                      fontWeight: FontWeight.w600,
                      color: selected == i ? colors.textBrand : colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ImpactTile extends StatelessWidget {
  const _ImpactTile({
    required this.icon,
    required this.label,
    required this.text,
  });

  final VIcons icon;
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ), // t5.css:1314
      decoration: BoxDecoration(
        color: VColors.neutral50,
        borderRadius: BorderRadius.circular(VRadius.input),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: VIcon(
              icon: icon,
              size: 18,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                Text(
                  text,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NarrowTile extends StatelessWidget {
  const _NarrowTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ), // t5.css:1503
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: VTypography.caption.copyWith(
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: VTypography.bodyDefault.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
