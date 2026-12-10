// Dữ liệu mẫu Theme 7 (Kho). Sản phẩm lấy từ prototype cũ (html-legacy/app/bj01.js, đã xoá 2026-12-03 — xem lịch sử git), chuyển sang trường của Flutter
// (apps/erp/lib/features/inventory/data/stock/stock_models.dart: StockOverviewItem / StockDetail / StockLot / StockCost).
// Mốc "hôm nay" = 01/12/2026 09:41. Hàm định dạng chép từ logic/inventory_format.dart, stock_list_page.dart, stock_provenance_sheet.dart.

export const NOW = { hh: '09', mm: '41', dd: '01', mo: '12', yyyy: '2026' };
export const WAREHOUSE = 'Kho chính';

/** formatQuantity: số nguyên → không thập phân; còn lại tối đa 3 chữ số, bỏ 0 cuối, dấu phẩy. */
export function formatQuantity(q) {
  if (q === Math.round(q)) return String(Math.round(q));
  return q.toFixed(3).replace(/0+$/, '').replace('.', ',');
}
/** formatStockQuantity: "41 hộp", "1,5 chai". */
export const qty = (q, uom) => `${formatQuantity(q)} ${uom}`;
/** formatStockContextAsOf: "09:41, 01/12/2026". */
export const asOfComma = () => `${NOW.hh}:${NOW.mm}, ${NOW.dd}/${NOW.mo}/${NOW.yyyy}`;
/** formatStockAsOfDot: "09:41 · 01/12/2026". */
export const asOfDot = () => `${NOW.hh}:${NOW.mm} · ${NOW.dd}/${NOW.mo}/${NOW.yyyy}`;
/** Dòng ngữ cảnh đầu danh sách / chi tiết. */
export const contextLine = () => `${WAREHOUSE} · Dữ liệu đến ${asOfComma()}`;

/** MoneyFormatter.formatMinor: "185.000đ". */
export const money = (n) => `${Math.round(n).toLocaleString('de-DE')}đ`;

// ---------------------------------------------------------------- chỉ báo tồn (logic/stock/stock_indicator_rules.dart)
export const IND = {
  out: { label: 'Hết hàng', tone: 'danger' },
  expired: { label: 'Có lô hết hạn', tone: 'danger' },
  low: { label: 'Tồn thấp', tone: 'warning' },
  nearExpiry: { label: 'Có lô cận hạn', tone: 'warning' },
  notConfigured: { label: 'Chưa có ngưỡng tồn', tone: null },
};
const PRIORITY = ['out', 'expired', 'low', 'nearExpiry', 'notConfigured'];

/** stockIndicators */
export function stockIndicators({ available, threshold, hasExpired, hasNearExpiry }) {
  const res = [];
  if (available === 0) res.push('out');
  if (hasExpired) res.push('expired');
  if (threshold != null && available > 0 && available <= threshold) res.push('low');
  if (hasNearExpiry) res.push('nearExpiry');
  if (threshold == null) res.push('notConfigured');
  return res;
}
/** primaryIndicator (filter: khoá chip, null = Tất cả) */
export function primaryIndicator(all, filter = null) {
  if (filter) {
    if (all.includes(filter)) return filter;
    if (all.includes('notConfigured')) return 'notConfigured';
    return null;
  }
  return PRIORITY.find((k) => all.includes(k)) || null;
}
/** urgencyRank */
export function urgencyRank(all) {
  const u = ['out', 'expired', 'low', 'nearExpiry'];
  const i = u.findIndex((k) => all.includes(k));
  if (i >= 0) return i;
  return all.includes('notConfigured') ? 5 : 4;
}

// ---------------------------------------------------------------- sản phẩm (StockOverviewItem + chi tiết)
// lot: { code, expiry (LotDate.format), physical, expired, near, days }
export const PRODUCTS = [
  { id: 'nob', name: 'Nobivac DHPPi', code: 'SP-000184', barcode: '8938500001012', uom: 'hộp', physical: 120, available: 120, threshold: 30, target: 80, lotTracked: true,
    lots: [{ code: 'DH2509', expiry: '30/12/2026', physical: 50, near: true, days: 29 }, { code: 'DH2507', expiry: '30/11/2027', physical: 70 }],
    cost: { method: 'MOVING', official: null, moving: 185000, ledger: 22200000, provisional: true },
    movement: { label: 'Nhận hàng', date: '01/12/2026', delta: 35, kind: 'RECEIPT' } }, // Rà luồng 2026-12-07 (người dùng chốt): PN-261201-01 sáng 01/12 (trước 09:41) đã tính vào tồn
  { id: 'amx', name: 'Amox 500', code: 'SP-000066', barcode: '8938500004068', uom: 'hộp', physical: 41, available: 41, threshold: 50, target: 80, lotTracked: false, lots: [],
    cost: { method: 'MOVING', official: 96000, moving: 95500, ledger: 3915500, provisional: false },
    movement: { label: 'Xuất bán', date: '30/11/2026', delta: -3, kind: 'SALE' } },
  { id: 'enro', name: 'Enrofloxacin 10%', code: 'SP-000091', barcode: '8938500005096', uom: 'chai', physical: 0, available: 0, threshold: 10, target: 30, lotTracked: false, lots: [],
    cost: { method: 'MOVING', official: 62000, moving: 61000, ledger: 0, provisional: false },
    movement: { label: 'Xuất bán', date: '29/11/2026', delta: -6, kind: 'SALE' } },
  { id: 'tylo', name: 'Tylosin 20%', code: 'SP-000122', barcode: '8938500006123', uom: 'lọ', physical: 14, available: 3, threshold: 8, target: 24, lotTracked: true,
    lots: [{ code: 'TY2408', expiry: '31/10/2026', physical: 11, expired: true }, { code: 'TY2511', expiry: '11/2027', physical: 3 }],
    expiredQty: 11,
    cost: { method: 'MOVING', official: 74000, moving: 73500, ledger: 1029000, provisional: false },
    movement: { label: 'Nhận hàng', date: '01/12/2026', delta: 3, kind: 'RECEIPT' } }, // PN-261201-01: lô TY2511
  { id: 'oxy', name: 'Oxytetracycline LA', code: 'SP-000147', barcode: '8938500007144', uom: 'chai', physical: 11, available: 11, threshold: null, target: null, lotTracked: false, lots: [],
    cost: { method: 'MOVING', official: 48000, moving: 48000, ledger: 528000, provisional: false },
    movement: { label: 'Nhận hàng', date: '24/11/2026', delta: 31, kind: 'RECEIPT' } },
  { id: 'fro', name: 'Frontline Plus chó 10–20kg', code: 'SP-000203', barcode: '3661103042853', uom: 'tuýp', physical: 36, available: 36, threshold: 12, target: 40, lotTracked: true,
    lots: [{ code: 'FP2606', expiry: '06/2028', physical: 36 }],
    cost: { method: 'MOVING', official: 128000, moving: 129500, ledger: 4662000, provisional: false },
    movement: { label: 'Nhận hàng', date: '20/11/2026', delta: 24, kind: 'RECEIPT' } },
  { id: 'rc', name: 'Royal Canin Mini Adult 2kg', code: 'SP-000031', barcode: '3182550402170', uom: 'gói', physical: 18, available: 18, threshold: 6, target: 20, lotTracked: false, lots: [],
    cost: { method: 'MOVING', official: 342000, moving: 340000, ledger: 6120000, provisional: false },
    movement: { label: 'Xuất bán', date: '01/12/2026', delta: -2, kind: 'SALE' } },
  { id: 'wk', name: 'Pate Whiskas cá ngừ 85g', code: 'SP-000045', barcode: '8850125071712', uom: 'lon', physical: 96, available: 96, threshold: 24, target: 72, lotTracked: true,
    lots: [{ code: 'WK2603', expiry: '03/2027', physical: 96 }],
    cost: { method: 'MOVING', official: 14500, moving: 14600, ledger: 1401600, provisional: false },
    movement: { label: 'Nhận hàng', date: '15/11/2026', delta: 96, kind: 'RECEIPT' } },
];

/** Cờ lô theo sản phẩm. */
export const hasExpired = (p) => (p.expiredQty || 0) > 0 || p.lots.some((l) => l.expired);
export const hasNear = (p) => p.lots.some((l) => l.near);
export const indicatorsOf = (p) => stockIndicators({ available: p.available, threshold: p.threshold, hasExpired: hasExpired(p), hasNearExpiry: hasNear(p) });
export const byId = (id) => PRODUCTS.find((p) => p.id === id);

/** StockFilter (logic/stock/stock_list_rules.dart): [khoá, nhãn, chỉ báo]. */
export const STOCK_FILTERS = [['all', 'Tất cả', null], ['out', 'Hết hàng', 'out'], ['low', 'Tồn thấp', 'low'], ['nearExpiry', 'Cận hạn', 'nearExpiry'], ['expired', 'Hết hạn', 'expired']];
export const filterCount = (list, ind) => (ind ? list.filter((p) => indicatorsOf(p).includes(ind)).length : list.length);
/** visibleProducts: lọc chip + từ khoá; "Tất cả" sắp ổn định theo urgencyRank. */
export function visibleProducts(list, ind, query = '') {
  const q = query.trim().toLowerCase();
  const f = list.filter((p) => (!ind || indicatorsOf(p).includes(ind)) && (!q || `${p.name} ${p.code} ${p.barcode}`.toLowerCase().includes(q)));
  if (ind) return f;
  return f.map((p, i) => ({ p, i, r: urgencyRank(indicatorsOf(p)) })).sort((a, b) => a.r - b.r || a.i - b.i).map((x) => x.p);
}

// ---------------------------------------------------------------- Hub (data/hub/warehouse_hub_summary.dart)
/** Số "Cần chú ý" của tồn: đếm theo sản phẩm (out / low / expired / near). */
export function hubProblems(list = PRODUCTS) {
  const c = (k) => list.filter((p) => indicatorsOf(p).includes(k)).length;
  const products = list.filter((p) => ['out', 'low', 'expired', 'nearExpiry'].some((k) => indicatorsOf(p).includes(k))).length;
  const parts = [[c('out'), 'hết hàng'], [c('low'), 'tồn thấp'], [c('expired'), 'có lô hết hạn'], [c('nearExpiry'), 'có lô cận hạn']].filter(([n]) => n > 0).map(([n, t]) => `${n} ${t}`);
  return products ? { count: products, text: parts.join(' · ') } : null;
}
export const HUB = { activated: true, openStocktakes: 2, programsReached: 1, costPeriodToClose: '11/2026', costRunsPending: 1 };

// ---------------------------------------------------------------- Chính sách tồn & cận hạn (CAP-01)
export const POLICY = { revision: 7, defaultDays: '30', overrides: [{ id: 'nob', days: '60' }] };
