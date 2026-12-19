import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/product_guided_create_state.dart';
import '../../utils/product_create_view.dart';

/// iPhone (width < 840) step-by-step layout for SP-03 (Q8–Q11).
class ProductCreateStepperLayout extends StatelessWidget {
  const ProductCreateStepperLayout({
    super.key,
    required this.state,
    required this.unitCommitted,
    required this.sectionBody,
    required this.onLeave,
    required this.onPrev,
    required this.onNext,
    required this.onSubmit,
  });

  final ProductGuidedCreateState state;
  final bool unitCommitted;
  final Widget sectionBody;
  final VoidCallback onLeave;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  static const _stepSubs = [
    'Tên nội bộ, tên thương mại, SKU, barcode',
    'Ảnh bìa và ảnh phụ',
    'Đơn vị gốc để tính tồn/giá. Có thể bổ sung sau.',
    'Thiết lập giá cơ sở ban đầu',
    'Thiết lập giá bán của sản phẩm. Bạn có thể chọn cách định giá tự động hoặc nhập thủ công.',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final titles = createStepTitles(state.customFieldGroups);
    final statuses = createSectionStatus(state, unitCommitted: unitCommitted);
    final active = state.activeStepIndex.clamp(0, titles.length - 1);
    final isSaving = state.status == ProductGuidedCreateStatus.loading;
    final canSave = state.hasAnyData;
    final canAdvance = active != 4 || state.canAdvanceFromPriceStep(unitCommitted: unitCommitted);

    final subs = [
      ..._stepSubs,
      for (final g in state.customFieldGroups)
        '${countFilledCustomFields(g, state.customFieldValues)}/${g.fields.length} trường đã điền',
      'Nhắc chính bạn: nguồn hàng, lưu ý riêng...',
    ];

    return Scaffold(
      key: const Key('wgt_e02_u01_fr01_01'),
      backgroundColor: colors.background,
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StepperTopBar(
                  canSave: canSave,
                  isSaving: isSaving,
                  onLeave: onLeave,
                  onSubmit: onSubmit,
                ),
                _StepperProgress(
                  active: active,
                  titles: titles,
                  statuses: statuses,
                ),
              ],
            ),
          ),
          Expanded(
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  20,
                  16,
                  24 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // t2.css:1184
                    Text(
                      titles[active],
                      style: TextStyle(
                        fontSize: 22,
                        height: 28 / 22,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    VText(
                      subs[active],
                      variant: VTextVariant.bodySmall,
                      color: colors.textSecondary,
                      style: const TextStyle(height: 20 / 13),
                    ),
                    const SizedBox(height: 20),
                    sectionBody,
                    if (active == 0) const _CreateTipBox(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _StepperFooter(
        active: active,
        stepCount: titles.length,
        canAdvance: canAdvance,
        canSave: canSave,
        isSaving: isSaving,
        onPrev: onPrev,
        onNext: onNext,
        onSubmit: onSubmit,
      ),
    );
  }
}

class _StepperTopBar extends StatelessWidget {
  const _StepperTopBar({
    required this.canSave,
    required this.isSaving,
    required this.onLeave,
    required this.onSubmit,
  });

  final bool canSave;
  final bool isSaving;
  final VoidCallback onLeave;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      height: 56,
      padding: const EdgeInsets.only(left: 4, right: 8),
      color: colors.surface,
      child: Row(
        children: [
          if (!hidesBackButton(context))
          SizedBox(
            width: 48,
            child: IconButton(
              icon: VIcon(icon: VIcons.arrowBack, color: colors.textPrimary),
              tooltip: 'Quay lại',
              onPressed: onLeave,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: VText(
              'Tạo nhanh sản phẩm',
              variant: VTextVariant.headingH3,
              color: colors.textPrimary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            key: const Key('btn_guided_save'),
            onPressed: (canSave && !isSaving) ? onSubmit : null,
            style: TextButton.styleFrom(
              minimumSize: const Size(52, 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: isSaving
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.primary,
                      backgroundColor: VColors.primary100,
                    ),
                  )
                : Opacity(
                    opacity: canSave ? 1.0 : VOpacity.disabled,
                    child: Text(
                      'Lưu',
                      // t2.css:1172
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.textBrand,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _StepperProgress extends StatelessWidget {
  const _StepperProgress({
    required this.active,
    required this.titles,
    required this.statuses,
  });

  final int active;
  final List<String> titles;
  final List<CreateSectionStatus> statuses;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final progress = createProgressText(active: active, titles: titles);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (var k = 0; k < titles.length; k++) ...[
                if (k > 0) const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(VRadius.pill),
                      color: k == active
                          ? colors.primary
                          : statuses[k].tone == CreateSectionTone.error
                              ? VColors.red600
                              : statuses[k].tone == CreateSectionTone.done
                                  ? VColors.primary300
                                  : VColors.neutral200,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: progress.bold,
                  style: VTypography.caption.copyWith(
                    height: 16 / 12,
                    fontWeight: FontWeight.w700,
                    color: colors.textBrand,
                  ),
                ),
                if (progress.rest.isNotEmpty)
                  TextSpan(
                    text: progress.rest,
                    style: VTypography.caption.copyWith(
                      height: 16 / 12,
                      color: colors.textSecondary,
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

class _CreateTipBox extends StatelessWidget {
  const _CreateTipBox();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceBrand,
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: colors.textBrand),
          const SizedBox(width: 8),
          Expanded(
            child: VText(
              'Chỉ cần tên nội bộ là lưu được. Các mục khác bổ sung sau cũng được.',
              variant: VTextVariant.bodySmall,
              color: colors.textBrand,
              style: const TextStyle(height: 19 / 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepperFooter extends StatelessWidget {
  const _StepperFooter({
    required this.active,
    required this.stepCount,
    required this.canAdvance,
    required this.canSave,
    required this.isSaving,
    required this.onPrev,
    required this.onNext,
    required this.onSubmit,
  });

  final int active;
  final int stepCount;
  final bool canAdvance;
  final bool canSave;
  final bool isSaving;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isLast = active >= stepCount - 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (active > 0)
              InkWell(
                key: const Key('btn_guided_step_prev'),
                onTap: onPrev,
                borderRadius: BorderRadius.circular(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 40),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 12, 0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.chevron_left, size: 20, color: colors.textSecondary),
                        const SizedBox(width: 2),
                        VText(
                          'Quay lại',
                          variant: VTextVariant.bodyDefault,
                          color: colors.textSecondary,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              const SizedBox.shrink(),
            if (!isLast)
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 140),
                child: VButton(
                  key: Key(
                    active == 4 ? 'btn_guided_price_band_confirm' : 'btn_guided_step_next',
                  ),
                  label: 'Tiếp',
                  onPressed: canAdvance ? onNext : null,
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 140),
                child: VButton(
                  key: const Key('btn_guided_save_footer'),
                  label: 'Lưu sản phẩm',
                  isLoading: isSaving,
                  onPressed: (canSave && !isSaving) ? onSubmit : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
