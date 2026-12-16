import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_form_draft.dart';

import 't7f6_samples.dart';
import 't7f8_samples.dart';

const kT7F9SupVm = '00000000-0000-4000-8000-000000000705';

final kT7F9EndedAt = DateTime(2026, 8, 31, 10, 0);

/// 6 chương trình mẫu đúng thứ tự prototype / SQL D7 (REACHED → ACTIVE → RECORDED → ENDED),
/// dùng lại `t7f8Programs()` và thêm `endedAt` cho `av-tier-old` (31/08/2026).
List<ProgramRow> t7f9Programs() {
  return t7f8Programs().map((r) {
    if (r.id == kT7F8ProgAvTierOld) {
      return ProgramRow(
        id: r.id,
        name: r.name,
        supplierId: r.supplierId,
        supplierName: r.supplierName,
        kind: r.kind,
        status: r.status,
        startedOn: r.startedOn,
        endedAt: kT7F9EndedAt,
        productIds: r.productIds,
        productCount: r.productCount,
        commonUom: r.commonUom,
        tiers: r.tiers,
        buyQty: r.buyQty,
        freeQty: r.freeQty,
        targetQty: r.targetQty,
        rebatePercent: r.rebatePercent,
        progressQty: r.progressQty,
      );
    }
    return r;
  }).toList();
}

ProgramRow t7f9ProgramById(String id) =>
    t7f9Programs().firstWhere((p) => p.id == id);

const kT7F9Suppliers = <SupplierOption>[
  SupplierOption(
    partnerId: kT7F8SupAv,
    displayName: 'Công ty TNHH Thú y An Việt',
    activeProgram: (
      id: kT7F8ProgAvRebate,
      name: 'Chiết khấu đạt mốc · An Việt 2026',
    ),
  ),
  SupplierOption(
    partnerId: kT7F8SupMd,
    displayName: 'Đại lý Thuốc thú y Minh Dũng',
  ),
  SupplierOption(
    partnerId: kT7F8SupPn,
    displayName: 'Công ty CP Dược thú y Phương Nam',
  ),
  SupplierOption(
    partnerId: kT7F8SupRcv,
    displayName: 'Royal Canin Việt Nam',
  ),
  SupplierOption(
    partnerId: kT7F9SupVm,
    displayName: 'Công ty CP Vemedim',
  ),
];

const kT7F9Products = <ProductOption>[
  ProductOption(
    productId: kT7F6ProdNobivac,
    name: 'Nobivac DHPPi',
    code: 'SP-000184',
    baseUnitId: 'u-hop',
    baseUom: 'hộp',
  ),
  ProductOption(
    productId: kT7F6ProdAmox,
    name: 'Amox 500',
    code: 'SP-000066',
    baseUnitId: 'u-hop',
    baseUom: 'hộp',
  ),
  ProductOption(
    productId: kT7F6ProdTylosin,
    name: 'Tylosin 20%',
    code: 'SP-000122',
    baseUnitId: 'u-lo',
    baseUom: 'lọ',
  ),
  ProductOption(
    productId: kT7F6ProdFrontline,
    name: 'Frontline Plus chó 10–20kg',
    code: 'SP-000203',
    baseUnitId: 'u-tuyp',
    baseUom: 'tuýp',
  ),
  ProductOption(
    productId: kT7F6ProdRoyalCanin,
    name: 'Royal Canin Mini Adult 2kg',
    code: 'SP-000031',
    baseUnitId: 'u-goi',
    baseUom: 'gói',
  ),
  ProductOption(
    productId: kT7F6ProdWhiskas,
    name: 'Pate Whiskas cá ngừ 85g',
    code: 'SP-000045',
    baseUnitId: 'u-lon',
    baseUom: 'lon',
  ),
];

const kT7F9Options = ProgramFormOptions(
  suppliers: kT7F9Suppliers,
  products: kT7F9Products,
);

ProgramProduct _pp(String productId) {
  final o = kT7F9Products.firstWhere((p) => p.productId == productId);
  return ProgramProduct(
    productId: o.productId,
    name: o.name,
    code: o.code,
    baseUom: o.baseUom,
  );
}

ProgramDetail t7f9Detail(
  String id, {
  bool noReceipts = false,
}) {
  final row = t7f9ProgramById(id);
  return switch (id) {
    kT7F8ProgAvRebate => ProgramDetail(
        row: row,
        revision: 2,
        isLocked: true,
        reachedAt: DateTime(2026, 12, 1, 9, 0),
        products: [_pp(kT7F6ProdNobivac), _pp(kT7F6ProdAmox)],
        receipts: noReceipts
            ? const []
            : [
                ProgramReceipt(
                  receiptLineId: 'av-r1',
                  paidQty: 150,
                  purchaseAmountVnd: 150 * 182000,
                  createdAt: DateTime(2026, 9, 15, 10, 0),
                ),
                ProgramReceipt(
                  receiptLineId: 'av-r2',
                  paidQty: 62,
                  purchaseAmountVnd: 62 * 95000,
                  createdAt: DateTime(2026, 10, 12, 10, 0),
                ),
                ProgramReceipt(
                  receiptLineId: 'av-r3',
                  paidQty: 65,
                  purchaseAmountVnd: 65 * 184000,
                  createdAt: DateTime(2026, 10, 20, 10, 0),
                ),
                ProgramReceipt(
                  receiptLineId: 'av-r4',
                  paidQty: 35,
                  purchaseAmountVnd: 35 * 180000,
                  createdAt: DateTime(2026, 12, 1, 10, 0),
                ),
              ],
        baseAmountVnd: noReceipts
            ? 0
            : 150 * 182000 + 62 * 95000 + 65 * 184000 + 35 * 180000,
        viewerIsOwner: true,
      ),
    kT7F8ProgMdTier => ProgramDetail(
        row: row,
        note: 'Áp cho đơn đặt qua Zalo của đại lý.',
        revision: 1,
        isLocked: false,
        products: [_pp(kT7F6ProdAmox)],
        receipts: const [],
        baseAmountVnd: 0,
        viewerIsOwner: true,
      ),
    kT7F8ProgPnBxgy => ProgramDetail(
        row: row,
        revision: 1,
        isLocked: true,
        products: [_pp(kT7F6ProdFrontline)],
        receipts: const [],
        baseAmountVnd: 0,
        viewerIsOwner: true,
      ),
    kT7F8ProgRcvRebate => ProgramDetail(
        row: row,
        revision: 1,
        isLocked: true,
        products: [_pp(kT7F6ProdRoyalCanin)],
        receipts: noReceipts
            ? const []
            : [
                ProgramReceipt(
                  receiptLineId: 'rc-r1',
                  paidQty: 60,
                  purchaseAmountVnd: 60 * 342000,
                  createdAt: DateTime(2026, 10, 5, 10, 0),
                ),
                ProgramReceipt(
                  receiptLineId: 'rc-r2',
                  paidQty: 50,
                  purchaseAmountVnd: 50 * 342000,
                  createdAt: DateTime(2026, 11, 2, 10, 0),
                ),
                ProgramReceipt(
                  receiptLineId: 'rc-r3',
                  paidQty: 30,
                  purchaseAmountVnd: 30 * 342000,
                  createdAt: DateTime(2026, 11, 20, 10, 0),
                ),
              ],
        baseAmountVnd: noReceipts ? 0 : 140 * 342000,
        viewerIsOwner: true,
      ),
    kT7F8ProgPnRebateQ3 => ProgramDetail(
        row: row,
        revision: 3,
        isLocked: true,
        reachedAt: DateTime(2026, 8, 22, 10, 0),
        products: [_pp(kT7F6ProdAmox)],
        receipts: noReceipts
            ? const []
            : [
                ProgramReceipt(
                  receiptLineId: 'pn-r1',
                  paidQty: 30,
                  purchaseAmountVnd: 30 * 95000,
                  createdAt: DateTime(2026, 7, 10, 10, 0),
                ),
                ProgramReceipt(
                  receiptLineId: 'pn-r2',
                  paidQty: 32,
                  purchaseAmountVnd: 32 * 95000,
                  createdAt: DateTime(2026, 8, 22, 10, 0),
                ),
              ],
        baseAmountVnd: noReceipts ? 0 : 62 * 95000,
        viewerIsOwner: true,
        rebate: RecordedRebate(
          rebateId: 'reb-pn-q3',
          documentNo: 'CK-PN-2609',
          documentDate: DateTime(2026, 9, 30),
          baseAmountVnd: 62 * 95000,
          proposedAmountVnd: 176700,
          rebateAmountVnd: 176700,
          inventoryPartVnd: 56700,
          cogsPartVnd: 120000,
          recordedAt: DateTime(2026, 11, 18, 14, 5),
          recordedByName: 'Chủ cửa hàng',
          allocations: const [],
        ),
      ),
    kT7F8ProgAvTierOld => ProgramDetail(
        row: row,
        revision: 2,
        isLocked: true,
        endedAt: kT7F9EndedAt,
        products: [_pp(kT7F6ProdNobivac)],
        receipts: const [],
        baseAmountVnd: 0,
        viewerIsOwner: true,
      ),
    _ => throw ArgumentError('Unknown program id: $id'),
  };
}

/// Số dự kiến Royal Canin (supplier.js:262-266).
ProjectedCost t7f9ProjectedRoyalCanin({
  required num extraQty,
  int unitPrice = 342000,
}) {
  const physical = 18;
  const avgNow = 340000;
  const progress = 140;
  const target = 200;
  const pct = 2;
  final base = 140 * 342000 + extraQty * unitPrice;
  final reach = progress + extraQty >= target;
  final est = (base * pct / 100).round();
  final avgProj =
      ((physical * avgNow + extraQty * unitPrice - (reach ? est : 0)) /
              (physical + extraQty))
          .round();
  return ProjectedCost(
    productId: kT7F6ProdRoyalCanin,
    uom: 'gói',
    progressQty: progress,
    targetQty: target,
    missingQty: target - progress,
    reachesTarget: reach,
    rebateEstimate: est,
    avgNow: avgNow,
    avgProjected: avgProj,
    defaultUnitPrice: unitPrice,
    financialMasked: false,
  );
}

ProgramFormDraft t7f9FormDraft(String state) {
  final start = DateTime(2026, 12, 1);
  final base = ProgramFormDraft.initial().copyWith(startedOn: start);
  return switch (state) {
    'new' => base.copyWith(
        kind: ProgramKind.tierDiscount,
        tiers: const [(minQty: '', percent: '')],
      ),
    'from-compare' => base.copyWith(
        supplierId: kT7F9SupVm,
        kind: ProgramKind.tierDiscount,
        name: '',
        productIds: const [kT7F6ProdNobivac],
        tiers: const [(minQty: '', percent: '')],
      ),
    'tier' => base.copyWith(
        supplierId: kT7F8SupMd,
        kind: ProgramKind.tierDiscount,
        name: 'Giảm theo bậc Amox · Minh Dũng',
        productIds: const [kT7F6ProdAmox],
        tiers: const [
          (minQty: '100', percent: '3'),
          (minQty: '300', percent: '5'),
        ],
      ),
    'bxgy' => base.copyWith(
        supplierId: kT7F9SupVm,
        kind: ProgramKind.buyXGetY,
        name: 'Mua 12 tặng 1 Nobivac',
        productIds: const [kT7F6ProdNobivac],
        buyQty: '12',
        freeQty: '1',
      ),
    'rebate' => base.copyWith(
        supplierId: kT7F9SupVm,
        kind: ProgramKind.volumeRebate,
        name: 'Tích luỹ Vemedim 2027',
        productIds: const [kT7F6ProdNobivac, kT7F6ProdAmox],
        targetQty: '500',
        rebatePercent: '2,5',
      ),
    'errors' => base.copyWith(
        kind: ProgramKind.tierDiscount,
        tiers: const [
          (minQty: '300', percent: '5'),
          (minQty: '100', percent: '3'),
        ],
      ),
    'overlap' => base.copyWith(
        supplierId: kT7F8SupAv,
        kind: ProgramKind.tierDiscount,
        tiers: const [(minQty: '', percent: '')],
      ),
    'mixed-uom' => base.copyWith(
        supplierId: kT7F9SupVm,
        kind: ProgramKind.volumeRebate,
        name: 'Tích luỹ Vemedim 2027',
        productIds: const [kT7F6ProdNobivac, kT7F6ProdFrontline],
        targetQty: '500',
        rebatePercent: '2,5',
      ),
    _ => ProgramFormDraft.fromDetail(t7f9Detail(kT7F8ProgMdTier)),
  };
}
