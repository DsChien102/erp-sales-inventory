import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/assistant/data.dart';
import 'package:erp/features/assistant/logic.dart';
import 'package:erp/features/assistant/presentation/widgets/assistant_message_bubble.dart';
import 'package:erp/features/assistant/presentation/widgets/assistant_waiting_dots.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child, {double width = 808, bool disableAnimations = false}) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 800), disableAnimations: disableAnimations),
        child: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    );
  }

  testWidgets('nhãn Mosaic Retail có ở tin trả lời, lỗi, chờ, chào; không có ở tin hỏi', (tester) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          children: [
            AssistantGreetingBubble(),
            AssistantMessageBubble(message: UserMessage('Chào')),
            AssistantMessageBubble(message: AssistantMessage(AssistantReply(status: AssistantStatus.ok, text: 'Trả lời'))),
            AssistantMessageBubble(message: ErrorMessage(offline: false)),
            AssistantWaitingBubble(),
          ],
        ),
        disableAnimations: true,
      ),
    );
    expect(find.text('Mosaic Retail'), findsNWidgets(4));
  });

  testWidgets('ban + onRetry hiện Thử lại; chuaHoTro + onRetry thì không', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      wrap(
        Column(
          children: [
            AssistantMessageBubble(
              message: const AssistantMessage(AssistantReply(status: AssistantStatus.ban, text: 'Đang bận')),
              onRetry: () => retried++,
            ),
            AssistantMessageBubble(
              message: const AssistantMessage(AssistantReply(status: AssistantStatus.chuaHoTro, text: 'Chưa hỗ trợ')),
              onRetry: () => retried++,
            ),
          ],
        ),
      ),
    );
    expect(find.text('Thử lại'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    expect(retried, 1);
  });

  testWidgets('web: bề ngang tin hỏi dài ≤ 80% khung cha (808 ⇒ ≤ 646.4)', (tester) async {
    await tester.pumpWidget(
      wrap(
        AssistantMessageBubble(
          message: UserMessage('Câu hỏi rất dài ' * 20),
          wide: true,
        ),
        width: 808,
      ),
    );
    final box = tester.getSize(find.byKey(const ValueKey('assistant-user-bubble')));
    expect(box.width, lessThanOrEqualTo(808 * 0.8 + 0.01));
  });

  testWidgets('wide có AssistantWaitingDots, hẹp thì không', (tester) async {
    await tester.pumpWidget(wrap(const AssistantWaitingBubble(wide: true), disableAnimations: true));
    expect(find.byType(AssistantWaitingDots), findsOneWidget);
    await tester.pumpAndSettle();

    await tester.pumpWidget(wrap(const AssistantWaitingBubble(wide: false), disableAnimations: true));
    expect(find.byType(AssistantWaitingDots), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('disableAnimations bật ⇒ AssistantWaitingDots pumpAndSettle kết thúc', (tester) async {
    await tester.pumpWidget(wrap(const AssistantWaitingDots(), disableAnimations: true));
    await tester.pumpAndSettle();
    expect(find.byType(AssistantWaitingDots), findsOneWidget);
  });

  testWidgets('tin cuối có liveRegion; tin trước thì không', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrap(
        const Column(
          children: [
            AssistantMessageBubble(
              message: AssistantMessage(AssistantReply(status: AssistantStatus.ok, text: 'Cũ')),
              isLatest: false,
            ),
            AssistantMessageBubble(
              message: AssistantMessage(AssistantReply(status: AssistantStatus.ok, text: 'Mới')),
              isLatest: true,
            ),
          ],
        ),
      ),
    );
    final oldNode = tester.getSemantics(find.text('Cũ'));
    final newNode = tester.getSemantics(find.text('Mới'));
    expect(oldNode.flagsCollection.isLiveRegion, isFalse);
    expect(newNode.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
  });
}
