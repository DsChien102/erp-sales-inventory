import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

enum SalesComposeNoteStyle { row, panel }

/// Ghi chú đơn hàng (SG-02):
/// - `row` (iPhone): hàng ghim trên thanh đáy, icon ghi chú + chevronRight xoay 90° khi mở (Q22).
/// - `panel` (web): thẻ phẳng trong cột phải, chevronDown / chevronUp (Q22).
class SalesComposeOrderNoteTile extends StatefulWidget {
  const SalesComposeOrderNoteTile({
    super.key,
    required this.note,
    required this.onChanged,
    this.style = SalesComposeNoteStyle.row,
  });

  final String? note;
  final ValueChanged<String> onChanged;
  final SalesComposeNoteStyle style;

  @override
  State<SalesComposeOrderNoteTile> createState() =>
      _SalesComposeOrderNoteTileState();
}

class _SalesComposeOrderNoteTileState extends State<SalesComposeOrderNoteTile> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  bool _expanded = false;

  String get _preview {
    final note = widget.note?.trim();
    if (note == null || note.isEmpty) return 'Chưa có ghi chú';
    return note;
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.note ?? '');
    _focusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant SalesComposeOrderNoteTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.note ?? '';
    if (widget.note != oldWidget.note && next != _controller.text) {
      _controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _collapse() {
    if (!_expanded) return;
    _focusNode.unfocus();
    setState(() => _expanded = false);
  }

  void _expand() {
    if (_expanded) return;
    setState(() => _expanded = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _onHeaderTap() {
    if (_expanded) {
      _collapse();
    } else {
      _expand();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final editor = VTextArea(
      key: const Key('input_compose_order_note'),
      controller: _controller,
      focusNode: _focusNode,
      hintText: 'VD: Giao trước 16:00',
      minLines: 3,
      maxLines: 5,
      maxLength: 500,
      showCounter: true,
      onChanged: widget.onChanged,
    );

    if (widget.style == SalesComposeNoteStyle.panel) {
      return DecoratedBox(
        key: const Key('card_compose_order_note'),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.borderDefault),
          borderRadius: BorderRadius.circular(VRadius.card), // t5.css:598
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(VRadius.card),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('btn_compose_order_note'),
                  onTap: _onHeaderTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ), // t5.css:639
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ghi chú đơn hàng',
                                style: VTypography.bodyDefault.copyWith(
                                  height: 22 / 14, // t5.css:642
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                              if (!_expanded)
                                Text(
                                  _preview,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: VTypography.bodySmall.copyWith(
                                    height: 20 / 13, // t5.css:643
                                    color: colors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8), // t5.css:639
                        VIcon(
                          icon: _expanded ? VIcons.chevronUp : VIcons.chevronDown,
                          size: 20, // t5.css:644
                          color: colors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_expanded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), // t5.css:665
                  child: editor,
                ),
            ],
          ),
        ),
      );
    }

    return DecoratedBox(
      key: const Key('card_compose_order_note'),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.borderDefault)), // t5.css:538
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              key: const Key('btn_compose_order_note'),
              onTap: _onHeaderTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56), // t5.css:539
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 12, 8), // t5.css:539
                  child: Row(
                    children: [
                      VIcon(
                        icon: VIcons.stickyNote,
                        size: 20, // t5.css:539
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 12), // t5.css:539
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ghi chú đơn hàng',
                              style: VTypography.bodyDefault.copyWith(
                                height: 20 / 14, // t5.css:542
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                            if (!_expanded)
                              Text(
                                _preview,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: VTypography.caption.copyWith(
                                  height: 16 / 12, // t5.css:543
                                  color: colors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12), // t5.css:539
                      AnimatedRotation(
                        turns: _expanded ? 0.25 : 0, // t5.css:545
                        duration: const Duration(milliseconds: 200),
                        curve: const Cubic(0.2, 0.8, 0.2, 1), // t5.css:544
                        child: VIcon(
                          icon: VIcons.chevronRight,
                          size: 20,
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), // t5.css:546
              child: editor,
            ),
        ],
      ),
    );
  }
}
