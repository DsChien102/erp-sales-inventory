import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Thanh đáy SG-14 iPhone (← `.t5rs-foot`, `t5.css:1857-1859`):
/// "Về trang chủ" (viền success) | "Xem chi tiết đơn" (primary success), cao 48, tỉ lệ 1 : 1.6.
class SalesReturnResultActionBar extends StatelessWidget {
  const SalesReturnResultActionBar({
    super.key,
    required this.onGoHome,
    required this.onViewOrderDetail,
    this.maxContentWidth,
  });

  final VoidCallback onGoHome;
  final VoidCallback onViewOrderDetail;
  final double? maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final row = Row(
      children: [
        Expanded(
          flex: 10, // tỉ lệ 1 : 1.6 (t5.css:1857)
          child: SizedBox(
            height: 48, // t5.css:1859
            child: VButton(
              key: const Key('btn_return_result_go_home'),
              label: 'Về trang chủ',
              variant: VButtonVariant.secondary,
              tone: VComponentTone.success,
              fullWidth: true,
              onPressed: onGoHome,
            ),
          ),
        ),
        const SizedBox(width: 8), // t5.css:1857
        Expanded(
          flex: 16,
          child: SizedBox(
            height: 48,
            child: VButton(
              key: const Key('btn_return_result_view_detail'),
              label: 'Xem chi tiết đơn',
              variant: VButtonVariant.primary,
              tone: VComponentTone.success,
              fullWidth: true,
              onPressed: onViewOrderDetail,
            ),
          ),
        ),
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12), // t5.css:1857
        child: maxContentWidth == null
            ? row
            : Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth!),
                  child: row,
                ),
              ),
      ),
    );
  }
}
