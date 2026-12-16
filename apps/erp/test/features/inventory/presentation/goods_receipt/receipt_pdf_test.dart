import 'dart:convert';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_detail_state.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_detail_dialog.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_detail_narrow.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_pdf.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f4_samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ReceiptPdf', () {
    test('pdf_builds_bytes', () async {
      final bytes = await buildReceiptPdf(t7f4DetailPn01);
      expect(bytes.length, greaterThan(100));
      expect(ascii.decode(bytes.sublist(0, 4)), '%PDF');
    });

    test('pdf_contains_texts', () {
      final rows = receiptPdfRows(t7f4DetailPn01);
      expect(rows.rows.length, 3);
      expect(rows.rows[0].name, 'Nobivac DHPPi');
      expect(rows.rows[0].qty, '35 hộp');
      expect(rows.rows[0].landed, '6.468.867');
      expect(rows.rows[1].name, 'Royal Canin Mini Adult 2kg');
      expect(rows.rows[2].name, 'Tylosin 20%');
      expect(rows.landedTotal, '9.845.000 đ');
    });

    testWidgets('print_button_calls_runner', (tester) async {
      String? printedName;
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: ReceiptDetailDialog(
              state: const ReceiptDetailState(
                status: ReceiptDetailStatus.ready,
                receipt: t7f4DetailPn01,
              ),
              onRetry: () {},
              onClose: () {},
              onPrint: () => printedName = t7f4DetailPn01.header.receiptNo,
            ),
          ),
        ),
      );

      await tester.tap(find.text('In phiếu'));
      await tester.pump();
      expect(printedName, 'PN-261201-01');
    });

    testWidgets('share_button_calls_runner', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      String? sharedFile;
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: ReceiptDetailNarrow(
            state: const ReceiptDetailState(
              status: ReceiptDetailStatus.ready,
              receipt: t7f4DetailPn01,
            ),
            onRetry: () {},
            onShare: () =>
                sharedFile = '${t7f4DetailPn01.header.receiptNo}.pdf',
          ),
        ),
      );

      await tester.tap(find.text('Chia sẻ'));
      await tester.pump();
      expect(sharedFile, 'PN-261201-01.pdf');
    });
  });
}
