import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../logic/partner_status_cubit.dart';
import '../shared/partner_toast.dart';

/// Success toast after creating a partner (D-10 / VD-09 / UI-13).
void showPartnerCreateSuccessToast(
  BuildContext context, {
  ScaffoldMessengerState? messenger,
  GlobalKey? areaKey,
}) {
  showPartnerToast(
    context,
    title: 'Thành công',
    message: 'Đã tạo KH & NCC thành công',
    type: VToastType.success,
    messenger: messenger,
    areaKey: areaKey,
  );
}

/// Success toast after updating a partner (UI-14 / IR-14 / VD-09).
void showPartnerUpdateSuccessToast(
  BuildContext context, {
  ScaffoldMessengerState? messenger,
  GlobalKey? areaKey,
}) {
  showPartnerToast(
    context,
    title: 'Thành công',
    message: 'Đã cập nhật hồ sơ KH & NCC',
    type: VToastType.success,
    messenger: messenger,
    areaKey: areaKey,
  );
}

/// Success toast after deactivating a partner (S7).
void showPartnerDeactivateSuccessToast(
  BuildContext context, {
  ScaffoldMessengerState? messenger,
  GlobalKey? areaKey,
}) {
  showPartnerToast(
    context,
    title: 'Thành công',
    message: PartnerStatusCubit.deactivateSuccessMessage,
    type: VToastType.success,
    messenger: messenger,
    areaKey: areaKey,
  );
}

/// Success toast after reactivating a partner (S7).
void showPartnerReactivateSuccessToast(
  BuildContext context, {
  ScaffoldMessengerState? messenger,
  GlobalKey? areaKey,
}) {
  showPartnerToast(
    context,
    title: 'Thành công',
    message: PartnerStatusCubit.reactivateSuccessMessage,
    type: VToastType.success,
    messenger: messenger,
    areaKey: areaKey,
  );
}

/// Success toast after soft-deleting a partner (S8).
void showPartnerSoftDeleteSuccessToast(
  BuildContext context, {
  ScaffoldMessengerState? messenger,
  GlobalKey? areaKey,
}) {
  showPartnerToast(
    context,
    title: 'Thành công',
    message: PartnerStatusCubit.softDeleteSuccessMessage,
    type: VToastType.success,
    messenger: messenger,
    areaKey: areaKey,
  );
}
