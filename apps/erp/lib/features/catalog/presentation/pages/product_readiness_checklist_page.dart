import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/features/catalog/presentation.dart';
import 'package:c45_design_system/design_system.dart';
import '../../data/models.dart';
import '../../logic/product_control_center_view.dart';
import '../routing/product_pcc_base.dart';
import '../routing/product_subroute_page.dart';
import '../utils/resolve_priority_custom_field_group.dart';
import '../widgets/pcc/product_readiness_checklist_view.dart';
import '../widgets/pcc/product_route_dialog.dart';
import 'product_measurement_units_page.dart';
import 'product_manual_base_price_page.dart';
import 'product_price_bands_page.dart';
import 'product_custom_field_group_edit_page.dart';

class ProductReadinessChecklistRouteArgs {
  final ProductReadinessViewDto readinessView;
  final ProductListItemModel product;
  final List<CustomFieldGroupCardDto> customFieldGroupCards;

  const ProductReadinessChecklistRouteArgs({
    required this.readinessView,
    required this.product,
    this.customFieldGroupCards = const [],
  });
}

class ProductReadinessChecklistPage extends StatelessWidget {
  const ProductReadinessChecklistPage({
    super.key,
    required this.readinessView,
    required this.product,
    this.customFieldGroupCards = const [],
  });

  final ProductReadinessViewDto readinessView;
  final ProductListItemModel product;
  final List<CustomFieldGroupCardDto> customFieldGroupCards;

  @override
  Widget build(BuildContext context) {
    const title = 'Sẵn sàng vận hành';
    final isDialog = ProductSubrouteScope.maybeOf(context)?.isDialog ?? false;
    final body = ProductReadinessChecklistView(
      view: readinessView,
      compact: !isDialog,
      onAction: (actionId) {
        // Chỉ chặn các mục phụ thuộc UOM. Custom field / ảnh độc lập đơn vị cơ sở.
        const actionsRequiringBaseUnit = {
          'missing_price',
          'missing_price_band',
        };
        final hasMissingBaseUnit = readinessView.readinessSummary.blockers.any(
          (b) => b.code == 'missing_base_unit',
        );

        if (hasMissingBaseUnit && actionsRequiringBaseUnit.contains(actionId)) {
          VToast.show(
            context,
            title: 'Yêu cầu',
            message: 'Vui lòng thiết lập đơn vị cơ sở trước.',
            type: VToastType.warning,
          );
          return;
        }

        // Checklist là route ở navigator gốc nên không có PCC phía trên: lấy gốc từ URL
        // để mở từ `/view` thì đẩy về `/view/...`.
        final location = GoRouterState.of(context).matchedLocation;
        final base = location.startsWith('/products/items/')
            ? productPccBase(location)
            : '/products/items/${product.id}';

        void popOnReturn(dynamic _) {
          if (context.mounted) {
            context.pop();
          }
        }

        if (actionId == 'missing_base_unit') {
          context
              .push(
                '$base/measurement-units',
                extra: ProductMeasurementUnitsRouteArgs(product: product),
              )
              .then(popOnReturn);
          return;
        }

        if (actionId == 'missing_image') {
          context
              .push(
                '$base/images-maintenance',
                extra: product,
              )
              .then(popOnReturn);
          return;
        }

        if (actionId == 'missing_price') {
          context
              .push(
                '$base/manual-base-price',
                extra: ProductManualBasePriceRouteArgs(
                  product: product,
                  basePriceCard: ProductBasePriceCardDto(
                    mode: BasePriceMode.manual,
                    sourceLabel: 'Nhập thủ công',
                    baseUnitName: product.baseUnit,
                  ),
                ),
              )
              .then(popOnReturn);
          return;
        }

        if (actionId == 'missing_price_band') {
          context
              .push(
                '$base/price-bands',
                extra: ProductPriceBandsRouteArgs(
                  productId: product.id,
                  productName: product.name,
                ),
              )
              .then(popOnReturn);
          return;
        }

        if (actionId == 'missing_required_custom_fields') {
          final groupId = resolvePriorityCustomFieldGroupId(customFieldGroupCards);
          if (groupId == null) {
            VToast.show(
              context,
              title: 'Thông báo',
              message: 'Không tìm thấy nhóm trường tùy chỉnh cần bổ sung.',
              type: VToastType.warning,
            );
            return;
          }
          context
              .push(
                '$base/custom-fields/edit',
                extra: ProductCustomFieldGroupEditRouteArgs(
                  productId: product.id,
                  productName: product.name,
                  groupId: groupId,
                ),
              )
              .then(popOnReturn);
          return;
        }
      },
    );

    if (isDialog) {
      final missing = productRequiredBlockerCount(readinessView.readinessSummary);
      return ProductRouteDialog(
        key: const Key('wgt_e02_u03_checklist'),
        title: title,
        subtitle: missing == 0 ? product.name : '${product.name} · Cần bổ sung ($missing)',
        body: body,
      );
    }
    return VPageScaffold(
      key: const Key('wgt_e02_u03_checklist'),
      title: title,
      body: body,
    );
  }
}
