import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/product_control_center_state.dart';
import '../../../logic/product_control_center_view.dart';
import '../dashed_border_container.dart';
import '../../models/product_list_item_model.dart';
import '../list/product_list_parts.dart';
import 'product_pcc_parts.dart';

/// PCC iPhone (`app/pcc.js` `pccMobileBody`): chạm cả dòng để mở, không có nút "Sửa".
class ProductControlCenterNarrow extends StatelessWidget {
  const ProductControlCenterNarrow({
    super.key,
    required this.state,
    required this.product,
    required this.actions,
    required this.onBack,
    required this.dangerOpen,
    required this.onToggleDanger,
  });

  final ProductControlCenterState state;
  final ProductListItemModel product;
  final ProductPccActions actions;
  final VoidCallback onBack;
  final bool dangerOpen;
  final VoidCallback onToggleDanger;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final data = state.controlCenter;
    final badge = data == null
        ? null
        : productStatusBadge(
            loaded: true,
            status: data.profile.businessStatus,
            ready: data.readinessSummary.status == ReadinessStatus.readyToSell,
          );

    return VPageScaffold(
      title: data?.profile.name ?? product.name,
      titleStyle: VTypography.headingH3.copyWith(
        color: colors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
      showBackButton: false,
      leading: IconButton(
        icon: VIcon(icon: VIcons.arrowBack, color: colors.textPrimary),
        onPressed: onBack,
      ),
      actions: [
        if (badge != null)
          Padding(
            padding: const EdgeInsets.only(right: VSpacing.space3),
            // Cỡ chữ lớn trên máy hẹp: thu nhãn lại thay vì đẩy tràn thanh trên.
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.3),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: VBadge(label: badge.label, tone: badge.tone, isSmall: true),
                ),
              ),
            ),
          ),
      ],
      body: data == null && state.status == ProductControlCenterStatus.failure
          ? ProductPccErrorView(message: state.errorMessage, onRetry: actions.retry)
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                VSpacing.space4,
                VSpacing.space4,
                VSpacing.space4,
                VSpacing.space8,
              ),
              child: SafeArea(
                top: false,
                child: data == null
                    ? const ProductPccSkeleton(wide: false)
                    : _content(context, data),
              ),
            ),
    );
  }

  Widget _content(BuildContext context, ProductControlCenterDto data) {
    final missing = productRequiredBlockerCount(data.readinessSummary);
    _NarrowRow row(ProductPccRow kind, String title, VoidCallback? onTap) => _NarrowRow(
      key: Key('pcc_row_${kind.name}'),
      title: title,
      value: productNarrowRowValue(data, kind),
      onTap: onTap,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: VSpacing.space4,
      children: [
        _NarrowHero(data: data),
        if (missing > 0) ProductReadinessBanner(count: missing, onTap: actions.openChecklist),
        _NarrowGroup(
          title: 'Thông tin',
          children: [
            row(ProductPccRow.profile, 'Hồ sơ sản phẩm', actions.openProfile),
            row(ProductPccRow.images, 'Ảnh sản phẩm', actions.openImages),
            row(ProductPccRow.units, 'Đơn vị đo lường', actions.openUnits),
            for (final group in data.customFieldGroupCards)
              _NarrowRow(
                key: Key('pcc_row_group_${group.groupId}'),
                title: group.name,
                value: productNarrowGroupValue(group),
                onTap: actions.openGroup == null ? null : () => actions.openGroup!(group),
              ),
            row(ProductPccRow.note, 'Ghi chú', actions.openNote),
          ],
        ),
        _NarrowGroup(
          title: 'Giá & tồn kho',
          children: [
            row(ProductPccRow.basePrice, 'Giá cơ sở', actions.openBasePrice),
            row(ProductPccRow.priceBand, 'Khung giá', actions.openPriceBands),
            row(ProductPccRow.stock, 'Tồn kho', actions.openStock),
          ],
        ),
        _NarrowGroup(
          children: [row(ProductPccRow.history, 'Lịch sử thay đổi', actions.openHistory)],
        ),
        _NarrowAdvanced(
          status: data.profile.businessStatus,
          open: dangerOpen,
          onToggle: onToggleDanger,
          actions: actions,
        ),
      ],
    );
  }
}

class _NarrowHero extends StatelessWidget {
  const _NarrowHero({required this.data});

  final ProductControlCenterDto data;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.r12),
      ),
      child: Row(
        spacing: 14,
        children: [
          ProductThumb(imageUrl: data.profile.primaryImageUrl, size: 64),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  data.profile.name,
                  style: VTypography.bodyDefault.copyWith(
                    color: colors.textPrimary,
                    fontSize: 16, // t2.css:1250
                    height: 22 / 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  productListPriceText(data.priceBand),
                  style: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
                ),
                Text(
                  productProfileStockText(data.stock),
                  style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NarrowGroup extends StatelessWidget {
  const _NarrowGroup({this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, VSpacing.space2),
            child: Text(
              title!,
              style: VTypography.bodySmall.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        Material(
          color: colors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VRadius.r12),
            side: BorderSide(color: colors.borderDefault),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: VSpacing.space4,
                    color: colors.borderDefault,
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _NarrowRow extends StatelessWidget {
  const _NarrowRow({super.key, required this.title, required this.value, this.onTap});

  final String title;
  final ProductRowValue value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: [title, value.value, ?value.sub].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(VSpacing.space4, 8, 10, 8),
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                spacing: VSpacing.space3,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: VTypography.bodyDefault.copyWith(
                            color: onTap == null ? colors.textMuted : colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (value.sub != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              value.sub!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.caption.copyWith(
                                color: colors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.5),
                    child: Text(
                      value.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodyDefault.copyWith(
                        color: value.missing ? colors.danger : colors.textSecondary,
                        fontWeight: value.missing ? FontWeight.w600 : FontWeight.w500,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (onTap != null)
                    VIcon(icon: VIcons.chevronRight, size: 18, color: colors.textMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Nâng cao" gập, viền đứt (`.t2pm-adv`); mở ra mới thấy hành động nguy hiểm.
class _NarrowAdvanced extends StatelessWidget {
  const _NarrowAdvanced({
    required this.status,
    required this.open,
    required this.onToggle,
    required this.actions,
  });

  final ProductBusinessStatus status;
  final bool open;
  final VoidCallback onToggle;
  final ProductPccActions actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    Widget item(VIcons icon, String label, VoidCallback? onTap) => InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: VSpacing.space4),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.borderDefault)),
        ),
        child: Row(
          spacing: VSpacing.space3,
          children: [
            VIcon(icon: icon, size: 20, color: colors.danger),
            Flexible(
              child: Text(
                label,
                style: VTypography.bodyDefault.copyWith(
                  color: colors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: const Key('btn_product_lifecycle_danger_toggle'),
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(VSpacing.space4, 8, 14, 8),
              child: Row(
                spacing: VSpacing.space3,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nâng cao',
                          style: VTypography.bodyDefault.copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          productDangerSubtitle(status),
                          style: VTypography.caption.copyWith(color: colors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  VIcon(
                    icon: open ? VIcons.chevronUp : VIcons.chevronDown,
                    size: 18,
                    color: colors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (open) ...[
          if (status == ProductBusinessStatus.inactive)
            item(VIcons.play, 'Kinh doanh lại', actions.reactivate)
          else
            item(VIcons.ban, 'Ngừng kinh doanh', actions.deactivate),
          item(VIcons.delete, 'Xoá sản phẩm', actions.delete),
        ],
      ],
    );

    final shaped = Material(
      color: open ? colors.surface : Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VRadius.r12),
        side: open ? BorderSide(color: colors.borderDefault) : BorderSide.none,
      ),
      child: content,
    );

    return open
        ? shaped
        : DashedBorderContainer(
            color: colors.borderStrong,
            radius: VRadius.r12,
            dashWidth: 4,
            dashSpace: 3,
            child: shaped,
          );
  }
}
