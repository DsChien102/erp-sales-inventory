import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../logic/sales_compose_view.dart';

/// Ô số lượng web gõ thẳng: `− | TextField | +` (T5-F2 Q13, `t5.css:622-625`, `:697-699`).
class SalesComposeWebQtyField extends StatefulWidget {
  const SalesComposeWebQtyField({
    super.key,
    required this.lineId,
    required this.quantity,
    required this.onCommit,
    required this.onIncrement,
    required this.onDecrement,
    this.enabled = true,
    this.max,
    this.zeroClears = false,
  });

  final String lineId;
  final int quantity;
  final ValueChanged<int> onCommit;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool enabled;
  final int? max;
  final bool zeroClears;

  @override
  State<SalesComposeWebQtyField> createState() => _SalesComposeWebQtyFieldState();
}

class _SalesComposeWebQtyFieldState extends State<SalesComposeWebQtyField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  bool _focused = false;
  bool _skipBlurCommit = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.quantity}');
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant SalesComposeWebQtyField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focused && widget.quantity != oldWidget.quantity) {
      _syncText(widget.quantity);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _syncText(int value) {
    final next = '$value';
    if (_controller.text == next) return;
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }

  void _handleFocusChange() {
    final hasFocus = _focusNode.hasFocus;
    if (_focused == hasFocus) return;
    setState(() => _focused = hasFocus);
    if (!hasFocus) {
      if (_skipBlurCommit) {
        _skipBlurCommit = false;
        _syncText(widget.quantity);
        return;
      }
      _commit();
    }
  }

  void _commit() {
    if (widget.zeroClears) {
      final raw = _controller.text.trim();
      final parsed = int.tryParse(raw);
      if (raw.isEmpty || parsed == null || parsed < 0) {
        _syncText(widget.quantity);
        return;
      }
      final clamped = widget.max != null && parsed > widget.max! ? widget.max! : parsed;
      _syncText(clamped);
      widget.onCommit(clamped);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.text != '${widget.quantity}') {
          _syncText(widget.quantity);
        }
      });
      return;
    }

    final result = parseComposeQuantityInput(
      _controller.text,
      current: widget.quantity,
    );
    switch (result) {
      case ComposeQtyKeep():
        _syncText(widget.quantity);
      case ComposeQtySet(:final quantity):
        final clamped = widget.max != null && quantity > widget.max! ? widget.max! : quantity;
        if (clamped != quantity) _syncText(clamped);
        widget.onCommit(clamped);
        // Nếu cubit từ chối (vd vượt tồn), parent không đổi widget.quantity
        // nên đảm bảo ô quay về giá trị hiện tại ở frame kế tiếp.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _controller.text != '${widget.quantity}') {
            _syncText(widget.quantity);
          }
        });
    }
  }

  void _cancelEdit() {
    _skipBlurCommit = true;
    _syncText(widget.quantity);
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final minQty = widget.zeroClears ? 0 : 1;
    final decDisabled = !widget.enabled || widget.quantity <= minQty;
    final incDisabled = !widget.enabled || (widget.max != null && widget.quantity >= widget.max!);

    return Opacity(
      opacity: widget.enabled ? 1 : 0.5, // t5.css:1492
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(VRadius.r8), // t5.css:622
          border: Border.all(
            color: _focused ? colors.primary : colors.borderStrong, // t5.css:698
          ),
          boxShadow: _focused
              ? [
                  BoxShadow(
                    color: colors.successBg, // t5.css:698 (gần đúng focus-12)
                    spreadRadius: 3,
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(VRadius.r8 - 1),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _QtyStepButton(
                key: Key('btn_compose_qty_dec_${widget.lineId}'),
                semanticLabel: 'Giảm',
                onTap: decDisabled ? null : widget.onDecrement,
                dimWhenDisabled: widget.zeroClears,
                child: Text(
                  '−',
                  style: TextStyle(
                    fontSize: 18, // t5.css:623
                    height: 1,
                    color: decDisabled ? colors.textMuted : colors.textSecondary,
                  ),
                ),
              ),
              Container(
                width: 44, // t5.css:697
                height: 32,
                decoration: BoxDecoration(
                  color: _focused ? colors.surfaceBrand : Colors.transparent, // t5.css:699
                  border: Border.symmetric(
                    vertical: BorderSide(color: colors.borderDefault),
                  ),
                ),
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.escape): _cancelEdit,
                  },
                  child: TextField(
                    key: Key('input_compose_qty_${widget.lineId}'),
                    controller: _controller,
                    focusNode: _focusNode,
                    enabled: widget.enabled,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    textAlign: TextAlign.center,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    style: VTypography.bodyDefaultMono.copyWith(
                      fontWeight: FontWeight.w600, // t5.css:697
                      color: colors.textPrimary,
                    ),
                    // Theme DS có enabledBorder / focusedBorder → phải tắt hết,
                    // viền ô do khung ngoài vẽ (t5.css:622, :697).
                    decoration: const InputDecoration(
                      isCollapsed: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 7),
                    ),
                    onSubmitted: (_) {
                      _commit();
                      _skipBlurCommit = true;
                      _focusNode.unfocus();
                    },
                  ),
                ),
              ),
              _QtyStepButton(
                key: Key('btn_compose_qty_inc_${widget.lineId}'),
                semanticLabel: 'Tăng',
                onTap: incDisabled ? null : widget.onIncrement,
                dimWhenDisabled: widget.zeroClears,
                child: VIcon(
                  icon: VIcons.add,
                  size: 16, // t5.css:625
                  color: incDisabled ? colors.textMuted : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QtyStepButton extends StatelessWidget {
  const _QtyStepButton({
    super.key,
    required this.semanticLabel,
    required this.onTap,
    required this.child,
    this.dimWhenDisabled = false,
  });

  final String semanticLabel;
  final VoidCallback? onTap;
  final bool dimWhenDisabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          hoverColor: colors.surfaceBrand, // t5.css:624
          child: SizedBox(
            width: 32, // t5.css:623
            height: 32,
            child: Center(
              child: Opacity(
                // t5.css:1458 button:disabled — chỉ ô đổi/trả (F7); F2 prototype
                // không làm mờ − ở SL 1.
                opacity: onTap == null && dimWhenDisabled ? 0.35 : 1,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
