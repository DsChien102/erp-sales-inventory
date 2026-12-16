import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_detail_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_form_draft.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_form_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ProgramRow rebateRow({
    ProgramStatus status = ProgramStatus.active,
    num progressQty = 140,
    num targetQty = 200,
    num rebatePercent = 2,
    DateTime? endedAt,
    String? uom = 'gói',
  }) {
    return ProgramRow(
      id: 'p-1',
      name: 'Tích luỹ Royal Canin Q4',
      supplierId: 'sup-1',
      supplierName: 'Royal Canin Việt Nam',
      kind: ProgramKind.volumeRebate,
      status: status,
      startedOn: DateTime(2026, 10, 1),
      endedAt: endedAt,
      productIds: const ['prod-1'],
      productCount: 1,
      commonUom: uom,
      tiers: const [],
      targetQty: targetQty,
      rebatePercent: rebatePercent,
      progressQty: progressQty,
    );
  }

  ProgramDetail detailOf(
    ProgramRow row, {
    bool isLocked = false,
    String? note,
    List<ProgramReceipt> receipts = const [],
  }) {
    return ProgramDetail(
      row: row,
      note: note,
      revision: 1,
      isLocked: isLocked,
      endedAt: row.endedAt,
      products: const [
        ProgramProduct(
          productId: 'prod-1',
          name: 'Royal Canin Maxi Adult 4kg',
          code: 'SP-000190',
          baseUom: 'gói',
        ),
      ],
      receipts: receipts,
      baseAmountVnd: receipts.fold(0, (s, r) => s + r.purchaseAmountVnd),
    );
  }

  group('program_view', () {
    test('list_subtitle', () {
      expect(
        programListSubtitle(6),
        '6 chương trình · chiết khấu và ưu đãi từ nhà cung cấp',
      );
    });

    test('time_cell_open_and_ended', () {
      final open = programTimeCell(
        ProgramRow(
          id: 'p',
          name: 'Test',
          supplierId: 's',
          supplierName: 'S',
          kind: ProgramKind.tierDiscount,
          status: ProgramStatus.active,
          startedOn: DateTime(2026, 11, 15),
          productIds: const ['a'],
          productCount: 1,
          tiers: const [],
          progressQty: 0,
        ),
      );
      expect(open.start, '15/11/2026');
      expect(open.end, 'không thời hạn');

      final ended = programTimeCell(
        ProgramRow(
          id: 'p',
          name: 'Test',
          supplierId: 's',
          supplierName: 'S',
          kind: ProgramKind.tierDiscount,
          status: ProgramStatus.ended,
          startedOn: DateTime(2025, 3, 1),
          endedAt: DateTime(2026, 8, 31),
          productIds: const ['a'],
          productCount: 1,
          tiers: const [],
          progressQty: 0,
        ),
      );
      expect(ended.start, '01/03/2025');
      expect(ended.end, 'đến 31/08/2026');
    });

    test('row_action_reached_and_active', () {
      final reached = programRowAction(rebateRow(status: ProgramStatus.reached));
      expect(reached.label, 'Ghi nhận');
      expect(reached.target, ProgramRowActionTarget.rebate);
      expect(reached.variant, VButtonVariant.secondary);

      final active = programRowAction(rebateRow(status: ProgramStatus.active));
      expect(active.label, 'Xem');
      expect(active.target, ProgramRowActionTarget.detail);
      expect(active.variant, VButtonVariant.tertiary);
    });

    test('head_subtitle_ended_and_hero_when', () {
      final ended = detailOf(
        rebateRow(
          status: ProgramStatus.ended,
          endedAt: DateTime(2026, 8, 31),
        ),
      );
      expect(
        programHeadSubtitle(ended),
        'Royal Canin Việt Nam · Chiết khấu đạt mốc · từ 01/10/2026 đến 31/08/2026',
      );
      expect(
        programHeroWhen(ended),
        'Chiết khấu đạt mốc · từ 01/10/2026 · đến 31/08/2026',
      );

      final active = detailOf(rebateRow(status: ProgramStatus.active));
      expect(
        programHeadSubtitle(active),
        'Royal Canin Việt Nam · Chiết khấu đạt mốc · từ 01/10/2026',
      );
      expect(programHeroWhen(active), 'Chiết khấu đạt mốc · từ 01/10/2026');
    });

    test('progress_line_left_over_exact', () {
      expect(
        rebateProgressLine(
          detailOf(rebateRow(progressQty: 140, targetQty: 200, rebatePercent: 2)),
        ),
        'còn 60 gói để đạt mốc 2%',
      );
      expect(
        rebateProgressLine(
          detailOf(
            rebateRow(
              status: ProgramStatus.reached,
              progressQty: 312,
              targetQty: 300,
              rebatePercent: 3,
              uom: 'hộp',
            ),
          ),
        ),
        'vượt mốc 12 hộp · chiết khấu 3%',
      );
      expect(
        rebateProgressLine(
          detailOf(
            rebateRow(
              status: ProgramStatus.reached,
              progressQty: 300,
              targetQty: 300,
              rebatePercent: 3,
              uom: 'hộp',
            ),
          ),
        ),
        'đã đạt mốc · chiết khấu 3%',
      );
    });

    test('percent_done_over_100', () {
      expect(
        rebatePercentDone(
          detailOf(rebateRow(progressQty: 312, targetQty: 300)),
        ),
        104,
      );
      expect(
        rebatePercentDone(
          detailOf(rebateRow(progressQty: 140, targetQty: 200)),
        ),
        70,
      );
    });

    test('hero_line_active_and_reached', () {
      final active = heroLine(detailOf(rebateRow(progressQty: 140, targetQty: 200)));
      expect(active.kind, ProgramHeroLineKind.active);
      expect(active.highlight, '60 gói');
      expect(active.prefix, 'Còn ');
      expect(active.suffix, ' để đạt mốc · giảm 2% tổng tiền mua');

      final reached = heroLine(
        detailOf(rebateRow(status: ProgramStatus.reached, progressQty: 312, targetQty: 300)),
      );
      expect(reached.kind, ProgramHeroLineKind.reached);
      expect(reached.text, 'Đã đạt mốc, chờ ghi nhận chiết khấu');
    });

    test('actions_states', () {
      final tierUnlocked = programActions(
        ProgramDetailState(
          status: ProgramDetailStatus.ready,
          data: detailOf(rebateRow(status: ProgramStatus.active), isLocked: false),
        ),
      );
      expect(tierUnlocked.canEnd, isTrue);
      expect(tierUnlocked.primary, ProgramPrimary.edit);

      final bxgyLocked = programActions(
        ProgramDetailState(
          status: ProgramDetailStatus.ready,
          data: detailOf(rebateRow(status: ProgramStatus.active), isLocked: true),
        ),
      );
      expect(bxgyLocked.canEnd, isTrue);
      expect(bxgyLocked.primary, isNull);

      final reached = programActions(
        ProgramDetailState(
          status: ProgramDetailStatus.ready,
          data: detailOf(rebateRow(status: ProgramStatus.reached), isLocked: true),
        ),
      );
      expect(reached.canEnd, isTrue);
      expect(reached.primary, ProgramPrimary.recordRebate);

      final recorded = programActions(
        ProgramDetailState(
          status: ProgramDetailStatus.ready,
          data: detailOf(rebateRow(status: ProgramStatus.recorded), isLocked: true),
        ),
      );
      expect(recorded.canEnd, isFalse);
      expect(recorded.primary, isNull);
    });

    test('receipt_rows_group_same_created_at', () {
      final t1 = DateTime(2026, 10, 5, 9, 0);
      final t2 = DateTime(2026, 11, 2, 10, 0);
      final t3 = DateTime(2026, 11, 20, 14, 0);
      final grouped = programReceiptRows([
        ProgramReceipt(receiptLineId: 'l1', paidQty: 20, purchaseAmountVnd: 6840000, createdAt: t1),
        ProgramReceipt(receiptLineId: 'l2', paidQty: 40, purchaseAmountVnd: 13680000, createdAt: t1),
        ProgramReceipt(receiptLineId: 'l3', paidQty: 50, purchaseAmountVnd: 17100000, createdAt: t2),
        ProgramReceipt(receiptLineId: 'l4', paidQty: 30, purchaseAmountVnd: 10260000, createdAt: t3),
      ]);
      expect(grouped.length, 3);
      expect(grouped[0].dateText, '05/10/2026');
      expect(grouped[0].paidQty, 60);
      expect(grouped[0].amountVnd, 20520000);
      expect(
        grouped.fold<num>(0, (s, r) => s + r.paidQty),
        140,
      );
      expect(
        grouped.fold<int>(0, (s, r) => s + r.amountVnd),
        47880000,
      );
      expect(receiptRowText(grouped[0], 'gói'), '60 gói · 20.520.000 đ');
    });

    test('info_rows_ended_has_end', () {
      final ended = detailOf(
        rebateRow(status: ProgramStatus.ended, endedAt: DateTime(2026, 8, 31)),
        note: 'Ghi chú test',
      );
      final rows = programInfoRows(ended);
      expect(rows.map((e) => e.$1).toList(), [
        'Nhà cung cấp',
        'Loại',
        'Bắt đầu',
        'Kết thúc',
        'Ưu đãi',
        'Ghi chú',
      ]);
      expect(rows[3].$2, '31/08/2026');
      expect(rows[3].$3, isTrue);
    });

    test('form_reason_and_can_save', () {
      final overlapState = ProgramFormState(
        status: ProgramFormStatus.editing,
        draft: ProgramFormDraft.initial().copyWith(supplierId: 'sup-av'),
        options: const ProgramFormOptions(
          suppliers: [
            SupplierOption(
              partnerId: 'sup-av',
              displayName: 'An Việt',
              activeProgram: (id: 'p1', name: 'CK An Việt'),
            ),
          ],
          products: [],
        ),
      );
      expect(programFormReason(overlapState), 'NCC đang có chương trình khác');
      expect(programFormCanSave(overlapState), isFalse);

      final missingState = ProgramFormState(
        status: ProgramFormStatus.editing,
        draft: ProgramFormDraft.initial(),
      );
      expect(programFormReason(missingState), 'Điền các mục có dấu *');
      expect(programFormCanSave(missingState), isTrue);

      final errorState = ProgramFormState(
        status: ProgramFormStatus.editing,
        draft: ProgramFormDraft.initial(),
        showErrors: true,
        errors: const {'name': 'Nhập tên chương trình'},
      );
      expect(programFormReason(errorState), 'Sửa các mục báo đỏ');
      expect(programFormCanSave(errorState), isTrue);

      final readyState = ProgramFormState(
        status: ProgramFormStatus.editing,
        draft: ProgramFormDraft.initial().copyWith(
          supplierId: 'sup-1',
          name: 'Test',
          productIds: ['prod-1'],
        ),
      );
      expect(programFormReason(readyState), isNull);
      expect(programFormCanSave(readyState), isTrue);
    });

    test('kind_example_and_icon', () {
      expect(programKindExampleWeb(ProgramKind.tierDiscount), 'Mua từ 100 hộp giảm 3%');
      expect(programKindExampleWeb(ProgramKind.buyXGetY), 'Mua 10 tặng 1');
      expect(programKindExampleWeb(ProgramKind.volumeRebate), 'Đủ 500 hộp được 2,5%');
      expect(programKindExampleMobile(ProgramKind.tierDiscount), 'VD: từ 100 hộp giảm 3%');
      expect(programKindExampleMobile(ProgramKind.buyXGetY), 'VD: mua 10 tặng 1');
      expect(
        programKindExampleMobile(ProgramKind.volumeRebate),
        'VD: đạt 300 hộp giảm 3% tổng tiền mua',
      );
      expect(programKindIconWeb(ProgramKind.tierDiscount), VIcons.badgePercent);
      expect(programKindIconWeb(ProgramKind.buyXGetY), VIcons.inventory);
      expect(programKindIconWeb(ProgramKind.volumeRebate), VIcons.coins);
      expect(programKindIconMobile(ProgramKind.tierDiscount), VIcons.tag);
      expect(programKindIconMobile(ProgramKind.buyXGetY), VIcons.inventory);
      expect(programKindIconMobile(ProgramKind.volumeRebate), VIcons.trendingUp);
    });
  });
}
