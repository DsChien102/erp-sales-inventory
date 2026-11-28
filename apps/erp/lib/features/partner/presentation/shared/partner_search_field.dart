import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Ô tìm kiếm dùng chung (`.mp-search` / `.wp-search`): debounce 300 ms,
/// nút xoá tức thì, Esc xoá chữ, phím "/" ngoài ô thì focus (khi `showSlashHint`).
class PartnerSearchField extends StatefulWidget {
  const PartnerSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.initial = '',
    this.showSlashHint = false,
    this.debounce = const Duration(milliseconds: 300),
    this.fieldKey,
    this.clearKey,
    this.enabled = true,
    this.height = 40,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final String initial;
  final bool showSlashHint;
  final Duration debounce;
  final Key? fieldKey;
  final Key? clearKey;
  final bool enabled;
  final double height;

  @override
  State<PartnerSearchField> createState() => _PartnerSearchFieldState();
}

class _PartnerSearchFieldState extends State<PartnerSearchField> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
    _controller.addListener(_onTextUpdate);
    _focusNode.addListener(_onFocusUpdate);
    if (widget.showSlashHint) {
      HardwareKeyboard.instance.addHandler(_handleGlobalKey);
    }
  }

  @override
  void didUpdateWidget(covariant PartnerSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initial != oldWidget.initial && widget.initial != _controller.text) {
      _controller.text = widget.initial;
    }
    if (widget.showSlashHint != oldWidget.showSlashHint) {
      if (widget.showSlashHint) {
        HardwareKeyboard.instance.addHandler(_handleGlobalKey);
      } else {
        HardwareKeyboard.instance.removeHandler(_handleGlobalKey);
      }
    }
  }

  @override
  void dispose() {
    if (widget.showSlashHint) {
      HardwareKeyboard.instance.removeHandler(_handleGlobalKey);
    }
    _debounce?.cancel();
    _controller
      ..removeListener(_onTextUpdate)
      ..dispose();
    _focusNode
      ..removeListener(_onFocusUpdate)
      ..dispose();
    super.dispose();
  }

  bool _handleGlobalKey(KeyEvent event) {
    if (!mounted || !widget.enabled || event is! KeyDownEvent) return false;
    if (event.logicalKey == LogicalKeyboardKey.slash && !_focusNode.hasFocus) {
      // Trang bị route khác che (hồ sơ, form tạo, hộp thoại) thì không bắt phím.
      if (ModalRoute.of(context)?.isCurrent == false) return false;
      // Đang gõ ở ô nhập khác thì để "/" là ký tự bình thường.
      if (_isEditingText(FocusManager.instance.primaryFocus)) return false;
      _focusNode.requestFocus();
      return true;
    }
    return false;
  }

  static bool _isEditingText(FocusNode? node) {
    final ctx = node?.context;
    if (ctx == null) return false;
    if (ctx.widget is EditableText) return true;
    return ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  void _onTextUpdate() {
    if (mounted) setState(() {});
  }

  void _onFocusUpdate() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  void _handleChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(widget.debounce, () {
      widget.onChanged(value);
    });
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasText = _controller.text.isNotEmpty;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (hasText) _clear();
        },
      },
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(VRadius.input),
          border: Border.all(
            color: _focused && widget.enabled ? colors.primary : colors.borderInput,
          ),
          boxShadow: _focused && widget.enabled
              ? [BoxShadow(color: colors.successBg, spreadRadius: 3)]
              : null,
        ),
        padding: const EdgeInsets.only(left: VSpacing.space3, right: 10),
        child: Row(
          children: [
            VIcon(
              icon: VIcons.search,
              size: 18,
              color: colors.textSecondary,
            ),
            const SizedBox(width: VSpacing.space2),
            Expanded(
              child: TextField(
                key: widget.fieldKey,
                controller: _controller,
                focusNode: _focusNode,
                enabled: widget.enabled,
                onChanged: _handleChanged,
                onSubmitted: (value) {
                  _debounce?.cancel();
                  widget.onChanged(value);
                },
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w500,
                  height: 22 / 14,
                  color: colors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.textMuted,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  filled: false,
                ),
              ),
            ),
            if (hasText)
              IconButton(
                key: widget.clearKey,
                tooltip: 'Xóa tìm kiếm',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                onPressed: widget.enabled ? _clear : null,
                icon: VIcon(
                  icon: VIcons.close,
                  size: 16,
                  color: colors.textSecondary,
                ),
              )
            else if (widget.showSlashHint)
              Container(
                key: const ValueKey('partner_search_slash_hint'),
                height:
                    20, // list-web.css:38 (không có height thì `alignment` giãn hết chiều cao ô)
                constraints: const BoxConstraints(minWidth: 20),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: colors.borderStrong),
                  borderRadius: BorderRadius.circular(VRadius.r4),
                ),
                child: Text(
                  '/',
                  style: VTypography.monoNumeric.copyWith(
                    fontSize: 11,
                    height: 1,
                    color: colors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
