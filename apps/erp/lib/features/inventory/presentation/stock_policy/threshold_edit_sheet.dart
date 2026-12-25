import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stock/stock_indicator_rules.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_cubit.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_rules.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_state.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_view.dart';
import 'package:erp/features/inventory/presentation/stock/stock_indicator_badge.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_fields.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_rulers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../patterns/inventory_meta_text.dart';

/// Sheet sửa ngưỡng một SP trên iPhone `.t7tem` (Q15, Q23, `t7.css:2657-2690`).
class ThresholdEditSheet extends StatefulWidget {
  const ThresholdEditSheet({
    super.key,
    required this.cubit,
    required this.product,
  });

  final StockPolicyCubit cubit;
  final StockPolicyProduct product;

  static Future<bool?> show(
    BuildContext context, {
    required StockPolicyCubit cubit,
    required StockPolicyProduct product,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.vColors.background, // t7.css:2657
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(VRadius.sheet)),
      ),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: ThresholdEditSheet(cubit: cubit, product: product),
      ),
    );
  }

  @override
  State<ThresholdEditSheet> createState() => _ThresholdEditSheetState();
}

class _ThresholdEditSheetState extends State<ThresholdEditSheet> {
  late final TextEditingController _thresholdController;
  late final TextEditingController _targetController;

  @override
  void initState() {
    super.initState();
    _thresholdController = TextEditingController(
      text: widget.product.threshold?.toString() ?? '',
    );
    _targetController = TextEditingController(
      text: widget.product.target?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _thresholdController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final ok = await widget.cubit.saveSingle(
      widget.product.productId,
      _thresholdController.text,
      _targetController.text,
    );
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final p = widget.product;

    return BlocBuilder<StockPolicyCubit, StockPolicyState>(
      builder: (context, state) {
        final tText = _thresholdController.text;
        final gText = _targetController.text;
        final err = thresholdRowError(tText, gText, configured: p.configured);
        final blocked = singleBlocked(tText, gText, configured: p.configured);
        final oldIndicators = stockIndicators(
          available: p.available,
          threshold: p.threshold,
          hasExpired: p.hasExpired,
          hasNearExpiry: p.hasNearExpiry,
        );
        final previewLabel = blocked
            ? null
            : thresholdPreviewLabel(p, threshold: int.parse(tText.trim()));

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // components.css:879 (.sheet-handle)
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(top: 2, bottom: 14),
                    decoration: BoxDecoration(
                      color: VColors.neutral300,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                // .t7tem-head (t7.css:2658-2663)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              style: VTypography.headingH3.copyWith(
                                fontSize: 20, // t7.css:2659
                                height: 26 / 20,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              joinMeta([p.code, 'Khả dụng ${formatQuantity(p.available.toDouble())} ${p.uom}']),
                              style: VTypography.bodySmall.copyWith(
                                fontSize: 13, // t7.css:2660
                                height: 18 / 13,
                                fontWeight: FontWeight.w400,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Transform.translate(
                        offset: const Offset(8, -4), // t7.css:2662
                        child: Tooltip(
                          message: 'Đóng',
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.of(context).pop(false),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: VColors.neutral200,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: VIcon(
                                  icon: VIcons.close,
                                  size: 18,
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.status == StockPolicyStatus.conflict ||
                          state.saveError != null) ...[
                        PolicySaveAlerts(
                          state: state,
                          onReload: widget.cubit.reloadKeepingView,
                        ),
                        const SizedBox(height: 12),
                      ],
                      ThresholdDotRuler(
                        available: p.available,
                        thresholdText: tText,
                        targetText: gText,
                        targetValid: err == null,
                        factor: 1.25, // policy.js:168
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ngưỡng cảnh báo',
                                  style: VTypography.caption.copyWith(
                                    fontSize: 12,
                                    height: 16 / 12,
                                    fontWeight: FontWeight.w600,
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                PolicyNumberField(
                                  fieldKey: const Key('sheet_threshold_field'),
                                  controller: _thresholdController,
                                  unit: p.uom,
                                  semanticLabel: 'Ngưỡng cảnh báo',
                                  onChanged: (_) => setState(() {}),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Mức tồn mục tiêu',
                                  style: VTypography.caption.copyWith(
                                    fontSize: 12,
                                    height: 16 / 12,
                                    fontWeight: FontWeight.w600,
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                PolicyNumberField(
                                  fieldKey: const Key('sheet_target_field'),
                                  controller: _targetController,
                                  unit: p.uom,
                                  error: err != null,
                                  semanticLabel: 'Mức tồn mục tiêu',
                                  onChanged: (_) => setState(() {}),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (err != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                          child: Text(
                            err,
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 16 / 12,
                              fontWeight: FontWeight.w400,
                              color: c.danger,
                            ),
                          ),
                        ),
                      if (previewLabel != null) ...[
                        const SizedBox(height: 12),
                        PolicyAfterCard(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Sau khi lưu',
                                style: VTypography.bodySmall.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: c.textSecondary,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  StockIndicatorBadge(indicators: oldIndicators),
                                  const SizedBox(width: 6),
                                  VIcon(
                                    icon: VIcons.arrowRight,
                                    size: 14,
                                    color: c.textMuted,
                                  ),
                                  const SizedBox(width: 6),
                                  PolicyAfterChip(label: previewLabel),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: VButton(
                    key: const Key('sheet_save_btn'),
                    label: 'Lưu',
                    fullWidth: true,
                    isLoading: state.saving,
                    onPressed:
                        (!blocked && !state.saving && !state.readOnly)
                            ? _save
                            : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
