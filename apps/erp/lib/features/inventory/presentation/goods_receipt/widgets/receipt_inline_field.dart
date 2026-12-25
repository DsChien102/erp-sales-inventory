import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Ô nhập nhỏ gọn theo `.t7ln-in` (`t7.css:1214-1217, 1270`).
class ReceiptInlineField extends StatefulWidget {
  const ReceiptInlineField({
    super.key,
    required this.controller,
    this.focusNode,
    this.hintText,
    this.suffix,
    this.isBad = false,
    this.isMono = false,
    this.textAlign = TextAlign.left,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.onEditDone,
    this.fieldKey,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? suffix;
  final bool isBad;
  final bool isMono;
  final TextAlign textAlign;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  /// Gọi khi rời ô, chỉ khi đã gõ gì đó vào ô.
  final VoidCallback? onEditDone;
  final Key? fieldKey;

  @override
  State<ReceiptInlineField> createState() => _ReceiptInlineFieldState();
}

class _ReceiptInlineFieldState extends State<ReceiptInlineField> {
  FocusNode? _ownedFocus;
  bool _focused = false;
  bool _edited = false;

  FocusNode get _focus => widget.focusNode ?? (_ownedFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(ReceiptInlineField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_onFocusChange);
      _focus.addListener(_onFocusChange);
    }
    // Ô được dùng lại cho dòng hàng khác.
    if (oldWidget.controller != widget.controller) _edited = false;
  }

  void _onFocusChange() {
    if (!mounted) return;
    setState(() => _focused = _focus.hasFocus);
    if (!_focused && _edited) {
      _edited = false;
      widget.onEditDone?.call();
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _ownedFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final borderColor = widget.isBad
        ? colors.danger // t7.css:1217
        : _focused
            ? colors.primary
            : colors.borderInput; // t7.css:1214
    final bgColor = widget.isBad ? colors.dangerBg : colors.surface;

    return Container(
      height: 36, // t7.css:1214
      padding: const EdgeInsets.symmetric(horizontal: 10), // t7.css:1214
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(8), // t7.css:1214
      ),
      alignment: Alignment.center,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: widget.fieldKey,
              controller: widget.controller,
              focusNode: _focus,
              textAlign: widget.textAlign,
              keyboardType: widget.keyboardType,
              inputFormatters: widget.inputFormatters,
              onChanged: (v) {
                _edited = true;
                widget.onChanged?.call(v);
              },
              style: VTypography.bodySmall.copyWith(
                fontFamily: widget.isMono ? VTypography.monoFontFamily : null,
                fontFeatures: widget.isMono
                    ? const [FontFeature.tabularFigures()]
                    : null,
                fontSize: 13,
                height: 18 / 13, // t7.css:1215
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
                hintText: widget.hintText,
                hintStyle: VTypography.bodySmall.copyWith(
                  fontFamily: widget.isMono ? VTypography.monoFontFamily : null,
                  fontSize: 13,
                  height: 18 / 13,
                  color: colors.textMuted,
                ),
              ),
            ),
          ),
          if (widget.suffix != null && widget.suffix!.isNotEmpty) ...[
            const SizedBox(width: 6), // t7.css:1216
            Text(
              widget.suffix!,
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 16 / 12, // t7.css:1216
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Khối trường trong ngăn sửa web (`.t7-field`, `t7.css:78, 310, 1225`).
class ReceiptFieldBlock extends StatelessWidget {
  const ReceiptFieldBlock({
    super.key,
    required this.label,
    this.required = false,
    required this.child,
    this.errorText,
    this.description,
  });

  final String label;
  final bool required;
  final Widget child;
  final String? errorText;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasError = errorText != null && errorText!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8), // t7.css:78
          child: Text.rich(
            TextSpan(
              text: label,
              children: [
                if (required)
                  TextSpan(text: ' *', style: TextStyle(color: colors.danger)),
              ],
            ),
            style: VTypography.bodyDefault.copyWith(
              fontSize: 14,
              height: 20 / 14, // t7.css:78
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
        ),
        child,
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4), // t7.css:1225
            child: Text(
              errorText!,
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 16 / 12, // t7.css:1225
                color: colors.danger,
              ),
            ),
          )
        else if (description != null && description!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8), // t7.css:310
            child: Text(
              description!,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 20 / 13, // t7.css:310
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}
