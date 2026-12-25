import 'package:erp/features/iam/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/session/session_controller.dart';

Future<void> openTenantContextSelector(BuildContext context) async {
  final cubit = context.read<SessionController>();
  if (cubit.state.tenantsLoading) return;
  // Luôn tải lại: tổ chức có thể vừa bị tạm ngừng hoặc vừa được kích hoạt lại.
  await cubit.loadAccessibleTenants();
  if (!context.mounted) return;

  await showSelectOrganizationBottomSheet(
    context: context,
    organizations: cubit.state.tenants,
    emptyStateType: cubit.selectorEmptyStateType,
    onRetryLoad: cubit.retryLoadAccessibleTenants,
    onEmptyAction: () => cubit.loadAccessibleTenants(),
    // Lỗi → "Không thể chuyển sang <tên>." (US-04.1 FR-03), không hiện mã kỹ thuật.
    onConfirmSwitch: (org) => cubit.switchTo(org.id),
  );
  cubit.consumeOpenSelectorRequest();
}
