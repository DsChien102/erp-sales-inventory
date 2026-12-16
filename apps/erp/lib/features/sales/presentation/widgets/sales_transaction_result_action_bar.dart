import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

class SalesTransactionResultActionBar extends StatelessWidget {
  const SalesTransactionResultActionBar({
    super.key,
    required this.onGoHome,
    required this.onCreateNewOrder,
    this.isErrorState = false,
    this.onRetryLoad,
  });

  final VoidCallback onGoHome;
  final VoidCallback onCreateNewOrder;
  final bool isErrorState;
  final VoidCallback? onRetryLoad;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12), // t5.css:1857
        child: Row(
          children: [
            Expanded(
              flex: 10, // tỉ lệ 1 : 1.6 (t5.css:1857)
              child: SizedBox(
                height: 48, // t5.css:1859
                child: VButton(
                  key: const Key('btn_sg06_home'),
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
                  key: const Key('btn_sg06_new_order'),
                  label: isErrorState ? 'Thử tải lại' : 'Tạo đơn mới',
                  tone: isErrorState ? VComponentTone.danger : VComponentTone.success,
                  fullWidth: true,
                  onPressed: isErrorState ? onRetryLoad : onCreateNewOrder,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
