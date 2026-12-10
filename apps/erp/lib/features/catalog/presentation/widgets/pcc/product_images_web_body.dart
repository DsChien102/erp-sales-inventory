import 'package:c45_design_system/design_system.dart';
import 'package:cross_file/cross_file.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../logic/product_images_maintenance_cubit.dart';
import '../catalog_storage_image.dart';
import '../dashed_border_container.dart';

/// Thân hộp thoại Ảnh trên web (← `imagesBody` + `.t2im-*`): vùng thả ở trên, lưới 4 cột ở dưới.
class ProductImagesWebBody extends StatefulWidget {
  const ProductImagesWebBody({
    super.key,
    required this.state,
    this.acceptsDrop = kIsWeb,
    required this.onPick,
    required this.onDrop,
    required this.onSetPrimary,
    required this.onRemove,
    required this.onPreview,
  });

  final ProductImagesMaintenanceState state;

  /// `desktop_drop` không có plugin iOS: máy không nhận thả (iPad ngang ≥ 840) dùng nút mở sheet nguồn ảnh.
  final bool acceptsDrop;
  final VoidCallback onPick;
  final ValueChanged<List<XFile>> onDrop;
  final ValueChanged<int> onSetPrimary;
  final ValueChanged<int> onRemove;
  final VoidCallback onPreview;

  @override
  State<ProductImagesWebBody> createState() => _ProductImagesWebBodyState();
}

class _ProductImagesWebBodyState extends State<ProductImagesWebBody> {
  bool _dragging = false;

  bool get _full => widget.state.images.length >= 8;
  bool get _uploading => widget.state.status == ProductImagesMaintenanceStatus.uploading;
  bool get _dropEnabled => !_full && !_uploading;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final images = widget.state.images;

    Widget drop = _ImageDropZone(
      acceptsDrop: widget.acceptsDrop,
      enabled: _dropEnabled,
      dragging: _dragging,
      onPick: widget.onPick,
    );
    if (widget.acceptsDrop) {
      drop = DropTarget(
        enable: _dropEnabled,
        onDragEntered: (_) => setState(() => _dragging = true),
        onDragExited: (_) => setState(() => _dragging = false),
        onDragDone: (detail) {
          setState(() => _dragging = false);
          if (_dropEnabled) widget.onDrop(detail.files);
        },
        child: drop,
      );
    }

    final tiles = <Widget>[
      for (var i = 0; i < images.length; i++)
        _WebImageTile(
          image: images[i],
          onSetPrimary: () => widget.onSetPrimary(i),
          onRemove: () => widget.onRemove(i),
        ),
      if (_uploading) const _WebUploadingTile(),
    ];

    final hint = _full
        ? RichText(
            text: TextSpan(
              style: VTypography.bodySmall.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              children: [
                TextSpan(
                  text: 'Đã đạt tối đa 8 ảnh. ',
                  style: VTypography.bodySmall.copyWith(
                    color: colors.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const TextSpan(text: 'Xóa bớt ảnh nếu muốn thêm ảnh mới.'),
              ],
            ),
          )
        : Text(
            'Chạm vào ảnh để đặt làm ảnh mặc định. Tối đa 8 ảnh.',
            style: VTypography.bodySmall.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        drop,
        if (tiles.isNotEmpty)
          GridView.count(
            crossAxisCount: 4,
            crossAxisSpacing: VSpacing.space3,
            mainAxisSpacing: VSpacing.space3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: tiles,
          ),
        const SizedBox(height: VSpacing.space3),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: hint),
            if (images.isNotEmpty) ...[
              const SizedBox(width: VSpacing.space4),
              TextButton(
                onPressed: widget.onPreview,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: colors.textBrand,
                  textStyle: VTypography.bodyDefault.copyWith(fontWeight: FontWeight.w600),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(VRadius.button),
                  ),
                ),
                child: const Text('Xem trước ảnh'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _ImageDropZone extends StatelessWidget {
  const _ImageDropZone({
    required this.acceptsDrop,
    required this.enabled,
    required this.dragging,
    required this.onPick,
  });

  final bool acceptsDrop;
  final bool enabled;
  final bool dragging;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final active = dragging && enabled;
    final zone = DashedBorderContainer(
      radius: VRadius.card,
      color: active ? colors.primary : colors.borderStrong,
      strokeWidth: 1.5,
      dashWidth: 4,
      dashSpace: 3,
      child: Container(
        padding: const EdgeInsets.all(VSpacing.space4),
        decoration: BoxDecoration(
          color: active ? colors.surfaceBrand : VColors.neutral50,
          borderRadius: BorderRadius.circular(VRadius.card),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.surfaceBrand,
                borderRadius: BorderRadius.circular(VRadius.iconBox),
              ),
              child: Center(
                child: VIcon(icon: VIcons.cloudUpload, size: 22, color: colors.primary),
              ),
            ),
            const SizedBox(width: VSpacing.space4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    acceptsDrop ? 'Kéo thả ảnh vào đây' : 'Thêm ảnh từ máy',
                    style: VTypography.bodyDefault.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Tối đa 8 ảnh cho mỗi sản phẩm.',
                    style: VTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: VSpacing.space4),
            VButton(
              label: acceptsDrop ? 'Chọn ảnh từ máy' : 'Thêm ảnh',
              variant: VButtonVariant.secondary,
              onPressed: enabled ? onPick : null,
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: VSpacing.space4),
      child: enabled ? zone : Opacity(opacity: VOpacity.disabled, child: zone),
    );
  }
}

class _WebImageTile extends StatefulWidget {
  const _WebImageTile({
    required this.image,
    required this.onSetPrimary,
    required this.onRemove,
  });

  final ProductImageStateItem image;
  final VoidCallback onSetPrimary;
  final VoidCallback onRemove;

  @override
  State<_WebImageTile> createState() => _WebImageTileState();
}

class _WebImageTileState extends State<_WebImageTile> {
  bool _hover = false;
  bool _focused = false;

  MouseTracker get _mouseTracker => RendererBinding.instance.mouseTracker;

  @override
  void initState() {
    super.initState();
    _mouseTracker.addListener(_onMouseChanged);
  }

  @override
  void dispose() {
    _mouseTracker.removeListener(_onMouseChanged);
    super.dispose();
  }

  void _onMouseChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final image = widget.image;
    // Máy không có chuột (iPad ngang ≥ 840): ✕ luôn hiện, nếu không thì không xoá được ảnh.
    final showX = _hover || _focused || !_mouseTracker.mouseIsConnected;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onSetPrimary,
        child: Container(
          decoration: BoxDecoration(
            color: colors.background,
            border: Border.all(
              color: image.isPrimary ? colors.primary : colors.borderDefault,
              width: image.isPrimary ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(VRadius.input),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CatalogStorageImage(
                storageReference: image.storageKey,
                localPath: image.localPath,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                placeholder: ColoredBox(color: colors.surfaceAlt),
              ),
              if (image.isPrimary)
                Positioned(
                  left: 6,
                  bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Mặc định',
                      style: VTypography.labelSmall.copyWith(
                        color: colors.textInverse,
                        fontWeight: FontWeight.w600,
                        height: 16 / 12,
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 4,
                right: 4,
                child: Focus(
                  onFocusChange: (f) => setState(() => _focused = f),
                  child: AnimatedOpacity(
                    opacity: showX ? 1 : 0,
                    duration: const Duration(milliseconds: 120),
                    child: Semantics(
                      button: true,
                      label: 'Xóa ảnh',
                      child: InkWell(
                        onTap: widget.onRemove,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: VColors.neutral900.withValues(alpha: 0.6), // t2.css:881
                          ),
                          child: Center(
                            child: VIcon(icon: VIcons.close, size: 16, color: colors.textInverse),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebUploadingTile extends StatelessWidget {
  const _WebUploadingTile();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return DashedBorderContainer(
      radius: VRadius.input,
      color: colors.borderStrong,
      child: const Center(
        child: SizedBox(width: 36, height: 36, child: CircularProgressIndicator()),
      ),
    );
  }
}
