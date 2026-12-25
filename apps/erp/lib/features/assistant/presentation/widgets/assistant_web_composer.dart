import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/assistant/logic.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'assistant_composer.dart';

/// Ô nhập web (≥ 1024): TextField 1–6 dòng, Enter gửi, Shift+Enter xuống dòng,
/// không gửi khi đang gõ dấu (composing). Bộ đếm N/500 và nút gửi 40×40.
class AssistantWebComposer extends StatefulWidget {
  const AssistantWebComposer({
    super.key,
    required this.controller,
    required this.waiting,
    required this.locked,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool waiting;
  final bool locked;
  final VoidCallback onSend;

  @override
  State<AssistantWebComposer> createState() => _AssistantWebComposerState();
}

class _AssistantWebComposerState extends State<AssistantWebComposer> {
  final _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
    widget.controller.addListener(_onTextChange);
  }

  @override
  void didUpdateWidget(covariant AssistantWebComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChange);
      widget.controller.addListener(_onTextChange);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    widget.controller.removeListener(_onTextChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  void _onTextChange() {
    setState(() {});
  }

  KeyEventResult _handleKeyEvent(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final isEnter = event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (!isEnter) return KeyEventResult.ignored;
    final kb = HardwareKeyboard.instance;
    if (kb.isShiftPressed || kb.isControlPressed || kb.isMetaPressed || kb.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final composing = widget.controller.value.composing;
    if (composing.isValid && !composing.isCollapsed) {
      return KeyEventResult.ignored;
    }
    if (widget.waiting || widget.locked || widget.controller.text.trim().isEmpty) {
      return KeyEventResult.handled;
    }
    widget.onSend();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    // Mặc định Flutter dồn phần giãn dòng lên trên nên chữ thấp hơn bộ đếm và nút Gửi; chia đều để thẳng hàng.
    final inputStyle = VTypography.bodyDefault.copyWith(leadingDistribution: TextLeadingDistribution.even);
    final canSend = !widget.waiting && !widget.locked && widget.controller.text.trim().isNotEmpty;
    final count = widget.controller.text.characters.length;
    final borderColor = widget.locked
        ? c.borderDefault
        : (_focused ? c.primary : c.borderInput);

    final isFocused = _focused && !widget.locked;
    final box = Container(
      decoration: BoxDecoration(
        color: widget.locked ? c.background : c.surface,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(VRadius.card),
        boxShadow: isFocused
            ? [BoxShadow(color: c.successBg, spreadRadius: 3)]
            : null,
      ),
      padding: const EdgeInsets.fromLTRB(0, 4, 4, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 132),
              child: Focus(
                onKeyEvent: _handleKeyEvent,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  enabled: !widget.locked,
                  minLines: 1,
                  maxLines: 6,
                  // Không dùng `send`: engine web sẽ chặn Shift+Enter xuống dòng và bỏ focus. Enter gửi ở _handleKeyEvent.
                  textInputAction: TextInputAction.newline,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(AskAssistantCubit.maxQuestionLength),
                  ],
                  style: inputStyle.copyWith(color: c.textPrimary),
                  decoration: InputDecoration(
                    isDense: true,
                    // Theme để filled: nền ô che góc bo của khung và đẩy chữ thêm 4 px.
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: VSpacing.cozy,
                      vertical: 9,
                    ),
                    hintText: widget.locked ? assistantLockedHint : assistantHint,
                    hintStyle: inputStyle.copyWith(color: c.textMuted),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: VSpacing.cozy),
            child: SizedBox(
              height: 40,
              child: Center(
                child: Text(
                  '$count/${AskAssistantCubit.maxQuestionLength}',
                  style: VTypography.caption.copyWith(
                    color: c.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    leadingDistribution: TextLeadingDistribution.even,
                  ),
                ),
              ),
            ),
          ),
          SizedBox.square(
            dimension: 40,
            child: Semantics(
              label: 'Gửi',
              button: true,
              enabled: canSend,
              child: IconButton(
                onPressed: canSend ? widget.onSend : null,
                tooltip: 'Gửi',
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                  backgroundColor: canSend
                      ? c.primary
                      : c.primary.withValues(alpha: 0.4),
                  disabledBackgroundColor: c.primary.withValues(alpha: 0.4),
                  foregroundColor: c.textInverse,
                  disabledForegroundColor: c.textInverse,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(VRadius.r8),
                  ),
                ),
                icon: VIcon(icon: VIcons.send, size: 18, color: c.textInverse),
              ),
            ),
          ),
        ],
      ),
    );
    // Hết lượt: mờ cả ô như prototype (`.is-disabled`).
    return Opacity(opacity: widget.locked ? 0.4 : 1, child: box);
  }
}
