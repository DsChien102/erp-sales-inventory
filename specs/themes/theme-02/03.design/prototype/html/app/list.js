// SP-01 Danh sách sản phẩm, cột phải khi chưa chọn sản phẩm (web). SP-02 Lọc thông tin bổ sung đã bỏ (2026-11-30).
// Nguồn Flutter (apps/erp/lib/features/catalog/):
//   presentation/product_area_shell.dart (VListDetailLayout: đủ 840 → danh sách 360 | VDivider | PCC), core/router/app_router.dart ('/products/items' khi isSplitOf)
//   presentation/pages/product_catalog_tab_page.dart, widgets/{product_list_search_bar, product_catalog_filter_chips, product_list_filter,
//     product_catalog_list_body, product_list_item_tile, product_list_item_skeleton_tile, custom_field_filter_sheet}.dart
//   logic/product_list_cubit.dart (pageSize 20, số đếm chip), data/models/product_search.dart (ProductListItemReadRow)
import { icon } from '../shared/icons.js';
import { button, emptyMedia, emptyState, emptyTitle, emptyDesc, esc, gap, searchBar, skeleton } from './ds.js';
import { COUNTS, PRODUCTS, money, photo } from './data.js';

// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/** ProductListFilter (product_list_filter.dart). */
export const FILTERS = [
  ['all', 'Tất cả'], ['readyToSell', 'Sẵn sàng bán'], ['incomplete', 'Thiếu dữ liệu'], ['inactive', 'Ngừng KD'],
  ['inStock', 'Còn hàng'], ['outOfStock', 'Hết hàng'],
];
export const filterLabel = (id) => FILTERS.find(([k]) => k === id)[1];

/**
 * ProductCatalogFilterChips: "Nhãn (n)" khi có số, không thì chỉ nhãn.
 * counts: all = globalTotalCount; readyToSell / incomplete / inactive ghi khi tải danh sách không lọc;
 * inStock / outOfStock chỉ khi danh sách không lọc đã tải hết (hasReachedMax). Chip "Đã xóa" đã bỏ (2026-11-30).
 */
export const chipLabel = (id, counts) => (counts[id] != null ? `${filterLabel(id)} (${counts[id]})` : filterLabel(id));

/**
 * Lọc tồn cục bộ (product_catalog_list_body.dart): chỉ lọc trên các dòng đã tải (không gọi máy chủ).
 * inStock: stockQuantity > 0; outOfStock: stockQuantity == 0.
 */
export function localStockFilter(items, filter) {
  if (filter === 'inStock') return items.filter((i) => i.stock != null && i.stock > 0);
  if (filter === 'outOfStock') return items.filter((i) => i.stock != null && i.stock === 0);
  return items;
}

/** _ProductCatalogEmptyState: [tiêu đề, mô tả | null, có nút "Tạo sản phẩm"]. Không xét từ khoá. */
export function emptyCopy(filter, hasProducts) {
  if (!hasProducts) return ['Chưa có sản phẩm nào được tạo', null, true];
  if (filter !== 'all') return [`Không có sản phẩm "${filterLabel(filter)}"`, null, false];
  return ['Không tìm thấy sản phẩm', 'Hãy thử tìm kiếm với từ khóa khác hoặc tạo sản phẩm mới.', false];
}

/** _buildStockInfo: stockQuantity null → "Chưa TL tồn"; có stockLabel (= số tồn dạng chuỗi) → "Hết" (warning w500) / số trơn (bodyDefault); còn lại không vẽ gì. */
export function stockText(item) {
  if (item.stock == null) return { text: 'Chưa TL tồn', kind: 'muted' };
  if (item.stockLabel) return item.stock === 0 ? { text: 'Hết', kind: 'out' } : { text: item.stockLabel, kind: 'normal' };
  return null;
}

/** Giá trị trường bổ sung kiểu số: VNumberValidator.format (nguyên → không phần thập phân). */
export function cfDisplay(value) {
  const n = Number(value);
  if (value === '' || Number.isNaN(n)) return value;
  return Number.isInteger(n) ? n.toLocaleString('de-DE') : n.toLocaleString('de-DE', { maximumFractionDigits: 6 });
}

// ---------------------------------------------------------------- phần màn
// iPhone (thiết kế lại, chốt Impeccable Live 2026-12-03 — phương án "dày, hàng phẳng"):
//   thanh tiêu đề 56 "Sản phẩm" + "<n> sản phẩm" (bỏ ⋮ không làm gì, không nút quét mã);
//   ô tìm + nút "Tồn kho" (gom chip Còn hàng / Hết hàng; đang lọc → nhãn bộ lọc, nền brand);
//   hàng chip Trạng thái có số riêng (Thiếu dữ liệu số vàng), dòng "Hiển thị n / 48 sản phẩm";
//   danh sách phẳng nền trắng, vạch ngăn thụt sau ảnh: ảnh 40 · tên 1 dòng (+ nhãn Ngừng KD) ·
//   dòng phụ "tên thương mại · Trường: giá trị" · bên phải giá đậm + chấm tồn "24 hộp" / "Hết hàng" / "Chưa TL tồn".
// Web ≥ 1024 dùng list-web.js, không đổi.

const STATUS_FILTERS = FILTERS.slice(0, 4);
const STOCK_FILTERS = ['inStock', 'outOfStock'];

/** Tồn trên iPhone: số + ĐVT chữ thường ("24 hộp"); 0 → "Hết hàng"; chưa theo dõi → "Chưa TL tồn". */
export function stockMobile(item) {
  const st = stockText(item);
  if (!st) return null;
  if (st.kind === 'out') return { text: 'Hết hàng', kind: 'out' };
  if (st.kind === 'muted') return st;
  return { text: `${st.text}${item.unit ? ` ${item.unit.toLowerCase()}` : ''}`, kind: 'normal' };
}

/** Dòng "Hiển thị": đã tải hết → "Hiển thị n sản phẩm"; chưa → "Hiển thị n / tổng sản phẩm". */
export function shownText(shown, total, reachedMax) {
  return `Hiển thị <b>${shown}</b>${total != null && !reachedMax ? ` / ${total}` : ''} sản phẩm`;
}

/** Ô tìm + nút Tồn kho (đang lọc tồn → nhãn bộ lọc, nền brand). */
function toolsRow(v) {
  const on = STOCK_FILTERS.includes(v.filter);
  const label = on ? filterLabel(v.filter) : 'Tồn kho';
  return `<div class="t2l-tools">${searchBar({ value: v.query || '', hint: 'Tìm tên, SKU, barcode, thông tin bổ sung...', clear: !!v.query })}<button type="button" class="t2l-filter${on ? ' is-on' : ''}" aria-label="Lọc tồn kho">${icon('filter')}<span>${label}</span></button></div>`;
}

/** Chip Trạng thái: nhãn + số riêng (chưa có số → chỉ nhãn). Đang lọc tồn → không chip nào bật. */
const statusChips = (v) => `<div class="t2l-chips">${STATUS_FILTERS.map(([id, label]) => {
  const on = v.filter === id;
  const n = v.counts[id];
  return `<button type="button" class="t2l-chip${on ? ' is-on' : ''}${id === 'incomplete' ? ' is-warn' : ''}" aria-pressed="${on}">${label}${n != null ? `<span>${n}</span>` : ''}</button>`;
}).join('')}</div>`;

/** Ảnh 40 bo 8 hoặc ô xám có icon ảnh. */
const thumb = (item) => (item.img != null
  ? `<img class="t2l-thumb" src="${photo(item.img)}" alt="" width="40" height="40">`
  : `<span class="t2l-thumb is-empty">${icon('image')}</span>`);

/** Một dòng sản phẩm (iPhone). */
export function itemTile(item, { selected = false } = {}) {
  const st = stockMobile(item);
  const sub = [item.tradeName ? esc(item.tradeName) : '', item.cf.map(([k, val]) => `${esc(k)}: ${esc(cfDisplay(val))}`).join(' · ')].filter(Boolean).join(' · ');
  const tag = item.status === 'inactive' ? '<span class="t2-badge t2-badge--neutral t2-badge--sm">Ngừng KD</span>' : '';
  return `<li class="t2l-row${item.status !== 'active' ? ' is-off' : ''}${selected ? ' is-selected' : ''}">
    ${thumb(item)}
    <span class="t2l-main"><span class="t2l-line"><b class="t2l-name">${esc(item.name)}</b>${tag}</span>${sub ? `<span class="t2l-sub">${sub}</span>` : ''}</span>
    <span class="t2l-side">${item.price != null ? `<b class="t2l-price">${esc(money(item.price))}</b>` : '<span class="t2l-price is-none">Chưa có giá</span>'}${st ? `<span class="t2l-stock is-${st.kind}"><i></i>${esc(st.text)}</span>` : ''}</span>
  </li>`;
}

/** Dòng khung khi đang tải: ảnh 40, 2 vạch trái, 2 vạch phải. */
const skelTile = () => `<li class="t2l-row" aria-hidden="true">${skeleton(40, { w: '40px', radius: 8 })}
  <span class="t2l-main">${skeleton(14, { w: '170px', radius: 4 })}${gap(6)}${skeleton(12, { w: '110px', radius: 4 })}</span>
  <span class="t2l-side">${skeleton(14, { w: '72px', radius: 4 })}${gap(6)}${skeleton(12, { w: '44px', radius: 4 })}</span></li>`;

/** Thân: đang tải / lỗi / rỗng / danh sách (+ đang tải thêm / cuối danh sách). */
function listBody(v) {
  if (v.kind === 'loading') return `<div class="t2l-scroll"><ul class="t2l-list">${Array.from({ length: 8 }, skelTile).join('')}</ul></div>`;
  // ProductListError: chữ đỏ canh giữa, không có nút thử lại.
  // L-07: "Lỗi: …" + "Thử lại" (sửa 2026-12-06; lỗi không có quyền thì không có nút).
  if (v.kind === 'error') return `<div class="t2-center"><div class="t2-retry"><p class="t2-errtext">Lỗi: ${esc(v.error)}</p>${v.retry ? button('Thử lại', { variant: 'secondary' }) : ''}</div></div>`;
  const items = localStockFilter(v.items, v.filter);
  if (!items.length && v.kind !== 'more') {
    const [title, desc, act] = emptyCopy(v.filter, v.hasProducts);
    const head = [emptyMedia('inventory'), emptyTitle(title), ...(desc ? [emptyDesc(desc)] : [])];
    return emptyState({ header: head, content: act ? `${gap(32)}${button('Tạo sản phẩm', { cls: 't2-btn--lead' })}` : '' });
  }
  const rows = items.map((p) => itemTile(p, { selected: p.id === v.selectedId })).join('');
  const tail = v.kind === 'more' ? Array.from({ length: 3 }, skelTile).join('') : '';
  const end = v.kind !== 'more' && v.reachedMax ? '<p class="t2-endnote">Đã ở cuối danh sách</p>' : '';
  return `<div class="t2l-count">${shownText(items.length, v.counts.all, v.reachedMax)}</div>
    <div class="t2l-scroll"${v.scrollEnd ? ' data-scroll-end' : ''}><ul class="t2l-list">${rows}${tail}</ul>${end}</div>`;
}

/** SP-01 iPhone. placeWidth giữ chữ ký cũ (không dùng: thân đủ ngang khung). */
export function listPage(v, placeWidth) { // eslint-disable-line no-unused-vars
  return `<div class="t2-page t2l">
    <header class="t2l-bar"><div class="t2l-titles"><h1>Sản phẩm</h1><p>${v.counts.all ?? 0} sản phẩm</p></div></header>
    ${toolsRow(v)}${statusChips(v)}${listBody(v)}
    <button type="button" class="t2l-fab" aria-label="Tạo sản phẩm">${icon('plus')}</button>
  </div>`;
}

/** T2-F1 (chốt 2026-12-07): sheet "Lọc theo tồn kho" mở từ nút Tồn kho (iPhone). Dòng 52: nhãn + số (muted) + ✓ ở dòng đang chọn. */
export function stockSheet(v) {
  const on = STOCK_FILTERS.includes(v.filter) ? v.filter : 'all';
  const row = (id, label, n) => `<button type="button" class="t2l-opt${on === id ? ' is-on' : ''}" aria-pressed="${on === id}"><span>${label}${n != null ? ` <small>${n}</small>` : ''}</span>${on === id ? icon('check') : ''}</button>`;
  return `<div class="t2l-opts">${row('all', 'Tất cả', null)}${row('inStock', 'Còn hàng', v.counts.inStock)}${row('outOfStock', 'Hết hàng', v.counts.outOfStock)}</div>`;
}

/** Cột phải khi chưa chọn sản phẩm (app_router.dart): Scaffold nền surfaceAlt + Center(VEmptyState(media inventory, tiêu đề)). */
export const detailPlaceholder = () => `<div class="t2-page">${emptyState({ header: [emptyMedia('inventory'), emptyTitle('Chọn một sản phẩm để xem chi tiết.')] })}</div>`;

// ---------------------------------------------------------------- ca → trạng thái

const COUNTS_DEFAULT = { all: COUNTS.all, readyToSell: COUNTS.ready, incomplete: COUNTS.incomplete, inactive: COUNTS.inactive };

/** Trạng thái danh sách của từng ca (cũng là nền của màn tạo khi quay về). */
export function listState(state) {
  const v = {
    kind: 'loaded', query: '', filter: 'all', counts: { ...COUNTS_DEFAULT }, items: PRODUCTS,
    reachedMax: false, hasProducts: true, selectedId: null, scrollEnd: false, error: '',
  };
  switch (state) {
    case 'loading': Object.assign(v, { kind: 'loading', counts: {} }); break;
    case 'search': Object.assign(v, { query: 'amox', items: [PRODUCTS[0]], reachedMax: true }); break;
    case 'chip-ready': Object.assign(v, { filter: 'readyToSell', items: [PRODUCTS[0], PRODUCTS[1], PRODUCTS[3], PRODUCTS[7]] }); break;
    case 'chip-inactive': Object.assign(v, { filter: 'inactive', items: [PRODUCTS[5]], reachedMax: true }); break;
    case 'chip-in-stock': Object.assign(v, { filter: 'inStock' }); break;
    case 'chip-out-of-stock': Object.assign(v, { filter: 'outOfStock' }); break;
    case 'end': Object.assign(v, { items: PRODUCTS.slice(2), reachedMax: true, scrollEnd: true, counts: { ...COUNTS_DEFAULT, inStock: 29, outOfStock: 19 } }); break;
    case 'more': Object.assign(v, { kind: 'more', items: PRODUCTS.slice(2), scrollEnd: true }); break;
    case 'empty': Object.assign(v, { items: [], hasProducts: false, counts: { all: 0, readyToSell: 0, incomplete: 0, inactive: 0 } }); break;
    case 'empty-filter': Object.assign(v, { filter: 'incomplete', items: [] }); break;
    case 'no-result': Object.assign(v, { query: 'xyz', items: [], reachedMax: true }); break;
    case 'error': Object.assign(v, { kind: 'error', error: 'Đã xảy ra lỗi. Vui lòng thử lại.', retry: true }); break;
    case 'error-permission': Object.assign(v, { kind: 'error', error: 'Bạn không có quyền thực hiện thao tác này.', counts: {} }); break;
    default: break;
  }
  return v;
}
