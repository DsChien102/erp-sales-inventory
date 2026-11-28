import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../shared/partner_toast.dart';

/// Success toast after person → organization transform (SG-05).
void showPartnerTransformSuccessToast(
  BuildContext context, {
  ScaffoldMessengerState? messenger,
  GlobalKey? areaKey,
}) {
  showPartnerToast(
    context,
    title: 'Thành công',
    message: 'Đã chuyển đổi thành công.',
    type: VToastType.success,
    messenger: messenger,
    areaKey: areaKey,
    toastKey: const Key('toast_partner_transform_success'),
  );
}
