import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/router/shell_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models.dart';
import '../../../logic/product_control_center_cubit.dart';
import '../../mappers/catalog_ui_mapper.dart';
import '../../models/product_list_item_model.dart';
import '../../pages/product_custom_field_group_edit_page.dart';
import '../../pages/product_manual_base_price_page.dart';
import '../../pages/product_measurement_units_page.dart';
import '../../pages/product_note_edit_page.dart';
import '../../pages/product_price_bands_page.dart';
import '../../pages/product_readiness_checklist_page.dart';

/// Hành động của PCC; `null` → dòng mờ, không chạm được.
class ProductPccActions {
  const ProductPccActions({
    this.openProfile,
    this.openImages,
    this.openUnits,
    this.openStock,
    this.openBasePrice,
    this.openPriceBands,
    this.openGroup,
    this.openNote,
    this.openHistory,
    this.openChecklist,
    this.retry,
    this.deactivate,
    this.reactivate,
    this.delete,
  });

  /// Các lệnh mở màn con. Tải lại khi về do `ProductSubrouteReturnListener` lo,
  /// nên ở đây không `await`.
  factory ProductPccActions.navigate(
    BuildContext context, {
    required ProductListItemModel product,
    required ProductControlCenterDto? controlCenter,
    required String basePath,
    required VoidCallback retry,
    required VoidCallback deactivate,
    required VoidCallback reactivate,
    required VoidCallback delete,
  }) {
    if (controlCenter == null) return ProductPccActions(retry: retry);

    final profile = controlCenter.profile;
    // Dựng từ PCC vừa tải: đủ hồ sơ + ghi chú + `version` cho Hồ sơ / Ảnh / Ghi chú.
    ProductListItemModel snapshot() =>
        CatalogUiMapper.listItemFromControlCenter(controlCenter, base: product);
    ProductListItemModel withBaseUnit() =>
        product.copyWith(baseUnit: controlCenter.units.baseUnitName);

    return ProductPccActions(
      retry: retry,
      deactivate: deactivate,
      reactivate: reactivate,
      delete: delete,
      openProfile: () => context.push('$basePath/profile-maintenance', extra: snapshot()),
      openImages: () => context.push('$basePath/images-maintenance', extra: snapshot()),
      openUnits: () => context.push(
        '$basePath/measurement-units',
        extra: ProductMeasurementUnitsRouteArgs(product: withBaseUnit()),
      ),
      openStock: () => openShellLocation(context, '/warehouse/stock/${product.id}', extra: product.name),
      openBasePrice: controlCenter.basePrice.canEdit
          ? () => context.push(
              '$basePath/manual-base-price',
              extra: ProductManualBasePriceRouteArgs(
                product: withBaseUnit(),
                basePriceCard: controlCenter.basePrice,
              ),
            )
          : null,
      openPriceBands: () => context.push(
        '$basePath/price-bands',
        extra: ProductPriceBandsRouteArgs(productId: product.id, productName: product.name),
      ),
      openGroup: (group) => context.push(
        '$basePath/custom-fields/edit',
        extra: ProductCustomFieldGroupEditRouteArgs(
          productId: product.id,
          productName: product.name,
          groupId: group.groupId,
        ),
      ),
      openNote: () => context.push(
        '$basePath/note',
        extra: ProductNoteEditRouteArgs(product: snapshot(), currentNote: profile.note),
      ),
      openHistory: () => context.push('$basePath/change-history', extra: product),
      openChecklist: () => _openChecklist(context, product: product, basePath: basePath),
    );
  }

  final VoidCallback? openProfile;
  final VoidCallback? openImages;
  final VoidCallback? openUnits;
  final VoidCallback? openStock;
  final VoidCallback? openBasePrice;
  final VoidCallback? openPriceBands;
  final ValueChanged<CustomFieldGroupCardDto>? openGroup;
  final VoidCallback? openNote;
  final VoidCallback? openHistory;
  final VoidCallback? openChecklist;
  final VoidCallback? retry;
  final VoidCallback? deactivate;
  final VoidCallback? reactivate;
  final VoidCallback? delete;
}

Future<void> _openChecklist(
  BuildContext context, {
  required ProductListItemModel product,
  required String basePath,
}) async {
  final cubit = context.read<ProductControlCenterCubit>();
  // Tải lại PCC để `hasRequiredMissing` đúng với lần lưu mới nhất.
  await cubit.loadControlCenter(product.id);
  if (!context.mounted) return;
  await cubit.loadReadinessForChecklist(product.id);
  if (!context.mounted) return;

  final readinessView = cubit.state.readinessView;
  if (readinessView == null) return;

  final controlCenter = cubit.state.controlCenter;
  context.push(
    '$basePath/checklist',
    extra: ProductReadinessChecklistRouteArgs(
      readinessView: readinessView,
      product: controlCenter != null
          ? CatalogUiMapper.listItemFromControlCenter(controlCenter, base: product)
          : product,
      customFieldGroupCards: controlCenter?.customFieldGroupCards ?? const [],
    ),
  );
}

/// Banner "Cần bổ sung (N)" (`.t2-readybanner`).
class ProductReadinessBanner extends StatelessWidget {
  const ProductReadinessBanner({
    super.key = const Key('btn_readiness_checklist_banner'),
    required this.count,
    this.onTap,
  });

  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final radius = BorderRadius.circular(VRadius.r12);

    return Semantics(
      button: true,
      child: Material(
        color: colors.warningBg,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: colors.warning.withValues(alpha: 0.3)),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(VSpacing.space4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VIcon(icon: VIcons.error, size: 24, color: colors.warning),
                const SizedBox(width: VSpacing.space2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: VSpacing.space1,
                    children: [
                      Text(
                        'Cần bổ sung ($count)',
                        style: VTypography.bodyDefault.copyWith(
                          color: colors.warning,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Bấm để xem checklist và bổ sung từng mục.',
                        style: VTypography.bodySmall.copyWith(
                          color: colors.warning,
                          fontWeight: FontWeight.w500,
                        ),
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

/// Khung xương lần mở đầu (P-01, `.t2-skelcard`).
class ProductPccSkeleton extends StatelessWidget {
  const ProductPccSkeleton({super.key, required this.wide});

  final bool wide;

  static const _wideCards = [
    [0.35, 0.70, 0.60, 0.65, 0.55],
    [0.35, 0.60, 0.70, 0.50],
    [0.45],
  ];
  static const _narrowCards = [
    [0.60, 0.40, 0.30],
    [0.70, 0.55, 0.65, 0.50],
    [0.60, 0.45, 0.55],
    [0.50],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return VSkeletonScope(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: wide ? VSpacing.space4 : VSpacing.space3,
        children: [
          for (final factors in wide ? _wideCards : _narrowCards)
            Container(
              padding: const EdgeInsets.all(VSpacing.space4),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(VRadius.r12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [
                  for (final factor in factors)
                    FractionallySizedBox(
                      widthFactor: factor,
                      child: const VSkeleton(height: 14, borderRadius: VRadius.r4),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// P-07: câu lỗi + "Thử lại".
class ProductPccErrorView extends StatelessWidget {
  const ProductPccErrorView({super.key, this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(VSpacing.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: VSpacing.space4,
          children: [
            Text(
              message ?? 'Không thể tải chi tiết sản phẩm',
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                color: context.vColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            VButton(label: 'Thử lại', variant: VButtonVariant.secondary, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
