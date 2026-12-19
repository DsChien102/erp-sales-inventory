import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/product_guided_create_state.dart';
import '../../utils/product_create_view.dart';
import 'product_create_sections.dart';

/// Web (width >= 840) layout for SP-03: left nav rail + single active section card (Q3–Q7).
class ProductCreateWebLayout extends StatelessWidget {
  const ProductCreateWebLayout({
    super.key,
    required this.state,
    required this.unitCommitted,
    required this.scrollController,
    required this.sectionBody,
    required this.onSelectStep,
    required this.onLeave,
    required this.onSubmit,
  });

  final ProductGuidedCreateState state;
  final bool unitCommitted;
  final ScrollController scrollController;
  final Widget sectionBody;
  final ValueChanged<int> onSelectStep;
  final VoidCallback onLeave;
  final VoidCallback onSubmit;

  static const _webSubs = [
    'Tên nội bộ, tên thương mại, SKU, barcode',
    'Ảnh bìa và ảnh phụ',
    'Chọn đơn vị gốc để tính giá',
    'Thiết lập giá cơ sở ban đầu',
    'Thiết lập cách tính giá bán',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final titles = createStepTitles(state.customFieldGroups);
    final statuses = createSectionStatus(state, unitCommitted: unitCommitted);
    final active = state.activeStepIndex.clamp(0, titles.length - 1);
    final isSaving = state.status == ProductGuidedCreateStatus.loading;
    final canSave = state.hasAnyData;

    final subs = [
      ..._webSubs,
      for (var i = 0; i < state.customFieldGroups.length; i++) 'Thông tin bổ sung theo nhóm',
      'Nhắc chính bạn: nguồn hàng, lưu ý riêng...',
    ];

    return Scaffold(
      key: const Key('wgt_e02_u01_fr01_01'),
      backgroundColor: colors.background,
      body: Column(
        children: [
          _WebTopBar(onLeave: onLeave),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 264,
                  child: _CreateNav(
                    titles: titles,
                    statuses: statuses,
                    active: active,
                    onSelectStep: onSelectStep,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(32, 24, 32, 48),
                          child: _CreateSectionCard(
                            index: active,
                            title: titles[active],
                            subtitle: subs[active],
                            tone: statuses[active].tone,
                            body: sectionBody,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _WebFooter(
        isSaving: isSaving,
        canSave: canSave,
        onLeave: onLeave,
        onSubmit: onSubmit,
      ),
    );
  }
}

class _WebTopBar extends StatelessWidget {
  const _WebTopBar({required this.onLeave});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      height: 57,
      padding: const EdgeInsets.symmetric(horizontal: VSpacing.space2),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          if (!hidesBackButton(context))
          IconButton(
            icon: VIcon(icon: VIcons.arrowBack, color: colors.textPrimary),
            tooltip: 'Quay lại',
            onPressed: onLeave,
          ),
          const SizedBox(width: VSpacing.space2),
          VText(
            'Tạo nhanh sản phẩm',
            variant: VTextVariant.headingH3,
            color: colors.textPrimary,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _CreateNav extends StatelessWidget {
  const _CreateNav({
    required this.titles,
    required this.statuses,
    required this.active,
    required this.onSelectStep,
  });

  final List<String> titles;
  final List<CreateSectionStatus> statuses;
  final int active;
  final ValueChanged<int> onSelectStep;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.borderDefault)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 48).clamp(0.0, double.infinity),
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                      child: VText(
                        'Các mục',
                        variant: VTextVariant.caption,
                        color: colors.textSecondary,
                        style: const TextStyle(height: 18 / 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    for (var i = 0; i < titles.length; i++) ...[
                      if (i > 0) const SizedBox(height: 2),
                      _CreateNavItem(
                        index: i,
                        title: titles[i],
                        status: statuses[i],
                        selected: i == active,
                        onTap: () => onSelectStep(i),
                      ),
                    ],
                    const Spacer(),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: colors.borderDefault)),
                      ),
                      child: VText(
                        'Chỉ cần tên nội bộ là lưu được. Các mục khác bổ sung sau cũng được.',
                        variant: VTextVariant.bodySmall,
                        color: colors.textSecondary,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CreateNavItem extends StatelessWidget {
  const _CreateNavItem({
    required this.index,
    required this.title,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final String title;
  final CreateSectionStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.surfaceBrand : Colors.transparent,
        borderRadius: BorderRadius.circular(VRadius.input),
        child: InkWell(
          key: Key('guided_nav_$index'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(VRadius.input),
          hoverColor: VColors.neutral150,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CreateSectionMark(
                  index: index,
                  tone: status.tone,
                  selected: selected,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VText(
                        title,
                        variant: VTextVariant.bodyDefault,
                        color: selected ? colors.textBrand : colors.textPrimary,
                        style: const TextStyle(height: 22 / 14, fontWeight: FontWeight.w600),
                      ),
                      VText(
                        status.text,
                        variant: VTextVariant.caption,
                        color: status.tone == CreateSectionTone.error
                            ? colors.danger
                            : colors.textSecondary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(height: 18 / 12, fontWeight: FontWeight.w500),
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

class _CreateSectionCard extends StatelessWidget {
  const _CreateSectionCard({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.body,
  });

  final int index;
  final String title;
  final String subtitle;
  final CreateSectionTone tone;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      key: Key('guided_section_$index'),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.borderDefault)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CreateSectionMark(index: index, tone: tone, selected: true),
                    const SizedBox(width: 10),
                    Expanded(
                      // t2.css:704
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          height: 24 / 16,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 34, top: 2),
                  child: VText(
                    subtitle,
                    variant: VTextVariant.bodySmall,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: body,
          ),
        ],
      ),
    );
  }
}

class _WebFooter extends StatelessWidget {
  const _WebFooter({
    required this.isSaving,
    required this.canSave,
    required this.onLeave,
    required this.onSubmit,
  });

  final bool isSaving;
  final bool canSave;
  final VoidCallback onLeave;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 120, minHeight: 40),
            child: VButton(
              key: const Key('btn_guided_cancel'),
              variant: VButtonVariant.secondary,
              label: 'Huỷ',
              onPressed: isSaving ? null : onLeave,
            ),
          ),
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 120, minHeight: 40),
            child: VButton(
              key: const Key('btn_guided_save'),
              label: 'Lưu sản phẩm',
              isLoading: isSaving,
              onPressed: (canSave && !isSaving) ? onSubmit : null,
            ),
          ),
        ],
      ),
    );
  }
}
