import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/presentation/widgets/web/einvoice_dialog_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> openDialog(
    WidgetTester tester, {
    required double maxWidth,
    String title = 'Hóa đơn điện tử',
    Size screenSize = const Size(1280, 800),
  }) async {
    tester.view.physicalSize = screenSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showEInvoiceDialog<void>(
                context,
                maxWidth: maxWidth,
                builder: (_) => EInvoiceDialogFrame(
                  title: title,
                  maxWidth: maxWidth,
                  body: const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Nội dung'),
                  ),
                ),
              ),
              child: const Text('Mở'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
  }

  testWidgets('frame width clamps to max', (tester) async {
    await openDialog(tester, maxWidth: 540);
    expect(tester.getSize(find.byType(EInvoiceDialogFrame)).width, 540);
    await tester.tap(find.byKey(const Key('btn_einvoice_dialog_close')));
    await tester.pumpAndSettle();

    await openDialog(tester, maxWidth: 600);
    expect(tester.getSize(find.byType(EInvoiceDialogFrame)).width, 600);
  });

  testWidgets('close button pops', (tester) async {
    await openDialog(tester, maxWidth: 540);
    expect(find.byType(EInvoiceDialogFrame), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_einvoice_dialog_close')));
    await tester.pumpAndSettle();
    expect(find.byType(EInvoiceDialogFrame), findsNothing);
  });

  testWidgets('escape pops', (tester) async {
    await openDialog(tester, maxWidth: 540);
    expect(find.byType(EInvoiceDialogFrame), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(EInvoiceDialogFrame), findsNothing);
  });

  testWidgets('barrier tap pops', (tester) async {
    await openDialog(tester, maxWidth: 540);
    expect(find.byType(EInvoiceDialogFrame), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byType(EInvoiceDialogFrame), findsNothing);
  });

  testWidgets('semantics label is title', (tester) async {
    final handle = tester.ensureSemantics();
    await openDialog(tester, maxWidth: 540, title: 'Gửi hóa đơn điện tử');
    final node = tester.getSemantics(find.byType(EInvoiceDialogFrame));
    expect(node.label, contains('Gửi hóa đơn điện tử'));
    expect(node.flagsCollection.scopesRoute, isTrue);
    expect(node.flagsCollection.namesRoute, isTrue);
    handle.dispose();
  });
}
