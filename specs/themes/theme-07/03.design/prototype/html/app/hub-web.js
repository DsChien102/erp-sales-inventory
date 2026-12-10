// Trang Kho web (≥ 1024), chốt qua Impeccable Live 2026-12-01, gộp theo người dùng 2026-12-02: MỘT trang Kho có tab.
// Đầu trang "Kho" 28 + mô tả + nút "+ Nhận hàng" (không app bar) + thanh tab:
//   Tồn kho | Nhận hàng | Kiểm kê | Giá trị kho | Báo cáo | Chính sách tồn (bỏ tab Tổng quan 2026-12-02: mở Kho = tab Tồn kho;
//   số việc chờ gắn lên tab; việc chờ hiện thành dải nhắc có nút ở đầu tab tương ứng).
// Khu chỉ có 1 chức năng → tab mang tên chức năng và hiện thẳng nội dung (bỏ một lần bấm; người dùng chốt 2026-12-02):
//   Tồn kho = bảng SCR-001 (stock-web.js), Nhận hàng / Kiểm kê (đợt 2 / 3), Chính sách tồn (SCR-062/063).
// Khu nhiều chức năng (Giá trị kho 2, Báo cáo 3) → bảng Chức năng · Mô tả · Tình trạng. Nhân viên: Báo cáo còn 1 mục → mở thẳng.
// Bố cục khung (chốt Impeccable Live 2026-12-02 lần 3, PA1 "Phân cấp rõ"): đầu trang MỘT hàng ("Kho" 22 + mô tả cùng dòng); KHÔNG có nút
// (bỏ "+ Nhận hàng" 2026-12-02 — trùng tab Nhận hàng; nút "+ Lập phiếu nhận" nằm trong tab, receipt-web.js);
// tab Kho gạch chân là cấp duy nhất kiểu gạch chân (15 w600, số việc chờ vàng); lọc trong thẻ là nhóm nút viên (t7k-seg) cùng hàng ô tìm.
// iPhone giữ hub.js (Hub + trang khu vực riêng).
import { button, esc, icon } from './ds.js';
import { HUB, PRODUCTS, hubProblems } from './data.js';
import { AREAS, ENTRIES } from './hub.js';
import { webStockListPage } from './stock-web.js';
import { webReceiptListPage } from './receipt-web.js';
import { webStocktakeListPage } from './stocktake-web.js';
import { webValuationPage } from './valuation-web.js';
import { webReportPage } from './report-web.js';
import { webPolicyPage } from './policy-web.js';


/** Việc chờ xử lý (ngoài tồn kho); staff → bỏ việc của chủ. */
function tasks(isOwner) {
  const t = [];
  if (HUB.openStocktakes) t.push({ area: 'control', ic: 'listCheck', title: 'Kiểm kê đang dở', sub: `${HUB.openStocktakes} phiên chưa ghi nhận`, act: 'Tiếp tục', n: HUB.openStocktakes });
  if (isOwner && HUB.programsReached) t.push({ area: 'valuation', ic: 'coins', title: 'Chương trình đạt mốc', sub: `${HUB.programsReached} chương trình chờ ghi nhận chiết khấu`, act: 'Ghi nhận', n: HUB.programsReached });
  if (isOwner && HUB.costPeriodToClose) t.push({ area: 'valuation', ic: 'calendar', title: `Kỳ ${HUB.costPeriodToClose} chưa chốt giá vốn`, sub: 'Tháng đã kết thúc, cần chốt giá vốn', act: 'Chốt kỳ' });
  if (isOwner && HUB.costRunsPending) t.push({ area: 'valuation', ic: 'coins', title: 'Lần tính giá vốn chờ công bố', sub: `${HUB.costRunsPending} lần tính đã tính, chờ công bố`, act: 'Xem', n: HUB.costRunsPending });
  return t;
}
const areasFor = (isOwner) => AREAS.filter((a) => isOwner || !a.ownerOnly).map((a) => ({ ...a, entries: ENTRIES[a.id].filter((e) => isOwner || !e.ownerOnly) }));

const head = (sub) => `<header class="t7k-head"><div class="t7k-title"><h1>Kho</h1><p>${esc(sub)}</p></div></header>`;
const sub = (state) => (state === 'not-activated' ? 'Kho chính · Chưa có biến động' : `Kho chính · ${PRODUCTS.length} sản phẩm · Dữ liệu đến 09:41, 01/12/2026`);

/** Tab của trang Kho web: id khu → nhãn tab (khu 1 chức năng mang tên chức năng). */
const TAB_LABEL = { inventory: 'Tồn kho', movement: 'Nhận hàng', control: 'Kiểm kê', valuation: 'Giá trị kho', history: 'Báo cáo', setup: 'Chính sách tồn' };
/** Số việc chờ trên tab (thay tab Tổng quan, bỏ 2026-12-02): Tồn kho = sản phẩm cần chú ý, Kiểm kê = phiên dở, Giá trị kho = việc giá vốn / NCC. */
function tabCount(id, isOwner, over = {}) {
  if (over[id] != null) return over[id]; // số theo ca đang vẽ (rà luồng 2026-12-06: tab Giá trị kho = số việc trên dải "Cần bạn xử lý")
  if (id === 'inventory') return hubProblems()?.count || 0;
  if (id === 'control') return HUB.openStocktakes;
  // Web tab Giá trị kho (chốt Live 2026-12-02 lần 2): số = việc ở dải "Cần bạn xử lý"; "Kỳ chưa chốt" gộp vào việc công bố khi lần tính kỳ đó đã sẵn sàng.
  if (id === 'valuation') return tasks(isOwner).filter((t) => t.area === 'valuation' && t.act !== 'Chốt kỳ').length;
  return 0;
}
function tabs(activeId, isOwner, counts, over = {}) {
  const items = areasFor(isOwner).map((a) => ({ ...a, title: TAB_LABEL[a.id], icon: a.entries.length === 1 ? a.entries[0].icon : a.icon }));
  return `<nav class="t7k-tabs" aria-label="Kho">${items.map((x) => {
    const n = counts ? tabCount(x.id, isOwner, over) : 0;
    return `<a class="t7k-tab${x.id === activeId ? ' is-on' : ''}"${x.id === activeId ? ' aria-current="page"' : ''}>${icon(x.icon)}<span>${esc(x.title)}</span>${n ? `<em>${n}</em>` : ''}</a>`;
  }).join('')}</nav>`;
}
/** Khung chung trang Kho web: đầu trang + nút + thanh tab, rồi nội dung tab. Dùng lại ở stock-web.js (tab Tồn kho). */
export const kho = (state, activeId, isOwner, body, over = {}) => `<div class="t7hw-page"><div class="t7k">${head(sub(state))}${tabs(activeId, isOwner, state === 'loaded', over)}<div class="t7k-body">${body}</div></div></div>`;
/** Nhóm nút viên lọc cấp 2 trong thẻ (chốt PA1): items = [[nhãn, số | null, đang chọn]]. Dùng ở Tồn kho, Chính sách tồn. */
export const seg = (items) => `<div class="t7k-seg" role="tablist">${items.map(([l, n, on]) => `<a class="t7k-pill${on ? ' is-on' : ''}" role="tab" aria-selected="${!!on}">${esc(l)}${n != null ? `<em>${n}</em>` : ''}</a>`).join('')}</div>`;

/** Dải nhắc việc chờ ở đầu tab, có nút làm ngay. */
const reminders = (list) => (list.length ? `<div class="t7hw-rems">${list.map((t) => `<div class="t7hw-rem"><span class="t7hw-ic">${icon(t.ic)}</span><span class="t7hw-rem__t"><b>${esc(t.title)}</b><small>${esc(t.sub)}</small></span>${button(t.act, { variant: 'secondary', size: 'small' })}</div>`).join('')}</div>` : '');

/** SCR-090 web: mở Kho = tab Tồn kho (bỏ tab Tổng quan 2026-12-02). state: loaded | not-activated | staff | loading | error */
export function webHubPage(state) {
  const map = { loaded: 'loaded', staff: 'loaded', 'not-activated': 'empty', loading: 'loading', error: 'error' };
  return webStockListPage(map[state], { staff: state === 'staff' });
}

/** Một dòng tình trạng ngắn cho từng lối vào (lấy từ số liệu Hub). */
const ENTRY_META = {
  'Tồn kho & khả dụng': () => `${PRODUCTS.length} sản phẩm · ${hubProblems().count} cần chú ý`,
  'Kiểm kê kho': () => `${HUB.openStocktakes} phiên đang dở`,
  'Chương trình nhà cung cấp': () => `${HUB.programsReached} chương trình đạt mốc`,
  'Giá vốn': () => `Kỳ ${HUB.costPeriodToClose} chưa chốt · ${HUB.costRunsPending} lần tính chờ công bố`,
};


/** SCR-091…096 = tab khu: mọi tab hiện thẳng nội dung (2026-12-02 — không còn bảng chọn chức năng / ô giữ chỗ). */
export function webAreaPage(areaId, { staff = false } = {}) {
  const a = AREAS.find((x) => x.id === areaId);
  const entries = ENTRIES[areaId].filter((e) => !staff || !e.ownerOnly);
  const state = staff ? 'staff' : 'loaded';
  if (areaId === 'inventory') return webStockListPage('loaded', { staff });
  if (areaId === 'movement') return webReceiptListPage('loaded', { staff });
  if (areaId === 'control') return webStocktakeListPage('loaded', { staff });
  if (areaId === 'valuation') return webValuationPage();
  if (areaId === 'history') return webReportPage('this-month', { staff });
  if (areaId === 'setup') return webPolicyPage(staff ? 'staff' : 'thresholds').page;
  const rows = entries.map((e) => `<a class="t7hwa3-row"><b>${esc(e.title)}</b><span>${esc(e.subtitle)}</span><em>${ENTRY_META[e.title] ? esc(ENTRY_META[e.title]()) : '—'}</em>${icon('chevronRight')}</a>`).join('');
  return kho(state, a.id, !staff, `${reminders(tasks(!staff).filter((t) => t.area === a.id))}<section class="t7hw-card"><header class="t7hw-card__h"><h2>${esc(TAB_LABEL[a.id])}</h2><span class="t7hwa3-sub">${esc(a.subtitle)}</span></header>
    <div class="t7hwa3-thead"><span>Chức năng</span><span>Mô tả</span><span>Tình trạng</span><span></span></div>${rows}</section>`);
}
