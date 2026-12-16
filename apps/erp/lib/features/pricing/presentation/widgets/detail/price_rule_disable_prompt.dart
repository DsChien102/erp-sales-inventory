import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/formatting/money_formatter.dart';
import '../../../data/models.dart';
import '../../../logic/price_rule_detail_cubit.dart';
import 'price_rule_detail_prompts.dart';

/// Lời nhắc tắt giá riêng dùng chung cho iPhone sheet và web hộp 480 (T4-F5 Q16).
class PriceRuleDisablePrompt extends StatefulWidget {
  const PriceRuleDisablePrompt({
    super.key,
    required this.rule,
    required this.cubit,
    required this.dialog,
  });

  final CustomerPriceRuleDetailDto rule;
  final PriceRuleDetailCubit cubit;
  final bool dialog;

  @override
  State<PriceRuleDisablePrompt> createState() => _PriceRuleDisablePromptState();
}

class _PriceRuleDisablePromptState extends State<PriceRuleDisablePrompt> {
  final _reasonController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _onDisable() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    final trimmed = _reasonController.text.trim();
    final result = await widget.cubit.disableRule(
      ruleId: widget.rule.id,
      expectedVersion: widget.rule.version,
      reason: trimmed.isEmpty ? null : trimmed,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    Navigator.of(context).pop(
      result != null
          ? PriceRulePromptOutcome.done
          : PriceRulePromptOutcome.failed,
    );
  }

  String _formatMoney(MoneyDto money) {
    final formatted = MoneyFormatter.format(
      amountMinor: money.amountMinor,
      currencyCode: money.currencyCode,
    );
    return '$formatted / ${widget.rule.productUnit.unitName}';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_submitting,
      child: widget.dialog
          ? _buildDialog(context)
          : _buildSheet(context),
    );
  }

  Widget _buildSheet(BuildContext context) {
    final colors = context.vColors;
    final rule = widget.rule;
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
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
              Center(
                child: VIconBox(
                  icon: VIcons.warning,
                  size: 56,
                  iconSize: 28,
                  tone: VComponentTone.danger,
                  isCircular: true,
                ),
              ),
              const VGap.md(),
              VText(
                'Tắt giá riêng?',
                variant: VTextVariant.headingH3,
                textAlign: TextAlign.center,
              ),
              const VGap.xs(),
              VText(
                'Giá riêng sẽ không còn áp dụng cho đơn hàng mới. Lịch sử vẫn được giữ lại.',
                variant: VTextVariant.bodySmall,
                color: colors.textSecondary,
                textAlign: TextAlign.center,
              ),
              const VGap.md(),
              VCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VText(
                      rule.customer.displayName,
                      variant: VTextVariant.bodyDefault,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const VGap.xs(),
                    VText(
                      '${rule.productUnit.productName} · ${rule.productUnit.unitName}',
                      variant: VTextVariant.bodySmall,
                      color: colors.textSecondary,
                    ),
                    const VGap.xs(),
                    VText(
                      _formatMoney(rule.price),
                      variant: VTextVariant.monoNumeric,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const VGap.md(),
              VField(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const VFieldLabel('Lý do tắt (không bắt buộc)'),
                    VTextArea(
                      key: const Key('input_price_rule_disable_reason'),
                      controller: _reasonController,
                      maxLines: 2,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(500),
                      ],
                    ),
                  ],
                ),
              ),
              const VGap.md(),
              Row(
                children: [
                  Expanded(
                    child: VButton(
                      key: const Key('btn_price_rule_disable_cancel'),
                      label: 'Giữ giá riêng',
                      variant: VButtonVariant.secondary,
                      fullWidth: true,
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(
                              context,
                            ).pop(PriceRulePromptOutcome.cancelled),
                    ),
                  ),
                  const VGap.horizontalMd(),
                  Expanded(
                    child: VButton(
                      key: const Key('btn_price_rule_disable_confirm'),
                      label: _submitting ? 'Đang tắt...' : 'Tắt giá riêng',
                      variant: VButtonVariant.primary,
                      tone: VComponentTone.danger,
                      fullWidth: true,
                      onPressed: _submitting ? null : _onDisable,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialog(BuildContext context) {
    final colors = context.vColors;
    final rule = widget.rule;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: 'Tắt giá riêng',
      child: Container(
        key: const Key('price_rule_disable_dialog'),
        width: 480, // t4.css:705
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(VRadius.sheet),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 16), // t4.css:705
              blurRadius: 32, // t4.css:705
              color: VColors.neutral900.withValues(alpha: 0.16), // t4.css:705
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20), // t4.css:705
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44, // t4.css:708
                  height: 44, // t4.css:708
                  decoration: BoxDecoration(
                    color: colors.dangerBg,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: VIcon(
                      icon: VIcons.warning,
                      size: 22, // t4.css:708
                      color: colors.danger,
                    ),
                  ),
                ),
                const SizedBox(width: 16), // t4.css:705
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Tắt giá riêng?',
                          style: VTypography.headingH3.copyWith(
                            height: 26 / 18, // t4.css:710
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4), // t4.css:711 (gap 12 - 8)
                      Text(
                        'Giá riêng sẽ không còn áp dụng cho đơn hàng mới. Lịch sử vẫn được giữ lại.',
                        style: VTypography.bodyDefault.copyWith(
                          height: 22 / 14, // t4.css:711
                          fontWeight: FontWeight.w500,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12), // t4.css:709
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14, // t4.css:712
                          vertical: 12, // t4.css:712
                        ),
                        decoration: BoxDecoration(
                          color: VColors.neutral50,
                          border: Border.all(color: colors.borderDefault),
                          borderRadius: BorderRadius.circular(VRadius.card),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rule.customer.displayName,
                                    style: VTypography.bodyDefault.copyWith(
                                      height: 22 / 14, // t4.css:714
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${rule.productUnit.productName} · ${rule.productUnit.unitName}',
                                    style: VTypography.bodySmall.copyWith(
                                      height: 20 / 13, // t4.css:715
                                      fontWeight: FontWeight.w500,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12), // t4.css:712
                            Text(
                              _formatMoney(rule.price),
                              maxLines: 1,
                              style: VTypography.bodyDefaultMono.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12), // t4.css:709
                      VField(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const VFieldLabel('Lý do tắt (không bắt buộc)'),
                            VTextArea(
                              key: const Key('input_price_rule_disable_reason'),
                              controller: _reasonController,
                              maxLines: 2,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(500),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16), // t4.css:709 + 717
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: VButton(
                              key: const Key('btn_price_rule_disable_cancel'),
                              label: 'Giữ giá riêng',
                              variant: VButtonVariant.secondary,
                              onPressed: _submitting
                                  ? null
                                  : () => Navigator.of(
                                      context,
                                    ).pop(PriceRulePromptOutcome.cancelled),
                            ),
                          ),
                          const SizedBox(width: 8), // t4.css:717
                          Flexible(
                            child: VButton(
                              key: const Key('btn_price_rule_disable_confirm'),
                              label: _submitting
                                  ? 'Đang tắt...'
                                  : 'Tắt giá riêng',
                              variant: VButtonVariant.primary,
                              tone: VComponentTone.danger,
                              onPressed: _submitting ? null : _onDisable,
                            ),
                          ),
                        ],
                      ),
                    ],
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
