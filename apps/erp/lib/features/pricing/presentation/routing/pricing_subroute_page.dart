// Chép từ ProductSubroutePage (T2-F2). Gom về core/ sau — PLAN 10-8 Theme 4.
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/config/wide_layout.dart';

/// Cho màn con biết đang đứng trong hộp thoại (web) hay toàn màn (iPhone).
/// Không có scope (route khai báo thẳng bằng `builder`) → toàn màn.
class PricingSubrouteScope extends InheritedWidget {
  const PricingSubrouteScope({
    super.key,
    required this.isDialog,
    required this.maxWidth,
    required super.child,
  });

  final bool isDialog;
  final double maxWidth;

  static PricingSubrouteScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PricingSubrouteScope>();

  @override
  bool updateShouldNotify(PricingSubrouteScope old) =>
      old.isDialog != isDialog || old.maxWidth != maxWidth;
}

/// Một lớp cho cả hai khổ: `Page.canUpdate` so `runtimeType`, đổi lớp theo bề ngang
/// sẽ thay route và mất State khi kéo cửa sổ.
class PricingSubroutePage<T> extends Page<T> {
  const PricingSubroutePage({
    required LocalKey super.key,
    required this.maxWidth,
    required this.child,
    this.maxHeightFactor = 0.85,
    this.hideWhenCovered = false,
  });

  final double maxWidth;
  final double maxHeightFactor;

  /// Web: khi một route khác (không phải đáy) chồng lên, ẩn hộp **và nền mờ** của trang này
  /// (State còn giữ) để chỉ còn một nền mờ — lịch sử chồng lên chi tiết (F6).
  final bool hideWhenCovered;
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _PricingSubrouteRoute<T>(this);
}

class _PricingSubrouteRoute<T> extends PageRoute<T> {
  _PricingSubrouteRoute(PricingSubroutePage<T> page) : super(settings: page);

  /// Giữ State của màn con khi khung chuyển cảnh đổi giữa hộp thoại và toàn màn.
  final _bodyKey = GlobalKey();
  final _stackKey = GlobalKey();

  PricingSubroutePage<T> get _page => settings as PricingSubroutePage<T>;

  bool get _wide => navigator != null && isWideLayout(navigator!.context);

  @override
  bool get opaque => false;

  @override
  bool get maintainState => true;

  @override
  bool get barrierDismissible => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration =>
      _wide ? const Duration(milliseconds: 150) : const Duration(milliseconds: 300);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final wide = isWideLayout(context);
    final colors = context.vColors;
    final dismiss = <Type, Action<Intent>>{
      DismissIntent: CallbackAction<DismissIntent>(onInvoke: (_) => navigator?.maybePop()),
    };
    return KeyedSubtree(
      key: _bodyKey,
      child: Shortcuts(
        shortcuts: const {SingleActivator(LogicalKeyboardKey.escape): DismissIntent()},
        child: Actions(
          actions: dismiss,
          child: Focus(
            autofocus: true,
            // Messenger + Scaffold riêng: toast của màn con hiện trên hộp thoại, không chìm dưới nền mờ.
            // Cùng một hình cây ở cả hai khổ.
            child: ScaffoldMessenger(
              child: Scaffold(
                backgroundColor: Colors.transparent,
                resizeToAvoidBottomInset: false,
                body: Actions(
                  actions: dismiss,
                  child: _CoverAware(
                    hideWhenCovered: wide && _page.hideWhenCovered,
                    child: Stack(
                      key: _stackKey,
                      fit: StackFit.expand,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: wide ? () => navigator?.maybePop() : null,
                          child: ColoredBox(
                            color: wide
                                ? VColors.neutral900.withValues(alpha: 0.48) // overlay-black-48
                                : colors.background,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(wide ? VSpacing.space4 : 0), // shell.css:112
                          child: Center(
                            child: ConstrainedBox(
                              constraints: wide
                                  ? BoxConstraints(
                                      minWidth: 0,
                                      maxWidth: _page.maxWidth,
                                      // shell.css:112 — max-height % tính trên
                                      // lớp phủ đã trừ đệm 16 hai đầu.
                                      maxHeight:
                                          (MediaQuery.sizeOf(context).height -
                                              2 * VSpacing.space4) *
                                          _page.maxHeightFactor,
                                    )
                                  : BoxConstraints.tight(MediaQuery.sizeOf(context)),
                              child: PricingSubrouteScope(
                                isDialog: wide,
                                maxWidth: _page.maxWidth,
                                child: _page.child,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (isWideLayout(context)) return FadeTransition(opacity: animation, child: child);
    return Theme.of(
      context,
    ).pageTransitionsTheme.buildTransitions<T>(this, context, animation, secondaryAnimation, child);
  }
}

/// Ẩn thân (giữ State) khi bị một `PageRoute` khác che lên (T4-F3 Q31).
/// `DialogRoute` / sheet (`PopupRoute`) không kích `secondaryAnimation` của `PageRoute`,
/// nên hộp thoại con mở trên form vẫn thấy form phía sau.
class _CoverAware extends StatelessWidget {
  const _CoverAware({required this.hideWhenCovered, required this.child});

  final bool hideWhenCovered;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!hideWhenCovered) return child;
    final secondary = ModalRoute.of(context)?.secondaryAnimation;
    if (secondary == null) return child;
    return AnimatedBuilder(
      animation: secondary,
      builder: (context, child) {
        final status = secondary.status;
        final visible = status == AnimationStatus.dismissed || status == AnimationStatus.reverse;
        return Visibility(
          visible: visible,
          maintainState: true,
          maintainAnimation: true,
          child: child!,
        );
      },
      child: child,
    );
  }
}
