import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/assistant/logic.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../widgets/assistant_composer.dart';
import '../widgets/assistant_footer.dart';
import '../widgets/assistant_message_bubble.dart';
import '../widgets/assistant_suggestions.dart';
import '../widgets/assistant_web_composer.dart';

/// Cần [AskAssistantCubit] cung cấp bởi `BlocProvider` phía trên.
class AskAssistantPage extends StatefulWidget {
  const AskAssistantPage({super.key});

  @override
  State<AskAssistantPage> createState() => _AskAssistantPageState();
}

class _AskAssistantPageState extends State<AskAssistantPage> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final _lastMessageKey = GlobalKey();

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final cubit = context.read<AskAssistantCubit>();
    if (cubit.state.waiting || cubit.state.locked) return;
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    _controller.clear();
    cubit.send(text);
  }

  void _scrollAfterUpdate(AskAssistantState state) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
      // D5: nếu tin cuối là trả lời và cao hơn vùng nhìn thì dừng ở đầu tin đó.
      final lastIsAssistant =
          !state.waiting && state.messages.isNotEmpty && state.messages.last is AssistantMessage;
      if (!lastIsAssistant) return;
      final ctx = _lastMessageKey.currentContext;
      if (ctx == null) return;
      final render = ctx.findRenderObject();
      if (render is RenderBox && render.size.height > _scroll.position.viewportDimension) {
        Scrollable.ensureVisible(ctx, alignment: 0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final wide = MediaQuery.sizeOf(context).width >= VBreakpoints.desktop;
    return Scaffold(
      backgroundColor: c.background,
      appBar: const VAppBar(title: 'Hỏi Mosaic Retail'),
      body: BlocConsumer<AskAssistantCubit, AskAssistantState>(
        listenWhen: (a, b) => a.messages.length != b.messages.length || a.waiting != b.waiting,
        listener: (_, state) => _scrollAfterUpdate(state),
        builder: (context, state) {
          final cubit = context.read<AskAssistantCubit>();
          final empty = state.messages.isEmpty && !state.waiting;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: wide
                      ? const EdgeInsets.symmetric(vertical: VSpacing.lg)
                      : const EdgeInsets.all(VSpacing.md),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        // Web: đệm 16 nằm trong cột 840 để thẳng mép với ô nhập (`.aw-col`).
                        constraints: BoxConstraints(maxWidth: wide ? 840 - VSpacing.md * 2 : 840),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (empty) AssistantGreetingBubble(wide: wide),
                            for (var i = 0; i < state.messages.length; i++)
                              Padding(
                                key: i == state.messages.length - 1 ? _lastMessageKey : null,
                                padding: EdgeInsets.only(
                                  // Web: khe 16 chỉ nằm giữa các tin (`.aw-list` gap).
                                  bottom: !wide
                                      ? VSpacing.cozy
                                      : i < state.messages.length - 1 || state.waiting
                                      ? VSpacing.md
                                      : 0,
                                ),
                                child: AssistantMessageBubble(
                                  message: state.messages[i],
                                  wide: wide,
                                  isLatest: i == state.messages.length - 1,
                                  onRetry: i == state.messages.length - 1 ? cubit.retry : null,
                                ),
                              ),
                            if (state.waiting) AssistantWaitingBubble(wide: wide),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (wide)
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: c.surface,
                    border: Border(top: BorderSide(color: c.borderDefault)),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 840),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: VSpacing.md,
                          vertical: VSpacing.cozy,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (empty) ...[
                              AssistantSuggestionChips(onPick: cubit.send, wide: true),
                              const SizedBox(height: VSpacing.cozy),
                            ],
                            AssistantWebComposer(
                              controller: _controller,
                              waiting: state.waiting,
                              locked: state.locked,
                              onSend: _send,
                            ),
                            const SizedBox(height: VSpacing.cozy),
                            AssistantFooter(remaining: state.remaining, wide: true),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              else
                SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 840),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (empty) AssistantSuggestionChips(onPick: cubit.send),
                          AssistantComposer(
                            controller: _controller,
                            waiting: state.waiting,
                            locked: state.locked,
                            onSend: _send,
                          ),
                          AssistantFooter(remaining: state.remaining),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
