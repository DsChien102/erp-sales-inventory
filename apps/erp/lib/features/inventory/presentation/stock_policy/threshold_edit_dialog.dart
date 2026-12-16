import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stock/stock_indicator_rules.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_cubit.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_rules.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_state.dart';
import 'package:erp/features/inventory/presentation/patterns/k7_edit_cell.dart';
import 'package:erp/features/inventory/presentation/stock/stock_indicator_badge.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_fields.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_rulers.dart';
import 'package:flutter/material.dart';

/// Nội dung hộp sửa ngưỡng 560 web bên trong `InventorySubroutePage` (Q13, Q15, Q20, Q28).
class ThresholdEditDialog extends StatelessWidget {
  const ThresholdEditDialog({
    super.key,
    required this.cubit,
    required this.state,
    required this.product,
    required this.initialName,
    required this.thresholdController,
    required this.targetController,
    required this.thresholdFocusNode,
    required this.onChanged,
    required this.onSave,
    required this.onRequestClose,
  });

  final StockPolicyCubit cubit;
  final StockPolicyState state;
  final StockPolicyProduct? product;
  final String? initialName;
  final TextEditingController thresholdController;
  final TextEditingController targetController;
  final FocusNode thresholdFocusNode;
  final VoidCallback onChanged;
  final VoidCallback onSave;
  final VoidCallback onRequestClose;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;

    if (state.status == StockPolicyStatus.loading && state.snapshot == null) {
      return PolicyDialogFrame(
        title: initialName ?? '',
        body: [
          for (var i = 0; i < 3; i++)
            const VSkeleton(height: 48, borderRadius: 8),
        ],
        footer: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            VButton(
              variant: VButtonVariant.secondary,
              label: 'Huỷ',
              onPressed: onRequestClose,
            ),
            const SizedBox(width: 8),
            const VButton(
              label: 'Lưu',
              onPressed: null,
            ),
          ],
        ),
        onClose: onRequestClose,
      );
    }

    if (state.status == StockPolicyStatus.loadError) {
      return PolicyDialogFrame(
        title: initialName ?? '',
        body: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
            child: Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c.dangerBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: VIcon(
                      icon: VIcons.error,
                      size: 20,
                      color: c.danger,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Không thể tải chính sách',
                  textAlign: TextAlign.center,
                  style: VTypography.headingH3.copyWith(
                    fontSize: 16,
                    height: 24 / 16,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  state.saveError?.userMessage() ??
                      'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.',
                  textAlign: TextAlign.center,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w400,
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                VButton(
                  variant: VButtonVariant.secondary,
                  label: 'Thử lại',
                  onPressed: cubit.reload,
                ),
              ],
            ),
          ),
        ],
        footer: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            VButton(
              variant: VButtonVariant.secondary,
              label: 'Đóng',
              onPressed: onRequestClose,
            ),
          ],
        ),
        onClose: onRequestClose,
      );
    }

    final p = product;
    if (p == null) {
      return const SizedBox.shrink();
    }

    final tText = thresholdController.text;
    final gText = targetController.text;
    final err = thresholdRowError(tText, gText, configured: p.configured);
    final blocked = singleBlocked(tText, gText, configured: p.configured);
    final tNum = tText.trim().isEmpty ? null : int.tryParse(tText.trim());
    final gNum = gText.trim().isEmpty ? null : int.tryParse(gText.trim());

    final oldIndicators = stockIndicators(
      available: p.available,
      threshold: p.threshold,
      hasExpired: p.hasExpired,
      hasNearExpiry: p.hasNearExpiry,
    );
    final newIndicators = blocked
        ? oldIndicators
        : stockIndicators(
            available: p.available,
            threshold: tNum,
            hasExpired: p.hasExpired,
            hasNearExpiry: p.hasNearExpiry,
          );

    final canSave = !blocked && !state.saving && !state.readOnly;

    final body = <Widget>[
      if (state.status == StockPolicyStatus.conflict || state.saveError != null)
        PolicySaveAlerts(
          state: state,
          onReload: cubit.reloadKeepingView,
        ),
      // .t7pwd-now-row (t7.css:738-739)
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                formatQuantity(p.available.toDouble()),
                style: TextStyle(
                  fontFamily: VTypography.monoFontFamily,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontSize: 28, // t7.css:739
                  height: 40 / 28,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '${p.uom} khả dụng',
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14, // t7.css:738
                  height: 20 / 14,
                  fontWeight: FontWeight.w400,
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
          StockIndicatorBadge(indicators: oldIndicators),
        ],
      ),
      ThresholdTrackRuler(
        available: p.available,
        threshold: tNum,
        target: gNum,
        targetValid: err == null,
        uom: p.uom,
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ngưỡng cảnh báo',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13, // t7.css:752
                    height: 20 / 13,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                K7EditCell(
                  key: const Key('threshold_dialog_threshold_field'),
                  value: tText,
                  unit: p.uom,
                  focusNode: thresholdFocusNode,
                  enabled: !state.saving && !state.readOnly,
                  semanticLabel: 'Ngưỡng cảnh báo',
                  onChanged: (v) {
                    if (thresholdController.text != v) {
                      thresholdController.text = v;
                    }
                    onChanged();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 12), // t7.css:750
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mức tồn mục tiêu',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13, // t7.css:752
                    height: 20 / 13,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                K7EditCell(
                  key: const Key('threshold_dialog_target_field'),
                  value: gText,
                  unit: p.uom,
                  errorText: err,
                  enabled: !state.saving && !state.readOnly,
                  semanticLabel: 'Mức tồn mục tiêu',
                  onChanged: (v) {
                    if (targetController.text != v) {
                      targetController.text = v;
                    }
                    onChanged();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      if (!blocked)
        PolicyAfterBox(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Chỉ báo sau khi lưu',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13, // t7.css:754
                    height: 20 / 13,
                    fontWeight: FontWeight.w400,
                    color: c.textSecondary,
                  ),
                ),
              ),
              StockIndicatorBadge(indicators: oldIndicators),
              const SizedBox(width: 8),
              VIcon(
                icon: VIcons.arrowRight,
                size: 16, // t7.css:756
                color: c.textMuted,
              ),
              const SizedBox(width: 8),
              StockIndicatorBadge(indicators: newIndicators),
            ],
          ),
        ),
    ];

    return PolicyDialogFrame(
      title: p.name,
      subtitle: p.code,
      body: body,
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          VButton(
            variant: VButtonVariant.secondary,
            label: 'Huỷ',
            onPressed: state.saving ? null : onRequestClose,
          ),
          const SizedBox(width: 8),
          VButton(
            key: const Key('threshold_dialog_save_btn'),
            label: 'Lưu',
            isLoading: state.saving,
            onPressed: canSave ? onSave : null,
          ),
        ],
      ),
      onClose: onRequestClose,
    );
  }
}
