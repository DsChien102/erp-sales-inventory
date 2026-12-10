import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';

/// Đóng màn con rồi báo thành công trên khu Sản phẩm.
///
/// `ProductSubroutePage` có `ScaffoldMessenger` riêng (để toast lỗi nằm trên hộp thoại), nên toast
/// phát ở đó sẽ mất theo route khi `pop`. Thành công thì lấy messenger của app (qua context của
/// `Navigator`), phát sau khi route đã đóng để hiện trên PCC / khu phía sau.
void popWithSuccessToast(BuildContext context, String message, {Object? result}) {
  final appContext = Navigator.of(context).context;
  final router = GoRouter.maybeOf(context);
  if (router != null) {
    router.pop(result);
  } else {
    Navigator.of(context).pop(result);
  }
  SchedulerBinding.instance.addPostFrameCallback((_) {
    if (!appContext.mounted) return;
    VToast.show(appContext, title: 'Thành công', message: message, type: VToastType.success);
  });
}
