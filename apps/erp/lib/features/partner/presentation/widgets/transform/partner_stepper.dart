import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Thanh 3 bước ngang khổ web cho PT-11 (`.wtf-stepbar` / `.wtf-steps`, Q12, Q20).
class PartnerStepper extends StatelessWidget {
  const PartnerStepper({super.key, required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 4, 32, 14),
        // Align nới ràng buộc chặt từ Column cha để max-width 640 có hiệu lực (form-web.css:125).
        child: Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Row(
              children: [
                _StepItem(number: 1, label: 'Thông tin tổ chức', current: step),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Container(
                      key: const Key('transform_step_connector_1'),
                      height: 1,
                      color: colors.borderStrong,
                    ),
                  ),
                ),
                _StepItem(number: 2, label: 'Xem trước', current: step),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Container(
                      key: const Key('transform_step_connector_2'),
                      height: 1,
                      color: colors.borderStrong,
                    ),
                  ),
                ),
                _StepItem(number: 3, label: 'Xác nhận', current: step),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.number,
    required this.label,
    required this.current,
  });

  final int number;
  final String label;
  final int current;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isDone = number < current;
    final isOn = number == current;
    final active = isDone || isOn;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? colors.primary : colors.surface,
            border: Border.all(
              color: active ? colors.primary : colors.borderStrong,
            ),
          ),
          alignment: Alignment.center,
          child: isDone
              ? VIcon(icon: VIcons.check, size: 12, color: colors.textInverse)
              : Text(
                  '$number',
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isOn ? colors.textInverse : colors.textSecondary,
                  ),
                ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: VTypography.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: isOn ? colors.textBrand : colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
