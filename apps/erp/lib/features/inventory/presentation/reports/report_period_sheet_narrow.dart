import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_canvas_sheet.dart';
import 'package:flutter/material.dart';

enum ReportPeriodInitialMode { auto, custom }

/// Sheet "Chọn kỳ" iPhone kiểu nhóm iOS (Q5 — `.t7pkm`, `t7.css:2472-2492`).
Future<ReportPeriod?> showReportPeriodSheetNarrow(
  BuildContext context, {
  required ReportPeriod current,
  required DateTime today,
  ReportPeriodInitialMode initialMode = ReportPeriodInitialMode.auto,
}) {
  return showInventoryCanvasSheet<ReportPeriod>(
    context,
    title: 'Chọn kỳ',
    subtitle: 'Báo cáo tính theo khoảng ngày này',
    child: _ReportPeriodSheetNarrowBody(
      current: current,
      today: today,
      initialMode: initialMode,
    ),
  );
}

class _ReportPeriodSheetNarrowBody extends StatefulWidget {
  const _ReportPeriodSheetNarrowBody({
    required this.current,
    required this.today,
    required this.initialMode,
  });

  final ReportPeriod current;
  final DateTime today;
  final ReportPeriodInitialMode initialMode;

  @override
  State<_ReportPeriodSheetNarrowBody> createState() =>
      _ReportPeriodSheetNarrowBodyState();
}

class _ReportPeriodSheetNarrowBodyState
    extends State<_ReportPeriodSheetNarrowBody> {
  late ReportPeriodKind _selected =
      widget.initialMode == ReportPeriodInitialMode.custom
          ? ReportPeriodKind.custom
          : kindOf(widget.current, widget.today);
  late DateTime _from = widget.current.from;
  late DateTime _to = widget.current.to;

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _from : _to,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final thisMonth = ReportPeriod.thisMonth(widget.today);
    final lastMonth = ReportPeriod.lastMonth(widget.today);
    final custom = _selected == ReportPeriodKind.custom;
    final err = custom ? customRangeError(_from, _to) : null;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        custom ? 0 : 16,
      ), // t7.css:2477
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _IosGroupCard(
              children: [
                _PeriodPresetRow(
                  label: 'Tháng này',
                  range: reportPeriodRange(thisMonth),
                  selected: _selected == ReportPeriodKind.thisMonth,
                  onTap: () => Navigator.of(context).pop(thisMonth),
                ),
                _PeriodPresetRow(
                  label: 'Tháng trước',
                  range: reportPeriodRange(lastMonth),
                  selected: _selected == ReportPeriodKind.lastMonth,
                  onTap: () => Navigator.of(context).pop(lastMonth),
                ),
                _PeriodPresetRow(
                  label: 'Tùy chọn',
                  range: null,
                  selected: custom,
                  onTap: () =>
                      setState(() => _selected = ReportPeriodKind.custom),
                ),
              ],
            ),
            if (custom) ...[
              // B14: ảnh proto-stock-report__period-custom-390 không có khe giữa 2 nhóm
              _IosGroupCard(
                key: const Key('report_period_sheet_dates_group'),
                borderColor: err != null ? colors.danger : null,
                children: [
                  _DatePickRow(
                    label: 'Từ ngày',
                    value: _fmtDate(_from),
                    invalid: false,
                    onTap: () => _pickDate(isFrom: true),
                  ),
                  _DatePickRow(
                    label: 'Đến ngày',
                    value: _fmtDate(_to),
                    invalid: err != null,
                    onTap: () => _pickDate(isFrom: false),
                  ),
                ],
              ),
              if (err != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), // t7.css:2492
                  child: Text(
                    err,
                    style: VTypography.caption.copyWith(
                      fontSize: 12, // t7.css:2492 (--sh-fs-xs)
                      height: 16 / 12, // t7.css:2492
                      fontWeight: FontWeight.w400,
                      color: colors.danger,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 16, 0, 16), // t7.css:2489
                child: VButton(
                  label: 'Áp dụng',
                  fullWidth: true,
                  onPressed: err == null
                      ? () => Navigator.of(context).pop(
                            ReportPeriod(from: _from, to: _to),
                          )
                      : null,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _IosGroupCard extends StatelessWidget {
  const _IosGroupCard({
    super.key,
    required this.children,
    this.borderColor,
  });

  final List<Widget> children;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface, // t7.css:2478
        border: Border.all(
          color: borderColor ?? colors.borderDefault, // t7.css:2478, 2490
        ),
        borderRadius: BorderRadius.circular(12), // t7.css:2478
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 16, // t7.css:2481
                color: colors.borderDefault,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _PeriodPresetRow extends StatelessWidget {
  const _PeriodPresetRow({
    required this.label,
    required this.range,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String? range;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52), // t7.css:2480
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 8), // t7.css:2480
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15, // t7.css:2483
                        height: 1.55, // không line-height ⇒ 1.55
                        fontWeight: FontWeight.w600, // t7.css:2483
                        color: colors.textPrimary,
                      ),
                    ),
                    if (range != null) ...[
                      const SizedBox(height: 2), // t7.css:2482
                      Text(
                        range!,
                        style: VTypography.monoNumeric.copyWith(
                          fontSize: 12, // t7.css:2484
                          height: 1.55, // không line-height ⇒ 1.55
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 10),
                VIcon(
                  icon: VIcons.check,
                  size: 20, // t7.css:2486
                  color: colors.textBrand, // t7.css:2485
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DatePickRow extends StatelessWidget {
  const _DatePickRow({
    required this.label,
    required this.value,
    required this.invalid,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool invalid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52), // t7.css:2480
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 8), // t7.css:2480
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14, // t7.css:2487 (--sh-fs-md)
                    height: 1.4,
                    fontWeight: FontWeight.w400,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Text(
                value,
                style: VTypography.monoNumeric.copyWith(
                  fontSize: 15, // t7.css:2483
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: invalid ? colors.danger : colors.textPrimary,
                ),
              ),
              const SizedBox(width: 10), // t7.css:2480
              VIcon(
                icon: VIcons.chevronRight,
                size: 18, // t7.css:2488
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
