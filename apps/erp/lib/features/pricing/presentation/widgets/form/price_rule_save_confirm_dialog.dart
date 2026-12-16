import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pricing_dialog_frame.dart';

/// Hộp xác nhận lưu thay đổi (hai thẻ) cho web (`form-web.js:124-139`, `t4.css:615-634`, T4-F3 Q22).
class PriceRuleSaveConfirmDialog extends StatefulWidget {
  const PriceRuleSaveConfirmDialog({
    super.key,
    required this.oldPriceLabel,
    required this.newPriceLabel,
    required this.oldFromLabel,
    required this.newFromLabel,
    required this.oldToLabel,
    required this.newToLabel,
    required this.showOverwriteWarning,
  });

  static const int maxReasonLength = 200;

  final String oldPriceLabel;
  final String newPriceLabel;
  final String oldFromLabel;
  final String newFromLabel;
  final String oldToLabel;
  final String newToLabel;
  final bool showOverwriteWarning;

  @override
  State<PriceRuleSaveConfirmDialog> createState() =>
      _PriceRuleSaveConfirmDialogState();
}

class _PriceRuleSaveConfirmDialogState
    extends State<PriceRuleSaveConfirmDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final fromChanged = widget.oldFromLabel != widget.newFromLabel;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(16),
      child: PricingDialogFrame(
        key: const Key('price_rule_save_confirm_dialog'),
        title: 'Lưu thay đổi?',
        subtitle: 'Bạn có chắc muốn cập nhật giá riêng này?',
        width: 520, // t4.css:615
        alignHeaderTop: true, // t4.css:616
        onClose: () => Navigator.of(context).pop(null),
        bodyPadding: const EdgeInsets.fromLTRB(24, 16, 24, 20), // t4.css:618
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _SaveCompareCard(
                      label: 'Hiện tại',
                      price: widget.oldPriceLabel,
                      fromLabel: fromChanged ? widget.oldFromLabel : null,
                      toLabel: widget.oldToLabel,
                      isNew: false,
                    ),
                  ),
                  const SizedBox(width: 8), // t4.css:619
                  SizedBox(
                    width: 28, // t4.css:619
                    child: Center(
                      child: VIcon(
                        icon: VIcons.arrowRight,
                        size: 20, // t4.css:627
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8), // t4.css:619
                  Expanded(
                    child: _SaveCompareCard(
                      label: 'Sau khi lưu',
                      price: widget.newPriceLabel,
                      fromLabel: fromChanged ? widget.newFromLabel : null,
                      toLabel: widget.newToLabel,
                      isNew: true,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.showOverwriteWarning) ...[
              const SizedBox(height: 16), // t4.css:618
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, // t4.css:599
                  vertical: 10, // t4.css:599
                ),
                decoration: BoxDecoration(
                  color: VColors.neutral50,
                  borderRadius: BorderRadius.circular(VRadius.input),
                ),
                child: Text.rich(
                  TextSpan(
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                    children: [
                      TextSpan(
                        text: 'Lưu ý tự động ghi đè.',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary, // t4.css:629
                        ),
                      ),
                      const TextSpan(
                        text:
                            ' Cập nhật thời gian hiệu lực này sẽ tự động ghi đè giá riêng đang áp dụng trùng khoảng thời gian (nếu có).',
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16), // t4.css:618
            VField(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const VFieldLabel('Lý do thay đổi (không bắt buộc)'),
                  Container(
                    constraints: const BoxConstraints(
                      minHeight: 68, // ds.js:289 (2*22 + 24)
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(VRadius.input),
                      border: Border.all(color: colors.borderInput),
                    ),
                    child: TextField(
                      controller: _reasonController,
                      minLines: 2,
                      maxLines: 3,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(
                          PriceRuleSaveConfirmDialog.maxReasonLength,
                        ),
                      ],
                      style: VTypography.bodyDefault.copyWith(
                        color: colors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: 'Nhập lý do thay đổi...',
                        hintStyle: VTypography.bodyDefault.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4), // t4.css:628
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _reasonController,
              builder: (context, value, _) => Text(
                '${value.text.characters.length}/${PriceRuleSaveConfirmDialog.maxReasonLength}',
                textAlign: TextAlign.right,
                style: VTypography.caption.copyWith(
                  height: 18 / 12, // t4.css:628
                  fontWeight: FontWeight.w600,
                  color: colors.textMuted,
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
                onPressed: () => Navigator.of(context).pop(null),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 40,
              child: VButton(
                label: 'Lưu thay đổi',
                variant: VButtonVariant.primary,
                onPressed: () {
                  final raw = _reasonController.text.trim();
                  Navigator.of(context).pop((
                    confirmed: true,
                    changeReason: raw.isEmpty ? null : raw,
                  ));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveCompareCard extends StatelessWidget {
  const _SaveCompareCard({
    required this.label,
    required this.price,
    this.fromLabel,
    required this.toLabel,
    required this.isNew,
  });

  final String label;
  final String price;
  final String? fromLabel;
  final String toLabel;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14, // t4.css:620
        vertical: 12, // t4.css:620
      ),
      decoration: BoxDecoration(
        color: isNew ? colors.surfaceBrand : VColors.neutral50,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(
          color: isNew ? colors.borderBrand : colors.borderDefault,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: VTypography.caption.copyWith(
              height: 18 / 12, // t4.css:621
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2), // t4.css:620
          Text(
            price,
            style: VTypography.monoNumeric.copyWith(
              fontSize: 20, // t4.css:622
              height: 30 / 20, // t4.css:622
              fontWeight: FontWeight.w700,
              color: isNew ? colors.textBrand : colors.textSecondary,
            ),
          ),
          if (fromLabel != null) ...[
            const SizedBox(height: 2), // t4.css:620
            Text(
              'Từ ngày: $fromLabel',
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w500,
                color: isNew ? colors.textPrimary : colors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 2), // t4.css:620
          Text(
            'Đến ngày: $toLabel',
            style: VTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w500,
              color: isNew ? colors.textPrimary : colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
