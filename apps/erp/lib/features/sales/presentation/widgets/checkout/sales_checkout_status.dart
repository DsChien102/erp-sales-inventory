import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_checkout_state.dart';
import 'package:erp/features/sales/logic/sales_checkout_view.dart';
import 'package:flutter/material.dart';

/// Nội dung trạng thái D-07 / D-08 / D-09 dùng chung cả iPhone và web (← `CHECKOUT_STATUS`).
class SalesCheckoutStatusBody extends StatelessWidget {
  const SalesCheckoutStatusBody({
    super.key,
    required this.branch,
    required this.state,
    required this.onCheckAgain,
    required this.onBackToCompose,
    this.fill = true,
  });

  final SalesCheckoutBodyBranch branch;
  final SalesCheckoutState state;
  final VoidCallback onCheckAgain;
  final VoidCallback onBackToCompose;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final (
      Widget media,
      String title,
      String desc,
      VComponentTone tone,
      Widget? action,
    ) = switch (branch) {
      SalesCheckoutBodyBranch.recovering => (
        const SizedBox(
          width: 40, // t5.css:2337
          height: 40,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        'Đang kiểm tra kết quả…',
        'Mất kết nối khi hoàn tất đơn. Hệ thống đang tra lại kết quả — không thanh toán lại.',
        VComponentTone.neutral,
        null,
      ),
      SalesCheckoutBodyBranch.unknown => (
        const VEmptyMedia(icon: VIcons.warning, tone: VComponentTone.warning),
        'Chưa xác định được kết quả',
        'Chưa biết đơn đã hoàn tất hay chưa. Kiểm tra lại trước khi thu tiền lần nữa.',
        VComponentTone.warning,
        VButton(
          key: const Key('btn_sg05_check_again'),
          label: 'Kiểm tra lại',
          tone: VComponentTone.success,
          onPressed: onCheckAgain,
        ),
      ),
      SalesCheckoutBodyBranch.blocked => (
        const VEmptyMedia(icon: VIcons.close, tone: VComponentTone.danger),
        'Đơn bị chặn khi hoàn tất',
        state.attemptErrorMessage ?? 'Vui lòng quay lại đơn để kiểm tra.',
        VComponentTone.danger,
        VButton(
          key: const Key('btn_sg05_back_to_compose'),
          label: 'Quay lại đơn',
          tone: VComponentTone.success,
          onPressed: onBackToCompose,
        ),
      ),
      _ => (
        const SizedBox.shrink(),
        '',
        '',
        VComponentTone.neutral,
        null,
      ),
    };

    final empty = VEmptyState(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VEmptyHeader(
            children: [
              if (branch == SalesCheckoutBodyBranch.recovering)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12), // t5.css:2337
                  child: media,
                )
              else
                // Tone chỉ tô ô nền icon, tiêu đề giữ màu chữ thường (`emptyMedia(c.media)`).
                media,
              VEmptyTitle(title),
              VEmptyDescription(desc),
            ],
          ),
          if (action != null)
            VEmptyContent(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: action,
              ),
            ),
        ],
      ),
    );

    if (!fill) return empty;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: empty,
      ),
    );
  }
}
