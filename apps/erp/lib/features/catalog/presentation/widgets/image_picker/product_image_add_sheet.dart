import 'package:c45_design_system/design_system.dart';
import 'package:cross_file/cross_file.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:erp/core/config/wide_layout.dart';

import '../../../logic/product_images_maintenance_cubit.dart';
import '../dashed_border_container.dart';

sealed class ProductImageAddChoice {
  const ProductImageAddChoice();
}

final class ProductImageAddPick extends ProductImageAddChoice {
  const ProductImageAddPick(this.source);
  final ProductImageSource source;
}

final class ProductImageAddDropped extends ProductImageAddChoice {
  const ProductImageAddDropped(this.files);
  final List<XFile> files;
}

class ProductImageAddSheet {
  const ProductImageAddSheet._();

  static Future<ProductImageAddChoice?> show(
    BuildContext context, {
    bool acceptsDrop = kIsWeb,
  }) {
    if (isWideLayout(context)) {
      return showDialog<ProductImageAddChoice>(
        context: context,
        builder: (dialogCtx) => VSheetDialog(
          title: 'Thêm ảnh sản phẩm',
          child: ProductImageAddWebBody(
            acceptsDrop: acceptsDrop,
            onPick: (source) => Navigator.of(dialogCtx).pop(ProductImageAddPick(source)),
            onDrop: (files) => Navigator.of(dialogCtx).pop(ProductImageAddDropped(files)),
            onCancel: () => Navigator.of(dialogCtx).pop(),
          ),
        ),
      );
    }

    return showCupertinoModalPopup<ProductImageAddChoice>(
      context: context,
      builder: (sheetCtx) {
        final colors = sheetCtx.vColors;
        return CupertinoTheme(
          data: CupertinoThemeData(primaryColor: colors.primary),
          child: CupertinoActionSheet(
            title: const Text('Thêm ảnh sản phẩm'),
            actions: [
              CupertinoActionSheetAction(
                onPressed: () => Navigator.of(sheetCtx).pop(
                  const ProductImageAddPick(ProductImageSource.camera),
                ),
                child: const Text('Chụp ảnh'),
              ),
              CupertinoActionSheetAction(
                onPressed: () => Navigator.of(sheetCtx).pop(
                  const ProductImageAddPick(ProductImageSource.gallery),
                ),
                child: const Text('Chọn từ thư viện'),
              ),
              CupertinoActionSheetAction(
                onPressed: () => Navigator.of(sheetCtx).pop(
                  const ProductImageAddPick(ProductImageSource.file),
                ),
                child: const Text('Chọn tệp'),
              ),
            ],
            cancelButton: CupertinoActionSheetAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(sheetCtx).pop(),
              child: const Text('Hủy'),
            ),
          ),
        );
      },
    );
  }
}

class ProductImageAddWebBody extends StatefulWidget {
  const ProductImageAddWebBody({
    super.key,
    this.acceptsDrop = kIsWeb,
    required this.onPick,
    required this.onDrop,
    required this.onCancel,
  });

  final bool acceptsDrop;
  final ValueChanged<ProductImageSource> onPick;
  final ValueChanged<List<XFile>> onDrop;
  final VoidCallback onCancel;

  @override
  State<ProductImageAddWebBody> createState() => _ProductImageAddWebBodyState();
}

class _ProductImageAddWebBodyState extends State<ProductImageAddWebBody> {
  bool _dragging = false;
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final active = _dragging || _hovering;

    Widget dropZone = DashedBorderContainer(
      color: active ? colors.primary : colors.borderInput,
      strokeWidth: 1.5,
      radius: VRadius.card,
      child: Material(
        color: active ? colors.surfaceBrand : VColors.neutral50,
        borderRadius: BorderRadius.circular(VRadius.card),
        child: InkWell(
          onTap: () => widget.onPick(ProductImageSource.gallery),
          onHover: (h) => setState(() => _hovering = h),
          borderRadius: BorderRadius.circular(VRadius.card),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.surfaceBrand,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.cloud_upload_outlined, size: 24, color: colors.primary),
                ),
                const SizedBox(height: 10),
                // t2.css:714
                Text(
                  widget.acceptsDrop ? 'Kéo thả ảnh vào đây' : 'Thêm ảnh từ máy',
                  style: TextStyle(
                    fontSize: 16,
                    height: 24 / 16,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                VText(
                  'hoặc',
                  variant: VTextVariant.bodySmall,
                  color: colors.textSecondary,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 40),
                  child: VButton(
                    label: 'Chọn ảnh từ máy',
                    onPressed: () => widget.onPick(ProductImageSource.gallery),
                  ),
                ),
                const SizedBox(height: 14),
                VText(
                  'Tối đa 8 ảnh cho mỗi sản phẩm.',
                  variant: VTextVariant.caption,
                  color: colors.textSecondary,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.acceptsDrop) {
      dropZone = DropTarget(
        onDragEntered: (_) => setState(() => _dragging = true),
        onDragExited: (_) => setState(() => _dragging = false),
        onDragDone: (detail) {
          setState(() => _dragging = false);
          widget.onDrop(detail.files);
        },
        child: dropZone,
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          dropZone,
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              VText(
                'Không có ảnh sẵn?',
                variant: VTextVariant.bodySmall,
                color: colors.textSecondary,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              InkWell(
                onTap: () => widget.onPick(ProductImageSource.camera),
                borderRadius: BorderRadius.circular(6),
                hoverColor: colors.surfaceBrand,
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.camera_alt_outlined, size: 16, color: colors.textBrand),
                      const SizedBox(width: 6),
                      VText(
                        'Chụp ảnh bằng camera',
                        variant: VTextVariant.bodySmall,
                        color: colors.textBrand,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 96, minHeight: 40),
                  child: VButton(
                    variant: VButtonVariant.secondary,
                    label: 'Hủy',
                    onPressed: widget.onCancel,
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
