import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Sheet "Đến ngày" cũ cho iPhone (chuyển từ `price_rule_form_body.dart`, giữ nguyên hình — T4-F3 Q23).
Future<({bool unlimited, DateTime? date})?> showPriceRuleEffectiveToSheet(
  BuildContext context, {
  DateTime? current,
  required DateTime minDate,
}) async {
  final action = await showVBottomSheet<String>(
    context: context,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        VSpacing.space4,
        VSpacing.space2,
        VSpacing.space4,
        VSpacing.space4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VText(
            'Đến ngày',
            variant: VTextVariant.headingH4,
            textAlign: TextAlign.center,
          ),
          const VGap.md(),
          VButton(
            label: 'Chọn ngày cụ thể',
            variant: VButtonVariant.secondary,
            fullWidth: true,
            onPressed: () => Navigator.of(context).pop('pick'),
          ),
          const VGap.sm(),
          VButton(
            label: 'Không giới hạn',
            variant: VButtonVariant.primary,
            fullWidth: true,
            onPressed: () => Navigator.of(context).pop('clear'),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted) return null;
  if (action == 'clear') {
    return (unlimited: true, date: null);
  }
  if (action == 'pick') {
    final firstDate = DateTime.utc(minDate.year, minDate.month, minDate.day);
    final preferred = current == null
        ? firstDate
        : DateTime.utc(current.year, current.month, current.day);
    final initialDate = preferred.isBefore(firstDate) ? firstDate : preferred;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      return (
        unlimited: false,
        date: DateTime.utc(picked.year, picked.month, picked.day),
      );
    }
  }
  return null;
}
