// Đợt 4 · Báo cáo kho (BJ-15) — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/reports/{stock_report_page, stock_card_page, stock_card_strip, movement_detail_page,
//   report_period_sheet, reports_ui}.dart, logic/reports/{report_period, reports_rules}.dart
// Lãi gộp / nhập theo NCC (cùng thư mục Dart) để đợt 5; ReportPeriodBar + sheet "Chọn kỳ" export ở đây cho đợt 5 dùng lại.
// Route /warehouse/reports/stock(/:productId), /warehouse/movements/:id trong StoreShell (web thanh bên, bó 1120), ngoài nhánh tab.
// VPageScaffold: 055 + thẻ kho web fullWidth; 056 web contentMaxWidth 960 (tablet 640).
import { mobileSwitch, mobileTabPage, REPORT_TABS } from './ds.js';
import { adaptiveSheet, appBar, button, datePicker, esc, filterChips, icon, invDenied, invEmpty, invLoading,
  kvGroup, kvRow, listRow, scaffold, searchBar, table } from './ds.js';
import { byId, formatQuantity, money, qty } from './data.js';
import { signedMoney } from './costing.js';

// ---------------------------------------------------------------- hàm thuần (reports_rules.dart, report_period.dart)
const pad2 = (n) => String(n).padStart(2, '0');
/** movementLabel(kind, intentType, reason) */
export function movementLabel(kind, intent = '', reason = null) {
  switch (kind) {
    case 'RECEIPT': return 'Nhận hàng';
    case 'SALE': return intent === 'RETURN_EXCHANGE' ? 'Đổi hàng' : 'Bán hàng';
    case 'SALE_REVERSAL': return intent === 'SALES_CANCELLATION' ? 'Huỷ đơn' : 'Trả hàng';
    case 'RETURN_IN': return 'Trả hàng';
    case 'COUNT_GAIN': return 'Kiểm kê thừa';
    case 'COUNT_LOSS': case 'WRITE_OFF': return { DAMAGED: 'Hỏng', EXPIRED: 'Hết hạn', LOSS: 'Thất thoát' }[reason] || 'Kiểm kê thiếu';
    default: return 'Biến động kho';
  }
}
/** signedQty: "+20" · "−2" (U+2212) · "0". */
export const signedQty = (v) => (v === 0 ? '0' : `${v > 0 ? '+' : '−'}${formatQuantity(Math.abs(v))}`);
/** Kỳ báo cáo: from / to = [năm, tháng, ngày]. */
const dmy = ([y, m, d]) => `${pad2(d)}/${pad2(m)}/${y}`;
/** reportPeriodRange: "dd/MM – dd/MM/yyyy" (khác năm → đủ năm hai đầu). */
export const reportPeriodRange = ({ from, to }) => `${pad2(from[2])}/${pad2(from[1])}${from[0] !== to[0] ? `/${from[0]}` : ''} – ${dmy(to)}`;
/** reportPeriodLabel: "Tháng MM/yyyy" khi from là mùng 1 và cùng tháng với to; khác → khoảng ngày. */
export const reportPeriodLabel = (p) => (p.from[2] === 1 && p.from[0] === p.to[0] && p.from[1] === p.to[1] ? `Tháng ${pad2(p.from[1])}/${p.from[0]}` : reportPeriodRange(p));
/** Hôm nay 01/12/2026 (NOW ở data.js): Tháng này = 01/12 → 01/12; Tháng trước = 01/11 → 30/11. */
export const THIS_MONTH = { from: [2026, 12, 1], to: [2026, 12, 1] };
export const LAST_MONTH = { from: [2026, 11, 1], to: [2026, 11, 30] };
const AS_OF = '01/12/2026 · 09:41';

// ---------------------------------------------------------------- khung
const back = (label = 'Quay lại') => `<button type="button" class="t7-appbar__back" aria-label="${esc(label)}">${icon('arrowLeft')}</button>`;
/** VPageScaffold; maxW: null → web fullWidth; số → bề rộng nội dung web (056: 960). */
function page(v, { title, subtitle = '', leading = back(), body, bottom = '', maxW = null }) {
  const wide = v.width >= 1024;
  const html = scaffold({ appbar: appBar(title, { subtitle, leading }), body, bottomBar: bottom, placeWidth: wide ? 1120 : v.width, windowWidth: v.width });
  if (!wide) return html;
  return html.replace(/max-width:[0-9]+px/g, maxW ? `max-width:${maxW}px` : '');
}
const scroll = (inner) => `<div class="t7-scroll t7-pad16">${inner}</div>`;
const center = (inner) => `<div class="t7-scroll t7-pad16 t7-vcenter">${inner}</div>`;
const gap = (h) => `<i class="t7-gap" style="height:${h}px"></i>`;
const kvTitled = (title, rows) => kvGroup(rows).replace('<div class="t7-kvg">', `<div class="t7-kvg"><b class="t7st-kvt">${esc(title)}</b>`);
/** ReportTotalLine: "Nhãn " secondary + giá trị mono w600. */
const totalLine = (label, value) => `<p class="t7rp-total">${esc(label)} <b class="t7-mono">${esc(value)}</b></p>`;
const note = (t) => `<p class="t7rp-note">${esc(t)}</p>`;
const productCell = (name, sub) => `<div class="t7-cellname"><b>${esc(name)}</b>${sub ? `<small>${esc(sub)}</small>` : ''}</div>`;
const num = (t, bold = false) => `<span class="t7-mono${bold ? ' t7rp-b' : ''}">${esc(t)}</span>`;

/** ReportPeriodBar: nút secondary "📅 Tháng 12/2026 ▾" canh trái + khe 8 + dòng "range · Số liệu đến …" 13/20 secondary. */
export function periodBar(p, { asOf = AS_OF } = {}) {
  const btn = button(reportPeriodLabel(p), { variant: 'secondary' }).replace('<span>', `${icon('calendar')}<span>`).replace(/<\/span>(\s*)<\/button>/, `</span>${icon('chevronDown')}$1</button>`);
  return `<div class="t7rp-bar"><div class="t7-start">${btn}</div>${gap(8)}<p class="t7rp-note">${esc(asOf ? `${reportPeriodRange(p)} · Số liệu đến ${asOf}` : reportPeriodRange(p))}</p></div>`;
}
/**
 * Sheet "Chọn kỳ" iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7pkm; dùng chung mọi báo cáo): nền canvas, "Chọn kỳ" + phụ đề + nút × tròn.
 * Nhóm 3 dòng Tháng này / Tháng trước (kèm khoảng ngày mono) / Tùy chọn, dòng chọn ✓ (bấm là áp, không nút). Tùy chọn → nhóm Từ ngày › · Đến ngày › + nút "Áp dụng"; ngày sai → nhóm viền đỏ + lỗi dưới.
 */
function mobilePeriodSheet(mode) {
  const custom = mode === 'custom' || mode === 'custom-error';
  const err = mode === 'custom-error';
  const sel = custom ? 2 : mode === 'last' ? 1 : 0;
  const pre = [['Tháng này', reportPeriodRange(THIS_MONTH)], ['Tháng trước', reportPeriodRange(LAST_MONTH)], ['Tùy chọn', '']];
  const rows = pre.map(([t, r], i) => `<li role="radio" aria-checked="${i === sel}"><div><b>${t}</b>${r ? `<small class="t7-mono">${esc(r)}</small>` : ''}</div>${i === sel ? `<span class="t7pkm-ck">${icon('check')}</span>` : ''}</li>`).join('');
  const dates = custom ? `<ul class="t7pkm-group t7pkm-dates${err ? ' is-invalid' : ''}"><li role="button"><span>Từ ngày</span><b class="t7-mono">${err ? '20/11/2026' : '01/11/2026'}</b>${icon('chevronRight')}</li><li role="button"><span>Đến ngày</span><b class="t7-mono${err ? ' is-err' : ''}">${err ? '10/11/2026' : '15/11/2026'}</b>${icon('chevronRight')}</li></ul>${err ? '<p class="t7pkm-err">Ngày bắt đầu phải trước ngày kết thúc</p>' : ''}` : '';
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7pkm" role="dialog" aria-modal="true" aria-label="Chọn kỳ"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7pkm-head"><div><h2>Chọn kỳ</h2><p>Báo cáo tính theo khoảng ngày này</p></div><button type="button" class="t7pkm-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7pkm-body"><ul class="t7pkm-group">${rows}</ul>${dates}</div>${custom ? `<div class="t7pkm-act">${button('Áp dụng', { full: true })}</div>` : ''}</section></div>`;
}
/**
 * Sheet "Chọn kỳ": K7FilterChips Tháng này | Tháng trước | Tùy chọn; Tùy chọn → hai VDatePicker (khe 8) + lỗi; Quay lại (| Áp dụng).
 * Thân sheet KHÔNG có đệm 16 như các sheet khác (Column trần trong report_period_sheet.dart) — vẽ đúng như vậy.
 * mode: this | last | custom | custom-error
 */
export function periodSheet(w, mode = 'this') {
  if (w < 1024) return mobilePeriodSheet(mode);
  const custom = mode === 'custom' || mode === 'custom-error';
  const err = mode === 'custom-error' ? 'Ngày bắt đầu phải trước ngày kết thúc' : '';
  const chips = filterChips([['THIS', 'Tháng này'], ['LAST', 'Tháng trước'], ['CUSTOM', 'Tùy chọn']], custom ? 'CUSTOM' : mode === 'last' ? 'LAST' : 'THIS');
  const dates = custom ? `${gap(12)}<div class="t7-row2 t7-row2--8 t7rp-dates"><div>${datePicker({ label: 'Từ ngày', value: err ? '20/11/2026' : '01/11/2026' })}</div>
    <div class="${err ? 't7rp-dinv' : ''}">${datePicker({ label: 'Đến ngày', value: err ? '10/11/2026' : '15/11/2026' })}${err ? `<span class="t7-error">${esc(err)}</span>` : ''}</div></div>` : '';
  const acts = `<div class="t7-row2 t7-row2--8">${button('Quay lại', { variant: 'secondary', full: true })}${custom ? button('Áp dụng', { full: true }) : ''}</div>`;
  return adaptiveSheet(w, `<div class="t7rp-psheet">${chips}${dates}${gap(16)}${acts}</div>`, { title: 'Chọn kỳ' });
}

// ---------------------------------------------------------------- dữ liệu mẫu NXT
/** Tháng 11/2026 theo sản phẩm: [id, đầu kỳ, nhập, xuất, giá trị cuối kỳ]. Cuối kỳ = tồn hiện tại (data.js), trừ Royal Canin vừa bán 2 gói hôm nay. */
const NOV_ROWS = [['nob', 80, 71, 31, 22200000], ['amx', 50, 24, 33, 3915500], ['enro', 6, 0, 6, 0], ['tylo', 14, 0, 0, 1029000],
  ['oxy', 0, 31, 20, 528000], ['fro', 18, 24, 6, 4662000], ['rc', 25, 0, 5, 6800000], ['wk', 0, 96, 0, 1401600]];
/** StockReportRow: { id, name, code, uom, opening, in, out, closing, available, value }. */
export function stockReportRows(month) {
  return NOV_ROWS.map(([id, o, i, x, val]) => {
    const p = byId(id); const close = o + i - x;
    if (month === 'last') return { id, name: p.name, code: p.code, uom: p.uom, opening: o, in: i, out: x, closing: close, available: null, value: val };
    const out = id === 'rc' ? 2 : 0; // 01/12: chỉ Royal Canin bán 2 gói
    return { id, name: p.name, code: p.code, uom: p.uom, opening: close, in: 0, out, closing: close - out, available: p.available, value: id === 'rc' ? 6120000 : val };
  });
}

// ---------------------------------------------------------------- SCR-055 Báo cáo nhập – xuất – tồn
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Dải số + nhóm iOS" — CSS .t7nxm): app bar "Nhập – xuất – tồn"; dải trắng trên: nút kỳ viên "📅 Tháng 12/2026 ▾" + "khoảng ngày · đến hh:mm" cùng dòng, ô tìm.
 * Dải 3 ô Sản phẩm · Có biến động · Giá trị cuối kỳ (nhân viên: bỏ ô giá trị); nhóm trắng mỗi sản phẩm: tên, "Đầu a +nhập −xuất" mono (nhập xanh, xuất đỏ, 0 mờ),
 * phải tồn cuối + đvt và giá trị cuối kỳ (nhân viên: không giá trị), ›. Câu "Không cộng các số lượng khác đơn vị thành một tổng giả."
 */
function mobileStockReport(state, month, p) {
  const masked = state === 'staff';
  const rows = state === 'search-empty' || state === 'empty' ? [] : stockReportRows(month);
  const moved = rows.filter((r) => r.in || r.out).length;
  const total = rows.reduce((t, r) => t + (r.value || 0), 0);
  const period = `<button type="button" class="t7nxm-period">${icon('calendar')}<span>${esc(reportPeriodLabel(p))}</span>${icon('chevronDown')}</button>`;
  const asof = `<span class="t7nxm-asof">${esc(reportPeriodRange(p))} · đến ${AS_OF.split(' · ')[1]}</span>`;
  const search = state === 'empty' ? '' : `<div class="t7nxm-search">${icon('search')}${state === 'search-empty' ? '<span class="is-val">Bravecto</span><button type="button" aria-label="Xoá">' + icon('close') + '</button>' : '<span>Tìm sản phẩm</span>'}</div>`;
  const io = (r) => `<span class="t7nxm-io"><span>Đầu ${formatQuantity(r.opening)}</span><span class="${r.in ? 'is-in' : 'is-zero'}">+${formatQuantity(r.in)}</span><span class="${r.out ? 'is-out' : 'is-zero'}">−${formatQuantity(r.out)}</span></span>`;
  let content;
  if (!rows.length) content = `<div class="t7nxm-empty">${invEmpty({ title: 'Không có biến động trong kỳ', desc: 'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.', action: state === 'search-empty' ? 'Xem tất cả' : 'Xem tháng trước', fill: false })}</div>`;
  else {
    const strip = `<dl class="t7nxm-strip${masked ? ' is-masked' : ''}"><div><dt>Sản phẩm</dt><dd class="t7-mono">${rows.length}</dd></div><div><dt>Có biến động</dt><dd class="t7-mono">${moved}</dd></div>${masked ? '' : `<div><dt>Giá trị cuối kỳ</dt><dd class="t7-mono">${money(total)}</dd></div>`}</dl>`;
    const list = `<ul class="t7nxm-group">${rows.map((r) => `<li role="button"><div class="t7nxm-t"><b>${esc(r.name)}</b>${io(r)}</div><div class="t7nxm-r"><b class="t7-mono">${formatQuantity(r.closing)} <small>${esc(r.uom)}</small></b>${masked || r.value == null ? '' : `<small class="t7-mono">${money(r.value)}</small>`}</div>${icon('chevronRight')}</li>`).join('')}</ul>`;
    content = `${strip}${list}<p class="t7nxm-foot">Không cộng các số lượng khác đơn vị thành một tổng giả.</p>`;
  }
  const back = `<button type="button" class="t7-appbar__back" aria-label="Quay về Kho">${icon('arrowLeft')}</button>`;
  return `<div class="t7-page t7nxm">${appBar(masked ? 'Nhập – xuất – tồn' : 'Báo cáo', { leading: back })}${masked ? '' : mobileSwitch(REPORT_TABS, 0)}<div class="t7nxm-top"><div class="t7nxm-prow">${period}${asof}</div>${search}</div><div class="t7-scroll t7nxm-scroll">${content}</div></div>`;
}
/** state: this-month | last-month | staff | search-empty | empty | loading | error | denied (+ sheet Chọn kỳ ở main.js) */
export function stockReportPage(state, v) {
  const wide = v.width >= 1024;
  const base = { title: 'Báo cáo nhập – xuất – tồn', leading: back('Quay về Kho') };
  if (state === 'denied') return page(v, { ...base, body: center(invDenied('xem báo cáo tồn', 'Liên hệ chủ cửa hàng để được cấp quyền xem Kho.')) });
  const month = state === 'last-month' ? 'last' : 'this';
  const p = month === 'last' ? LAST_MONTH : THIS_MONTH;
  if (!wide && ['this-month', 'last-month', 'staff', 'search-empty', 'empty'].includes(state)) return mobileStockReport(state, month, p);
  if (!wide) return mobileTabPage('Báo cáo', mobileSwitch(REPORT_TABS, 0), state === 'loading' ? scroll(invLoading(['search', 'row', 'row', 'row'])) : center(invEmpty({ title: 'Không tải được báo cáo nhập – xuất – tồn.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })));
  const bar = periodBar(p, { asOf: state === 'loading' ? null : AS_OF });
  let content;
  if (state === 'loading') content = invLoading(['search', 'row', 'row', 'row']);
  else if (state === 'error') content = invEmpty({ title: 'Không tải được báo cáo nhập – xuất – tồn.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false });
  else {
    const masked = state === 'staff';
    const showAvail = month === 'this';
    const rows = state === 'search-empty' || state === 'empty' ? [] : stockReportRows(month);
    const empty = invEmpty({ title: 'Không có biến động trong kỳ', desc: 'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.', action: state === 'search-empty' ? 'Xem tất cả' : 'Xem tháng trước', fill: false });
    if (state === 'empty') content = empty; // K6TaskList total = 0 → chỉ còn khối rỗng (không ô tìm)
    else {
      const search = searchBar({ hint: 'Tìm sản phẩm', value: state === 'search-empty' ? 'Bravecto' : '', clear: state === 'search-empty' });
      let list;
      if (!rows.length) list = empty;
      else if (wide) {
        const cols = [{ label: 'Sản phẩm' }, { label: 'Đầu kỳ', numeric: true }, { label: 'Nhập', numeric: true }, { label: 'Xuất', numeric: true }, { label: 'Cuối kỳ', numeric: true },
          ...(showAvail ? [{ label: 'Khả dụng', numeric: true }] : []), ...(masked ? [] : [{ label: 'Giá trị cuối kỳ', numeric: true }])];
        list = table(cols, rows.map((r) => [productCell(r.name, `${r.code} · ${r.uom}`), num(formatQuantity(r.opening)), num(formatQuantity(r.in)), num(formatQuantity(r.out)), num(formatQuantity(r.closing), true),
          ...(showAvail ? [num(r.available == null ? '—' : formatQuantity(r.available))] : []), ...(masked ? [] : [num(r.value == null ? '—' : money(r.value))])]), { cls: 't7-table--click' });
      } else list = `<div class="t7-stack8">${rows.map((r) => listRow({ title: r.name, subtitle: `Đầu ${formatQuantity(r.opening)} · Nhập ${formatQuantity(r.in)} · Xuất ${formatQuantity(r.out)}`, trailing: `<b class="t7-mono t7rp-tq">${esc(qty(r.closing, r.uom))}</b>` })).join('')}</div>`;
      const total = rows.reduce((s, r) => s + (r.value || 0), 0);
      const tail = rows.length ? `${masked ? '' : `${gap(12)}${totalLine('Tổng giá trị cuối kỳ', money(total))}`}${gap(8)}${note('Không cộng các số lượng khác đơn vị thành một tổng giả.')}` : '';
      content = `${search}${gap(12)}${list}${tail}`;
    }
  }
  return page(v, { ...base, body: scroll(`${bar}${gap(12)}${content}`) });
}

// ---------------------------------------------------------------- Thẻ kho (/warehouse/reports/stock/:productId)
const BAO = 'Lê Quốc Bảo'; const HA = 'Phạm Thu Hà';
/** StockCardLine tháng 11/2026: [ngày, chứng từ, kind, intent, reason, lô, ±sl, người]. balanceAfter tính dồn từ đầu kỳ. */
export const CARD_LINES = {
  nob: { opening: 80, lots: [['DH2509', 80, 50], ['DH2507', 0, 70]], value: 22200000, rows: [
    ['03/11/2026', 'DH-261103-0012', 'SALE', 'SALE', null, 'DH2509', -6, BAO], ['12/11/2026', 'DH-261112-0031', 'SALE', 'SALE', null, 'DH2509', -10, BAO],
    ['15/11/2026', 'KK-261115-01', 'COUNT_LOSS', 'STOCKTAKE', null, 'DH2509', -2, HA], ['22/11/2026', 'TH-261122-0003', 'RETURN_IN', 'RETURN', null, 'DH2509', 1, BAO],
    ['25/11/2026', 'DH-261125-0047', 'SALE', 'SALE', null, 'DH2509', -13, BAO], ['28/11/2026', 'PN-261128-02', 'RECEIPT', 'RECEIPT', null, 'DH2507', 70, HA]] },
  amx: { opening: 50, lots: [], value: 3915500, rows: [
    ['05/11/2026', 'DH-261105-0018', 'SALE', 'SALE', null, null, -12, BAO], ['14/11/2026', 'DH-261114-0026', 'SALE', 'SALE', null, null, -9, BAO],
    ['21/11/2026', 'DH-261121-0040', 'SALE', 'SALE', null, null, -9, HA], ['24/11/2026', 'PN-261124-01', 'RECEIPT', 'RECEIPT', null, null, 24, BAO],
    ['30/11/2026', 'DH-261130-0058', 'SALE', 'SALE', null, null, -3, BAO]] },
};
/** Thẻ kho đã lọc: { product, opening, in, out, closing, rows[{…, balance}] }. lot: mã lô hoặc null (Tất cả lô). */
export function stockCard(id, lot = null) {
  const c = CARD_LINES[id];
  const lines = c.rows.map(([date, doc, kind, intent, reason, lotCode, delta, actor]) => ({ date, doc, kind, intent, reason, lotCode, delta, actor })).filter((l) => !lot || l.lotCode === lot);
  let bal = lot ? c.lots.find(([code]) => code === lot)[1] : c.opening;
  const opening = bal;
  const rows = lines.map((l) => { bal += l.delta; return { ...l, balance: bal }; });
  const inQ = rows.filter((r) => r.delta > 0).reduce((s, r) => s + r.delta, 0);
  const outQ = rows.filter((r) => r.delta < 0).reduce((s, r) => s - r.delta, 0);
  return { product: byId(id), opening, in: inQ, out: outQ, closing: bal, rows };
}
const cardTitle = (r) => movementLabel(r.kind, r.intent, r.reason);

/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7skm): dải trắng trên — nút kỳ viên + "khoảng ngày · đến 01/12" cùng dòng, chip lô (có số tồn) hoặc câu
 * "Sản phẩm không quản lý theo lô."; thẻ 4 ô Đầu kỳ · Nhập +(xanh) · Xuất −(đỏ) · Cuối kỳ + dòng Giá trị cuối kỳ (nhân viên/không biến động: bỏ);
 * nhóm trắng: Tồn đầu kỳ, mỗi biến động (diễn giải; "dd/MM · chứng từ"; "Lô · người"; phải ±sl màu + "Tồn n" ›), Tồn cuối kỳ.
 */
function mobileStockCard(state, id, p, subtitle) {
  const lot = state === 'lot-filter' ? 'DH2507' : null;
  const c = stockCard(id, lot);
  if (state === 'empty') Object.assign(c, { in: 0, out: 0, closing: c.opening, rows: [] });
  const tracked = p.lotTracked; const lots = CARD_LINES[id].lots;
  const period = `<button type="button" class="t7skm-period">${icon('calendar')}<span>${esc(reportPeriodLabel(LAST_MONTH))}</span>${icon('chevronDown')}</button>`;
  const asof = `<span class="t7skm-asof">${esc(reportPeriodRange(LAST_MONTH))} · đến ${AS_OF.slice(0, 5)}</span>`;
  const chips = tracked ? `<div class="t7skm-chips">${[['ALL', 'Tất cả lô', lots.reduce((t, l) => t + l[2], 0)], ...lots.map(([k, , n]) => [k, `Lô ${k}`, n])].map(([k, t, n]) => `<button type="button" aria-pressed="${(lot || 'ALL') === k}"${(lot || 'ALL') === k ? ' class="is-on"' : ''}>${esc(t)} <b>${formatQuantity(n)}</b></button>`).join('')}</div>`
    : '<p class="t7skm-nolot">Sản phẩm không quản lý theo lô.</p>';
  const showVal = state !== 'staff' && state !== 'empty';
  const cell = (k, val, cls = '', pre = '') => `<div><dt>${k}</dt><dd class="t7-mono${val ? cls : ''}">${val ? pre : ''}${formatQuantity(val)}</dd></div>`;
  const strip = `<dl class="t7skm-strip${showVal ? '' : ' is-solo'}">${cell('Đầu kỳ', c.opening)}${cell('Nhập', c.in, ' is-in', '+')}${cell('Xuất', c.out, ' is-out', '−')}${cell('Cuối kỳ', c.closing)}</dl>`;
  const value = showVal ? `<p class="t7skm-val"><span>Giá trị cuối kỳ</span><b class="t7-mono">${money(lot ? 70 * 185000 : CARD_LINES[id].value)}</b></p>` : '';
  const edge = (t, n) => `<li class="t7skm-edge"><span>${t}</span><b class="t7-mono">${esc(qty(n, p.uom))}</b></li>`;
  const row = (r) => `<li role="button"><div class="t7skm-t"><b>${esc(cardTitle(r))}</b><span><span class="t7-mono">${r.date.slice(0, 5)}</span> · ${esc(r.doc)}</span><span>${esc([tracked && r.lotCode ? `Lô ${r.lotCode}` : '', r.actor].filter(Boolean).join(' · '))}</span></div>
    <div class="t7skm-n"><b class="t7-mono ${r.delta > 0 ? 'is-in' : 'is-out'}">${signedQty(r.delta)}</b><small class="t7-mono">Tồn ${formatQuantity(r.balance)}</small></div>${icon('chevronRight')}</li>`;
  const list = c.rows.length ? `<ul class="t7skm-group">${edge('Tồn đầu kỳ', c.opening)}${c.rows.map(row).join('')}${edge('Tồn cuối kỳ', c.closing)}</ul>`
    : `<div class="t7skm-empty">${invEmpty({ title: 'Không có biến động trong kỳ', desc: 'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.', action: lot ? 'Xem tất cả' : 'Xem tháng trước', fill: false })}</div>`;
  return `<div class="t7-page t7skm">${appBar('Thẻ kho', { subtitle, leading: back() })}<div class="t7skm-top"><div class="t7skm-prow">${period}${asof}</div>${chips}</div>
    <div class="t7-scroll t7skm-scroll">${strip}${value}${list}</div></div>`;
}
/** state: lots | lot-filter | no-lot | staff | empty | loading | error | denied (+ sheet Chọn kỳ ở main.js) */
export function stockCardPage(state, v) {
  const wide = v.width >= 1024;
  const id = state === 'no-lot' ? 'amx' : 'nob';
  const p = byId(id);
  const subtitle = state === 'loading' || state === 'error' || state === 'denied' ? '' : `${p.name} · ${p.code} · ${p.uom}`;
  const base = { title: 'Thẻ kho', subtitle };
  if (state === 'denied') return page(v, { ...base, body: center(invDenied('xem thẻ kho', 'Liên hệ chủ cửa hàng để được cấp quyền xem Kho.')) });
  if (!wide && ['lots', 'lot-filter', 'no-lot', 'staff', 'empty'].includes(state)) return mobileStockCard(state, id, p, subtitle);
  const bar = periodBar(LAST_MONTH, { asOf: state === 'loading' ? null : AS_OF });
  let content;
  if (state === 'loading') content = invLoading(['search', 'card', 'row', 'row']);
  else if (state === 'error') content = invEmpty({ title: 'Không tải được thẻ kho.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false });
  else {
    const lot = state === 'lot-filter' ? 'DH2507' : null;
    const c = stockCard(id, lot);
    if (state === 'empty') Object.assign(c, { in: 0, out: 0, closing: c.opening, rows: [] });
    const tracked = p.lotTracked;
    const chips = tracked ? filterChips([['ALL', 'Tất cả lô', CARD_LINES[id].lots.reduce((s, l) => s + l[2], 0)], ...CARD_LINES[id].lots.map(([code, , close]) => [code, `Lô ${code}`, close])], lot || 'ALL')
      : note('Sản phẩm không quản lý theo lô.');
    const strip = `<div class="t7rp-strip">${[['Đầu kỳ', c.opening], ['Nhập', c.in], ['Xuất', c.out], ['Cuối kỳ', c.closing]].map(([k, val]) => `<div><small>${k}</small><b class="t7-mono">${formatQuantity(val)}</b></div>`).join('')}</div>`;
    const value = state === 'staff' || state === 'empty' ? '' : `${gap(12)}${totalLine('Giá trị cuối kỳ', money(lot ? 70 * 185000 : CARD_LINES[id].value))}`;
    const head = `${chips}${gap(12)}${strip}${value}${gap(12)}`;
    let list;
    if (!c.rows.length) list = invEmpty({ title: 'Không có biến động trong kỳ', desc: 'Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.', action: lot ? 'Xem tất cả' : 'Xem tháng trước', fill: false });
    else if (wide) {
      const edge = (label, val) => ['', '', `<b class="t7rp-edge">${esc(label)}</b>`, ...(tracked ? [''] : []), '', '', num(formatQuantity(val), true)];
      list = table([{ label: 'Ngày nghiệp vụ' }, { label: 'Chứng từ' }, { label: 'Diễn giải' }, ...(tracked ? [{ label: 'Lô' }] : []), { label: 'Nhập', numeric: true }, { label: 'Xuất', numeric: true }, { label: 'Tồn', numeric: true }],
        [edge('Tồn đầu kỳ', c.opening), ...c.rows.map((r) => [num(r.date), num(r.doc), `<span class="t7-cell14">${esc(cardTitle(r))}</span>`, ...(tracked ? [`<span class="t7-cell14">${esc(r.lotCode || '—')}</span>`] : []),
          num(r.delta > 0 ? formatQuantity(r.delta) : ''), num(r.delta < 0 ? formatQuantity(-r.delta) : ''), num(formatQuantity(r.balance))]), edge('Tồn cuối kỳ', c.closing)], { cls: 't7-table--click' });
    } else {
      const edge = (label, val) => `<div class="t7rp-edgerow"><span>${esc(label)}</span><b class="t7-mono">${esc(qty(val, p.uom))}</b></div>`;
      list = `<div class="t7-stack8">${edge('Tồn đầu kỳ', c.opening)}${c.rows.map((r) => listRow({ title: `${cardTitle(r)} ${r.doc}`, subtitle: [r.date, tracked && r.lotCode ? `Lô ${r.lotCode}` : '', r.actor].filter(Boolean).join(' · '),
        trailing: `<span class="t7rp-delta"><b class="t7-mono">${signedQty(r.delta)}</b><small class="t7-mono">Tồn ${formatQuantity(r.balance)}</small></span>` })).join('')}${edge('Tồn cuối kỳ', c.closing)}</div>`;
    }
    content = `${head}${list}`;
  }
  return page(v, { ...base, body: scroll(`${bar}${gap(12)}${content}`) });
}

// ---------------------------------------------------------------- SCR-056 Chi tiết biến động
export const MOVES = {
  sale: { id: 'nob', lot: 'DH2509', kind: 'SALE', intent: 'SALE', doc: 'DH-261125-0047', delta: -13, before: 63, date: '25/11/2026', at: '25/11/2026 · 15:22', actor: BAO, value: -13 * 184000 },
  receipt: { id: 'nob', lot: 'DH2507', kind: 'RECEIPT', intent: 'RECEIPT', doc: 'PN-261128-02', delta: 70, before: 50, date: '28/11/2026', at: '28/11/2026 · 10:05', actor: HA, value: 70 * 188000 },
  count: { id: 'tylo', lot: 'TY2408', kind: 'COUNT_LOSS', intent: 'STOCKTAKE', reason: 'EXPIRED', doc: 'KK-261201-02', delta: -11, before: 11, date: '01/12/2026', at: '01/12/2026 · 08:30', actor: BAO, value: -11 * 74000 },
  staff: { id: 'amx', lot: null, kind: 'SALE', intent: 'SALE', doc: 'DH-261121-0040', delta: -9, before: 39, date: '21/11/2026', at: '21/11/2026 · 17:48', actor: HA, value: null },
};
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA2 "Thanh tồn" — CSS .t7mvm): app bar "Chi tiết biến động"; thẻ đầu diễn giải + chứng từ | ±sl đvt (đỏ giảm / xanh tăng);
 * thanh tồn — phần giữ nguyên đặc, phần đổi kẻ sọc (đỏ giảm / xanh tăng) + "Trước n · Sau n đvt"; nhóm iOS Sản phẩm · Lô (không lô: bỏ) · Ngày nghiệp vụ · Ghi nhận ·
 * Người thực hiện · Tác động giá trị (nhân viên: bỏ); dòng bấm "Mở phiếu gốc" + "chứng từ · đã hoàn tất" ›. Không thanh đáy.
 */
function mobileMovement(m, p) {
  const after = m.before + m.delta;
  const max = Math.max(m.before, after) || 1;
  const keep = Math.round((Math.min(m.before, after) / max) * 100);
  const dir = m.delta < 0 ? 'is-out' : 'is-in';
  const rows = [['Sản phẩm', esc(p.name), false], ...(p.lotTracked && m.lot ? [['Lô', m.lot, true]] : []), ['Ngày nghiệp vụ', m.date, true], ['Ghi nhận', m.at, true], ['Người thực hiện', esc(m.actor), false],
    ...(m.value == null ? [] : [['Tác động giá trị', signedMoney(m.value), true]])];
  const card = `<div class="t7mvm-card"><div class="t7mvm-ch"><div><b>${esc(movementLabel(m.kind, m.intent, m.reason))}</b><span class="t7-mono">${esc(m.doc)}</span></div><b class="t7-mono ${dir}">${signedQty(m.delta)} ${esc(p.uom)}</b></div>
    <div class="t7mvm-meter ${dir}" role="img" aria-label="Tồn từ ${m.before} thành ${after} ${esc(p.uom)}"><span style="width:${keep}%"></span><i style="width:${100 - keep}%"></i></div>
    <div class="t7mvm-mk"><span>Trước <b class="t7-mono">${formatQuantity(m.before)}</b></span><span>Sau <b class="t7-mono">${esc(qty(after, p.uom))}</b></span></div></div>`;
  const group = `<dl class="t7mvm-group">${rows.map(([k, val, mono]) => `<div><dt>${k}</dt><dd${mono ? ' class="t7-mono"' : ''}>${val}</dd></div>`).join('')}</dl>`;
  const link = `<ul class="t7mvm-link"><li role="button">${icon('box')}<div><b>Mở phiếu gốc</b><span class="t7-mono">${esc(m.doc)} · đã hoàn tất</span></div>${icon('chevronRight')}</li></ul>`;
  return `<div class="t7-page t7mvm">${appBar('Chi tiết biến động', { leading: back() })}<div class="t7-scroll t7mvm-scroll">${card}${group}${link}</div></div>`;
}
/** state: sale | count | receipt | staff | loading | error | denied */
export function movementDetailPage(state, v) {
  const wide = v.width >= 1024;
  const opts = { maxW: 960 };
  if (state === 'denied') return page(v, { ...opts, title: 'Chi tiết biến động', body: center(invDenied('xem chi tiết biến động', 'Liên hệ chủ cửa hàng để được cấp quyền xem Kho.')) });
  if (state === 'loading') return page(v, { ...opts, title: 'Chi tiết biến động', body: `<div class="t7-pad16">${invLoading(['heading', 'card', 'card'])}</div>` });
  if (state === 'error') return page(v, { ...opts, title: 'Chi tiết biến động', body: center(invEmpty({ title: 'Không tải được chi tiết biến động.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  const m = MOVES[state] || MOVES.sale;
  const p = byId(m.id);
  if (!wide) return mobileMovement(m, p);
  const after = m.before + m.delta;
  const label = movementLabel(m.kind, m.intent, m.reason);
  const quantity = kvTitled('Số lượng', [kvRow('Trước', qty(m.before, p.uom), { mono: true }), kvRow('Biến động', m.delta === 0 ? `0 ${p.uom}` : `${signedQty(m.delta)} ${p.uom}`, { mono: true }), kvRow('Sau', qty(after, p.uom), { mono: true }),
    ...(p.lotTracked && m.lot ? [kvRow('Lô', m.lot, { mono: true })] : [])]);
  const who = kvTitled('Thời gian và người thực hiện', [kvRow('Ngày nghiệp vụ', m.date, { mono: true }), kvRow('Ngày ghi nhận', m.at, { mono: true }), kvRow('Người thực hiện', m.actor)]);
  const value = m.value == null ? '' : `${gap(12)}${kvTitled('Giá trị', [kvRow('Tác động', signedMoney(m.value), { mono: true })])}`;
  const move = m.delta === 0 ? 'Tồn không đổi' : `${m.delta > 0 ? 'Tồn tăng' : 'Tồn giảm'} ${qty(Math.abs(m.delta), p.uom)}`;
  const items = [['checkCircle', m.doc, 'Giao dịch nguồn được hoàn tất'], ['info', 'Đã ghi nhận kho', m.at], ['edit', move, `Số dư sau biến động: ${qty(after, p.uom)}`]];
  const source = `<div class="t7rp-src"><h3 class="t7rp-srch">Nguồn</h3><div class="t7-card t7-card--pad">${items.map(([ic, t, d]) => `<div class="t7rp-tl"><i>${icon(ic)}</i><span><b>${esc(t)}</b><small>${esc(d)}</small></span></div>`).join('<hr class="t7-divider t7rp-tlhr">')}</div></div>`;
  const main = `${quantity}${gap(12)}${who}${value}`;
  const body = wide ? `<div class="t7-split75"><div class="t7-split75__main">${main}</div><div class="t7-split75__aside">${source}</div></div>` : `${main}${gap(12)}${source}`;
  const bottom = wide ? `<div class="t7-foot t7-foot--web">${button('Mở phiếu gốc')}</div>` : button('Mở phiếu gốc', { full: true });
  return page(v, { ...opts, title: `${label} ${m.doc}`, subtitle: `${p.name}${p.lotTracked && m.lot ? ` · Lô ${m.lot}` : ''}`, body: scroll(body), bottom });
}


