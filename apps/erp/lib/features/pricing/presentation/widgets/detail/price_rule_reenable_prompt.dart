import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/price_rule_detail_cubit.dart';
import '../../../logic/price_rule_detail_view.dart';
import 'price_rule_detail_prompts.dart';

/// Lời nhắc bật lại giá riêng dùng chung cho iPhone sheet và web hộp 480 (T4-F5 Q17).
class PriceRuleReenablePrompt extends StatefulWidget {
  const PriceRuleReenablePrompt({
    super.key,
    required this.rule,
    required this.cubit,
    required this.dialog,
  });

  final CustomerPriceRuleDetailDto rule;
  final PriceRuleDetailCubit cubit;
  final bool dialog;

  @override
  State<PriceRuleReenablePrompt> createState() =>
      _PriceRuleReenablePromptState();
}

class _PriceRuleReenablePromptState extends State<PriceRuleReenablePrompt> {
  bool _isLoadingPrecheck = true;
  bool _isSubmitting = false;
  bool _acknowledgeFloorWarning = false;
  CustomerPriceRuleReenablePrecheckDto? _precheck;
  String? _precheckError;

  @override
  void initState() {
    super.initState();
    _runPrecheck();
  }

  Future<void> _runPrecheck() async {
    setState(() {
      _isLoadingPrecheck = true;
      _precheckError = null;
      _precheck = null;
      _acknowledgeFloorWarning = false;
    });

    final result = await widget.cubit.precheckReenable(
      ruleId: widget.rule.id,
      expectedVersion: widget.rule.version,
    );

    if (!mounted) return;

    if (result == null) {
      setState(() {
        _isLoadingPrecheck = false;
        _precheckError =
            widget.cubit.actionErrorMessage ??
            'Không thể kiểm tra điều kiện bật lại.';
      });
      return;
    }

    setState(() {
      _isLoadingPrecheck = false;
      _precheck = result;
    });
  }

  bool get _hasFloorWarning =>
      _precheck?.validationOutcome.outcome == 'warning' &&
      _precheck!.validationOutcome.warningCodes.contains('below_floor_price');

  bool get _isBlocked => _precheck?.validationOutcome.outcome == 'blocked';

  bool get _offersEdit =>
      _precheck != null &&
      priceRuleReenableOffersEdit(
        _precheck!.validationOutcome,
        widget.rule.availableActions,
      );

  bool get _canConfirm =>
      !_isLoadingPrecheck &&
      !_isSubmitting &&
      _precheck != null &&
      !_isBlocked &&
      (!_hasFloorWarning || _acknowledgeFloorWarning);

  Future<void> _onReenable() async {
    final precheck = _precheck;
    if (precheck == null || !_canConfirm) return;

    setState(() => _isSubmitting = true);
    final result = await widget.cubit.reenableRule(
      ruleId: widget.rule.id,
      expectedVersion: precheck.ruleVersion,
      precheckToken: precheck.precheckToken,
      acknowledgeFloorWarning: _hasFloorWarning && _acknowledgeFloorWarning,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    Navigator.of(context).pop(
      result != null
          ? PriceRulePromptOutcome.done
          : PriceRulePromptOutcome.failed,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: widget.dialog ? _buildDialog(context) : _buildSheet(context),
    );
  }

  Widget _buildSheet(BuildContext context) {
    final colors = context.vColors;
    final rule = widget.rule;
    final to = rule.effectivePeriod.effectiveTo;

    if (_isLoadingPrecheck) {
      return const Material(
        color: Colors.transparent,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(VSpacing.space4),
            child: VSkeletonScope(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VSkeleton(width: double.infinity, height: 56),
                  VGap.md(),
                  VSkeleton(width: double.infinity, height: 120),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_precheckError != null) {
      return Material(
        color: Colors.transparent,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(VSpacing.space4),
            child: VEmptyState(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VEmptyHeader(
                    children: [
                      const VEmptyMedia(icon: VIcons.error),
                      const VEmptyTitle('Không thể kiểm tra'),
                      VEmptyDescription(_precheckError!),
                    ],
                  ),
                  VEmptyContent(
                    child: VButton(
                      key: const Key('btn_price_rule_reenable_retry'),
                      label: 'Thử lại',
                      onPressed: _runPrecheck,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final precheck = _precheck!;
    final blockedMessage = _isBlocked
        ? widget.cubit.messageForPrecheckBlocked(precheck.validationOutcome)
        : null;

    return Material(
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            VSpacing.space4,
            VSpacing.space2,
            VSpacing.space4,
            VSpacing.space5,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: VIconBox(
                  icon: _isBlocked ? VIcons.warning : VIcons.success,
                  size: 56,
                  iconSize: 28,
                  tone: _isBlocked
                      ? VComponentTone.danger
                      : VComponentTone.success,
                  isCircular: true,
                ),
              ),
              const VGap.md(),
              VText(
                _isBlocked ? 'Không thể bật lại' : 'Bật lại giá riêng?',
                variant: VTextVariant.headingH3,
                textAlign: TextAlign.center,
              ),
              const VGap.xs(),
              VText(
                _isBlocked
                    ? blockedMessage!
                    : 'Giá riêng sẽ được áp dụng lại nếu còn trong thời gian hiệu lực.',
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
                    const VGap.sm(),
                    _MetaRow(
                      label: 'Hiệu lực từ',
                      value: VDateTime.date(rule.effectivePeriod.effectiveFrom),
                    ),
                    _MetaRow(
                      label: 'Đến ngày',
                      value: to == null ? 'Không giới hạn' : VDateTime.date(to),
                    ),
                  ],
                ),
              ),
              if (_hasFloorWarning) ...[
                const VGap.md(),
                const VBanner(
                  tone: VComponentTone.warning,
                  title: 'Giá dưới giá sàn',
                  description:
                      'Giá riêng thấp hơn giá sàn hiện tại. Bạn cần xác nhận trước khi bật lại.',
                ),
                const VGap.sm(),
                VCheckbox(
                  key: const Key('chk_price_rule_reenable_ack'),
                  value: _acknowledgeFloorWarning,
                  label: 'Tôi xác nhận bật lại giá dưới giá sàn',
                  enabled: !_isSubmitting,
                  onChanged: (value) => setState(
                    () => _acknowledgeFloorWarning = value ?? false,
                  ),
                ),
              ] else if (!_isBlocked) ...[
                const VGap.md(),
                const VBanner(
                  tone: VComponentTone.info,
                  title: 'Lưu ý',
                  description:
                      'Bật lại giá riêng này sẽ tự động ghi đè (xoá) giá riêng trùng (nếu có).',
                ),
              ],
              const VGap.md(),
              Row(
                children: [
                  Expanded(
                    child: VButton(
                      key: const Key('btn_price_rule_reenable_cancel'),
                      label: 'Giữ đã tắt',
                      variant: VButtonVariant.secondary,
                      fullWidth: true,
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(
                              context,
                            ).pop(PriceRulePromptOutcome.cancelled),
                    ),
                  ),
                  if (_offersEdit) ...[
                    const VGap.horizontalMd(),
                    Expanded(
                      child: VButton(
                        key: const Key('btn_price_rule_reenable_edit'),
                        label: 'Sửa giá riêng',
                        variant: VButtonVariant.primary,
                        fullWidth: true,
                        onPressed: () => Navigator.of(
                          context,
                        ).pop(PriceRulePromptOutcome.edit),
                      ),
                    ),
                  ] else if (!_isBlocked) ...[
                    const VGap.horizontalMd(),
                    Expanded(
                      child: VButton(
                        key: const Key('btn_price_rule_reenable_confirm'),
                        label: _isSubmitting
                            ? 'Đang bật lại...'
                            : 'Bật lại giá riêng',
                        variant: VButtonVariant.primary,
                        fullWidth: true,
                        onPressed: _canConfirm ? _onReenable : null,
                      ),
                    ),
                  ],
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
    final Widget icon;
    final Widget main;

    if (_isLoadingPrecheck) {
      icon = _DialogIcon(
        bg: colors.successBg,
        fg: colors.primary,
        icon: VIcons.success,
      );
      main = VSkeletonScope(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: 0.6,
                child: VSkeleton(
                  width: double.infinity,
                  height: 26,
                  borderRadius: 6,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: 0.9,
                child: VSkeleton(
                  width: double.infinity,
                  height: 18,
                  borderRadius: 4,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const VSkeleton(
              width: double.infinity,
              height: 104,
              borderRadius: 12,
            ),
            const SizedBox(height: 12),
            const VSkeleton(
              width: double.infinity,
              height: 40,
              borderRadius: 8,
            ),
          ],
        ),
      );
    } else if (_precheckError != null) {
      icon = _DialogIcon(
        bg: colors.dangerBg,
        fg: colors.danger,
        icon: VIcons.error,
      );
      main = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Không thể kiểm tra',
            style: VTypography.headingH3.copyWith(
              height: 26 / 18, // t4.css:726
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4), // t4.css:727
          Text(
            _precheckError!,
            style: VTypography.bodyDefault.copyWith(
              height: 22 / 14, // t4.css:727
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16), // t4.css:725 + 739
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              VButton(
                key: const Key('btn_price_rule_reenable_cancel'),
                label: 'Giữ đã tắt',
                variant: VButtonVariant.secondary,
                onPressed: () => Navigator.of(
                  context,
                ).pop(PriceRulePromptOutcome.cancelled),
              ),
              const SizedBox(width: 8), // t4.css:739
              VButton(
                key: const Key('btn_price_rule_reenable_retry'),
                label: 'Thử lại',
                onPressed: _runPrecheck,
              ),
            ],
          ),
        ],
      );
    } else {
      final precheck = _precheck!;
      final blockedMessage = _isBlocked
          ? widget.cubit.messageForPrecheckBlocked(precheck.validationOutcome)
          : null;
      final rule = widget.rule;
      final to = rule.effectivePeriod.effectiveTo;

      icon = _DialogIcon(
        bg: _isBlocked ? colors.dangerBg : colors.successBg,
        fg: _isBlocked ? colors.danger : colors.primary,
        icon: _isBlocked ? VIcons.warning : VIcons.success,
      );
      main = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              _isBlocked ? 'Không thể bật lại' : 'Bật lại giá riêng?',
              style: VTypography.headingH3.copyWith(
                height: 26 / 18, // t4.css:726
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 4), // t4.css:727
          Text(
            _isBlocked
                ? blockedMessage!
                : 'Giá riêng sẽ được áp dụng lại nếu còn trong thời gian hiệu lực.',
            style: VTypography.bodyDefault.copyWith(
              height: 22 / 14, // t4.css:727
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 12), // t4.css:725
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14, // t4.css:728
              vertical: 12, // t4.css:728
            ),
            decoration: BoxDecoration(
              color: VColors.neutral50,
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(VRadius.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  rule.customer.displayName,
                  style: VTypography.bodyDefault.copyWith(
                    height: 22 / 14, // t4.css:730
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  '${rule.productUnit.productName} · ${rule.productUnit.unitName}',
                  style: VTypography.bodySmall.copyWith(
                    height: 20 / 13, // t4.css:731
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8), // t4.css:728
                Container(
                  padding: const EdgeInsets.only(top: 8), // t4.css:732
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: colors.borderDefault),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _DialogDateCell(
                          label: 'Hiệu lực từ',
                          value: VDateTime.date(
                            rule.effectivePeriod.effectiveFrom,
                          ),
                          mono: true,
                        ),
                      ),
                      const SizedBox(width: 12), // t4.css:732
                      Expanded(
                        child: _DialogDateCell(
                          label: 'Đến ngày',
                          value: to == null
                              ? 'Không giới hạn'
                              : VDateTime.date(to),
                          mono: to != null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_hasFloorWarning) ...[
            const SizedBox(height: 12), // t4.css:725
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12, // t4.css:735
                vertical: 10, // t4.css:735
              ),
              decoration: BoxDecoration(
                color: colors.warningBg,
                borderRadius: BorderRadius.circular(VRadius.input),
              ),
              child: Text.rich(
                TextSpan(
                  style: VTypography.bodySmall.copyWith(
                    height: 20 / 13, // t4.css:735
                    fontWeight: FontWeight.w500,
                    color: colors.textPrimary,
                  ),
                  children: [
                    TextSpan(
                      text: 'Giá dưới giá sàn. ',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colors.warning,
                      ),
                    ),
                    const TextSpan(
                      text:
                          'Giá riêng thấp hơn giá sàn hiện tại. Bạn cần xác nhận trước khi bật lại.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12), // t4.css:725
            VCheckbox(
              key: const Key('chk_price_rule_reenable_ack'),
              value: _acknowledgeFloorWarning,
              label: 'Tôi xác nhận bật lại giá dưới giá sàn',
              enabled: !_isSubmitting,
              onChanged: (value) => setState(
                () => _acknowledgeFloorWarning = value ?? false,
              ),
            ),
          ] else if (!_isBlocked) ...[
            const SizedBox(height: 12), // t4.css:725
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12, // t4.css:735
                vertical: 10, // t4.css:735
              ),
              decoration: BoxDecoration(
                color: VColors.neutral50,
                borderRadius: BorderRadius.circular(VRadius.input),
              ),
              child: Text.rich(
                TextSpan(
                  style: VTypography.bodySmall.copyWith(
                    height: 20 / 13, // t4.css:735
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                  children: [
                    TextSpan(
                      text: 'Lưu ý. ',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const TextSpan(
                      text:
                          'Bật lại giá riêng này sẽ tự động ghi đè (xoá) giá riêng trùng (nếu có).',
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16), // t4.css:725 + 739
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: VButton(
                  key: const Key('btn_price_rule_reenable_cancel'),
                  label: 'Giữ đã tắt',
                  variant: VButtonVariant.secondary,
                  onPressed: _isSubmitting
                      ? null
                      : () => Navigator.of(
                          context,
                        ).pop(PriceRulePromptOutcome.cancelled),
                ),
              ),
              if (_offersEdit) ...[
                const SizedBox(width: 8), // t4.css:739
                Flexible(
                  child: VButton(
                    key: const Key('btn_price_rule_reenable_edit'),
                    label: 'Sửa giá riêng',
                    onPressed: () =>
                        Navigator.of(context).pop(PriceRulePromptOutcome.edit),
                  ),
                ),
              ] else if (!_isBlocked) ...[
                const SizedBox(width: 8), // t4.css:739
                Flexible(
                  child: VButton(
                    key: const Key('btn_price_rule_reenable_confirm'),
                    label: _isSubmitting
                        ? 'Đang bật lại...'
                        : 'Bật lại giá riêng',
                    onPressed: _canConfirm ? _onReenable : null,
                  ),
                ),
              ],
            ],
          ),
        ],
      );
    }

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: 'Bật lại giá riêng',
      child: Container(
        key: const Key('price_rule_reenable_dialog'),
        width: 480, // t4.css:720
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(VRadius.sheet),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 16), // t4.css:720
              blurRadius: 32, // t4.css:720
              color: VColors.neutral900.withValues(alpha: 0.16), // t4.css:720
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20), // t4.css:720
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(width: 16), // t4.css:720
                Expanded(child: main),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogIcon extends StatelessWidget {
  const _DialogIcon({required this.bg, required this.fg, required this.icon});

  final Color bg;
  final Color fg;
  final VIcons icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44, // t4.css:723
      height: 44, // t4.css:723
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Center(
        child: VIcon(
          icon: icon,
          size: 22, // t4.css:723
          color: fg,
        ),
      ),
    );
  }
}

class _DialogDateCell extends StatelessWidget {
  const _DialogDateCell({
    required this.label,
    required this.value,
    required this.mono,
  });

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: VTypography.caption.copyWith(
            height: 18 / 12, // t4.css:733
            fontWeight: FontWeight.w600,
            color: colors.textMuted,
          ),
        ),
        Text(
          value,
          style: (mono ? VTypography.bodyDefaultMono : VTypography.bodyDefault)
              .copyWith(
                height: 22 / 14, // t4.css:734
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          VText(label, variant: VTextVariant.caption, color: colors.textMuted),
          VText(
            value,
            variant: VTextVariant.monoNumeric,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
