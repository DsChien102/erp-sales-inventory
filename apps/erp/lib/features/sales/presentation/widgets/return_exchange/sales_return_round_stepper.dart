import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Bước ± dạng viên tròn cho SG-12 iPhone (T5-F7 Q5, ← `.t5rk-step`).
/// Thứ tự nút là `−` rồi `+` để giữ test tìm `InkWell.last` trong `qty_return_<id>`.
class SalesReturnRoundStepper extends StatelessWidget {
  const SalesReturnRoundStepper({
    super.key,
    required this.id,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    this.max,
    this.enabled = true,
  });

  final String id;
  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final int? max;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final decDisabled = !enabled || quantity <= 0;
    final incDisabled = !enabled || (max != null && quantity >= max!);

    return Container(
      height: 32, // t5.css:2125
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            label: 'Bớt',
            child: InkWell(
              key: Key('btn_qty_dec_$id'),
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(999)),
              onTap: decDisabled ? null : onDecrement,
              child: Opacity(
                opacity: decDisabled ? 0.5 : 1, // t5.css:2127
                child: SizedBox(
                  width: 32, // t5.css:2126
                  height: 30,
                  child: Center(
                    child: Text(
                      '−',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1,
                        fontWeight: FontWeight.w500,
                        color: decDisabled ? colors.textMuted : colors.textBrand,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24), // Q5
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Semantics(
            button: true,
            label: 'Thêm',
            child: InkWell(
              key: Key('btn_qty_inc_$id'),
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(999)),
              onTap: incDisabled ? null : onIncrement,
              child: Opacity(
                opacity: incDisabled ? 0.5 : 1, // t5.css:2127
                child: SizedBox(
                  width: 32, // t5.css:2126
                  height: 30,
                  child: Center(
                    child: VIcon(
                      icon: VIcons.add,
                      size: 16,
                      color: incDisabled ? colors.textMuted : colors.textBrand,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
