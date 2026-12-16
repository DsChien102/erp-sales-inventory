import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/presentation/support/order_einvoice_copy.dart';
import 'package:erp/features/einvoice/presentation/widgets/pre_issue_einvoice_action_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildNarrow({
    PreIssueSheetState state = const PreIssueSheetState(),
    String orderCode = 'DH-000130',
    VoidCallback? onPreview,
    ValueChanged<PreIssueAction>? onSelectAction,
  }) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: PreIssueEInvoiceActionSheet(
          state: state,
          orderCode: orderCode,
          onPreview: onPreview,
          onSelectAction: onSelectAction,
        ),
      ),
    );
  }

  Widget buildWide({
    PreIssueSheetState state = const PreIssueSheetState(),
    String orderCode = 'DH-000130',
    String orderTotalFormatted = '441.000đ',
    String customerLabel = 'Nguyễn Văn Hùng',
    VoidCallback? onPreview,
    ValueChanged<PreIssueAction>? onSelectAction,
  }) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: Center(
          child: PreIssueEInvoiceDialogBody(
            state: state,
            orderCode: orderCode,
            orderTotalFormatted: orderTotalFormatted,
            customerLabel: customerLabel,
            onPreview: onPreview,
            onSelectAction: onSelectAction,
          ),
        ),
      ),
    );
  }

  group('PreIssueEInvoiceActionSheet (narrow)', () {
    testWidgets('narrow header shows order and status', (tester) async {
      await tester.pumpWidget(buildNarrow());
      expect(find.text('Hóa đơn điện tử'), findsOneWidget);
      expect(find.text('Đơn DH-000130 · Chưa phát hành'), findsOneWidget);
      expect(find.text(OrderEInvoiceCopy.issueTitle), findsOneWidget);
      expect(find.text(OrderEInvoiceCopy.previewTitle), findsOneWidget);
      expect(find.text(OrderEInvoiceCopy.sendTitle), findsOneWidget);
    });

    testWidgets('narrow buyer banner update button pushes partner edit', (tester) async {
      PreIssueAction? picked;
      await tester.pumpWidget(
        buildNarrow(
          state: const PreIssueSheetState(
            isBuyerNotReady: true,
            showBuyerCorrection: true,
          ),
          onSelectAction: (a) => picked = a,
        ),
      );
      expect(find.text(OrderEInvoiceCopy.buyerWarningTitle), findsOneWidget);
      expect(find.text('Cập nhật'), findsOneWidget);
      expect(find.text('Cần bổ sung đủ thông tin'), findsOneWidget);
      expect(
        find.text('Cần bổ sung thông tin khách trước khi xem trước'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('action_correct_buyer')));
      expect(picked, PreIssueAction.correctBuyer);
    });

    testWidgets('walk-in buyer banner has no button', (tester) async {
      await tester.pumpWidget(
        buildNarrow(
          state: const PreIssueSheetState(
            isBuyerNotReady: true,
            showBuyerCorrection: false,
          ),
        ),
      );
      expect(find.text(OrderEInvoiceCopy.buyerWarningTitle), findsOneWidget);
      expect(find.byKey(const Key('action_correct_buyer')), findsNothing);
      expect(find.text('Thông tin người mua trên đơn chưa đủ'), findsNWidgets(2));
    });

    testWidgets('not connected disables preview and issue', (tester) async {
      var previewTaps = 0;
      PreIssueAction? picked;
      await tester.pumpWidget(
        buildNarrow(
          state: const PreIssueSheetState(isProviderConnected: false),
          onPreview: () => previewTaps++,
          onSelectAction: (a) => picked = a,
        ),
      );
      expect(find.text('Chưa kết nối MISA meInvoice'), findsNWidgets(2));
      await tester.tap(find.byKey(const Key('action_preview')));
      await tester.tap(find.byKey(const Key('action_issue')));
      expect(previewTaps, 0);
      expect(picked, isNull);
    });

    testWidgets('preview loading disables update', (tester) async {
      PreIssueAction? picked;
      await tester.pumpWidget(
        buildNarrow(
          state: const PreIssueSheetState(
            isPreviewLoading: true,
            isBuyerNotReady: true,
            showBuyerCorrection: true,
          ),
          onSelectAction: (a) => picked = a,
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final btn = tester.widget<OutlinedButton>(
        find.byKey(const Key('action_correct_buyer')),
      );
      expect(btn.onPressed, isNull);
      expect(picked, isNull);
    });

    testWidgets('preview callback keeps sheet open', (tester) async {
      var previewTaps = 0;
      await tester.pumpWidget(buildNarrow(onPreview: () => previewTaps++));
      await tester.tap(find.byKey(const Key('action_preview')));
      await tester.pump();
      expect(previewTaps, 1);
      expect(find.byType(PreIssueEInvoiceActionSheet), findsOneWidget);
    });

    testWidgets('failed shows compact error', (tester) async {
      await tester.pumpWidget(
        buildNarrow(
          state: const PreIssueSheetState(
            isFailed: true,
            failureCode: 'COMMAND_INTEGRITY',
          ),
        ),
      );
      expect(find.text('Đơn DH-000130 · Phát hành không thành công'), findsOneWidget);
      expect(find.byKey(const Key('wgt_einvoice_inline_error')), findsOneWidget);
      expect(
        find.text(OrderEInvoiceCopy.failureBannerIntegrityMessage),
        findsOneWidget,
      );
    });
  });

  group('PreIssueEInvoiceDialogBody (wide)', () {
    testWidgets('wide shows three steps with send locked', (tester) async {
      await tester.pumpWidget(buildWide());
      expect(find.text('#DH-000130 · 441.000đ · Nguyễn Văn Hùng'), findsOneWidget);
      expect(find.text('Xem trước'), findsOneWidget);
      expect(find.text('Phát hành'), findsOneWidget);
      expect(find.text('Gửi qua email · mở sau khi phát hành'), findsOneWidget);
      expect(find.text('Chưa gửi'), findsOneWidget);
      expect(find.byKey(const Key('action_send')), findsOneWidget);
    });

    testWidgets('wide header badge failed', (tester) async {
      await tester.pumpWidget(
        buildWide(
          state: const PreIssueSheetState(
            isFailed: true,
            failureCode: 'PROVIDER_REJECTED',
          ),
        ),
      );
      expect(find.text('Phát hành lỗi'), findsOneWidget);
      expect(find.byKey(const Key('wgt_einvoice_inline_error')), findsOneWidget);
      expect(find.text(OrderEInvoiceCopy.failureBannerTitle), findsOneWidget);
    });
  });
}
