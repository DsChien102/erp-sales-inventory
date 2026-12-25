import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/session/session_controller.dart';
import '../../../core/session/session_state.dart';

/// Bọc toàn app: khi bị tạm ngừng / loại khỏi tổ chức đang dùng mà còn tổ chức khác,
/// đóng các màn đang mở (dữ liệu của tổ chức cũ), về Trang chủ và báo đã chuyển tổ chức.
class TenantAccessLostListener extends StatelessWidget {
  const TenantAccessLostListener({
    super.key,
    required this.session,
    required this.router,
    required this.child,
  });

  final SessionController session;
  final GoRouter router;
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<SessionController, SessionState>(
    bloc: session,
    listenWhen: (previous, current) =>
        current.accessLostNotice != null &&
        previous.accessLostNotice != current.accessLostNotice,
    listener: (_, state) {
      final notice = state.accessLostNotice!;
      session.consumeAccessLostNotice();
      final navigatorKey = router.routerDelegate.navigatorKey;
      // Hộp / sheet không gắn với route nên `go` không tự đóng.
      navigatorKey.currentState?.popUntil((route) => route.settings is Page);
      router.go('/');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final navigatorContext = navigatorKey.currentContext;
        if (navigatorContext == null || !navigatorContext.mounted) return;
        showVAdaptiveSheet<void>(
          context: navigatorContext,
          child: _TenantAccessLostContent(notice: notice),
        );
      });
    },
    child: child,
  );
}

class _TenantAccessLostContent extends StatelessWidget {
  const _TenantAccessLostContent({required this.notice});

  final TenantAccessLostNotice notice;

  @override
  Widget build(BuildContext context) {
    final lost = notice.lostTenantName;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: VSpacing.screenMobile,
        vertical: VSpacing.space4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: VText(
              notice.suspended
                  ? 'Bạn đã bị tạm ngừng ở "$lost"'
                  : 'Bạn không còn là thành viên của "$lost"',
              variant: VTextVariant.headingH3,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const VGap.sm(),
          VText(
            'Ứng dụng đã chuyển sang tổ chức "${notice.currentTenantName}". '
            '${notice.suspended ? 'Liên hệ Chủ cửa hàng của "$lost" để được kích hoạt lại.' : 'Liên hệ Chủ cửa hàng của "$lost" nếu bạn cần được mời lại.'}',
            variant: VTextVariant.bodyDefault,
            color: context.vColors.textSecondary,
          ),
          const VGap.lg(),
          VButton(
            label: 'Đã hiểu',
            fullWidth: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const VGap.md(),
        ],
      ),
    );
  }
}
