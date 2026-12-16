import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/assistant/presentation/widgets/assistant_web_composer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: VTheme.lightTheme,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(width: 808, child: child),
      ),
    ),
  );

  testWidgets('gõ abc ⇒ 3/500; dán 600 ký tự ⇒ 500/500; ô trống ⇒ nút Gửi tắt', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrap(
        AssistantWebComposer(
          controller: controller,
          waiting: false,
          locked: false,
          onSend: () {},
        ),
      ),
    );

    expect(find.text('0/500'), findsOneWidget);
    final sendBtn = tester.widget<IconButton>(find.byType(IconButton));
    expect(sendBtn.onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    expect(find.text('3/500'), findsOneWidget);
    expect(tester.widget<IconButton>(find.byType(IconButton)).onPressed, isNotNull);

    await tester.enterText(find.byType(TextField), 'x' * 600);
    await tester.pump();
    expect(controller.text.length, 500);
    expect(find.text('500/500'), findsOneWidget);
  });

  testWidgets('Enter gọi onSend 1 lần; Shift+Enter không gọi; composing thì Enter không gọi', (tester) async {
    final controller = TextEditingController(text: 'Xin chào');
    addTearDown(controller.dispose);
    var sends = 0;

    await tester.pumpWidget(
      wrap(
        AssistantWebComposer(
          controller: controller,
          waiting: false,
          locked: false,
          onSend: () => sends++,
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();

    // Engine web chỉ để trình duyệt xuống dòng khi action là newline; `send` thì chặn Shift+Enter và bỏ focus.
    expect(tester.widget<TextField>(find.byType(TextField)).textInputAction, TextInputAction.newline);

    // Shift+Enter không gửi
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(sends, 0);

    // Đang gõ dấu tiếng Việt (composing) ⇒ Enter không gửi
    controller.value = const TextEditingValue(
      text: 'vie',
      selection: TextSelection.collapsed(offset: 3),
      composing: TextRange(start: 0, end: 3),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(sends, 0);

    // Bình thường ⇒ Enter gửi 1 lần
    controller.value = const TextEditingValue(
      text: 'việt',
      selection: TextSelection.collapsed(offset: 4),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(sends, 1);
  });

  testWidgets('locked ⇒ hint Đã hết lượt hôm nay, không gõ được', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrap(
        AssistantWebComposer(
          controller: controller,
          waiting: false,
          locked: true,
          onSend: () {},
        ),
      ),
    );

    expect(find.text('Đã hết lượt hôm nay'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(tester.widget<IconButton>(find.byType(IconButton)).onPressed, isNull);
  });

  testWidgets('gõ 10 dòng ⇒ ô cao tối đa 132', (tester) async {
    final controller = TextEditingController(text: List.filled(10, 'dòng').join('\n'));
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrap(
        AssistantWebComposer(
          controller: controller,
          waiting: false,
          locked: false,
          onSend: () {},
        ),
      ),
    );
    await tester.pump();
    final size = tester.getSize(find.byType(TextField));
    expect(size.height, lessThanOrEqualTo(132.0));
  });
}
