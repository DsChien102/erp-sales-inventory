import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/order_einvoice_view.dart';
import 'package:erp/features/einvoice/presentation/support/order_einvoice_post_issue_copy.dart';
import 'package:erp/features/einvoice/presentation/widgets/einvoice_action_item.dart';
import 'package:erp/features/einvoice/presentation/widgets/post_issue_einvoice_action_sheet.dart';

void main() {
  Widget buildSubject({
    PostIssueSheetState state = const PostIssueSheetState(),
    VoidCallback? onViewOfficial,
  }) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: PostIssueEInvoiceActionSheet(
          state: state,
          onViewOfficial: onViewOfficial,
        ),
      ),
    );
  }

  group('PostIssueEInvoiceActionSheet (app-owned)', () {
    testWidgets('idle shows official/documents/send actions', (tester) async {
      await tester.pumpWidget(buildSubject(onViewOfficial: () {}));

      // Title now lives in the sheet chrome: covered by einvoice_sheets_adaptive_test.
      expect(
        find.text(OrderEInvoicePostIssueCopy.viewOfficialTitle),
        findsOneWidget,
      );
      expect(
        find.text(OrderEInvoicePostIssueCopy.documentsTitle),
        findsOneWidget,
      );
      expect(find.text(OrderEInvoicePostIssueCopy.sendTitle), findsOneWidget);
    });

    testWidgets(
      'official view loading keeps copy and disables siblings',
      (tester) async {
        var officialTapped = false;
        await tester.pumpWidget(
          buildSubject(
            state: const PostIssueSheetState(isOfficialViewLoading: true),
            onViewOfficial: () => officialTapped = true,
          ),
        );

        expect(
          find.text(OrderEInvoicePostIssueCopy.viewOfficialTitle),
          findsOneWidget,
        );
        expect(
          find.text(OrderEInvoicePostIssueCopy.viewOfficialSupporting),
          findsOneWidget,
        );

        final official = tester.widget<EInvoiceActionItem>(
          find.byKey(const Key('action_view_official')),
        );
        expect(official.loading, isTrue);
        expect(official.onTap, isNull);

        expect(
          tester
              .widget<EInvoiceActionItem>(
                find.byKey(const Key('action_documents')),
              )
              .enabled,
          isFalse,
        );
        expect(
          tester.widget<EInvoiceActionItem>(find.byKey(const Key('action_send'))).enabled,
          isFalse,
        );

        await tester.tap(find.byKey(const Key('action_view_official')));
        await tester.pump();
        expect(officialTapped, isFalse);
      },
    );

    testWidgets('sending delivery disables send while keeping badge', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          state: const PostIssueSheetState(
            deliveryStatus: DeliveryDisplayState.sending,
          ),
          onViewOfficial: () {},
        ),
      );

      expect(
        find.text(OrderEInvoicePostIssueCopy.deliverySending),
        findsOneWidget,
      );
      expect(
        tester.widget<EInvoiceActionItem>(find.byKey(const Key('action_send'))).enabled,
        isFalse,
      );
    });

    testWidgets('deliveryPending disables send action', (tester) async {
      await tester.pumpWidget(
        buildSubject(
          state: const PostIssueSheetState(isDeliveryPending: true),
          onViewOfficial: () {},
        ),
      );

      expect(
        tester.widget<EInvoiceActionItem>(find.byKey(const Key('action_send'))).enabled,
        isFalse,
      );
    });

    testWidgets(
      'hasSecondaryAttention keeps badge and shows secondary supporting copy',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            state: const PostIssueSheetState(
              deliveryStatus: DeliveryDisplayState.sent,
              hasSecondaryAttention: true,
            ),
            onViewOfficial: () {},
          ),
        );

        expect(
          find.text(OrderEInvoicePostIssueCopy.deliverySent),
          findsOneWidget,
        );
        expect(
          find.text('Kiểm tra lần gửi gần nhất trong lịch sử'),
          findsOneWidget,
        );
        expect(
          find.text(OrderEInvoicePostIssueCopy.sendSupporting),
          findsNothing,
        );
        expect(find.textContaining('Kiểm tra kết quả gửi'), findsNothing);
      },
    );

    testWidgets(
      'unknown delivery shows warning badge and keeps send enabled',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            state: const PostIssueSheetState(
              deliveryStatus: DeliveryDisplayState.unknown,
            ),
            onViewOfficial: () {},
          ),
        );

        expect(find.text('Chưa rõ'), findsOneWidget);
        final badge = tester.widget<VBadge>(
          find.descendant(
            of: find.byKey(const Key('action_send')),
            matching: find.byType(VBadge),
          ),
        );
        expect(badge.tone, VComponentTone.warning);
        expect(
          tester.widget<EInvoiceActionItem>(find.byKey(const Key('action_send'))).enabled,
          isTrue,
        );
        expect(
          find.text('Kiểm tra lần gửi gần nhất trong lịch sử'),
          findsOneWidget,
        );
        expect(find.byType(AlertDialog), findsNothing);
      },
    );

    testWidgets('pending shows Đang chờ gửi', (tester) async {
      await tester.pumpWidget(
        buildSubject(
          state: const PostIssueSheetState(
            deliveryStatus: DeliveryDisplayState.sent,
            isDeliveryPending: true,
          ),
        ),
      );
      expect(find.text('Đang chờ gửi'), findsOneWidget);
      expect(
        find.text('Hệ thống đang tự gửi hóa đơn cho khách'),
        findsOneWidget,
      );
      expect(
        tester.widget<EInvoiceActionItem>(find.byKey(const Key('action_send'))).enabled,
        isFalse,
      );
    });

    testWidgets('official view failure shows inline error narrow', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: const Scaffold(
            body: PostIssueEInvoiceActionSheet(
              inlineError: 'Không mở được hóa đơn chính thức.',
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('wgt_einvoice_inline_error')).hitTestable(), findsOneWidget);
      expect(find.text('Không mở được hóa đơn chính thức.'), findsOneWidget);
    });
  });

  group('PostIssueEInvoiceDialogBody (wide)', () {
    testWidgets('wide meta shows number series date and no documents row', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: PostIssueEInvoiceDialogBody(
                orderCode: 'DH-000130',
                orderTotalFormatted: '441.000đ',
                customerLabel: 'Nguyễn Văn Hùng',
                invoiceNumber: '00000057',
                invoiceSeries: '1C26TAA',
                issuedAt: DateTime(2026, 11, 22, 10, 0),
              ),
            ),
          ),
        ),
      );
      expect(find.textContaining('00000057'), findsOneWidget);
      expect(find.textContaining('1C26TAA'), findsOneWidget);
      expect(find.textContaining('22/11/2026'), findsOneWidget);
      expect(find.byKey(const Key('action_documents')), findsNothing);
    });

    testWidgets('wide pdf button downloads and keeps dialog', (tester) async {
      var pdfCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: PostIssueEInvoiceDialogBody(
                onDownloadPdf: () => pdfCalls++,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('action_save_pdf')));
      await tester.pump();
      expect(pdfCalls, 1);
      expect(find.byType(PostIssueEInvoiceDialogBody), findsOneWidget);
    });

    testWidgets('wide downloading disables other buttons', (tester) async {
      var viewCalls = 0;
      var xmlCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: PostIssueEInvoiceDialogBody(
                documentsState: InvoiceDocumentsSheetState.loadingPdf,
                onViewOfficial: () => viewCalls++,
                onDownloadXml: () => xmlCalls++,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('action_view_official')));
      await tester.tap(find.byKey(const Key('action_save_xml')));
      expect(viewCalls, 0);
      expect(xmlCalls, 0);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('wide send label Gửi lại when sent and inline error hitTestable', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: const Scaffold(
            body: Center(
              child: PostIssueEInvoiceDialogBody(
                state: PostIssueSheetState(
                  deliveryStatus: DeliveryDisplayState.sent,
                ),
                inlineError: 'Không thực hiện được yêu cầu.',
              ),
            ),
          ),
        ),
      );
      expect(find.text('Gửi lại'), findsOneWidget);
      expect(find.byKey(const Key('wgt_einvoice_inline_error')).hitTestable(), findsOneWidget);
      expect(find.text('Không thực hiện được'), findsOneWidget);
    });
  });
}
