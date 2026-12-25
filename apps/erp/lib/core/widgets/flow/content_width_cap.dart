import 'package:flutter/widgets.dart';

/// Bề ngang tối đa của phần nội dung trong trang toàn màn hình, do `StoreShell` đặt.
///
/// Trang nhận cả vùng bên phải thanh menu để nền thanh dưới kéo hết bề ngang,
/// rồi tự bó phần nội dung bằng [CappedContent].
class ContentWidthCap extends InheritedWidget {
  const ContentWidthCap({
    super.key,
    required this.maxWidth,
    required super.child,
  });

  /// `null` = không bó.
  final double? maxWidth;

  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ContentWidthCap>()?.maxWidth;

  @override
  bool updateShouldNotify(ContentWidthCap old) => old.maxWidth != maxWidth;
}

/// Canh giữa [child] và bó theo [ContentWidthCap] gần nhất. Cây con luôn cùng
/// hình dạng dù có bó hay không, để đổi route không làm mất state.
class CappedContent extends StatelessWidget {
  const CappedContent({super.key, this.shrinkHeight = true, required this.child});

  /// `true` → cao vừa nội dung; `false` → nhận hết chiều cao còn lại.
  final bool shrinkHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: shrinkHeight ? 1 : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ContentWidthCap.of(context) ?? double.infinity,
        ),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
