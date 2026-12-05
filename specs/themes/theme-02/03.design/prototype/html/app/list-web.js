// SP-01 trên web (khung ≥ 1024, khi chưa chọn sản phẩm) — bố cục chốt qua Impeccable Live 2026-11-30, thay bố cục 2 cột của Flutter.
// Một thẻ bảng đủ bề ngang: tab Trạng thái + số, hàng công cụ (tìm · Tồn kho; web không có lọc thông tin bổ sung), bảng, chân thẻ đếm dòng.
// Chọn một sản phẩm → về bố cục 2 cột (danh sách 360 | PCC). iPhone / cửa sổ hẹp giữ list.js.
// Giữ màu, font Mosaic; mọi ca của SP-01 (đang tải, lỗi, rỗng, không kết quả…) vẽ trong thân thẻ.
import { icon } from '../shared/icons.js';
import { button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, searchBar, skeleton } from './ds.js';
import { money, photo } from './data.js';
import { FILTERS, cfDisplay, emptyCopy, localStockFilter, stockText } from './list.js';

// ---------------------------------------------------------------- phần dùng chung

const thumb = (item, size) => (item.img != null
  ? `<img class="t2w-thumb" src="${photo(item.img)}" alt="" width="${size}" height="${size}" style="--s:${size}px">`
  : `<span class="t2w-thumb t2w-thumb--empty" style="--s:${size}px">${icon('image')}</span>`);

const stockCell = (item) => {
  const st = stockText(item);
  return st ? `<span class="t2w-stock is-${st.kind}">${esc(st.text)}</span>` : '';
};
/** Nhãn "Ngừng KD" cạnh tên (như iPhone, thêm 2026-12-06). */
const statusTag = (item) => (item.status === 'inactive' ? '<span class="t2-badge t2-badge--neutral t2-badge--sm">Ngừng KD</span>' : '');

/** Trạng thái không có dòng: lỗi / rỗng / không kết quả (giữ nguyên chữ của ProductCatalogEmptyState). */
function emptyOrError(v) {
  // L-07: "Lỗi: …" + "Thử lại" (sửa 2026-12-06; lỗi không có quyền thì không có nút).
  if (v.kind === 'error') return `<div class="t2w-center"><div class="t2-retry"><p class="t2-errtext">Lỗi: ${esc(v.error)}</p>${v.retry ? button('Thử lại', { variant: 'secondary' }) : ''}</div></div>`;
  const [title, desc, act] = emptyCopy(v.filter, v.hasProducts);
  const head = [emptyMedia('inventory'), emptyTitle(title), ...(desc ? [emptyDesc(desc)] : [])];
  return `<div class="t2w-center">${emptyState({ header: head, content: act ? `${gap(32)}${button('Tạo sản phẩm', { cls: 't2-btn--lead' })}` : '' })}</div>`;
}

const rowsOf = (v) => localStockFilter(v.items, v.filter);
const isEmpty = (v) => v.kind === 'error' || (v.kind !== 'loading' && v.kind !== 'more' && !rowsOf(v).length);

// ---------------------------------------------------------------- bảng
// Một thẻ trắng chứa: tab Trạng thái (Tất cả / Sẵn sàng bán / Thiếu dữ liệu / Ngừng KD + số),
// hàng công cụ (tìm · Tồn kho Tất cả/Còn hàng/Hết hàng · Lọc), bảng, chân thẻ đếm dòng.

const STATUS_TABS = FILTERS.slice(0, 4);
const STOCK_SEG = [['all', 'Tất cả'], ['inStock', 'Còn hàng'], ['outOfStock', 'Hết hàng']];
const COLS = [['Sản phẩm'], ['Thông tin bổ sung'], ['Giá bán', true], ['ĐVT'], ['Tồn kho', true], ['']];

function tabsBar(v) {
  const tab = (id, label, n, extra = '') => {
    const on = v.filter === id;
    return `<button type="button" class="t2b-tab${on ? ' is-on' : ''}${extra}" role="tab" aria-selected="${on}">${label}${n != null ? `<b>${n}</b>` : ''}</button>`;
  };
  return `<div class="t2b-tabs" role="tablist" aria-label="Trạng thái">${STATUS_TABS.map(([id, label]) => tab(id, `<span>${label}</span>`, v.counts[id], id === 'incomplete' ? ' is-warn' : '')).join('')}</div>`;
}

function toolsBar(v) {
  const stockOn = ['inStock', 'outOfStock'].includes(v.filter) ? v.filter : 'all';
  const seg = STOCK_SEG.map(([id, label]) => {
    const n = id === 'all' ? null : v.counts[id];
    return `<button type="button" class="t2b-seg__opt${stockOn === id ? ' is-on' : ''}" aria-pressed="${stockOn === id}">${label}${n != null ? ` <small>${n}</small>` : ''}</button>`;
  }).join('');
  return `<div class="t2b-tools">
    <div class="t2b-search">${searchBar({ value: v.query || '', hint: 'Tìm tên, SKU, barcode, thông tin bổ sung...', clear: !!v.query })}</div>
    <div class="t2b-seg" role="group" aria-label="Tồn kho"><span class="t2b-seg__label">Tồn kho</span>${seg}</div>
  </div>`;
}

const tableHead = () => `<div class="t2b-tr t2b-tr--head" role="row">${COLS.map(([t, num]) => `<span${num ? ' class="is-num"' : ''} role="columnheader">${t}</span>`).join('')}</div>`;

const tableRow = (item, selected) => `<div class="t2b-tr${selected ? ' is-selected' : ''}" role="row">
  <span class="t2b-prod">${thumb(item, 40)}<span class="t2b-prod__text"><b>${esc(item.name)}</b>${statusTag(item)}${item.tradeName ? `<small>${esc(item.tradeName)}</small>` : ''}</span></span>
  <span>${item.cf.length ? `<span class="t2b-cfs">${item.cf.map(([k, val]) => `<span class="t2b-cf">${esc(k)}: ${esc(cfDisplay(val))}</span>`).join('')}</span>` : '<i class="t2w-none">—</i>'}</span>
  <span class="is-num">${item.price != null ? `<b class="t2b-money">${esc(money(item.price))}</b>` : '<i class="t2w-none">—</i>'}</span>
  <span class="t2b-unit">${item.unit ? esc(item.unit.toLowerCase()) : '<i class="t2w-none">—</i>'}</span>
  <span class="is-num">${stockCell(item)}</span>
  <span class="t2b-go" aria-hidden="true">${icon('chevronRight')}</span></div>`;

const tableSkel = () => `<div class="t2b-tr" aria-hidden="true">
  <span class="t2b-prod">${skeleton(40, { w: '40px', radius: 8 })}<span class="t2b-prod__text">${skeleton(14, { w: '180px', radius: 4 })}${gap(6)}${skeleton(12, { w: '110px', radius: 4 })}</span></span>
  <span>${skeleton(18, { w: '120px', radius: 9 })}</span><span class="is-num">${skeleton(14, { w: '80px', radius: 4 })}</span><span>${skeleton(12, { w: '32px', radius: 4 })}</span><span class="is-num">${skeleton(14, { w: '28px', radius: 4 })}</span><span></span></div>`;

function tableFoot(v) {
  if (v.kind === 'loading') return '';
  const shown = rowsOf(v).length;
  const total = v.counts.all;
  const note = v.kind === 'more' ? 'Đang tải thêm...' : v.reachedMax ? 'Đã ở cuối danh sách' : 'Cuộn xuống để tải thêm';
  return `<footer class="t2b-foot"><span>Hiển thị <b>${shown}</b>${total != null && !v.reachedMax ? ` / ${total}` : ''} sản phẩm</span><span>${note}</span></footer>`;
}

function tableCard(v) {
  let body;
  if (isEmpty(v)) body = emptyOrError(v);
  else {
    const skel = (n) => Array.from({ length: n }, tableSkel).join('');
    const rows = v.kind === 'loading' ? skel(8) : rowsOf(v).map((p) => tableRow(p, p.id === v.selectedId)).join('') + (v.kind === 'more' ? skel(3) : '');
    body = `<div class="t2b-table" role="table">${tableHead()}<div class="t2b-rows"${v.scrollEnd ? ' data-scroll-end' : ''}>${rows}</div></div>${tableFoot(v)}`;
  }
  return `<section class="t2b-card">${tabsBar(v)}${toolsBar(v)}${body}</section>`;
}

/** Trang SP-01 web: tiêu đề + nút Tạo sản phẩm, rồi một thẻ bảng chiếm phần còn lại. */
export function webListPage(v) {
  return `<div class="t2-page t2b">
    <header class="t2b-head"><div><h1>Sản phẩm</h1><p>${v.counts.all ?? 0} sản phẩm trong cửa hàng</p></div>${v.hasProducts === false ? '' : button('Tạo sản phẩm', { cls: 't2b-cta' })}</header>
    ${tableCard(v)}
  </div>`;
}
