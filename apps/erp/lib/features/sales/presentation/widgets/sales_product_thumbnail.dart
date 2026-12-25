import 'package:erp/core/media/catalog_storage_image.dart';
import 'package:flutter/material.dart';
import 'package:c45_design_system/design_system.dart';

/// Product thumbnail square.
class SalesProductThumbnail extends StatelessWidget {
  const SalesProductThumbnail({
    super.key,
    this.size = 40.0,
    this.iconSize = 20.0,
    this.borderRadius = VRadius.r8,
    this.icon = VIcons.inventory,
    this.backgroundColor,
    this.iconColor,
    this.image,
    this.imageRef,
  });

  final double size;
  final double iconSize;
  final double borderRadius;
  final VIcons icon;
  final Color? backgroundColor;
  final Color? iconColor;
  final Widget? image;

  /// Ảnh sản phẩm (URL hoặc khoá lưu trữ); thiếu hoặc lỗi tải thì hiện [icon].
  final String? imageRef;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final bg = backgroundColor ?? colors.surfaceAlt;
    final fg = iconColor ?? colors.textSecondary;
    final placeholder = Center(
      child: VIcon(icon: icon, size: iconSize, color: fg),
    );
    final reference = imageRef?.trim() ?? '';

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: ColoredBox(
        color: bg,
        child: SizedBox(
          width: size,
          height: size,
          child: image != null
              ? Center(child: image)
              : reference.isEmpty
              ? placeholder
              : CatalogStorageImage(
                  storageReference: reference,
                  width: size,
                  height: size,
                  placeholder: placeholder,
                ),
        ),
      ),
    );
  }
}
