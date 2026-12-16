import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const Color _kDanger50 = Color(0xFFFBE8E8); // tokens.css:6
const Color _kSuccess50 = Color(0xFFE8F6EC); // tokens.css:36
const Color _kWarning50 = Color(0xFFFDF3E0); // tokens.css:38

/// Ô nhập số trong sheet ngưỡng / sheet số ngày / trang một SP iPhone `.t7tem-in` (Q23, Q25, Q27, `t7.css:2680-2688`).
class PolicyNumberField extends StatefulWidget {
  const PolicyNumberField({
    super.key,
    this.fieldKey,
    required this.controller,
    required this.unit,
    this.error = false,
    this.autofocus = false,
    this.semanticLabel,
    this.onChanged,
  });

  final Key? fieldKey;
  final TextEditingController controller;
  final String unit;
  final bool error;
  final bool autofocus;
  final String? semanticLabel;
  final ValueChanged<String>? onChanged;

  @override
  State<PolicyNumberField> createState() => _PolicyNumberFieldState();
}

class _PolicyNumberFieldState extends State<PolicyNumberField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final hasFocus = _focusNode.hasFocus;

    return GestureDetector(
      onTap: _focusNode.requestFocus,
      child: Container(
        key: const Key('policy_number_field_box'),
        height: 44, // t7.css:2680
        padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:2680
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(10), // t7.css:2680
          border: Border.all(
            color: widget.error
                ? c.danger // t7.css:2687
                : hasFocus
                    ? c.primary
                    : c.borderDefault,
            width: hasFocus && !widget.error ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                label: widget.semanticLabel,
                child: TextField(
                  key: widget.fieldKey,
                  controller: widget.controller,
                  focusNode: _focusNode,
                  autofocus: widget.autofocus,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  textAlign: TextAlign.right,
                  onChanged: widget.onChanged,
                  style: TextStyle(
                    fontFamily: VTypography.monoFontFamily,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    fontSize: 17, // t7.css:2681
                    fontWeight: FontWeight.w700,
                    color: widget.error ? c.danger : c.textPrimary, // t7.css:2688
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: hasFocus ? null : '—', // Q23, Q27
                    hintStyle: TextStyle(
                      fontFamily: VTypography.monoFontFamily,
                      fontSize: 17,
                      fontWeight: FontWeight.w500, // t7.css:2717
                      color: c.textMuted,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6), // t7.css:2680
            Text(
              widget.unit,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13, // t7.css:2682
                fontWeight: FontWeight.w400,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ô số ngày cận hạn trên dòng iPhone `.t7exm-in` (Q24, `t7.css:2633-2635, 2650-2651`).
class PolicyDaysInlineField extends StatefulWidget {
  const PolicyDaysInlineField({
    super.key,
    this.fieldKey,
    required this.value,
    required this.onChanged,
    this.error = false,
  });

  final Key? fieldKey;
  final String value;
  final ValueChanged<String> onChanged;
  final bool error;

  @override
  State<PolicyDaysInlineField> createState() => _PolicyDaysInlineFieldState();
}

class _PolicyDaysInlineFieldState extends State<PolicyDaysInlineField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant PolicyDaysInlineField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && _controller.text != widget.value) {
      _controller.text = widget.value;
      _controller.selection = TextSelection.collapsed(
        offset: widget.value.length,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;

    return Container(
      key: const Key('policy_days_inline_box'),
      height: 36, // t7.css:2633
      margin: const EdgeInsets.only(right: 8), // t7.css:2633
      padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:2633
      decoration: BoxDecoration(
        color: widget.error ? _kDanger50 : VColors.neutral150, // t7.css:2633, 2650
        borderRadius: BorderRadius.circular(8),
        border: widget.error
            ? Border.all(color: c.danger, width: 1) // t7.css:2650
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IntrinsicWidth(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 28), // t7.css:2634
              child: TextField(
                key: widget.fieldKey,
                controller: _controller,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.right,
                onChanged: widget.onChanged,
                style: TextStyle(
                  fontFamily: VTypography.monoFontFamily,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontSize: 17, // t7.css:2634
                  fontWeight: FontWeight.w700,
                  color: widget.error ? c.danger : c.textPrimary, // t7.css:2651
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6), // t7.css:2633
          Text(
            'ngày',
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:2635
              fontWeight: FontWeight.w400,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Dải xung đột / lỗi lưu trong hộp web, sheet iPhone, trang một SP (Q15).
class PolicySaveAlerts extends StatelessWidget {
  const PolicySaveAlerts({
    super.key,
    required this.state,
    required this.onReload,
  });

  final StockPolicyState state;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;

    if (state.status == StockPolicyStatus.conflict) {
      return Container(
        key: const Key('policy_conflict_alert'),
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10), // t7.css:633
        decoration: BoxDecoration(
          color: c.warningBg,
          border: Border.all(color: c.warning),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            VIcon(icon: VIcons.warning, size: 18, color: c.warning),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w400,
                    color: c.textPrimary,
                  ),
                  children: const [
                    TextSpan(
                      text: 'Chính sách vừa được cập nhật. ',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text: 'Tải lại giá trị hiện hành trước khi lưu thay đổi.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            VButton(
              variant: VButtonVariant.secondary,
              label: 'Tải lại',
              size: VButtonSize.small,
              onPressed: onReload,
            ),
          ],
        ),
      );
    }

    if (state.saveError != null && state.status != StockPolicyStatus.loadError) {
      return Container(
        key: const Key('policy_save_error_alert'),
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10), // t7.css:658
        decoration: BoxDecoration(
          color: c.dangerBg,
          border: Border.all(color: c.danger),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            VIcon(icon: VIcons.error, size: 18, color: c.danger),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w400,
                    color: c.textPrimary,
                  ),
                  children: [
                    const TextSpan(
                      text: 'Chưa lưu được chính sách. ',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: state.saveError!.userMessage()),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

/// Chip kết quả "Sau khi lưu" trên iPhone `.t7tem-ok` / `.t7tem-warn` (Q7, Q23, `t7.css:2686, 2690`).
class PolicyAfterChip extends StatelessWidget {
  const PolicyAfterChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final ok = label == 'Không có cảnh báo';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2), // t7.css:2686
      decoration: BoxDecoration(
        color: ok ? _kSuccess50 : _kWarning50, // tokens.css:36, 38
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        style: VTypography.bodySmall.copyWith(
          fontSize: 13, // t7.css:2686
          height: 20 / 13,
          fontWeight: FontWeight.w600,
          color: ok ? c.success : c.warning,
        ),
      ),
    );
  }
}

/// Khối nền canvas trong hộp web `.t7pwd-chg` (Q13, Q18, `t7.css:754-756, 768-770`).
class PolicyAfterBox extends StatelessWidget {
  const PolicyAfterBox({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), // t7.css:754
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

/// Khối nền trắng viền mảnh trong sheet / trang iPhone `.t7tem-after` (Q23, Q25, Q27, `t7.css:2683`).
class PolicyAfterCard extends StatelessWidget {
  const PolicyAfterCard({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t7.css:2683
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.borderDefault),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }
}
