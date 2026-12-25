import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/price_rule_form_view.dart';
import 'pricing_dialog_frame.dart';

/// Hộp "Đến ngày" có lịch tháng cho web (`form-web.js:63-92`, `t4.css:561-583`, T4-F3 Q19).
class PriceRuleEffectiveToDialog extends StatefulWidget {
  const PriceRuleEffectiveToDialog({
    super.key,
    this.current,
    required this.minDate,
  });

  final DateTime? current;
  final DateTime minDate;

  @override
  State<PriceRuleEffectiveToDialog> createState() =>
      _PriceRuleEffectiveToDialogState();
}

class _PriceRuleEffectiveToDialogState
    extends State<PriceRuleEffectiveToDialog> {
  late bool _unlimited;
  DateTime? _selected;
  late int _year;
  late int _month;

  DateTime get _minUtc =>
      DateTime.utc(widget.minDate.year, widget.minDate.month, widget.minDate.day);

  bool get _canGoPrev {
    final prevEnd = DateTime.utc(_year, _month, 0);
    return !prevEnd.isBefore(_minUtc);
  }

  @override
  void initState() {
    super.initState();
    final cur = widget.current;
    if (cur == null) {
      _unlimited = true;
      _selected = null;
      _year = _minUtc.year;
      _month = _minUtc.month;
    } else {
      _unlimited = false;
      _selected = DateTime.utc(cur.year, cur.month, cur.day);
      _year = cur.year;
      _month = cur.month;
    }
  }

  void _prevMonth() {
    if (!_canGoPrev) return;
    setState(() {
      if (_month == 1) {
        _year -= 1;
        _month = 12;
      } else {
        _month -= 1;
      }
    });
  }

  void _nextMonth() {
    setState(() {
      if (_month == 12) {
        _year += 1;
        _month = 1;
      } else {
        _month += 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cells = monthGridCells(_year, _month);
    const weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(16),
      child: PricingDialogFrame(
        key: const Key('price_rule_effective_to_dialog'),
        title: 'Đến ngày',
        width: 360, // t4.css:561
        onClose: () => Navigator.of(context).pop(null),
        bodyPadding: const EdgeInsets.symmetric(
          horizontal: 16, // t4.css:562
          vertical: 12, // t4.css:562
        ),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              selected: _unlimited,
              child: Material(
                color: _unlimited ? colors.surfaceBrand : colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(VRadius.input),
                  side: BorderSide(
                    color: _unlimited ? colors.borderBrand : colors.borderInput,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const Key('btn_price_rule_effective_unlimited'),
                  onTap: () => setState(() {
                    _unlimited = true;
                    _selected = null;
                  }),
                  child: Container(
                    height: 40, // t4.css:563
                    padding: const EdgeInsets.symmetric(horizontal: 12), // t4.css:563
                    child: Row(
                      children: [
                        VIcon(
                          icon: VIcons.check,
                          size: 18, // t4.css:564
                          color: _unlimited
                              ? colors.primary
                              : Colors.transparent,
                        ),
                        const SizedBox(width: 8), // t4.css:563
                        Expanded(
                          child: Text(
                            'Không giới hạn',
                            style: VTypography.bodyDefault.copyWith(
                              fontWeight: FontWeight.w600,
                              color: _unlimited
                                  ? colors.textBrand
                                  : colors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 0, 4), // t4.css:567
              child: Text(
                'hoặc chọn ngày cụ thể',
                style: VTypography.caption.copyWith(
                  height: 18 / 12, // t4.css:567
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 4, 0, 8), // t4.css:568
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CalNavButton(
                    icon: VIcons.chevronLeft,
                    label: 'Tháng trước',
                    enabled: _canGoPrev,
                    onTap: _canGoPrev ? _prevMonth : null,
                  ),
                  Text(
                    'Tháng $_month, $_year',
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  _CalNavButton(
                    icon: VIcons.chevronRight,
                    label: 'Tháng sau',
                    enabled: true,
                    onTap: _nextMonth,
                  ),
                ],
              ),
            ),
            Row(
              children: [
                for (final w in weekdays)
                  Expanded(
                    child: SizedBox(
                      height: 28, // t4.css:573
                      child: Center(
                        child: Text(
                          w,
                          style: VTypography.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2), // t4.css:572
            for (var rowStart = 0; rowStart < cells.length; rowStart += 7)
              Padding(
                padding: const EdgeInsets.only(bottom: 2), // t4.css:572
                child: Row(
                  children: [
                    for (var col = 0; col < 7; col++)
                      Expanded(
                        child: _buildDayCell(
                          context,
                          rowStart + col < cells.length
                              ? cells[rowStart + col]
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
        footer: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              height: 40,
              child: VButton(
                label: 'Hủy',
                variant: VButtonVariant.secondary,
                onPressed: () => Navigator.of(context).pop(null),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 40,
              child: VButton(
                key: const Key('btn_price_rule_effective_done'),
                label: 'Xong',
                variant: VButtonVariant.primary,
                onPressed: () => Navigator.of(
                  context,
                ).pop((unlimited: _unlimited, date: _unlimited ? null : _selected)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCell(BuildContext context, int? day) {
    if (day == null) return const SizedBox(height: 36);
    final colors = context.vColors;
    final date = DateTime.utc(_year, _month, day);
    final disabled = date.isBefore(_minUtc);
    final selected =
        !_unlimited &&
        _selected != null &&
        _selected!.year == _year &&
        _selected!.month == _month &&
        _selected!.day == day;
    final iso =
        '${_year.toString().padLeft(4, '0')}-${_month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

    final pill = Center(
      child: SizedBox(
        width: 36, // t4.css:574
        height: 36, // t4.css:574
        child: Material(
          color: selected ? colors.primary : Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('price_rule_cal_$iso'),
            onTap: disabled
                ? null
                : () => setState(() {
                    _unlimited = false;
                    _selected = date;
                  }),
            hoverColor: selected ? colors.primary : VColors.neutral50,
            child: Center(
              child: Text(
                '$day',
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w500,
                  color: selected
                      ? colors.textInverse
                      : disabled
                      ? colors.textMuted
                      : colors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (disabled) {
      return Opacity(opacity: 0.45, child: pill); // t4.css:576
    }
    return pill;
  }
}

class _CalNavButton extends StatelessWidget {
  const _CalNavButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final VIcons icon;
  final String label;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final child = Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        hoverColor: VColors.neutral50,
        child: SizedBox(
          width: 32, // t4.css:570
          height: 32, // t4.css:570
          child: Center(
            child: VIcon(
              icon: icon,
              size: 18, // t4.css:570
              color: colors.textSecondary,
            ),
          ),
        ),
      ),
    );
    return enabled ? child : Opacity(opacity: 0.35, child: child);
  }
}
