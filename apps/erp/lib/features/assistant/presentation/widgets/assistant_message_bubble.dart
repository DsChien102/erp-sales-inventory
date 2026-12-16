import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/assistant/logic.dart';
import 'package:flutter/material.dart';

import 'assistant_result_list.dart';
import 'assistant_result_table.dart';
import 'assistant_suggestions.dart';
import 'assistant_waiting_dots.dart';

const assistantName = 'Mosaic Retail';

/// Chữ khi lỗi / mất mạng (AI-0 mục 8). Câu từ chối / lỗi khác lấy từ backend.
const assistantErrorText = 'Có lỗi khi trả lời. Bạn thử lại nhé.';
const assistantOfflineText = 'Không có kết nối mạng.';
const assistantWaitingText = 'Đang trả lời…';
const assistantWaitingSlowText = 'Vẫn đang xử lý, chờ chút nhé…';

/// Sau bao lâu thì đổi chữ chờ sang [assistantWaitingSlowText].
const assistantWaitingSlowAfter = Duration(seconds: 8);

class AssistantMessageBubble extends StatelessWidget {
  const AssistantMessageBubble({
    super.key,
    required this.message,
    this.wide = false,
    this.onRetry,
    this.isLatest = false,
  });

  final ChatMessage message;
  final bool wide;
  final VoidCallback? onRetry;
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    switch (message) {
      case UserMessage(:final text):
        return _UserBubble(text: text, wide: wide);
      case ErrorMessage(:final offline):
        final showRetry = onRetry != null && canRetryMessage(message);
        final widget = _AssistantRow(
          wide: wide,
          tone: AssistantTone.danger,
          isLatest: isLatest,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SelectionArea(child: VText(offline ? assistantOfflineText : assistantErrorText)),
              if (showRetry) ...[
                SizedBox(height: wide ? VSpacing.cozy : VSpacing.sm),
                VButton(
                  label: 'Thử lại',
                  variant: VButtonVariant.secondary,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        );
        return widget;
      case AssistantMessage(:final reply):
        final blocks = [for (final b in reply.blocks) if (isDrawable(b)) b];
        final tone = assistantTone(reply.status);
        final showRetry = onRetry != null && canRetryMessage(message);
        final hasText = reply.text.isNotEmpty;
        final hasBubble = hasText || showRetry;
        final hasInlineLists = !wide && blocks.isNotEmpty;
        final bubbleChild = (hasBubble || hasInlineLists)
            ? Column(
                crossAxisAlignment: hasInlineLists ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasText)
                    Padding(
                      padding: hasInlineLists
                          ? const EdgeInsets.fromLTRB(VSpacing.cozy, 10, VSpacing.cozy, VSpacing.cozy)
                          : EdgeInsets.zero,
                      child: SelectionArea(child: VText(reply.text)),
                    ),
                  if (hasInlineLists)
                    for (var i = 0; i < blocks.length; i++)
                      Padding(
                        padding: EdgeInsets.only(top: !hasText && i == 0 ? 10 : 0),
                        child: AssistantResultList(
                          block: blocks[i],
                          isLast: i == blocks.length - 1 && !showRetry,
                        ),
                      ),
                  if (showRetry)
                    Padding(
                      padding: hasInlineLists
                          ? const EdgeInsets.fromLTRB(VSpacing.cozy, VSpacing.sm, VSpacing.cozy, 10)
                          : EdgeInsets.only(top: hasText ? (wide ? VSpacing.cozy : VSpacing.sm) : 0),
                      child: VButton(
                        label: 'Thử lại',
                        variant: VButtonVariant.secondary,
                        onPressed: onRetry,
                      ),
                    ),
                ],
              )
            : null;

        return _AssistantRow(
          wide: wide,
          tone: tone,
          fullWidth: blocks.isNotEmpty,
          isLatest: isLatest,
          flushBubble: hasInlineLists,
          afterBubble: wide && blocks.isNotEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < blocks.length; i++) ...[
                      if (i > 0 || bubbleChild != null) const SizedBox(height: VSpacing.sm),
                      AssistantResultTable(block: blocks[i]),
                    ],
                  ],
                )
              : null,
          child: bubbleChild,
        );
    }
  }
}

class AssistantGreetingBubble extends StatelessWidget {
  const AssistantGreetingBubble({super.key, this.wide = false});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    return _AssistantRow(
      wide: wide,
      tone: AssistantTone.plain,
      child: const SelectionArea(child: VText(assistantGreeting)),
    );
  }
}

class AssistantWaitingBubble extends StatefulWidget {
  const AssistantWaitingBubble({super.key, this.wide = false});

  final bool wide;

  @override
  State<AssistantWaitingBubble> createState() => _AssistantWaitingBubbleState();
}

class _AssistantWaitingBubbleState extends State<AssistantWaitingBubble> {
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(assistantWaitingSlowAfter, () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final text = _slow ? assistantWaitingSlowText : assistantWaitingText;
    return _AssistantRow(
      wide: widget.wide,
      tone: AssistantTone.plain,
      isLatest: true,
      child: widget.wide
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AssistantWaitingDots(),
                const SizedBox(width: VSpacing.cozy),
                Flexible(child: VText(text, color: c.textSecondary)),
              ],
            )
          : VText(text, color: c.textSecondary),
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text, required this.wide});

  final String text;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    Widget box(double maxWidth) => Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          key: const ValueKey('assistant-user-bubble'),
          padding: EdgeInsets.symmetric(
            horizontal: wide ? VSpacing.md : VSpacing.cozy,
            vertical: VSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: c.primary,
            borderRadius: wide
                ? const BorderRadius.only(
                    topLeft: Radius.circular(VRadius.r12),
                    topRight: Radius.circular(4),
                    bottomLeft: Radius.circular(VRadius.r12),
                    bottomRight: Radius.circular(VRadius.r12),
                  )
                : BorderRadius.circular(VRadius.r12),
          ),
          child: VText(text, color: c.textInverse),
        ),
      ),
    );

    if (!wide) return box(MediaQuery.sizeOf(context).width * 0.8);
    return LayoutBuilder(
      builder: (context, constraints) => box(
        constraints.hasBoundedWidth
            ? constraints.maxWidth * 0.8
            : MediaQuery.sizeOf(context).width * 0.8,
      ),
    );
  }
}

class _AssistantRow extends StatelessWidget {
  const _AssistantRow({
    required this.wide,
    required this.tone,
    this.fullWidth = false,
    this.isLatest = false,
    this.flushBubble = false,
    this.child,
    this.afterBubble,
  });

  final bool wide;
  final AssistantTone tone;
  final bool fullWidth;
  final bool isLatest;
  final bool flushBubble;
  final Widget? child;
  final Widget? afterBubble;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final (bg, border) = switch (tone) {
      AssistantTone.plain => (c.surface, c.borderDefault),
      AssistantTone.warning => (c.warningBg, c.warning),
      AssistantTone.danger => (c.dangerBg, c.danger),
    };

    final avatar = Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: c.surfaceBrand,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: VIcon(
        icon: VIcons.bolt,
        size: 16,
        color: wide ? c.textBrand : c.primary,
      ),
    );

    final body = Column(
      crossAxisAlignment: fullWidth ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5, bottom: 4),
          child: VText(
            assistantName,
            variant: VTextVariant.caption,
            color: c.textSecondary,
          ),
        ),
        if (child != null)
          _Bubble(
            background: bg,
            border: border,
            clip: flushBubble,
            padding: flushBubble
                ? EdgeInsets.zero
                : wide
                    ? const EdgeInsets.symmetric(horizontal: VSpacing.md, vertical: VSpacing.cozy)
                    : const EdgeInsets.symmetric(horizontal: VSpacing.cozy, vertical: 10),
            child: child!,
          ),
        ?afterBubble,
      ],
    );

    Widget buildRow(double? bodyMaxWidth) {
      final Widget bodySlot;
      if (fullWidth) {
        bodySlot = Expanded(child: body);
      } else if (wide && bodyMaxWidth != null) {
        bodySlot = Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: bodyMaxWidth),
            child: body,
          ),
        );
      } else {
        bodySlot = Flexible(child: body);
      }

      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          avatar,
          SizedBox(width: wide ? VSpacing.cozy : 10),
          bodySlot,
        ],
      );
    }

    Widget content;
    if (wide && !fullWidth) {
      content = LayoutBuilder(
        builder: (context, constraints) {
          final maxW = constraints.hasBoundedWidth ? constraints.maxWidth * 0.8 : null;
          return buildRow(maxW);
        },
      );
    } else {
      content = buildRow(null);
    }

    if (isLatest) {
      return Semantics(liveRegion: true, child: content);
    }
    return content;
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.background,
    required this.border,
    required this.padding,
    required this.child,
    this.clip = false,
  });

  final Color background;
  final Color border;
  final EdgeInsets padding;
  final Widget child;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.only(
      topLeft: Radius.circular(4),
      topRight: Radius.circular(VRadius.r12),
      bottomLeft: Radius.circular(VRadius.r12),
      bottomRight: Radius.circular(VRadius.r12),
    );
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: border),
        borderRadius: radius,
      ),
      child: clip
          ? ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(3),
                topRight: Radius.circular(VRadius.r12 - 1),
                bottomLeft: Radius.circular(VRadius.r12 - 1),
                bottomRight: Radius.circular(VRadius.r12 - 1),
              ),
              child: child,
            )
          : child,
    );
  }
}
