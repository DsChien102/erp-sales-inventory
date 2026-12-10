// Thành phần dùng chung của SP-01 (iPhone + web). Chuẩn: prototype Theme 2
// `app/list.js`, `app/list-web.js`, `styles/t2.css`.
import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/product_list_view.dart';
import '../catalog_storage_image.dart';

/// Ảnh vuông bo `input`; không có ảnh → ô nền canvas có icon.
class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, this.imageUrl, this.size = 40});

  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final radius = BorderRadius.circular(VRadius.input);
    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: colors.background, borderRadius: radius),
      alignment: Alignment.center,
      child: VIcon(icon: VIcons.image, size: 18, color: colors.textMuted), // t2.css:1159
    );
    final reference = imageUrl;
    if (reference == null || reference.isEmpty) return placeholder;
    return CatalogStorageImage(
      storageReference: reference,
      width: size,
      height: size,
      fit: BoxFit.cover,
      borderRadius: radius,
      placeholder: placeholder,
    );
  }
}

class ProductInactiveTag extends StatelessWidget {
  const ProductInactiveTag({super.key});

  @override
  Widget build(BuildContext context) {
    return const VBadge(label: 'Ngừng KD', tone: VComponentTone.neutral, isSmall: true);
  }
}

/// "Hiển thị n / tổng sản phẩm"; đã tải hết → bỏ "/ tổng".
class ProductShownCountText extends StatelessWidget {
  const ProductShownCountText({
    super.key = const Key('txt_product_shown_count'),
    required this.shown,
    required this.total,
    required this.reachedMax,
    required this.style,
  });

  final int shown;
  final int? total;
  final bool reachedMax;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Hiển thị '),
          TextSpan(
            text: '$shown',
            style: TextStyle(color: context.vColors.textPrimary, fontWeight: FontWeight.w600),
          ),
          if (total != null && !reachedMax) TextSpan(text: ' / $total'),
          const TextSpan(text: ' sản phẩm'),
        ],
      ),
      style: style,
    );
  }
}

class ProductListErrorView extends StatelessWidget {
  const ProductListErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: VSpacing.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Lỗi: $message',
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(color: context.vColors.danger),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: VSpacing.space4),
              VButton(label: 'Thử lại', variant: VButtonVariant.secondary, onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}

class ProductListEmptyView extends StatelessWidget {
  const ProductListEmptyView({super.key, required this.copy, this.onCreate});

  final ProductListEmptyCopy copy;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final description = copy.description;
    return Center(
      child: SingleChildScrollView(
        child: VEmptyState(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VEmptyHeader(
                children: [
                  const VEmptyMedia(icon: VIcons.inventory),
                  VEmptyTitle(copy.title),
                  if (description != null) VEmptyDescription(description),
                ],
              ),
              if (copy.showCreate && onCreate != null) ...[
                const SizedBox(height: VSpacing.space8),
                VEmptyContent(
                  child: VButton(label: 'Tạo sản phẩm', leading: VIcons.add, onPressed: onCreate),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ô tìm SP-01: chờ 300 ms sau phím cuối; nút × xoá và tìm ngay.
class ProductSearchField extends StatefulWidget {
  const ProductSearchField({
    super.key,
    required this.onChanged,
    this.height = VSpacing.minTouchTarget,
    this.initial = '',
  });

  final ValueChanged<String> onChanged;
  final double height;
  final String initial;

  @override
  State<ProductSearchField> createState() => _ProductSearchFieldState();
}

class _ProductSearchFieldState extends State<ProductSearchField> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);
  final FocusNode _focus = FocusNode();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => widget.onChanged(value));
  }

  void _clear() {
    _debounce?.cancel();
    setState(_controller.clear);
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final focused = _focus.hasFocus;
    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Container(
        constraints: BoxConstraints(minHeight: widget.height),
        padding: const EdgeInsets.symmetric(horizontal: VSpacing.space3),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(VRadius.input),
          border: Border.all(color: focused ? colors.primary : colors.borderInput),
          boxShadow: focused ? [BoxShadow(color: colors.successBg, spreadRadius: 3)] : null,
        ),
        child: Row(
          children: [
            VIcon(icon: VIcons.search, size: 20, color: colors.textSecondary),
            const SizedBox(width: 5), // t2.css:99
            Expanded(
              child: TextField(
                key: const Key('input_product_search'),
                controller: _controller,
                focusNode: _focus,
                textInputAction: TextInputAction.search,
                onChanged: _onChanged,
                onSubmitted: _onChanged,
                onTapOutside: (_) => _focus.unfocus(),
                style: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
                decoration: InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: 'Tìm tên, SKU, barcode, thông tin bổ sung...',
                  hintMaxLines: 1,
                  hintStyle: VTypography.bodyDefault.copyWith(color: colors.textSecondary),
                ),
              ),
            ),
            if (_controller.text.isNotEmpty)
              IconButton(
                key: const Key('btn_clear_product_search'),
                tooltip: 'Xóa tìm kiếm',
                padding: EdgeInsets.zero,
                // Không nới vùng chạm 48: ô sẽ cao lên khi có chữ.
                style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                constraints: BoxConstraints.tightFor(
                  width: widget.height - 4,
                  height: widget.height - 4,
                ),
                icon: VIcon(icon: VIcons.close, size: 20, color: colors.textSecondary),
                onPressed: _clear,
              ),
          ],
        ),
      ),
    );
  }
}
