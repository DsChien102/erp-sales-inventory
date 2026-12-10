import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/product_control_center_state.dart';
import '../../../logic/product_control_center_view.dart';
import '../../models/product_list_item_model.dart';
import '../list/product_list_parts.dart';
import 'product_pcc_parts.dart';

/// PCC trong ngăn bên phải của khu Sản phẩm (web, `app/pcc-web.js` `pccPane`).
class ProductDetailPane extends StatelessWidget {
  const ProductDetailPane({
    super.key,
    required this.state,
    required this.product,
    required this.actions,
    required this.onClose,
    required this.dangerOpen,
    required this.onToggleDanger,
  });

  final ProductControlCenterState state;

  /// Dòng danh sách: cho tên ở đầu ngăn khi chưa có dữ liệu.
  final ProductListItemModel product;
  final ProductPccActions actions;
  final VoidCallback onClose;
  final bool dangerOpen;
  final VoidCallback onToggleDanger;

  @override
  Widget build(BuildContext context) {
    final data = state.controlCenter;

    // Scaffold riêng: bảng bên trái dùng messenger khác, toast của ngăn cần chỗ hiện.
    return Scaffold(
      backgroundColor: context.vColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PaneHead(data: data, name: data?.profile.name ?? product.name, onClose: onClose),
          Expanded(
            child: data == null && state.status == ProductControlCenterStatus.failure
                ? ProductPccErrorView(message: state.errorMessage, onRetry: actions.retry)
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      VSpacing.space6,
                      VSpacing.space5,
                      VSpacing.space6,
                      VSpacing.space8,
                    ),
                    child: data == null
                        ? const ProductPccSkeleton(wide: true)
                        : _content(context, data),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, ProductControlCenterDto data) {
    final missing = productRequiredBlockerCount(data.readinessSummary);
    _PaneRow row(
      ProductPccRow kind,
      VIcons icon,
      String title,
      VoidCallback? onTap, {
      String action = 'Sửa',
    }) => _PaneRow(
      key: Key('pcc_row_${kind.name}'),
      icon: icon,
      title: title,
      subtitle: productWebRowSubtitle(data, kind),
      action: action,
      onTap: onTap,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: VSpacing.space4,
      children: [
        if (missing > 0) ProductReadinessBanner(count: missing, onTap: actions.openChecklist),
        _PaneGroup(
          title: 'Thông tin sản phẩm',
          children: [
            row(ProductPccRow.profile, VIcons.clipboard, 'Hồ sơ sản phẩm', actions.openProfile),
            row(ProductPccRow.images, VIcons.camera, 'Ảnh sản phẩm', actions.openImages),
            row(ProductPccRow.units, VIcons.straighten, 'Đơn vị đo lường', actions.openUnits),
            for (final group in data.customFieldGroupCards)
              _PaneRow(
                key: Key('pcc_row_group_${group.groupId}'),
                icon: VIcons.clipboard,
                emoji: group.iconKey,
                title: group.name,
                subtitle: productGroupFilledText(group),
                action: group.fields.every((f) => !f.isActive) ? 'Xem' : 'Sửa',
                hasError: group.hasRequiredMissing,
                onTap: actions.openGroup == null ? null : () => actions.openGroup!(group),
              ),
            row(ProductPccRow.note, VIcons.description, 'Ghi chú', actions.openNote),
          ],
        ),
        _PaneGroup(
          title: 'Giá & tồn kho',
          children: [
            row(ProductPccRow.basePrice, VIcons.coins, 'Giá cơ sở', actions.openBasePrice),
            row(ProductPccRow.priceBand, VIcons.tag, 'Khung giá', actions.openPriceBands),
            row(
              ProductPccRow.stock,
              VIcons.inventory,
              'Tồn kho',
              actions.openStock,
              action: 'Xem tồn kho',
            ),
          ],
        ),
        _PaneGroup(
          children: [
            row(
              ProductPccRow.history,
              VIcons.history,
              'Lịch sử thay đổi',
              actions.openHistory,
              action: 'Xem',
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: VSpacing.space2),
          child: _PaneDangerZone(
            status: data.profile.businessStatus,
            open: dangerOpen,
            onToggle: onToggleDanger,
            actions: actions,
          ),
        ),
      ],
    );
  }
}

class _PaneHead extends StatelessWidget {
  const _PaneHead({required this.data, required this.name, required this.onClose});

  final ProductControlCenterDto? data;
  final String name;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final data = this.data;
    final badge = data == null
        ? null
        : productStatusBadge(
            loaded: true,
            status: data.profile.businessStatus,
            ready: data.readinessSummary.status == ReadinessStatus.readyToSell,
          );
    final factStyle = VTypography.bodyDefault.copyWith(
      color: colors.textSecondary,
      fontWeight: FontWeight.w500,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Container(
      constraints: const BoxConstraints(minHeight: 97),
      padding: const EdgeInsets.fromLTRB(
        VSpacing.space6,
        VSpacing.space5,
        VSpacing.space4,
        VSpacing.space5,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (data != null) ...[
            ProductThumb(imageUrl: data.profile.primaryImageUrl, size: 56),
            const SizedBox(width: VSpacing.space4),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: VSpacing.space1,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.headingH2.copyWith(
                          color: colors.textPrimary,
                          height: 32 / 22, // t2.css .t2d-head h1
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: VSpacing.space3),
                      VBadge(label: badge.label, tone: badge.tone, isSmall: true),
                    ],
                  ],
                ),
                if (data != null)
                  Wrap(
                    spacing: VSpacing.space2,
                    children: [
                      Text(productListPriceText(data.priceBand), style: factStyle),
                      Text('·', style: factStyle.copyWith(color: colors.textMuted)),
                      Text(productProfileStockText(data.stock), style: factStyle),
                    ],
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Đóng',
            icon: VIcon(icon: VIcons.close, color: colors.textPrimary),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _PaneGroup extends StatelessWidget {
  const _PaneGroup({this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final line = Divider(height: 1, thickness: 1, color: colors.borderDefault);

    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VRadius.r12),
        side: BorderSide(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VSpacing.space4,
                vertical: VSpacing.space3,
              ),
              child: Text(
                title!,
                style: VTypography.bodyDefault.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            line,
          ],
          for (var i = 0; i < children.length; i++) ...[if (i > 0) line, children[i]],
        ],
      ),
    );
  }
}

class _PaneRow extends StatelessWidget {
  const _PaneRow({
    super.key,
    required this.icon,
    this.emoji,
    required this.title,
    required this.subtitle,
    required this.action,
    this.hasError = false,
    this.onTap,
  });

  final VIcons icon;
  final String? emoji;
  final String title;
  final String subtitle;
  final String action;
  final bool hasError;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final sub = VTypography.bodySmall.copyWith(
      color: colors.textSecondary,
      fontWeight: FontWeight.w500,
    );

    return InkWell(
      onTap: onTap,
      hoverColor: VColors.neutral50,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            VSpacing.space4,
            10,
            VSpacing.space2,
            10,
          ),
          child: Row(
            spacing: VSpacing.space3,
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: hasError ? colors.dangerBg : colors.surfaceBrand,
                  borderRadius: BorderRadius.circular(VRadius.r8),
                ),
                child: emoji?.isNotEmpty == true
                    ? ExcludeSemantics(
                        child: Text(emoji!, style: const TextStyle(fontSize: 16)),
                      )
                    : VIcon(
                        icon: icon,
                        size: 18,
                        color: hasError ? colors.danger : colors.primary,
                      ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: VTypography.bodyDefault.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(subtitle, style: sub),
                    if (hasError)
                      Text('Thiếu thông tin bắt buộc', style: sub.copyWith(color: colors.danger)),
                  ],
                ),
              ),
              TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  foregroundColor: colors.textBrand,
                  disabledForegroundColor: colors.textBrand.withValues(alpha: VOpacity.disabled),
                  overlayColor: colors.success,
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: VSpacing.space3),
                  textStyle: VTypography.bodyDefault.copyWith(fontWeight: FontWeight.w600),
                ),
                child: Text(action),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Nâng cao" gập (`.t2dz`): hành động nguy hiểm chỉ hiện khi mở.
class _PaneDangerZone extends StatelessWidget {
  const _PaneDangerZone({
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
      hoverColor: colors.dangerBg,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.only(left: VSpacing.space4, right: VSpacing.space2),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.borderDefault)),
        ),
        child: Row(
          spacing: VSpacing.space3,
          children: [
            VIcon(icon: icon, size: 18, color: colors.danger),
            Text(
              label,
              style: VTypography.bodyDefault.copyWith(
                color: colors.danger,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderStrong)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              key: const Key('btn_product_lifecycle_danger_toggle'),
              onTap: onToggle,
              hoverColor: VColors.neutral150,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: VSpacing.space2),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    spacing: VSpacing.space3,
                    children: [
                      Text(
                        'Nâng cao',
                        style: VTypography.bodyDefault.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          productDangerSubtitle(status),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodySmall.copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      VIcon(
                        icon: open ? VIcons.chevronUp : VIcons.chevronDown,
                        size: 18,
                        color: colors.textSecondary,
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
        ),
      ),
    );
  }
}
