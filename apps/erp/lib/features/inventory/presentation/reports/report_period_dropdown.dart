import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum ReportPeriodDropdownMode { thisMonth, lastMonth, custom }

/// Nút chọn kỳ báo cáo web + thả xuống 320 / 360 (Q4 — `.t7rr-period`, `.t7nxp.t7nxp1`, `t7.css:1518-1524`).
class ReportPeriodButton extends StatefulWidget {
  const ReportPeriodButton({
    super.key,
    required this.period,
    required this.today,
    required this.onChanged,
    this.initiallyOpen = false,
    this.initialCustomExpanded = false,
  });

  final ReportPeriod period;
  final DateTime today;
  final ValueChanged<ReportPeriod> onChanged;

  /// Dùng cho golden test mở sẵn thả xuống.
  final bool initiallyOpen;

  /// Dùng cho golden test mở sẵn khối "Tùy chọn".
  final bool initialCustomExpanded;

  @override
  State<ReportPeriodButton> createState() => _ReportPeriodButtonState();
}

class _ReportPeriodButtonState extends State<ReportPeriodButton> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  final _focusScope = FocusNode();
  final _fromCtrl = TextEditingController();
  final _toCtrl = TextEditingController();
  bool _customExpanded = false;
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    _syncDatesFromPeriod();
    _customExpanded = widget.initialCustomExpanded;
    if (widget.initiallyOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _open();
      });
    }
  }

  @override
  void didUpdateWidget(covariant ReportPeriodButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period && !_portal.isShowing) {
      _syncDatesFromPeriod();
    }
  }

  @override
  void dispose() {
    _focusScope.dispose();
    _fromCtrl.dispose();
    _toCtrl.dispose();
    super.dispose();
  }

  void _syncDatesFromPeriod() {
    _from = widget.period.from;
    _to = widget.period.to;
    _fromCtrl.text = _fmtDate(widget.period.from);
    _toCtrl.text = _fmtDate(widget.period.to);
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  DateTime? _parseDate(String raw) {
    final s = raw.trim();
    final m = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(s);
    if (m == null) return null;
    final d = int.tryParse(m.group(1)!);
    final mo = int.tryParse(m.group(2)!);
    final y = int.tryParse(m.group(3)!);
    if (d == null || mo == null || y == null) return null;
    if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;
    final dt = DateTime(y, mo, d);
    if (dt.year != y || dt.month != mo || dt.day != d) return null;
    return dt;
  }

  void _open() {
    _syncDatesFromPeriod();
    _customExpanded = widget.initialCustomExpanded ||
        kindOf(widget.period, widget.today) == ReportPeriodKind.custom;
    _portal.show();
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _portal.isShowing) {
        _focusScope.requestFocus();
      }
    });
  }

  void _close() {
    if (!_portal.isShowing) return;
    _portal.hide();
    setState(() {});
  }

  void _toggle() {
    if (_portal.isShowing) {
      _close();
    } else {
      _open();
    }
  }

  void _pickPreset(ReportPeriod p) {
    _close();
    widget.onChanged(p);
  }

  Future<void> _pickCalendar({required bool isFrom}) async {
    final initial = (isFrom ? _from : _to) ?? widget.today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _from = picked;
        _fromCtrl.text = _fmtDate(picked);
      } else {
        _to = picked;
        _toCtrl.text = _fmtDate(picked);
      }
    });
  }

  void _applyCustom() {
    final err = customRangeError(_from, _to);
    if (err != null) return;
    final p = ReportPeriod(from: _from!, to: _to!);
    _close();
    widget.onChanged(p);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isOpen = _portal.isShowing;

    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (overlayCtx) {
        final thisMonth = ReportPeriod.thisMonth(widget.today);
        final lastMonth = ReportPeriod.lastMonth(widget.today);
        final currentKind = kindOf(widget.period, widget.today);
        final err = _customExpanded ? customRangeError(_from, _to) : null;

        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _close,
              ),
            ),
            CompositedTransformFollower(
              link: _link,
              targetAnchor: Alignment.bottomRight,
              followerAnchor: Alignment.topRight,
              offset: const Offset(0, 6), // t7.css:1520
              showWhenUnlinked: false,
              child: Focus(
                focusNode: _focusScope,
                onKeyEvent: (_, event) {
                  if (event is KeyDownEvent &&
                      event.logicalKey == LogicalKeyboardKey.escape) {
                    _close();
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    key: const Key('report_period_panel'),
                    width: _customExpanded ? 360 : 320, // t7.css:1521, 1524
                    padding: const EdgeInsets.all(6), // t7.css:1521
                    decoration: BoxDecoration(
                      color: colors.surface, // t7.css:1520
                      border: Border.all(color: colors.borderDefault),
                      borderRadius: BorderRadius.circular(12), // t7.css:1520
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x24101828), // rgba(16,24,40,.14)
                          blurRadius: 32,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _OptionRow(
                          title: 'Tháng này',
                          subtitle: reportPeriodRange(thisMonth),
                          monoSubtitle: true,
                          selected: !_customExpanded &&
                              currentKind == ReportPeriodKind.thisMonth,
                          onTap: () => _pickPreset(thisMonth),
                        ),
                        _OptionRow(
                          title: 'Tháng trước',
                          subtitle: reportPeriodRange(lastMonth),
                          monoSubtitle: true,
                          selected: !_customExpanded &&
                              currentKind == ReportPeriodKind.lastMonth,
                          onTap: () => _pickPreset(lastMonth),
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 4), // t7.css:1522
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: colors.borderDefault),
                            ),
                          ),
                          child: _OptionRow(
                            title: 'Tùy chọn',
                            subtitle: 'Chọn từ ngày – đến ngày',
                            monoSubtitle: false,
                            selected: _customExpanded,
                            openBottomFlat: _customExpanded,
                            trailingIcon: _customExpanded
                                ? VIcons.chevronDown
                                : VIcons.chevronRight,
                            trailingColor: _customExpanded
                                ? colors.primary
                                : colors.textSecondary,
                            onTap: () => setState(
                              () => _customExpanded = !_customExpanded,
                            ),
                          ),
                        ),
                        if (_customExpanded)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              12,
                              10,
                              12,
                              8,
                            ), // t7.css:1523
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _DateInputField(
                                        fieldKey: const Key(
                                          'report_period_from_input',
                                        ),
                                        label: 'Từ ngày',
                                        controller: _fromCtrl,
                                        invalid: false,
                                        onChanged: (v) => setState(
                                          () => _from = _parseDate(v),
                                        ),
                                        onPick: () =>
                                            _pickCalendar(isFrom: true),
                                      ),
                                    ),
                                    const SizedBox(width: 8), // t7.css:1523
                                    Expanded(
                                      child: _DateInputField(
                                        fieldKey: const Key(
                                          'report_period_to_input',
                                        ),
                                        label: 'Đến ngày',
                                        controller: _toCtrl,
                                        invalid: err != null,
                                        onChanged: (v) => setState(
                                          () => _to = _parseDate(v),
                                        ),
                                        onPick: () =>
                                            _pickCalendar(isFrom: false),
                                      ),
                                    ),
                                  ],
                                ),
                                if (err != null) ...[
                                  const SizedBox(height: 6), // gap 10 - margin-top -4 = 6
                                  Text(
                                    err,
                                    style: VTypography.caption.copyWith(
                                      fontSize: 12,
                                      height: 1.55,
                                      fontWeight: FontWeight.w400,
                                      color: colors.danger,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10), // t7.css:1523
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    VButton(
                                      label: 'Quay lại',
                                      variant: VButtonVariant.secondary,
                                      size: VButtonSize.small,
                                      onPressed: () => setState(
                                        () => _customExpanded = false,
                                      ),
                                    ),
                                    const SizedBox(width: 8), // t7.css:1523
                                    VButton(
                                      label: 'Áp dụng',
                                      size: VButtonSize.small,
                                      onPressed:
                                          err == null ? _applyCustom : null,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      child: CompositedTransformTarget(
        link: _link,
        child: Container(
          key: const Key('report_period_button'),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: isOpen
                ? [
                    BoxShadow(
                      color: colors.surfaceBrand, // t7.css:1518
                      spreadRadius: 3,
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              onTap: _toggle,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 40, // t7.css:1123
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isOpen ? colors.primary : colors.borderDefault,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VIcon(
                      icon: VIcons.calendar,
                      size: 16, // t7.css:1124
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: 6), // t7.css:1123
                    Text(
                      reportPeriodLabel(widget.period, today: widget.today),
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 1.55,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    VIcon(
                      icon: VIcons.chevronDown,
                      size: 16,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.title,
    required this.subtitle,
    required this.monoSubtitle,
    required this.selected,
    required this.onTap,
    this.openBottomFlat = false,
    this.trailingIcon,
    this.trailingColor,
  });

  final String title;
  final String subtitle;
  final bool monoSubtitle;
  final bool selected;
  final VoidCallback onTap;
  final bool openBottomFlat;
  final VIcons? trailingIcon;
  final Color? trailingColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final radius = openBottomFlat
        ? const BorderRadius.vertical(top: Radius.circular(8)) // t7.css:1522
        : BorderRadius.circular(8); // t7.css:1521
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t7.css:1521
        decoration: BoxDecoration(
          color: selected ? colors.surfaceBrand : null, // t7.css:1522
          borderRadius: radius,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // t7.css:1521 (--sh-fs-sm)
                      height: 1.55,
                      fontWeight: FontWeight.w600, // t7.css:1521
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: (monoSubtitle
                            ? VTypography.monoNumeric
                            : VTypography.caption)
                        .copyWith(
                      fontSize: 12, // t7.css:1521
                      height: 1.55,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (trailingIcon != null)
              VIcon(
                icon: trailingIcon!,
                size: 16,
                color: trailingColor ?? colors.textSecondary,
              )
            else if (selected)
              VIcon(
                icon: VIcons.check,
                size: 16,
                color: colors.primary, // t7.css:1522
              ),
          ],
        ),
      ),
    );
  }
}

class _DateInputField extends StatelessWidget {
  const _DateInputField({
    required this.fieldKey,
    required this.label,
    required this.controller,
    required this.invalid,
    required this.onChanged,
    required this.onPick,
  });

  final Key fieldKey;
  final String label;
  final TextEditingController controller;
  final bool invalid;
  final ValueChanged<String> onChanged;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: VTypography.caption.copyWith(
            fontSize: 12, // t7.css:1523
            height: 1.55,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 4), // t7.css:1523
        Container(
          height: 44, // .t7-input height 44
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: invalid ? colors.danger : colors.borderInput,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: fieldKey,
                  controller: controller,
                  onChanged: onChanged,
                  // `.t7-input input` (t7.css:84): sans 14/22 w500 — ảnh proto (Review R4c).
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 14,
                    height: 22 / 14,
                    fontWeight: FontWeight.w500,
                    color: colors.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
              ),
              InkWell(
                onTap: onPick,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8, left: 4), // t7.css:1523
                  child: VIcon(
                    icon: VIcons.calendar,
                    size: 16,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
