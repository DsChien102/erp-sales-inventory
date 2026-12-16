/// Khoá điều hướng rời khỏi `/sales/checkout` khi trình duyệt bấm Back (T5-F4 Q8, Q27).
/// `SalesCheckoutPage` gán `isLocked` trong `initState` và xoá trong `dispose`.
abstract final class SalesCheckoutExitGuard {
  static bool Function()? isLocked;

  static bool get locked => isLocked?.call() ?? false;
}
