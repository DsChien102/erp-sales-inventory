import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../../../core/config/wide_layout.dart';
import '../../../data/models.dart';
import '../list/product_list_parts.dart';

enum ProductLifecycleKind { deactivate, reactivate }

/// Thẻ sản phẩm trong hộp xác nhận: chắc đang thao tác đúng sản phẩm.
class ProductLifecycleProduct {
  const ProductLifecycleProduct({
    required this.name,
    this.sku,
    this.imageUrl,
    this.stockText = '',
  });

  factory ProductLifecycleProduct.fromControlCenter(ProductControlCenterDto data) {
    final unit = data.stock.unitName;
    return ProductLifecycleProduct(
      name: data.profile.name,
      sku: data.profile.sku,
      imageUrl: data.profile.primaryImageUrl,
      stockText: 'Tồn ${data.stock.quantity ?? 0}${unit == null ? '' : ' $unit'}',
    );
  }

  final String name;
  final String? sku;
  final String? imageUrl;
  final String stockText;
}

/// Rẽ theo `isWideLayout` (840) như khu Sản phẩm: web hộp thoại, iPhone sheet đáy.
Future<void> showProductLifecycleConfirm(
  BuildContext context, {
  required ProductLifecycleKind kind,
  required ProductLifecycleProduct product,
  required VoidCallback onConfirm,
  List<ProductBusinessStatusWarningDto>? warnings,
}) {
  final (title, text, label, icon) = switch (kind) {
    ProductLifecycleKind.deactivate => (
      'Ngừng kinh doanh sản phẩm này?',
      'Sản phẩm sẽ không xuất hiện khi tạo đơn mới. Dữ liệu đơn cũ vẫn giữ nguyên. '
          'Bạn có thể mở lại bất cứ lúc nào.',
      'Ngừng kinh doanh',
      VIcons.ban,
    ),
    ProductLifecycleKind.reactivate => (
      'Kinh doanh lại sản phẩm này?',
      'Sản phẩm sẽ xuất hiện lại khi tạo đơn và nhập hàng.',
      'Kinh doanh lại',
      VIcons.play,
    ),
  };
  final extra = warnings == null || warnings.isEmpty
      ? null
      : ProductWarnBox(title: 'Cần xác nhận', items: [for (final w in warnings) w.message]);
  void confirm(BuildContext context) {
    Navigator.of(context).pop();
    onConfirm();
  }

  if (isWideLayout(context)) {
    return showDialog<void>(
      context: context,
      builder: (context) => ProductLifecycleDialog(
        title: title,
        icon: icon,
        product: product,
        text: text,
        extra: extra,
        actions: [
          VButton(
            label: 'Huỷ',
            variant: VButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(),
          ),
          VButton(label: label, tone: VComponentTone.danger, onPressed: () => confirm(context)),
        ],
      ),
    );
  }
  return showVBottomSheet<void>(
    context: context,
    title: title,
    child: Builder(
      builder: (context) => ProductLifecycleSheet(
        product: product,
        text: text,
        extra: extra,
        actions: [
          VButton(
            label: label,
            tone: VComponentTone.danger,
            fullWidth: true,
            onPressed: () => confirm(context),
          ),
          VButton(
            label: 'Huỷ',
            variant: VButtonVariant.secondary,
            fullWidth: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
  );
}

/// Vòng tải + chữ. [large]: sheet iPhone (`.t2-loadrow`), còn lại là hộp thoại web.
class _Busy extends StatelessWidget {
  const _Busy(this.label, {this.large = false});

  final String label;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: large ? VSpacing.space4 : VSpacing.space2,
      children: [
        SizedBox.square(
          dimension: large ? 36 : 18,
          child: CircularProgressIndicator(strokeWidth: large ? 4 : 2.5),
        ),
        Flexible(
          child: Text(
            label,
            style: large
                ? VTypography.bodyDefault.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  )
                : VTypography.bodySmall.copyWith(color: colors.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// Hộp thoại web (`.t2lc`). [busy] != null → vòng tải nằm bên phải thẻ sản phẩm.
class ProductLifecycleDialog extends StatelessWidget {
  const ProductLifecycleDialog({
    super.key,
    required this.title,
    required this.icon,
    required this.product,
    this.text,
    this.extra,
    this.busy,
    this.actions = const [],
    this.canClose = true,
  });

  final String title;
  final VIcons icon;
  final ProductLifecycleProduct product;
  final String? text;
  final Widget? extra;
  final String? busy;
  final List<Widget> actions;
  final bool canClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final indent = busy == null ? 80.0 : 24.0;
    final sku = product.sku;

    return Dialog(
      backgroundColor: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(VRadius.r16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 16, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: VSpacing.space4,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.dangerBg,
                        borderRadius: BorderRadius.circular(VRadius.r12),
                      ),
                      child: VIcon(icon: icon, size: 20, color: colors.danger),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Text(
                            title,
                            style: VTypography.headingH3.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (text != null && busy == null)
                            Text(
                              text!,
                              style: VTypography.bodyDefault.copyWith(
                                color: colors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Không đặt tooltip 'Đóng': trùng chữ với nút "Đóng".
                    Semantics(
                      button: true,
                      label: 'Đóng',
                      child: IconButton(
                        icon: VIcon(icon: VIcons.close, size: 20, color: colors.textSecondary),
                        onPressed: canClose ? () => Navigator.of(context).pop() : null,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.fromLTRB(indent, 16, 24, 0),
                padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                decoration: BoxDecoration(
                  color: VColors.neutral50,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(VRadius.r8),
                ),
                child: Row(
                  spacing: VSpacing.space3,
                  children: [
                    ProductThumb(imageUrl: product.imageUrl, size: 36),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.bodyDefault.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (sku != null && sku.isNotEmpty)
                            Text(
                              sku,
                              style: VTypography.caption.copyWith(color: colors.textSecondary),
                            ),
                        ],
                      ),
                    ),
                    if (busy != null) Flexible(child: _Busy(busy!)),
                  ],
                ),
              ),
              if (extra != null)
                Padding(padding: const EdgeInsets.fromLTRB(80, 12, 24, 0), child: extra),
              Padding(
                padding: const EdgeInsets.all(VSpacing.space6),
                child: actions.isEmpty
                    ? const SizedBox.shrink()
                    : Wrap(
                        alignment: WrapAlignment.end,
                        spacing: VSpacing.space3,
                        runSpacing: VSpacing.space2,
                        children: actions,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thân sheet iPhone (`.t2-lc`): thẻ sản phẩm, câu, hộp cảnh báo, nút xếp dọc.
/// [busy] != null → chỉ còn vòng tải.
class ProductLifecycleSheet extends StatelessWidget {
  const ProductLifecycleSheet({
    super.key,
    required this.product,
    this.text,
    this.extra,
    this.busy,
    this.actions = const [],
  });

  final ProductLifecycleProduct product;
  final String? text;
  final Widget? extra;
  final String? busy;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    if (busy != null) {
      return Padding(
        padding: const EdgeInsets.all(VSpacing.space5),
        child: Align(
          alignment: Alignment.centerLeft,
          heightFactor: 1,
          child: _Busy(busy!, large: true),
        ),
      );
    }
    final sku = product.sku;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(VSpacing.space5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(VSpacing.space3),
              margin: const EdgeInsets.only(bottom: VSpacing.space4),
              decoration: BoxDecoration(
                color: colors.background,
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(VRadius.r12),
              ),
              child: Row(
                spacing: VSpacing.space3,
                children: [
                  ProductThumb(imageUrl: product.imageUrl, size: 44),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefault.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${sku == null || sku.isEmpty ? 'Chưa có mã SKU' : sku} · '
                          '${product.stockText}',
                          style: VTypography.caption.copyWith(color: colors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (text != null)
              Text(
                text!,
                style: VTypography.bodyDefault.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            if (extra != null) ...[const SizedBox(height: VSpacing.space4), extra!],
            const SizedBox(height: VSpacing.space6),
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(height: VSpacing.space2),
              actions[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// Hộp vàng "Cần xác nhận" / "Lưu ý" (`.t2-sheetwarn`).
class ProductWarnBox extends StatelessWidget {
  const ProductWarnBox({super.key, required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final style = VTypography.bodySmall.copyWith(
      color: colors.warning,
      fontWeight: FontWeight.w500,
    );

    return Container(
      padding: const EdgeInsets.all(VSpacing.space3),
      decoration: BoxDecoration(
        color: colors.warningBg,
        border: Border.all(color: colors.warning.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(VRadius.r8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: VSpacing.space2,
            children: [
              VIcon(icon: VIcons.warning, color: colors.warning, size: 20),
              Text(title, style: style.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: VSpacing.space2),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: style),
                  Expanded(child: Text(item, style: style)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
