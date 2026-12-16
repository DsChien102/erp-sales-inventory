import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SalesOrderDetail S17–S18 section widgets', () {

    testWidgets('returns section shows projection pending retry instead of empty slips', (
      tester,
    ) async {
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: SalesOrderDetailReturnsSection(
              slips: const [],
              status: SalesOrderDetailSectionStatus.projectionPending,
              onTap: () {},
              onRetry: () => retried = true,
            ),
          ),
        ),
      );

      expect(find.textContaining('0 phiếu'), findsNothing);
      expect(find.textContaining('đồng bộ'), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      expect(retried, isTrue);
    });

    testWidgets('returns section loaded uses entry row subtitle', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: SalesOrderDetailReturnsSection(
              slips: _historyVm().returns,
              status: SalesOrderDetailSectionStatus.loaded,
              onTap: () {},
              onRetry: () {},
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('btn_sg08_returns_entry')), findsOneWidget);
      expect(find.textContaining('1 phiếu · Mới nhất'), findsOneWidget);
    });

    testWidgets('history entry navigates label matches Figma copy', (tester) async {
      var opened = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: SalesOrderDetailHistoryEntry(
              status: SalesOrderDetailSectionStatus.loaded,
              onTap: () => opened = true,
              onRetry: () {},
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('btn_sg08_history_entry')), findsOneWidget);
      expect(find.text('Xem thanh toán và các hoạt động của đơn'), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn_sg08_history_entry')));
      expect(opened, isTrue);
    });

    testWidgets('documents section uses grouped surface with hub rows', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: SalesOrderDetailDocumentsSection(
              isCancelled: false,
              eInvoiceStatus: SalesEInvoiceStatus.notIssued,
              historyStatus: SalesOrderDetailSectionStatus.loaded,
              returnSlips: _historyVm().returns,
              onOpenReceipt: () {},
              onOpenEInvoice: () {},
              onOpenReturnList: () {},
              onOpenHistory: () {},
              onRetryHistory: () {},
              showHistory: true,
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('wgt_sg08_documents_grouped')), findsOneWidget);
      expect(find.byKey(const Key('btn_sg08_receipt')), findsOneWidget);
      expect(find.byKey(const Key('btn_sg08_einvoice')), findsOneWidget);
      expect(find.byKey(const Key('btn_sg08_returns_entry')), findsOneWidget);
      expect(find.byKey(const Key('btn_sg08_history_entry')), findsOneWidget);
    });

    testWidgets('documents section cancelled shows only returns and history rows', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: SalesOrderDetailDocumentsSection(
              isCancelled: true,
              eInvoiceStatus: SalesEInvoiceStatus.notIssued,
              historyStatus: SalesOrderDetailSectionStatus.loaded,
              returnSlips: const [],
              onOpenReceipt: () {},
              onOpenEInvoice: () {},
              onOpenReturnList: () {},
              onOpenHistory: () {},
              onRetryHistory: () {},
              showHistory: true,
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('btn_sg08_receipt')), findsNothing);
      expect(find.byKey(const Key('btn_sg08_einvoice')), findsNothing);
      expect(find.byKey(const Key('btn_sg08_returns_entry')), findsNothing);
      expect(find.byKey(const Key('btn_sg08_history_entry')), findsOneWidget);
    });
  });
}

SalesOrderHistoryVm _historyVm() {
  return const SalesOrderHistoryVm(
    timeline: [
      SalesOrderDetailTimelineVm(
        title: 'Xác nhận đơn hàng',
        timestamp: '12/08/2026 10:15',
        actorName: 'Minh Anh',
        description: 'Xác nhận đơn hàng',
        amountMinor: 1250000,
      ),
    ],
    returns: [
      SalesReturnExchangeSlipItemVm(
        returnExchangeId: 're-42',
        slipNumber: 'DT-2026-00042',
        typeText: 'Đổi/trả',
        dateFormatted: '14/08/2026 09:30',
        statusText: 'Hoàn tất',
        diffText: 'Khách trả thêm 150.000đ',
      ),
    ],
  );
}

