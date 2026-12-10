import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Lỗi tải màn con (← `retryBody` / `.t2pb-err`): câu giữa + "Thử lại".
/// [onRetry] null (không có quyền) → chỉ câu. [dialog]: lề dọc 24 như hộp web.
class ProductRetryBody extends StatelessWidget {
  const ProductRetryBody({
    super.key,
    required this.message,
    this.onRetry,
    this.dialog = false,
  });

  final String message;
  final VoidCallback? onRetry;
  final bool dialog;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        VText(
          message,
          variant: VTextVariant.bodyDefault,
          color: dialog ? colors.textPrimary : colors.textSecondary,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        if (onRetry != null) ...[
          const SizedBox(height: VSpacing.space4),
          ConstrainedBox(
            constraints: const BoxConstraints.tightFor(height: 40),
            child: VButton(
              label: 'Thử lại',
              variant: VButtonVariant.secondary,
              onPressed: onRetry,
            ),
          ),
        ],
      ],
    );
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: dialog ? 24 : VSpacing.space6,
          horizontal: VSpacing.space4,
        ),
        child: body,
      ),
    );
  }
}
