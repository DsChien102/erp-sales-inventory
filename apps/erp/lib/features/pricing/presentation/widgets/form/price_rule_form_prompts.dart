import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../routing/pricing_subroute_page.dart';
import '../price_rule_leave_form_dialog.dart';
import '../price_rule_overwrite_confirm_dialog.dart';
import '../price_rule_save_confirm_sheet.dart';
import 'price_rule_effective_to_dialog.dart';
import 'price_rule_effective_to_sheet.dart';
import 'price_rule_leave_dialog.dart';
import 'price_rule_overwrite_dialog.dart';
import 'price_rule_save_confirm_dialog.dart';

Color _dialogBarrier() => VColors.neutral900.withValues(alpha: 0.48);

bool _isWideDialog(BuildContext context) =>
    PricingSubrouteScope.maybeOf(context)?.isDialog ?? false;

/// Hỏi xác nhận rời form: hộp web (Q21) hoặc sheet iPhone cũ (Q23).
Future<bool> confirmPriceRuleLeave(BuildContext context) async {
  if (_isWideDialog(context)) {
    final result = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      barrierColor: _dialogBarrier(),
      builder: (_) => const PriceRuleLeaveDialog(),
    );
    return result ?? false;
  }
  return showPriceRuleLeaveFormDialog(context);
}

/// Hỏi xác nhận tự động ghi đè giá trùng: hộp so sánh web (Q20) hoặc sheet iPhone cũ (Q23).
Future<bool> confirmPriceRuleOverwrite(
  BuildContext context, {
  required PriceRuleOverwriteSummary summary,
}) async {
  if (_isWideDialog(context)) {
    final result = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      barrierColor: _dialogBarrier(),
      builder: (_) => PriceRuleOverwriteDialog(summary: summary),
    );
    return result ?? false;
  }
  return showPriceRuleOverwriteConfirmDialog(context);
}

/// Hỏi xác nhận lưu thay đổi khi sửa: hộp 2 thẻ web (Q22) hoặc sheet iPhone cũ (Q23).
Future<({bool confirmed, String? changeReason})?> confirmPriceRuleSave(
  BuildContext context, {
  required String oldPriceLabel,
  required String newPriceLabel,
  required String oldFromLabel,
  required String newFromLabel,
  required String oldToLabel,
  required String newToLabel,
  required bool showOverwriteWarning,
}) {
  if (_isWideDialog(context)) {
    return showDialog<({bool confirmed, String? changeReason})>(
      context: context,
      useRootNavigator: true,
      barrierColor: _dialogBarrier(),
      builder: (_) => PriceRuleSaveConfirmDialog(
        oldPriceLabel: oldPriceLabel,
        newPriceLabel: newPriceLabel,
        oldFromLabel: oldFromLabel,
        newFromLabel: newFromLabel,
        oldToLabel: oldToLabel,
        newToLabel: newToLabel,
        showOverwriteWarning: showOverwriteWarning,
      ),
    );
  }
  return PriceRuleSaveConfirmSheet.show(
    context: context,
    oldPriceLabel: oldPriceLabel,
    newPriceLabel: newPriceLabel,
    oldFromLabel: oldFromLabel,
    newFromLabel: newFromLabel,
    oldToLabel: oldToLabel,
    newToLabel: newToLabel,
    showOverwriteWarning: showOverwriteWarning,
  );
}

/// Chọn "Đến ngày": hộp có lịch web (Q19) hoặc sheet iPhone cũ (Q23).
Future<({bool unlimited, DateTime? date})?> pickPriceRuleEffectiveTo(
  BuildContext context, {
  DateTime? current,
  required DateTime minDate,
}) {
  if (_isWideDialog(context)) {
    return showDialog<({bool unlimited, DateTime? date})>(
      context: context,
      useRootNavigator: true,
      barrierColor: _dialogBarrier(),
      builder: (_) => PriceRuleEffectiveToDialog(
        current: current,
        minDate: minDate,
      ),
    );
  }
  return showPriceRuleEffectiveToSheet(
    context,
    current: current,
    minDate: minDate,
  );
}
