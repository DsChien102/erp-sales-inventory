import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../../../core/formatting/money_formatter.dart';
import '../../../data/models.dart';
import '../../../logic/price_rule_form_state.dart';
import '../../../logic/price_rule_list_view.dart';
import 'pricing_dialog_frame.dart';

/// Dữ liệu tóm tắt để hiển thị hộp xác nhận tự động ghi đè giá trùng (T4-F3 Q20).
final class PriceRuleOverwriteSummary {
  const PriceRuleOverwriteSummary({
    required this.customerName,
    required this.productName,
    required this.unitName,
    this.conflict,
    required this.newPriceMinor,
    required this.currencyCode,
    required this.newFrom,
    this.newTo,
    required this.mode,
  });

  final String customerName;
  final String productName;
  final String unitName;
  final PriceRuleConflictDto? conflict;
  final int newPriceMinor;
  final String currencyCode;
  final DateTime newFrom;
  final DateTime? newTo;
  final PriceRuleFormMode mode;
}

/// Hộp xác nhận tự động ghi đè giá trùng cho web (`form-web.js:94-112`, `t4.css:584-604`, T4-F3 Q20).
class PriceRuleOverwriteDialog extends StatelessWidget {
  const PriceRuleOverwriteDialog({super.key, required this.summary});

  final PriceRuleOverwriteSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final conflict = summary.conflict;
    final noteText = summary.mode == PriceRuleFormMode.edit
        ? 'Cập nhật thời gian hiệu lực này sẽ tự động ghi đè giá riêng đang áp dụng trùng khoảng thời gian (nếu có).'
        : 'Tạo giá riêng này sẽ tự động ghi đè giá riêng đang áp dụng trùng khoảng thời gian (nếu có).';

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(16),
      child: PricingDialogFrame(
        key: const Key('price_rule_overwrite_dialog'),
        title: 'Tự động ghi đè giá trùng?',
        width: 480, // t4.css:584
        onClose: () => Navigator.of(context).pop(false),
        bodyPadding: const EdgeInsets.symmetric(
          horizontal: 24, // t4.css:585
          vertical: 16, // t4.css:585
        ),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Bạn có chắc muốn tự động ghi đè giá riêng này?',
              style: VTypography.bodyDefault.copyWith(
                fontWeight: FontWeight.w500,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 12), // t4.css:585
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.customerName,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  '${summary.productName} · ${summary.unitName}',
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
            if (conflict != null) ...[
              const SizedBox(height: 12), // t4.css:585
              _OverwriteComparisonBlock(
                conflict: conflict,
                newPriceMinor: summary.newPriceMinor,
                currencyCode: summary.currencyCode,
                newFrom: summary.newFrom,
                newTo: summary.newTo,
              ),
            ],
            const SizedBox(height: 12), // t4.css:585
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12, // t4.css:599
                vertical: 10, // t4.css:599
              ),
              decoration: BoxDecoration(
                color: VColors.neutral50,
                borderRadius: BorderRadius.circular(VRadius.input),
              ),
              child: Text(
                noteText,
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        footer: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              height: 40,
              child: VButton(
                label: 'Hủy',
                variant: VButtonVariant.secondary,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 40,
              child: VButton(
                label: 'Ghi đè & Lưu',
                variant: VButtonVariant.primary,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverwriteComparisonBlock extends StatelessWidget {
  const _OverwriteComparisonBlock({
    required this.conflict,
    required this.newPriceMinor,
    required this.currencyCode,
    required this.newFrom,
    required this.newTo,
  });

  final PriceRuleConflictDto conflict;
  final int newPriceMinor;
  final String currencyCode;
  final DateTime newFrom;
  final DateTime? newTo;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final oldLook = priceRuleStatusLook(conflict.derivedStatus);
    final oldPrice = MoneyFormatter.format(
      amountMinor: conflict.priceMinor,
      currencyCode: conflict.currencyCode,
    );
    final oldEff = effectiveText(
      EffectivePeriodDto(
        effectiveFrom: conflict.effectiveFrom,
        effectiveTo: conflict.effectiveTo,
      ),
    );
    final newPrice = MoneyFormatter.format(
      amountMinor: newPriceMinor,
      currencyCode: currencyCode,
    );
    final newEff = effectiveText(
      EffectivePeriodDto(effectiveFrom: newFrom, effectiveTo: newTo),
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _RuleCompareRow(
                tag: oldLook.label,
                tone: VComponentTone.neutral,
                price: oldPrice,
                effective: oldEff,
                isOld: true,
              ),
              _RuleCompareRow(
                tag: 'Giá mới',
                tone: VComponentTone.success,
                price: newPrice,
                effective: newEff,
                isOld: false,
              ),
            ],
          ),
          Container(
            width: 24, // t4.css:598
            height: 24, // t4.css:598
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: colors.borderDefault),
            ),
            child: Center(
              child: RotatedBox(
                quarterTurns: 1,
                child: VIcon(
                  icon: VIcons.arrowRight,
                  size: 16, // t4.css:598
                  color: colors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RuleCompareRow extends StatelessWidget {
  const _RuleCompareRow({
    required this.tag,
    required this.tone,
    required this.price,
    required this.effective,
    required this.isOld,
  });

  final String tag;
  final VComponentTone tone;
  final String price;
  final String effective;
  final bool isOld;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final decoration = isOld ? TextDecoration.lineThrough : TextDecoration.none;

    return Container(
      color: isOld ? VColors.neutral50 : colors.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: 16, // t4.css:591
        vertical: 12, // t4.css:591
      ),
      child: Row(
        children: [
          SizedBox(
            width: 120, // t4.css:591
            child: Align(
              alignment: Alignment.centerLeft,
              child: VBadge(
                label: tag,
                tone: tone,
                isSmall: true,
              ),
            ),
          ),
          const SizedBox(width: 12), // t4.css:591
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  price,
                  style: VTypography.monoNumeric.copyWith(
                    fontSize: 14, // t4.css:593
                    height: 22 / 14, // t4.css:593
                    fontWeight: FontWeight.w700,
                    color: isOld ? colors.textMuted : colors.textPrimary,
                    decoration: decoration,
                    decorationColor: colors.textMuted,
                  ),
                ),
                Text(
                  'Hiệu lực: $effective',
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                    color: isOld ? colors.textMuted : colors.textSecondary,
                    decoration: decoration,
                    decorationColor: colors.textMuted,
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
