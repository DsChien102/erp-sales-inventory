// Khu Sản phẩm trên web: bảng đủ ngang; đang mở sản phẩm → bảng thu hẹp + ngăn 560.
// Vùng khu < 920 → ngăn đè lên bảng, bóng + nền mờ (chốt 2026-12-07, t2.css:1551-1563).
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

const double kProductDetailPaneWidth = 560;
const double kProductAreaOverlayBelow = 920;

class ProductAreaWide extends StatefulWidget {
  const ProductAreaWide({
    super.key,
    required this.list,
    required this.child,
    required this.paneOpen,
    required this.onClosePane,
  });

  final Widget list;

  /// Navigator lồng của ShellRoute: luôn được gắn, ẩn khi chưa chọn sản phẩm.
  final Widget child;

  final bool paneOpen;
  final VoidCallback onClosePane;

  @override
  State<ProductAreaWide> createState() => _ProductAreaWideState();
}

class _ProductAreaWideState extends State<ProductAreaWide> {
  final GlobalKey<ScaffoldMessengerState> _listKey = GlobalKey<ScaffoldMessengerState>();
  final GlobalKey _paneKey = GlobalKey();
  final GlobalKey _stackKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final overlay = widget.paneOpen && constraints.maxWidth < kProductAreaOverlayBelow;
        final beside = widget.paneOpen && !overlay;
        // Viền trái 1 khi đứng cạnh bảng.
        final paneWidth = kProductDetailPaneWidth + (overlay ? 0 : 1);

        // Một hình cây cho cả 3 trường hợp: bảng và ngăn giữ State.
        final area = KeyedSubtree(
          key: _stackKey,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                right: beside ? paneWidth : 0,
                // Messenger riêng cho bảng: toast của ngăn không hiện lặp ở cả hai cột.
                child: ScaffoldMessenger(key: _listKey, child: widget.list),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: !overlay,
                  child: Offstage(
                    offstage: !overlay,
                    child: GestureDetector(
                      key: const Key('product_area_scrim'),
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onClosePane,
                      child: ColoredBox(color: VColors.neutral900.withValues(alpha: 0.48)),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: paneWidth,
                child: Offstage(
                  offstage: !widget.paneOpen,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.background,
                      boxShadow: overlay ? VShadows.e3 : null,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: overlay ? 0 : 1,
                          child: ColoredBox(color: colors.borderDefault),
                        ),
                        Expanded(
                          child: KeyedSubtree(key: _paneKey, child: widget.child),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

        // Ngăn đóng thì còn Scaffold này để toast của ngăn vẫn hiện (vd vừa xoá sản phẩm).
        // Ngăn mở thì bỏ: toast nằm trong Scaffold của ngăn, không trải cả khu.
        // `_stackKey` giữ State khi đổi lớp bọc.
        if (widget.paneOpen) return area;
        return Scaffold(
          backgroundColor: Colors.transparent,
          resizeToAvoidBottomInset: false,
          body: area,
        );
      },
    );
  }
}
