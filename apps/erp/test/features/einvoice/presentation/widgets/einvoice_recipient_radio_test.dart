import 'dart:ui' show CheckedState;
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/logic/order_einvoice_view.dart';
import 'package:erp/features/einvoice/presentation/widgets/web/einvoice_recipient_radio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap({
    required bool wide,
    required RecipientSuggestion? suggestion,
    required bool pickOther,
    required TextEditingController controller,
    bool locked = false,
    bool showInvalidError = false,
    FocusNode? focusNode,
    VoidCallback? onPickSuggested,
    VoidCallback? onPickOther,
    ValueChanged<String>? onEmailChanged,
  }) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: EInvoiceRecipientRadio(
            wide: wide,
            suggestion: suggestion,
            pickOther: pickOther,
            controller: controller,
            locked: locked,
            showInvalidError: showInvalidError,
            focusNode: focusNode,
            onPickSuggested: onPickSuggested,
            onPickOther: onPickOther,
            onEmailChanged: onEmailChanged,
          ),
        ),
      ),
    );
  }

  const suggestion = RecipientSuggestion(
    email: 'buyer@fake.test',
    sourceLabel: 'Hồ sơ khách hàng',
  );

  testWidgets('suggested selected by default', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrap(
        wide: false,
        suggestion: suggestion,
        pickOther: false,
        controller: controller,
      ),
    );
    expect(find.text('buyer@fake.test'), findsOneWidget);
    expect(find.text('Email của khách · Hồ sơ khách hàng'), findsOneWidget);
    expect(find.byKey(const Key('field_recipient_email')), findsNothing);
  });

  testWidgets('other shows field and focuses', (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    var pickedOther = false;
    await tester.pumpWidget(
      wrap(
        wide: true,
        suggestion: suggestion,
        pickOther: false,
        controller: controller,
        focusNode: focusNode,
        onPickOther: () => pickedOther = true,
      ),
    );
    await tester.tap(find.byKey(const Key('radio_recipient_other')));
    expect(pickedOther, isTrue);

    await tester.pumpWidget(
      wrap(
        wide: true,
        suggestion: suggestion,
        pickOther: true,
        controller: controller,
        focusNode: focusNode,
      ),
    );
    focusNode.requestFocus();
    await tester.pump();
    expect(find.byKey(const Key('field_recipient_email')), findsOneWidget);
    expect(focusNode.hasFocus, isTrue);
  });

  testWidgets('invalid email shows error after typing', (tester) async {
    final controller = TextEditingController(text: 'bad@');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrap(
        wide: false,
        suggestion: suggestion,
        pickOther: true,
        controller: controller,
        showInvalidError: true,
      ),
    );
    expect(find.text('Email không đúng định dạng.'), findsOneWidget);
    expect(find.text('Chỉ áp dụng cho lần gửi này.'), findsNothing);
  });

  testWidgets('solo field when no suggestion', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrap(
        wide: true,
        suggestion: null,
        pickOther: true,
        controller: controller,
      ),
    );
    expect(find.byKey(const Key('radio_recipient_suggested')), findsNothing);
    expect(find.byKey(const Key('field_recipient_email')), findsOneWidget);
    expect(find.text('Khách chưa có email trong hồ sơ'), findsOneWidget);
  });

  testWidgets('locked disables radios', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var tapped = false;
    await tester.pumpWidget(
      wrap(
        wide: false,
        suggestion: suggestion,
        pickOther: false,
        controller: controller,
        locked: true,
        onPickOther: () => tapped = true,
      ),
    );
    await tester.tap(find.byKey(const Key('radio_recipient_other')));
    expect(tapped, isFalse);
  });

  testWidgets('semantics checked', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrap(
        wide: false,
        suggestion: suggestion,
        pickOther: false,
        controller: controller,
      ),
    );
    final suggestedNode = tester.getSemantics(
      find.byKey(const Key('radio_recipient_suggested')),
    );
    final otherNode = tester.getSemantics(
      find.byKey(const Key('radio_recipient_other')),
    );
    expect(suggestedNode.flagsCollection.isChecked, CheckedState.isTrue);
    expect(otherNode.flagsCollection.isChecked, CheckedState.isFalse);
    handle.dispose();
  });
}
