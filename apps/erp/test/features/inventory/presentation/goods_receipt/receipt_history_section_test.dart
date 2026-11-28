import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_history_section.dart';

class _FakeReceiptRepo extends Fake implements GoodsReceiptRepository {
  List<ReceiptListRow> rows = [];
  Object? error;

  @override
  Future<List<ReceiptListRow>> list({String? supplierId, int limit = 100}) async {
    if (error != null) throw error!;
    return rows;
  }
}

void main() {
  late _FakeReceiptRepo repository;

  final sampleRows = [
    const ReceiptListRow(
      receiptId: 'rc-1',
      receiptNo: 'PN-261110-01',
      supplierId: 's-1',
      supplierName: 'Công ty Á Châu',
      supplierIsSystem: false,
      businessDate: '2026-11-10',
      lineCount: 2,
      lotCount: 3,
      landedTotalVnd: 5500000,
      createdByName: 'Nguyễn Văn Kho',
      createdAt: '2026-11-10T08:00:00Z',
    ),
  ];

  setUp(() {
    repository = _FakeReceiptRepo();
  });

  Widget buildApp(Widget child) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  group('ReceiptHistorySection', () {
    testWidgets('history_rows_and_see_all', (tester) async {
      repository.rows = sampleRows;
      var seeAllTapped = false;
      String? receiptTapped;

      await tester.pumpWidget(
        buildApp(
          ReceiptHistorySection(
            supplierId: 's-1',
            repository: repository,
            onViewAll: () => seeAllTapped = true,
            onOpenReceipt: (id) => receiptTapped = id,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lịch sử nhập hàng'), findsOneWidget);
      expect(find.text('PN-261110-01'), findsOneWidget);
      expect(find.text('5.500.000 ₫'), findsOneWidget);

      final seeAllBtn = find.text('Xem tất cả');
      expect(seeAllBtn, findsOneWidget);
      await tester.tap(seeAllBtn);
      expect(seeAllTapped, isTrue);

      await tester.tap(find.text('PN-261110-01'));
      expect(receiptTapped, 'rc-1');
    });

    testWidgets('history_empty', (tester) async {
      repository.rows = [];

      await tester.pumpWidget(
        buildApp(
          ReceiptHistorySection(
            supplierId: 's-1',
            repository: repository,
            onViewAll: () {},
            onOpenReceipt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chưa có lịch sử nhập hàng từ nhà cung cấp này.'), findsOneWidget);
    });

    testWidgets('receipts: date dd/MM/yyyy and money with ₫', (tester) async {
      repository.rows = const [
        ReceiptListRow(
          receiptId: 'rc-2',
          receiptNo: 'PN-261118-02',
          supplierId: 's-1',
          supplierName: 'Công ty Á Châu',
          supplierIsSystem: false,
          businessDate: '2026-11-18',
          lineCount: 3,
          lotCount: 4,
          landedTotalVnd: 12500000,
          createdByName: 'Nguyễn Văn Kho',
          createdAt: '2026-11-18T08:00:00Z',
        ),
      ];

      await tester.pumpWidget(
        buildApp(
          ReceiptHistorySection(
            supplierId: 's-1',
            repository: repository,
            onViewAll: () {},
            onOpenReceipt: (_) {},
            layout: ProfileBlockLayout.wide,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('18/11/2026 · 3 dòng (4 lô)'), findsOneWidget);
      expect(find.text('12.500.000 ₫'), findsOneWidget);
    });

    testWidgets('receipts: empty businessDate drops the date part; bad date shows raw', (
      tester,
    ) async {
      repository.rows = const [
        ReceiptListRow(
          receiptId: 'rc-empty',
          receiptNo: 'PN-1',
          supplierId: 's-1',
          supplierName: 'NCC',
          supplierIsSystem: false,
          businessDate: '',
          lineCount: 1,
          lotCount: 1,
          landedTotalVnd: 1000,
          createdByName: 'A',
          createdAt: '2026-11-18T08:00:00Z',
        ),
        ReceiptListRow(
          receiptId: 'rc-bad',
          receiptNo: 'PN-2',
          supplierId: 's-1',
          supplierName: 'NCC',
          supplierIsSystem: false,
          businessDate: 'bad-date',
          lineCount: 2,
          lotCount: 3,
          landedTotalVnd: 2000,
          createdByName: 'A',
          createdAt: '2026-11-18T08:00:00Z',
        ),
      ];

      await tester.pumpWidget(
        buildApp(
          ReceiptHistorySection(
            supplierId: 's-1',
            repository: repository,
            onViewAll: () {},
            onOpenReceipt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 dòng (1 lô)'), findsOneWidget);
      expect(find.text('bad-date · 2 dòng (3 lô)'), findsOneWidget);
    });

    testWidgets('receipts: load error shows Thử lại, not the empty text', (tester) async {
      repository.error = Exception('boom');

      await tester.pumpWidget(
        buildApp(
          ReceiptHistorySection(
            supplierId: 's-1',
            repository: repository,
            onViewAll: () {},
            onOpenReceipt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không tải được lịch sử nhập hàng.'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.text('Chưa có lịch sử nhập hàng từ nhà cung cấp này.'), findsNothing);

      repository.error = null;
      repository.rows = sampleRows;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('PN-261110-01'), findsOneWidget);
    });

    testWidgets('receipts narrow empty is a plain line without a card', (tester) async {
      repository.rows = [];

      await tester.pumpWidget(
        buildApp(
          ReceiptHistorySection(
            supplierId: 's-1',
            repository: repository,
            onViewAll: () {},
            onOpenReceipt: (_) {},
            layout: ProfileBlockLayout.narrow,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chưa có lịch sử nhập hàng từ nhà cung cấp này.'), findsOneWidget);
      expect(find.byType(ProfileBlock), findsNothing);
    });
  });
}

