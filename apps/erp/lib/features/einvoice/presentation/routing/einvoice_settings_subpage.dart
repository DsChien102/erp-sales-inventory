import 'package:flutter/material.dart';

import '../../logic/order_einvoice_view.dart';

/// Trang con của khu thiết lập HĐĐT.
///
/// - Khổ rộng: trang nằm trong ô chi tiết (nền trong suốt) của `EInvoiceSettingsWide`, đổi mục
///   phải thay ngay; chạy hiệu ứng trượt sẽ thấy nội dung cũ và mới chồng lên nhau.
/// - Khổ hẹp: hiệu ứng đẩy trang (và vuốt để quay lại) mặc định của nền tảng.
///
/// Một lớp cho cả hai khổ để kéo cửa sổ qua ngưỡng không thay route và không mất State.
class EInvoiceSettingsSubpage<T> extends Page<T> {
  const EInvoiceSettingsSubpage({
    required LocalKey super.key,
    super.name,
    required this.child,
  });

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _EInvoiceSettingsSubpageRoute<T>(this);
}

class _EInvoiceSettingsSubpageRoute<T> extends PageRoute<T>
    with MaterialRouteTransitionMixin<T> {
  _EInvoiceSettingsSubpageRoute(EInvoiceSettingsSubpage<T> page) : super(settings: page);

  bool get _wide =>
      navigator != null && einvoiceUsesWebLayout(MediaQuery.sizeOf(navigator!.context));

  /// Giữ State của trang khi kéo cửa sổ qua ngưỡng làm thêm / bớt khung cuộn.
  final _bodyKey = GlobalKey();

  @override
  Widget buildContent(BuildContext context) {
    final body = KeyedSubtree(
      key: _bodyKey,
      child: (settings as EInvoiceSettingsSubpage<T>).child,
    );
    // Thẻ web không cao theo trang con (nằm trong Navigator): nội dung dài thì cuộn trong ô.
    return einvoiceUsesWebLayout(MediaQuery.sizeOf(context))
        ? SingleChildScrollView(child: body)
        : body;
  }

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => _wide ? Duration.zero : super.transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      _wide ? Duration.zero : super.reverseTransitionDuration;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (einvoiceUsesWebLayout(MediaQuery.sizeOf(context))) return child;
    return super.buildTransitions(context, animation, secondaryAnimation, child);
  }
}
