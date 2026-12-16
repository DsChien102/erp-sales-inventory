import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/return_settlement_preview.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_view.dart';
import 'package:flutter/material.dart';

/// SG-13 nhánh "Khách được hưởng" trên iPhone (T5-F7 Q17, ← `entitledMobile`).
class SalesReturnEntitledNarrow extends StatelessWidget {
  const SalesReturnEntitledNarrow({
    super.key,
    required this.entitledMinor,
    required this.returnValueMinor,
    required this.exchangeValueMinor,
    required this.preview,
    required this.candidates,
    required this.selectedIds,
    required this.onToggle,
    required this.method,
    required this.onMethodChanged,
    this.today,
  });

  final int entitledMinor;
  final int returnValueMinor;
  final int exchangeValueMinor;
  final ReturnSettlementPreview preview;
  final List<ReturnExchangeOffsetCandidateDto> candidates;
  final Set<String> selectedIds;
  final ValueChanged<String>? onToggle;
  final SalesPaymentMethod method;
  final ValueChanged<SalesPaymentMethod>? onMethodChanged;
  final DateTime? today;

  String _formatBare(int minor) {
    final s = MoneyFormatter.formatMinor(minor);
    return s.endsWith('đ') ? s.substring(0, s.length - 1) : s;
  }

  ({String kind, String text}) _dueLabel(ReturnExchangeOffsetCandidateDto c, DateTime now) {
    if (c.overdueDays > 0) {
      return (kind: 'overdue', text: 'Quá hạn ${c.overdueDays} ngày');
    }
    final due = c.dueDate;
    if (due == null) return (kind: 'none', text: 'Không có hẹn');
    final todayDate = DateTime(now.year, now.month, now.day);
    final dueDate = DateTime(due.year, due.month, due.day);
    if (!dueDate.isAfter(todayDate)) {
      return (kind: 'today', text: 'Đến hạn hôm nay');
    }
    final dd = dueDate.day.toString().padLeft(2, '0');
    final mm = dueDate.month.toString().padLeft(2, '0');
    return (kind: 'upcoming', text: 'Hẹn $dd/$mm');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final now = today ?? DateTime.now();
    final parts = entitledParts(preview);
    final multi = parts.length > 1;
    final sectionTitle = parts.length == 1 && parts.first.key == 'refund' ? 'Hoàn tiền' : 'Phân bổ';
    final sharesById = {for (final o in preview.offsets) o.salesOrderId: o.amountMinor};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const Key('wgt_sg12_primary_amount'),
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18), // t5.css:2178
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.card),
            border: Border.all(color: colors.borderDefault),
          ),
          child: KeyedSubtree(
            key: const Key('wgt_sg12_plan_refund'),
            child: Column(
              children: [
                Container(
                  width: 44, // t5.css:2179
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.successBg,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: VIcon(
                      icon: VIcons.accountBalanceWallet,
                      size: 22,
                      color: colors.success,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Khách được hưởng',
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  MoneyFormatter.formatMinor(entitledMinor),
                  key: const Key('wgt_sg13_entitled_amount'),
                  style: TextStyle(
                    fontSize: 32, // t5.css:2182
                    height: 38 / 32,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: colors.success,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Column(
          key: const Key('wgt_sg12_plan_breakdown'),
          children: [
            _NarrowKvLine(
              label: 'Giá trị hàng đổi',
              value: MoneyFormatter.formatMinor(exchangeValueMinor),
            ),
            Divider(height: 1, color: colors.borderDefault),
            _NarrowKvLine(
              label: 'Giá trị hàng trả',
              value: '−${MoneyFormatter.formatMinor(returnValueMinor)}',
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 6), // t5.css:2197
          child: Text(
            sectionTitle,
            style: VTypography.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
        ),
        Container(
          key: const Key('wgt_sg13_flow'),
          padding: const EdgeInsets.all(12), // t5.css:2198
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.card),
            border: Border.all(color: colors.borderDefault),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < parts.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _EntitledPartRow(
                  partKey: parts[i].key,
                  label: parts[i].label,
                  amountMinor: parts[i].amount,
                  showDot: multi,
                ),
              ],
              if (preview.refundMinor > 0) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    'Phương thức hoàn',
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                _EntitledMethodSegment(
                  key: const Key('seg_sg12_settlement_method'),
                  selected: method,
                  onChanged: onMethodChanged,
                ),
              ],
            ],
          ),
        ),
        if (preview.showOffsetBlock) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 2),
            child: Text(
              'Cấn trừ vào đơn khác',
              style: VTypography.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              'Trừ vào nợ đơn khác của khách thay vì hoàn tiền.',
              style: VTypography.caption.copyWith(
                fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                color: colors.textSecondary,
              ),
            ),
          ),
          for (var i = 0; i < candidates.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _OffsetCandidateRow(
              candidate: candidates[i],
              selected: selectedIds.contains(candidates[i].salesOrderId),
              shareMinor: sharesById[candidates[i].salesOrderId] ?? 0,
              due: _dueLabel(candidates[i], now),
              formatBare: _formatBare,
              onTap: onToggle == null ? null : () => onToggle!(candidates[i].salesOrderId),
            ),
          ],
        ],
      ],
    );
  }
}

class _NarrowKvLine extends StatelessWidget {
  const _NarrowKvLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 34), // t5.css:2192
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                  color: colors.textSecondary,
                ),
              ),
            ),
            Text(
              value,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntitledPartRow extends StatelessWidget {
  const _EntitledPartRow({
    required this.partKey,
    required this.label,
    required this.amountMinor,
    required this.showDot,
  });

  final String partKey;
  final String label;
  final int amountMinor;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final dotColor = switch (partKey) {
      'own' => colors.info,
      'offset' => colors.primary,
      _ => VColors.neutral400, // t5.css:772
    };
    return Row(
      key: partKey == 'own' ? const Key('wgt_sg12_debt_reduction') : null,
      children: [
        if (showDot) ...[
          Container(
            width: 10, // t5.css:774
            height: 10,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            label,
            style: VTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
        ),
        Text(
          MoneyFormatter.formatMinor(amountMinor),
          style: VTypography.bodyDefault.copyWith(
            fontSize: 16, // t5.css:2187
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _EntitledMethodSegment extends StatelessWidget {
  const _EntitledMethodSegment({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final SalesPaymentMethod selected;
  final ValueChanged<SalesPaymentMethod>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isBank = selected == SalesPaymentMethod.manualBankTransfer;
    return Container(
      padding: const EdgeInsets.all(2), // t5.css:2200
      decoration: BoxDecoration(
        color: VColors.neutral100, // Q12
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegItem(
              label: 'Tiền mặt',
              selected: !isBank,
              onTap: onChanged == null ? null : () => onChanged!(SalesPaymentMethod.cash),
              colors: colors,
            ),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: _SegItem(
              label: 'Chuyển khoản',
              selected: isBank,
              onTap: onChanged == null
                  ? null
                  : () => onChanged!(SalesPaymentMethod.manualBankTransfer),
              colors: colors,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegItem extends StatelessWidget {
  const _SegItem({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.colors,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final VColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 32, // t5.css:2201
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: VColors.neutral900.withValues(alpha: 0.08), // t5.css:2202
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: VTypography.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: selected ? colors.textPrimary : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _OffsetCandidateRow extends StatelessWidget {
  const _OffsetCandidateRow({
    required this.candidate,
    required this.selected,
    required this.shareMinor,
    required this.due,
    required this.formatBare,
    required this.onTap,
  });

  final ReturnExchangeOffsetCandidateDto candidate;
  final bool selected;
  final int shareMinor;
  final ({String kind, String text}) due;
  final String Function(int) formatBare;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final dueColor = switch (due.kind) {
      'overdue' => colors.danger,
      'today' => colors.warning,
      _ => colors.textSecondary,
    };

    return Semantics(
      checked: selected,
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        child: InkWell(
          key: Key('wgt_sg13_offset_${candidate.salesOrderId}'),
          borderRadius: BorderRadius.circular(VRadius.card),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44), // t5.css:781
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(VRadius.card),
              border: Border.all(color: colors.borderDefault),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 44, // t5.css:782
                  height: 44,
                  child: Center(
                    child: Container(
                      width: 22, // Q17
                      height: 22,
                      decoration: BoxDecoration(
                        color: selected ? colors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: selected ? colors.primary : colors.borderInput,
                        ),
                      ),
                      child: selected
                          ? Center(
                              child: VIcon(
                                icon: VIcons.check,
                                size: 14,
                                color: colors.textInverse,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${candidate.orderCode} · còn nợ ${MoneyFormatter.formatMinor(candidate.outstandingMinor)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (due.kind == 'overdue') ...[
                                    VIcon(
                                      icon: VIcons.warning,
                                      size: 14,
                                      color: dueColor,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Flexible(
                                    child: Text(
                                      due.text,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: VTypography.caption.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: dueColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'Trừ ${formatBare(shareMinor)}',
                              style: VTypography.bodySmall.copyWith(
                                fontWeight: shareMinor == 0 ? FontWeight.w600 : FontWeight.w700,
                                color: shareMinor == 0 ? colors.textMuted : colors.textPrimary,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
