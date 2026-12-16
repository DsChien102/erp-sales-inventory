import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Khung trang luồng iPhone (Q13 — `page()`, `receipt-mobile.js:23-26`).
class ReceiptFlowScaffold extends StatelessWidget {
  const ReceiptFlowScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.step,
    required this.body,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final int? step;
  final Widget body;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: title,
        subtitle: (subtitle != null && subtitle!.isNotEmpty) ? subtitle : null,
        leading: leading,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (step != null) ReceiptStepBar(step: step!),
          Expanded(child: body),
          ?bottom,
        ],
      ),
    );
  }
}

/// Thanh 3 bước trên iPhone (Q13 — `.t7rf-steps`, `t7.css:1770-1776`).
class ReceiptStepBar extends StatelessWidget {
  const ReceiptStepBar({super.key, required this.step});

  final int step;

  static const _labels = ['Nhà cung cấp', 'Hàng nhận', 'Rà soát'];

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), // t7.css:1770
      child: Row(
        children: [
          for (var i = 0; i < _labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 4), // t7.css:1770
            Expanded(
              child: _StepCell(
                index: i,
                label: _labels[i],
                isDone: i < step,
                isCurrent: i == step,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepCell extends StatelessWidget {
  const _StepCell({
    required this.index,
    required this.label,
    required this.isDone,
    required this.isCurrent,
  });

  final int index;
  final String label;
  final bool isDone;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final Color circleBg;
    final Color labelColor;
    if (isDone) {
      circleBg = colors.successBg; // t7.css:1774
      labelColor = colors.textSecondary; // t7.css:1774
    } else if (isCurrent) {
      circleBg = colors.primary; // t7.css:1773
      labelColor = colors.textBrand; // t7.css:1773
    } else {
      circleBg = colors.surfaceHoverStrong; // t7.css:1772
      labelColor = colors.textMuted; // t7.css:1771
    }

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: 'Bước ${index + 1}: $label',
      selected: isCurrent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24, // t7.css:1772
            height: 24,
            decoration: BoxDecoration(
              color: circleBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: isDone
                ? VIcon(
                    icon: VIcons.check,
                    size: 14, // t7.css:1774
                    color: colors.success,
                  )
                : Text(
                    '${index + 1}',
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      height: 16 / 12, // t7.css:1772
                      fontWeight: FontWeight.w700,
                      color: isCurrent ? colors.surface : colors.textMuted,
                    ),
                  ),
          ),
          const SizedBox(height: 4), // t7.css:1771
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VTypography.caption.copyWith(
              fontSize: 11,
              height: 14 / 11, // t7.css:1771
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Thanh đáy dính trên iPhone (Q13 — `.t7rf-bottom`, `t7.css:1778`).
class ReceiptBottomBar extends StatelessWidget {
  const ReceiptBottomBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset), // t7.css:1778
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 8), // t7.css:1778
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Câu lý do nhỏ ở thanh đáy iPhone (Q13 — `.t7rf-why`, `t7.css:1779`).
class ReceiptWhy extends StatelessWidget {
  const ReceiptWhy(this.text, {super.key});

  final String? text;

  @override
  Widget build(BuildContext context) {
    if (text == null || text!.isEmpty) return const SizedBox.shrink();
    final colors = context.vColors;
    return Text(
      text!,
      textAlign: TextAlign.center,
      style: VTypography.caption.copyWith(
        fontSize: 12,
        height: 16 / 12, // t7.css:1779
        fontWeight: FontWeight.w400,
        color: colors.textSecondary,
      ),
    );
  }
}

/// Hàng tổng tiền ở thanh đáy iPhone (Q13 — `.t7rf-tot`, `t7.css:1780-1781`).
class ReceiptTotalRow extends StatelessWidget {
  const ReceiptTotalRow({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: Text(
            label,
            style: VTypography.bodySmall.copyWith(
              fontSize: 13,
              height: 18 / 13, // t7.css:1780
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              value,
              style: VTypography.headingH3.copyWith(
                fontFamily: VTypography.monoFontFamily,
                fontFeatures: const [FontFeature.tabularFigures()],
                fontSize: 18,
                height: 24 / 18, // t7.css:1781
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tiêu đề mục iPhone (tách từ F4 — `.t7rf-sec`, `t7.css:1783-1784`).
class ReceiptSectionHeader extends StatelessWidget {
  const ReceiptSectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8), // t7.css:1783
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              title,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 18 / 13, // t7.css:1783
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            Text(
              trailing!,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 18 / 13, // t7.css:1784
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Thẻ nhóm các hàng iPhone (tách từ F4 — `.t7rf-group`, `t7.css:1789-1792`).
class ReceiptGroupedCard extends StatelessWidget {
  const ReceiptGroupedCard({
    super.key,
    required this.children,
    this.invalid = false,
  });

  final List<Widget> children;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12), // t7.css:1789
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(
          color: invalid ? colors.danger : colors.borderDefault,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.only(left: 16), // t7.css:1792
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: colors.borderDefault,
                ),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Hàng khoá–giá trị iPhone (tách từ F4 — `t7.css:1801-1803`).
class ReceiptKvRow extends StatelessWidget {
  const ReceiptKvRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10), // t7.css:1801
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 20 / 14, // t7.css:1801
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 20 / 14, // t7.css:1803
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ô trong dải 3 số iPhone (tách từ F4 — `.t7rf-strip`, `t7.css:1841-1844`).
class ReceiptStripTile extends StatelessWidget {
  const ReceiptStripTile({super.key, required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.all(10), // t7.css:1842
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: VTypography.caption.copyWith(
              fontSize: 11,
              height: 14 / 11, // t7.css:1843
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${MoneyFormatter.formatMinorPlain(amount)} đ',
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: VTypography.caption.copyWith(
              fontFamily: VTypography.monoFontFamily,
              fontFeatures: const [FontFeature.tabularFigures()],
              fontSize: 12,
              height: 16 / 12, // t7.css:1844
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Trường nhập iPhone (Q13 — `.t7rf-field`, `t7.css:1809-1818`).
class ReceiptFlowField extends StatefulWidget {
  const ReceiptFlowField({
    super.key,
    required this.label,
    this.required = false,
    required this.controller,
    this.hintText,
    this.suffix,
    this.description,
    this.errorText,
    this.isNumber = false,
    this.maxLength,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.fieldKey,
  });

  final String label;
  final bool required;
  final TextEditingController controller;
  final String? hintText;
  final String? suffix;
  final String? description;
  final String? errorText;
  final bool isNumber;
  final int? maxLength;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final Key? fieldKey;

  @override
  State<ReceiptFlowField> createState() => _ReceiptFlowFieldState();
}

class _ReceiptFlowFieldState extends State<ReceiptFlowField> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() => _focused = _focus.hasFocus);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final borderColor = hasError
        ? colors.danger
        : _focused
            ? colors.primary
            : colors.borderInput;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: widget.label,
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 16 / 12, // t7.css:1810
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
            children: [
              if (widget.required)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: colors.danger),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4), // t7.css:1809
        Container(
          height: 44, // t7.css:1811
          padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:1811
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(VRadius.input),
          ),
          alignment: Alignment.center,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: widget.fieldKey,
                  controller: widget.controller,
                  focusNode: _focus,
                  maxLength: widget.maxLength,
                  keyboardType: widget.keyboardType,
                  inputFormatters: widget.inputFormatters,
                  onChanged: widget.onChanged,
                  style: VTypography.bodyDefault.copyWith(
                    fontFamily: widget.isNumber
                        ? VTypography.monoFontFamily
                        : null,
                    fontFeatures: widget.isNumber
                        ? const [FontFeature.tabularFigures()]
                        : null,
                    fontSize: 14,
                    height: 20 / 14, // t7.css:1812
                    fontWeight: FontWeight.w500,
                    color: colors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    fillColor: Colors.transparent,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    counterText: '',
                    hintText: widget.hintText,
                    hintStyle: VTypography.bodyDefault.copyWith(
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w400,
                      color: colors.textMuted,
                    ),
                  ),
                ),
              ),
              if (widget.suffix != null && widget.suffix!.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(
                  widget.suffix!,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 18 / 13, // t7.css:1813
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(
            widget.errorText!,
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 16 / 12, // t7.css:1817
              color: colors.danger,
            ),
          ),
        ] else if (widget.description != null && widget.description!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            widget.description!,
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 16 / 12, // t7.css:1818
              color: colors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// Ô tìm kiếm trên iPhone (Q13 — `.t7rf-search`, `t7.css:1785-1787`).
class ReceiptSearchBox extends StatefulWidget {
  const ReceiptSearchBox({
    super.key,
    required this.hintText,
    this.controller,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
  });

  final String hintText;
  final TextEditingController? controller;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  @override
  State<ReceiptSearchBox> createState() => _ReceiptSearchBoxState();
}

class _ReceiptSearchBoxState extends State<ReceiptSearchBox> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() => _focused = _focus.hasFocus);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final active = _focused && !widget.readOnly;
    final inner = Container(
      height: 40, // t7.css:1785
      padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:1785
      decoration: BoxDecoration(
        color: active ? colors.surface : colors.surfaceHoverStrong, // t7.css:1785-1786
        border: Border.all(
          color: active ? colors.primary : Colors.transparent, // t7.css:1786
        ),
        borderRadius: BorderRadius.circular(10), // t7.css:1785
      ),
      child: Row(
        children: [
          VIcon(
            icon: VIcons.search,
            size: 18, // t7.css:1787
            color: colors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: widget.readOnly
                ? Text(
                    widget.hintText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14,
                      height: 20 / 14, // t7.css:1787
                      fontWeight: FontWeight.w500,
                      color: colors.textMuted,
                    ),
                  )
                : TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    onChanged: widget.onChanged,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14,
                      height: 20 / 14, // t7.css:1787
                      fontWeight: FontWeight.w500,
                      color: colors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: widget.hintText,
                      hintStyle: VTypography.bodyDefault.copyWith(
                        fontSize: 14,
                        height: 20 / 14,
                        fontWeight: FontWeight.w500,
                        color: colors.textMuted,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );

    if (widget.readOnly && widget.onTap != null) {
      return InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(10),
        child: inner,
      );
    }
    return inner;
  }
}
