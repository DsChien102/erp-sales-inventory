import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_cost_rules.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f4_samples.dart';
import '../../support/t7f5_samples.dart';

void main() {
  group('receipt_draft_view', () {
    test('recent_suppliers_default_limit_and_selected', () {
      final list = [
        for (var i = 1; i <= 10; i++)
          ReceiptSupplierOption(
            id: 's$i',
            name: 'NCC $i',
            isSystem: i == 2,
          ),
      ];
      final res = recentSuppliers(list, query: '', selectedId: 's10');
      expect(res.length, 9);
      expect(res.take(8).map((e) => e.id).toList(), [
        's1', 's2', 's3', 's4', 's5', 's6', 's7', 's8',
      ]);
      expect(res.last.id, 's10');
    });

    test('recent_suppliers_search_all_matches', () {
      final list = [
        for (var i = 1; i <= 9; i++)
          ReceiptSupplierOption(id: 's$i', name: 'NCC $i'),
        const ReceiptSupplierOption(id: 's10', name: 'Phương Nam'),
      ];
      final res = recentSuppliers(list, query: 'phuong');
      expect(res.map((e) => e.id).toList(), ['s10']);
    });

    test('supplier_subtitle_no_code', () {
      expect(
        supplierSubtitle(t7f5Suppliers[0], narrow: false),
        'Nhập 01/12/2026',
      );
      expect(
        supplierSubtitle(
          const ReceiptSupplierOption(id: 'x', name: 'Mới'),
          narrow: false,
        ),
        'Chưa nhập',
      );
      expect(
        supplierSubtitle(t7f5Suppliers[3], narrow: true),
        'Không gắn nhà cung cấp',
      );
      expect(
        supplierSubtitle(t7f5Suppliers[3], narrow: false),
        'Nhập 15/11/2026',
      );
    });

    test('program_badge', () {
      final reached = supplierProgramBadge(t7f5Suppliers[0]);
      expect(reached?.label, 'Chương trình đạt mốc');
      expect(reached?.tone, VComponentTone.warning);

      final active = supplierProgramBadge(t7f5Suppliers[1]);
      expect(active?.label, 'Chương trình đang chạy');
      expect(active?.tone, VComponentTone.info);

      expect(supplierProgramBadge(t7f5Suppliers[3]), isNull);
    });

    test('offer_text_rebate_tier_free', () {
      final nob = ReceiptLineDraft(
        key: 'l1',
        product: t7f5Nobivac,
        unit: t7f5Nobivac.units.first,
        unitPriceVnd: 180000,
        lots: const [
          ReceiptLotEntry(
            key: 'lot1',
            code: 'A',
            expiryText: '28/02/2028',
            manufactureText: '',
            quantity: 10,
          ),
        ],
        hint: t7f5HintAvRebate,
      );
      expect(
        draftOfferText(nob),
        'Tính vào Chiết khấu đạt mốc · An Việt 2026',
      );

      final amox = ReceiptLineDraft(
        key: 'l2',
        product: t7f5Amox,
        unit: t7f5Amox.units.first,
        unitPriceVnd: 95000,
        tierPercent: 3,
        lots: const [
          ReceiptLotEntry(
            key: 'lot1',
            code: '',
            expiryText: '',
            manufactureText: '',
            quantity: 120,
          ),
        ],
      );
      expect(draftOfferText(amox), 'Giảm 3%');

      final front = ReceiptLineDraft(
        key: 'l3',
        product: t7f5Frontline,
        unit: t7f5Frontline.units.first,
        unitPriceVnd: 125000,
        freeQty: 2,
        lots: const [
          ReceiptLotEntry(
            key: 'lot1',
            code: 'FP',
            expiryText: '30/11/2028',
            manufactureText: '',
            quantity: 22,
          ),
        ],
      );
      expect(draftOfferText(front), 'tặng 2 tuýp');
    });

    test('lots_meta', () {
      final nob = ReceiptLineDraft(
        key: 'l1',
        product: t7f5Nobivac,
        unit: t7f5Nobivac.units.first,
        unitPriceVnd: 180000,
        lots: const [
          ReceiptLotEntry(key: '1', code: 'A', expiryText: '', manufactureText: '', quantity: 40),
          ReceiptLotEntry(key: '2', code: 'B', expiryText: '', manufactureText: '', quantity: 20),
        ],
        hint: t7f5HintAvRebate,
      );
      expect(
        draftLotsMeta(nob),
        '2 lô · 60 hộp · Tính vào Chiết khấu đạt mốc · An Việt 2026',
      );

      final amox = ReceiptLineDraft(
        key: 'l2',
        product: t7f5Amox,
        unit: t7f5Amox.units.first,
        unitPriceVnd: 92000,
        lots: const [
          ReceiptLotEntry(key: '1', code: '', expiryText: '', manufactureText: '', quantity: 24),
        ],
        hint: t7f5HintAvRebate,
      );
      expect(
        draftLotsMeta(amox),
        'Không theo lô · 24 hộp · Tính vào Chiết khấu đạt mốc · An Việt 2026',
      );

      final tyl = ReceiptLineDraft(
        key: 'l3',
        product: t7f5Tylosin,
        unit: t7f5Tylosin.units.first,
        unitPriceVnd: 70000,
        lots: const [
          ReceiptLotEntry(key: '1', code: 'TY', expiryText: '', manufactureText: '', quantity: 12),
        ],
      );
      expect(draftLotsMeta(tyl), '1 lô · 12 lọ');
    });

    test('footer_reason', () {
      expect(linesFooterReason(const [], const []), 'Thêm ít nhất một mặt hàng');
      final invalid = ReceiptLineDraft(
        key: 'l1',
        product: t7f5Tylosin,
        unit: t7f5Tylosin.units.first,
        unitPriceVnd: 70000,
        lots: const [
          ReceiptLotEntry(key: '1', code: 'TY', expiryText: '', manufactureText: '', quantity: 12),
        ],
      );
      expect(
        linesFooterReason([invalid], const []),
        'Còn 1 mặt hàng chưa xử lý',
      );
      final valid = invalid.copyWith(
        lots: [invalid.lots.first.copyWith(expiryText: '31/10/2028')],
      );
      expect(linesFooterReason([valid], const []), isNull);
    });

    test('lot_count_skips_untracked', () async {
      final cubit = ReceiptDraftCubit(
        repository: T7f5FakeGoodsReceiptRepository(),
        programs: T7f5FakeSupplierProgramRepository(),
      );
      await seedT7f5Draft(cubit, 'done');
      expect(draftLotCount(cubit.state.draft.lines), 3);
      await cubit.close();
    });

    test('draft_subtitle_no_doc', () {
      final draft = ReceiptDraft(supplier: t7f5Suppliers[0], docNo: '   ');
      expect(draftSubtitle(draft), 'Công ty TNHH Thú y An Việt');
      expect(
        draftSubtitle(draft.copyWith(docNo: 'HĐ 0001523')),
        'Công ty TNHH Thú y An Việt · HĐ 0001523',
      );
    });

    test('rows_from_draft', () async {
      final cubit = ReceiptDraftCubit(
        repository: T7f5FakeGoodsReceiptRepository(),
        programs: T7f5FakeSupplierProgramRepository(),
      );
      await seedT7f5Draft(cubit, 'done');
      final lines = cubit.state.draft.lines;
      final inputs = [
        for (final l in lines)
          ReceiptCostLineInput(
            paidQty: l.paidQuantity,
            freeQty: l.freeQty,
            rate: l.unit.rate,
            unitPriceVnd: l.unitPriceVnd,
            tierPercent: l.hint?.kind == ProgramKind.tierDiscount ? l.tierPercent : null,
            lotQuantities: [for (final lot in l.lots) lot.quantity],
          ),
      ];
      final cost = computeReceiptCost(inputs, freightVnd: 300000, discountVnd: 150000);
      final rows = rowsFromDraft(lines, cost);
      expect(rows.length, 3);
      expect(rows[0].lotLines.first, 'DH2602 · HSD 28/02/2028 · 40 hộp');
      expect(rows[1].lotLines, isEmpty);

      // Amox Minh Dũng tierNote
      final cubitMd = ReceiptDraftCubit(
        repository: T7f5FakeGoodsReceiptRepository(),
        programs: T7f5FakeSupplierProgramRepository(),
      );
      await seedT7f5Draft(cubitMd, 'editor_untracked');
      final mdLines = cubitMd.state.draft.lines;
      final mdCost = computeReceiptCost(
        [
          ReceiptCostLineInput(
            paidQty: mdLines[0].paidQuantity,
            freeQty: mdLines[0].freeQty,
            rate: mdLines[0].unit.rate,
            unitPriceVnd: mdLines[0].unitPriceVnd,
            tierPercent: mdLines[0].tierPercent,
            lotQuantities: [for (final lot in mdLines[0].lots) lot.quantity],
          ),
        ],
        freightVnd: 0,
        discountVnd: 0,
      );
      final mdRows = rowsFromDraft(mdLines, mdCost);
      expect(mdRows[0].tierNote, 'đã giảm 342.000');

      final tooLarge = computeReceiptCost(
        [
          ReceiptCostLineInput(
            paidQty: mdLines[0].paidQuantity,
            freeQty: mdLines[0].freeQty,
            rate: mdLines[0].unit.rate,
            unitPriceVnd: mdLines[0].unitPriceVnd,
            tierPercent: mdLines[0].tierPercent,
            lotQuantities: [for (final lot in mdLines[0].lots) lot.quantity],
          ),
        ],
        freightVnd: 0,
        discountVnd: 99000000,
      );
      final tooLargeRows = rowsFromDraft(mdLines, tooLarge);
      expect(tooLargeRows[0].landed, isNull);
      expect(tooLargeRows[0].unitCost, isNull);
      await cubitMd.close();
      await cubit.close();
    });

    test('rows_from_detail_unchanged', () {
      final rows = rowsFromDetail(t7f4DetailPn01);
      expect(rows.length, t7f4DetailPn01.lines.length);
      expect(rows[0].name, t7f4DetailPn01.lines[0].productName);
      expect(rows[0].code, t7f4DetailPn01.lines[0].productCode);
      expect(rows[0].purchase, t7f4DetailPn01.lines[0].purchaseAmountVnd);
      expect(rows[0].landed, t7f4DetailPn01.lines[0].landedAmountVnd);
      expect(rows[0].tierNote, isNull);
    });
  });
}
