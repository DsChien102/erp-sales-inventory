import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/presentation/support/order_einvoice_copy.dart';
import 'package:erp/features/einvoice/presentation/widgets/issue_invoice_confirmation_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const summary = IssueInvoiceConfirmationSummary(
    orderReference: '#DH-000130',
    orderTotal: '441.000đ',
    templateNumber: 'C26TAA',
    templateSymbol: '1C26TAA',
    authorityMode: 'Có mã CQT',
  );

  testWidgets('confirm grid shows four cells narrow', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: const Scaffold(
          body: IssueInvoiceConfirmationSheet(summary: summary),
        ),
      ),
    );
    expect(find.text('Phát hành hóa đơn điện tử?'), findsOneWidget);
    expect(
      find.text('Hóa đơn sẽ được gửi sang MISA để phát hành.'),
      findsOneWidget,
    );
    expect(find.text('Đơn hàng'), findsOneWidget);
    expect(find.text('#DH-000130'), findsOneWidget);
    expect(find.text('Tổng tiền'), findsOneWidget);
    expect(find.text('441.000đ'), findsOneWidget);
    expect(find.text('Mẫu · Ký hiệu'), findsOneWidget);
    expect(find.text('C26TAA · 1C26TAA'), findsOneWidget);
    expect(find.text('Hình thức'), findsOneWidget);
    expect(find.text('Có mã CQT'), findsOneWidget);

    final confirmY = tester.getTopLeft(find.byKey(const Key('action_confirm_issue'))).dy;
    final cancelY = tester.getTopLeft(find.byKey(const Key('action_cancel_issue'))).dy;
    expect(confirmY, lessThan(cancelY));
  });

  testWidgets('confirm grid shows four cells wide and footer order', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: const Scaffold(
          body: Center(
            child: IssueInvoiceConfirmationDialogBody(summary: summary),
          ),
        ),
      ),
    );
    expect(find.text('Đơn hàng'), findsOneWidget);
    expect(find.text('Tổng tiền'), findsOneWidget);
    expect(find.text('Mẫu · Ký hiệu'), findsOneWidget);
    expect(find.text('Hình thức'), findsOneWidget);

    final footerWrap = tester.widget<Wrap>(
      find.ancestor(
        of: find.byKey(const Key('action_cancel_issue')),
        matching: find.byType(Wrap),
      ).first,
    );
    expect(footerWrap.children.first.key, const Key('action_cancel_issue'));
    expect(footerWrap.children.last.key, const Key('action_confirm_issue'));
  });

  testWidgets('cancel callback does not require navigator pop', (tester) async {
    var cancelled = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: IssueInvoiceConfirmationSheet(
            summary: summary,
            onConfirm: () {},
            onCancel: () => cancelled = true,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('action_cancel_issue')));
    await tester.pump();
    expect(cancelled, isTrue);
  });

  testWidgets('confirm via show helper returns true', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: VButton(
              label: 'Open',
              onPressed: () async {
                final confirmed = await showIssueInvoiceConfirmationSheet(
                  context,
                  summary: summary,
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(confirmed ? 'confirmed' : 'cancelled')),
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('action_confirm_issue')));
    await tester.pumpAndSettle();
    expect(find.text('confirmed'), findsOneWidget);
  });

  testWidgets('cancel via show helper returns false', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: VButton(
              label: 'Open',
              onPressed: () async {
                final confirmed = await showIssueInvoiceConfirmationSheet(
                  context,
                  summary: summary,
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(confirmed ? 'confirmed' : 'cancelled')),
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('action_cancel_issue')));
    await tester.pumpAndSettle();
    expect(find.text('cancelled'), findsOneWidget);
    expect(OrderEInvoiceCopy.issueConfirmationCancel, 'Hủy');
  });
}
