import 'dart:async';

/// Cầu nối cho `SalesComposeRoute.onExit`: đổi mục ở thanh bên / Back trình duyệt
/// là `router.go(...)`, không qua `PopScope` (TH-05 BR-08). Theo khuôn
/// `ProductLeaveGuard`.
abstract final class SalesComposeLeaveGuard {
  static Future<bool> Function()? _confirm;

  static void register(Future<bool> Function() confirm) => _confirm = confirm;

  /// Chỉ gỡ nếu [confirm] vẫn là hàm đang giữ (tránh gỡ nhầm hàm của màn mới).
  static void unregister(Future<bool> Function() confirm) {
    if (_confirm == confirm) _confirm = null;
  }

  static Future<bool> confirmExit() async => await _confirm?.call() ?? true;
}
