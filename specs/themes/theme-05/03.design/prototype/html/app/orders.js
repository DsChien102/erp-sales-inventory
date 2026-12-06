// SG-08 Đơn hàng (/orders, tab "Đơn hàng" — TRONG StoreShell) + sheet bộ lọc.
// Nguồn Dart (apps/erp/lib/features/sales/presentation/):
//   pages/sales_order_list_page.dart, widgets/{sales_order_list_body, sales_order_list_card, sales_order_list_search_bar, sales_order_saved_search_chips,
//   sales_order_list_empty_state, sales_order_list_no_result_state, sales_order_list_error_state, sales_order_list_blocked_state,
//   sales_order_filter_bottom_sheet}.dart, models/sales_order/{sales_order_list_item_vm, sales_order_saved_search_preset}.dart,
//   support/sales_order_list_mapper.dart, logic/{sales_order_list_cubit, sales_order_list_state}.dart (câu lỗi, đếm bộ lọc).
// Key Dart dùng "sg07" / "e03_u01" cho màn này (đánh số cũ); TH-05 / CHECKLIST gọi là SG-08.
import { DESKTOP, SIDE_WIDTH } from '../shared/shell.js';
import {
  button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, fab, gap, icon, searchBar, skeleton,
} from './ds.js';
import { ORDERS, money, orderMetaLine, orderTimeLabel } from './data.js';

/** Bề ngang vùng nội dung của khung: web ≥ 1024 trừ thanh bên 240. */
export const contentWidth = (width) => (width >= DESKTOP ? width - SIDE_WIDTH : width);

/** SalesOrderSavedSearchPreset.label — chip không kèm số đếm. */
export const PRESETS = ['Tất cả', 'Còn phải thu', 'Chưa phát hành HĐĐT'];

/** SalesOrderListState.activeFilterCount: preset ≠ Tất cả cũng tính 1 (dù sheet lọc không có mục preset). */
export function activeFilterCount({ preset = 0, time = 0, lifecycle = 0, settlement = 0, postSale = 0, eInvoice = 0 } = {}) {
  return [preset, time, lifecycle, settlement, postSale, eInvoice].filter((x) => x !== 0).length;
}

/** SalesOrderListNoResultState: có từ khoá → “…” + xuống dòng; nút luôn "Xóa tìm kiếm" (kể cả khi chỉ đang lọc). */
export function noResultDescription(query) {
  const q = (query || '').trim();
  return q ? `Không có đơn phù hợp với “${q}”\ntrong phạm vi hiện tại.` : 'Không có đơn phù hợp trong phạm vi hiện tại.';
}

/** Mapper: không có khách → "Khách Lẻ" (L hoa). */
export const listCustomerLabel = (o) => o.customer || 'Khách Lẻ';

const LIST = {
  loaded: { total: 128 },
  outstanding: { total: 7, preset: 1, items: ['o2', 'o3'] },
  filtered: { total: 4, filters: { time: 1, lifecycle: 1 }, items: ['o1', 'o2', 'o4', 'o7'] },
  search: { total: 2, query: 'mai', items: ['o2', 'o7'] },
  loading: { total: 0 },
  empty: { total: 0, items: [] },
  'no-result': { total: 0, query: 'xyz', items: [] },
  'no-result-filter': { total: 0, filters: { lifecycle: 2, time: 1 }, items: [] },
  error: { total: 0 },
  'load-more': { total: 128, more: 'loading' },
  'load-more-error': { total: 128, more: 'error' },
};
export const listState = (state) => {
  const s = LIST[state] || LIST.loaded;
  const items = s.items ? ORDERS.filter((o) => s.items.includes(o.id)) : ORDERS;
  return { preset: 0, filters: {}, query: '', ...s, items };
};

/** Nhãn thanh toán trên hàng (MỚI 2026-12-04 — đặc tả cũ không cho biết đơn nào còn nợ): hủy → đỏ "Đã hủy"; chưa thu / thu một phần → vàng; đã thu đủ → không nhãn. */
export function orderTag(o) {
  if (o.status === 'cancelled') return ['Đã hủy', 'danger'];
  if (o.settlement === 'unpaid') return ['Chưa thu', 'warning'];
  if (o.settlement === 'partiallyPaid') return ['Còn phải thu', 'warning'];
  return null;
}

/**
 * Hàng đơn iPhone (chốt Impeccable Live 2026-12-04, "hai dòng gọn"): hàng phẳng nền trắng, đệm 12 / 16, vạch mảnh thụt 16.
 * Dòng 1: tên khách 16 w600 (1 dòng, "Khách lẻ") | tổng 16 w700 (đơn hủy: xám, gạch ngang). Dòng 2: "DH-… · HH:mm" 13 xám | nhãn thanh toán. Bỏ badge "Hoàn tất" và tên cửa hàng.
 */
function orderRow(o) {
  const t = orderTag(o);
  const name = o.customer || 'Khách lẻ';
  return `<li class="t5ol-row${o.status === 'cancelled' ? ' is-cancel' : ''}" role="button" aria-label="${esc(o.number)}"><div class="t5ol-l1"><b>${esc(name)}</b><em>${esc(money(o.total))}</em></div>
    <div class="t5ol-l2"><span>${esc(o.number)} · ${esc(orderTimeLabel(o))}</span>${t ? `<span class="t5ol-tag is-${t[1]}">${t[0]}</span>` : ''}</div></li>`;
}

const rowSkeleton = () => `<li class="t5ol-row t5ol-skel"><div class="t5ol-l1">${skeleton(20, { radius: 4, w: '160px' })}${skeleton(20, { radius: 4, w: '80px' })}</div><div class="t5ol-l2">${skeleton(16, { radius: 4, w: '120px' })}</div></li>`;

function listBody(state, st) {
  if (state === 'loading') return `<ul class="t5ol-list">${Array.from({ length: 8 }, rowSkeleton).join('')}</ul>`;
  if (state === 'error') {
    return emptyState({ header: [emptyMedia('circleX'), emptyTitle('Không thể tải danh sách'), emptyDesc('Kiểm tra kết nối rồi thử lại.')], tone: 'danger', content: `${gap(8)}${button('Thử lại', { variant: 'tertiary', cls: 't5-btn--fg-danger' })}` });
  }
  if (state === 'empty') return emptyState({ header: [emptyMedia('receiptText'), emptyTitle('Chưa có đơn hàng'), emptyDesc('Đơn hàng hoàn tất sẽ xuất hiện tại đây. Bấm + để tạo đơn.')] });
  if (state.startsWith('no-result')) {
    const byQuery = !!(st.query || '').trim();
    return emptyState({ header: [emptyMedia('search'), emptyTitle('Không tìm thấy đơn hàng'), emptyDesc(noResultDescription(st.query).replace('\n', ' '))], content: `${gap(8)}${button(byQuery ? 'Xóa tìm kiếm' : 'Xóa bộ lọc', { variant: 'tertiary' })}` });
  }
  let footer = '';
  if (st.more === 'loading') footer = '<li class="t5ol-more"><span class="t5-spin t5-spin--18"></span></li>';
  if (st.more === 'error') footer = `<li class="t5ol-more is-error"><span>Không thể tải thêm đơn hàng.</span>${button('Thử lại', { variant: 'tertiary', size: 'small' })}</li>`;
  return `<ul class="t5ol-list"${st.more ? ' data-scroll-end' : ''}>${st.items.map(orderRow).join('')}${footer}</ul>`;
}

/** Nút lọc 40 xám không viền (icon tune 18); đang lọc → nền xanh nhạt, icon xanh + badge số. */
function filterButton(count) {
  const on = count > 0;
  return `<button type="button" class="t5ol-filter${on ? ' is-on' : ''}" aria-label="Lọc đơn hàng">${icon('tune')}${on ? `<b>${count}</b>` : ''}</button>`;
}

/**
 * SG-08 iPhone (chốt Impeccable Live 2026-12-04, "hai dòng gọn") — trong StoreShell (thanh dưới), không ←.
 * Khối trắng trên: tiêu đề lớn "Đơn hàng" 28 w700 | "<N> đơn hàng" bên phải (đang tải / lỗi: ẩn số); ô tìm xám không viền 40 + nút lọc 40;
 * chip nhanh cuộn ngang (chọn → nền đen chữ trắng); viền dưới. Thân: hàng phẳng (orderRow), FAB "+" Tạo đơn bán hàng.
 * Sửa luôn: lỗi không ghi "0 đơn hàng"; "Thu lai" → "Thử lại"; chỉ lọc → "Xóa bộ lọc"; trống bỏ nút trùng FAB.
 */
export function orderListPage(state, v, { sheet = '' } = {}) {
  if (state === 'blocked') {
    const body = emptyState({ header: [emptyMedia('lock'), emptyTitle('Không có quyền xem đơn hàng'), emptyDesc('Tài khoản của bạn không có quyền truy cập danh sách đơn hàng trong phạm vi này.')], tone: 'warning', content: `${gap(8)}${button('Quay lại', { variant: 'tertiary', cls: 't5-btn--fg-warning' })}`, cls: 't5-empty--twarning' });
    return `<div class="t5-area"><div class="t5-page t5ol"><div class="t5ol-head"><div class="t5ol-bar"><h1>Đơn hàng</h1></div></div><div class="t5ol-body">${body}</div></div></div>`;
  }
  const st = listState(state);
  const count = activeFilterCount({ preset: st.preset, ...st.filters });
  const total = state === 'loading' || state === 'error' || st.total === 0 ? '' : `<span>${st.total} đơn hàng</span>`;
  const chips = PRESETS.map((p, i) => `<button type="button" class="${i === st.preset ? 'is-on' : ''}">${esc(p)}</button>`).join('');
  return `<div class="t5-area"><div class="t5-page t5ol"><div class="t5ol-head">
    <div class="t5ol-bar"><h1>Đơn hàng</h1>${total}</div>
    <div class="t5ol-tools">${searchBar({ value: st.query, hint: 'Tìm đơn, khách hàng, SĐT', clear: !!st.query })}${filterButton(count)}</div>
    <div class="t5ol-chips">${chips}</div></div>
    <div class="t5ol-body">${listBody(state, st)}</div><div class="t5-fabpos t5ol-fab">${fab('plus', 'Tạo đơn bán hàng')}</div></div>${sheet}</div>`;
}

// ---------------------------------------------------------------- sheet bộ lọc

export const FILTER_GROUPS = [
  ['Thời gian', ['Tất cả', 'Hôm nay', '7 ngày', '30 ngày']],
  ['Trạng thái đơn', ['Tất cả', 'Hoàn tất', 'Đã hủy']],
  ['Thanh toán', ['Tất cả', 'Đã thanh toán', 'Còn phải thu', 'Chưa thu']],
  ['Sau bán', ['Tất cả', 'Có đổi/trả']],
  ['Hóa đơn điện tử', ['Tất cả', 'Chưa phát hành', 'Đã phát hành']],
];

/**
 * Sheet lọc iPhone (chốt Impeccable Live 2026-12-04, "chip đen", bản gọn): đầu "Bộ lọc" 17 w700 | "Đặt lại" chữ xanh (chỉ xoá lựa chọn, không đóng sheet);
 * mỗi nhóm: nhãn 12 w600 xám (khe trên 10) + chip 30 bọc dòng khe 6 (chọn → nền đen chữ trắng, giống chip nhanh danh sách);
 * đáy viền trên: nút xanh 44 "Xem <N> đơn hàng" (N = số đơn khớp bộ lọc đang chọn — cần đếm trước, MỚI).
 */
export function filterSheet(selected = [0, 0, 0, 0, 0], matches = selected.some((x) => x) ? 4 : 128) {
  const groups = FILTER_GROUPS.map(([title, opts], g) => `<p class="t5fq-cap">${esc(title)}</p><div class="t5fq-chips">${opts.map((o, i) => `<button type="button" class="${i === selected[g] ? 'is-on' : ''}" aria-pressed="${i === selected[g]}">${esc(o)}</button>`).join('')}</div>`).join('');
  return `<div class="t5fq"><div class="t5fq-head"><h2>Bộ lọc</h2><button type="button" class="t5fq-reset">Đặt lại</button></div>
    <div class="t5fq-scroll">${groups}</div><footer class="t5fq-foot">${button(`Xem ${matches} đơn hàng`, { full: true })}</footer></div>`;
}
