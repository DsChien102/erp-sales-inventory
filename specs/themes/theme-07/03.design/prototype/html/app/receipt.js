// Đợt 2 · Nhận hàng (G5-3, BJ-02 gộp BJ-03) — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/goods_receipt/{receipt_list_page, receipt_header_page, receipt_lines_page,
//   receipt_line_editor(_page), receipt_review_page, receipt_result_page, receipt_detail_page}.dart + widgets/*.dart, patterns/k4_result_page.dart
// Mọi route /warehouse/receipts/* nằm trong StoreShell (web thanh bên, bó 1120) nhưng ngoài nhánh tab → iPhone không thanh dưới.
// VPageScaffold: list / review / detail contentMaxWidth desktop 1200 (≥ 1120 nên kín cột); header / lines / editor / result mặc định 720.
import { adaptiveSheet, appBar, banner, button, esc, fieldDesc, fieldLabel, icon, input,
  invEmpty, invLoading, kvGroup, kvRow, listRow, scaffold, searchBar, skeleton, suffixText } from './ds.js';
import { money } from './data.js';

// ---------------------------------------------------------------- dữ liệu mẫu (nhà cung cấp, sản phẩm như prototype cũ / Theme 3)
export const SUPPLIERS = [
  { id: 'av', name: 'Công ty TNHH Thú y An Việt', code: 'NCC-0012' },
  { id: 'md', name: 'Đại lý Thuốc thú y Minh Dũng', code: 'NCC-0007' },
  { id: 'pn', name: 'Công ty CP Dược thú y Phương Nam', code: 'NCC-0021' },
  { id: 'le', name: 'Mua lẻ / khác', code: null },
];
export const RECEIPTS = [
  { id: 'r1', no: 'PN-261201-01', supplier: 'Công ty TNHH Thú y An Việt', lines: 3, lots: 2, total: 9845000, date: '01/12/2026', by: 'Phạm Thu Hà' },
  { id: 'r2', no: 'PN-261128-02', supplier: 'Đại lý Thuốc thú y Minh Dũng', lines: 2, lots: 2, total: 7460000, date: '28/11/2026', by: 'Phạm Thu Hà' },
  { id: 'r3', no: 'PN-261124-01', supplier: 'Công ty CP Dược thú y Phương Nam', lines: 1, lots: 0, total: 1488000, date: '24/11/2026', by: 'Lê Quốc Bảo' },
  { id: 'r4', no: 'PN-261120-03', supplier: 'Công ty TNHH Thú y An Việt', lines: 2, lots: 1, total: 4662000, date: '20/11/2026', by: 'Phạm Thu Hà' },
  { id: 'r5', no: 'PN-261115-01', supplier: 'Mua lẻ / khác', lines: 1, lots: 1, total: 1392000, date: '15/11/2026', by: 'Lê Quốc Bảo' },
];
const plain = (n) => Math.round(n).toLocaleString('de-DE');
const vnd = (n) => `${plain(n)} đ`;

/**
 * Dòng phiếu nháp. lots: [{code, exp, mfg, qty}] (qty gồm hàng tặng); paid = tổng − tặng. hint: ưu đãi NCC. rebate: chương trình đạt mốc mà dòng được tính vào.
 * Rà luồng 2026-12-06 (người dùng chốt): An Việt mỗi lúc chỉ một chương trình → phiếu An Việt chỉ có "Chiết khấu đạt mốc · An Việt 2026" (không giảm bậc, không tặng);
 * các ca giảm bậc / tặng của màn sửa dòng vẽ bằng NCC khác (EDITOR_CASES).
 */
const AV_REBATE = { kind: 'rebate', name: 'Chiết khấu đạt mốc · An Việt 2026', lines: ['Số lượng nhập lần này được tính vào tiến độ chương trình; giá mua không đổi.'] };
export const DRAFT_LINES = [
  { key: 'l1', name: 'Nobivac DHPPi', code: 'SP-000184', unit: 'hộp', lotTracked: true, expiryRequired: true, price: 180000, free: 0, tier: null, rebate: 'Chiết khấu đạt mốc · An Việt 2026',
    lots: [{ code: 'DH2602', exp: '28/02/2028', qty: 40 }, { code: 'DH2604', exp: '30/04/2028', qty: 20 }], hint: AV_REBATE },
  { key: 'l2', name: 'Amox 500', code: 'SP-000066', unit: 'hộp', lotTracked: false, price: 92000, free: 0, tier: null, rebate: 'Chiết khấu đạt mốc · An Việt 2026', lots: [{ code: '', exp: '', qty: 24 }], hint: AV_REBATE },
  { key: 'l3', name: 'Tylosin 20%', code: 'SP-000122', unit: 'lọ', lotTracked: true, expiryRequired: true, price: 70000, free: 0, tier: null, lots: [{ code: 'TY2610', exp: '', qty: 12 }], hint: null },
];
/** Ca ưu đãi của màn sửa dòng (SCR-084) — NCC khác An Việt. sup: id trong SUPPLIERS. */
export const EDITOR_CASES = {
  lots: { sup: 'pn', line: { key: 'e1', name: 'Frontline Plus chó 10–20kg', code: 'SP-000203', unit: 'tuýp', lotTracked: true, expiryRequired: true, price: 125000, free: 2, tier: null,
    lots: [{ code: 'FP2611', exp: '30/11/2028', qty: 12 }, { code: 'FP2612', exp: '31/12/2028', qty: 10 }], hint: { kind: 'free', name: 'Mua 10 tặng 1 Frontline · Phương Nam', lines: ['Tặng 2 tuýp (mua 10 tặng 1)'] } } },
  untracked: { sup: 'md', line: { key: 'e2', name: 'Amox 500', code: 'SP-000066', unit: 'hộp', lotTracked: false, price: 95000, free: 0, tier: 3, lots: [{ code: '', exp: '', qty: 120 }],
    hint: { kind: 'tier', name: 'Giảm theo bậc Amox · Minh Dũng', lines: ['Đang áp bậc từ 100: giảm 3%', 'Nhập thêm 180 hộp để được giảm 5%'] } } },
};
EDITOR_CASES['free-error'] = EDITOR_CASES.lots;
EDITOR_CASES['offer-loading'] = { sup: 'av', line: DRAFT_LINES[0] };
/**
 * PN-261201-01 (phiếu An Việt ghi sáng 01/12, trước 09:41 — đã có trong tồn, thẻ kho, báo cáo và tiến độ chương trình; mở từ danh sách): 3 dòng, 2 lô;
 * giá mua 9.588.000 + chi phí 257.000 = giá gốc 9.845.000 (khớp RECEIPTS r1). Rà luồng 2026-12-07 (người dùng chốt): Nobivac một lô DH2507, Royal Canin thay Amox (Amox 41 hộp không đổi).
 */
export const DETAIL_LINES = [
  { key: 'd1', name: 'Nobivac DHPPi', code: 'SP-000184', unit: 'hộp', lotTracked: true, expiryRequired: true, price: 180000, free: 0, tier: null, rebate: 'Chiết khấu đạt mốc · An Việt 2026',
    lots: [{ code: 'DH2507', exp: '30/11/2027', qty: 35 }] },
  { key: 'd2', name: 'Royal Canin Mini Adult 2kg', code: 'SP-000031', unit: 'gói', lotTracked: false, price: 342000, free: 0, tier: null, lots: [{ code: '', exp: '', qty: 9 }] },
  { key: 'd3', name: 'Tylosin 20%', code: 'SP-000122', unit: 'lọ', lotTracked: true, expiryRequired: true, price: 70000, free: 0, tier: null, lots: [{ code: 'TY2511', exp: '11/2027', qty: 3 }] },
];
export const DETAIL_COST = { freight: 257000, discount: 0 };
/** "Giảm 5% · tặng 2 hộp" / "Tính vào Chiết khấu đạt mốc · An Việt 2026" — dùng chung các bản. */
export const offerText = (l) => { const p = []; if (l.tier) p.push(`Giảm ${l.tier}%`); if (l.free) p.push(`tặng ${l.free} ${l.unit}`); if (l.rebate) p.push(`Tính vào ${l.rebate}`); return p.join(' · '); };
const totalQty = (l) => l.lots.reduce((s, x) => s + x.qty, 0);
const paidQty = (l) => totalQty(l) - l.free;
export const purchaseOf = (l) => { const g = paidQty(l) * l.price; return g - (l.tier ? Math.round(g * l.tier / 100) : 0); };
const tierOf = (l) => (l.tier ? Math.round(paidQty(l) * l.price * l.tier / 100) : 0);
/** lineInvalidReason (receipt_line_rules.dart) — rút gọn cho dữ liệu mẫu. */
export function invalidReason(l) {
  if (!l.lots.length || totalQty(l) === 0) return 'Nhập số lượng nhận.';
  if (l.lotTracked) for (const x of l.lots) {
    if (!x.code.trim()) return 'Nhập mã lô';
    if (l.expiryRequired && !x.exp.trim()) return 'Nhập hạn dùng';
  }
  if (!l.price) return 'Nhập giá mua';
  return null;
}
/** offerSummary: "Giảm 5% · tặng 2 hộp". */
const offerSummary = (l) => offerText(l) || null;
/** computeReceiptCost: phân bổ chi phí / chiết khấu theo giá mua dòng. */
export function costBreakdown(lines, freight, discount) {
  const purchaseTotal = lines.reduce((s, l) => s + purchaseOf(l), 0);
  const rows = lines.map((l) => {
    const p = purchaseOf(l); const share = purchaseTotal ? p / purchaseTotal : 0;
    const f = Math.round(freight * share); const d = Math.round(discount * share);
    return { l, purchase: p, tier: tierOf(l), freight: f, discount: d, landed: p + f - d, unit: (p + f - d) / totalQty(l) };
  });
  return { purchaseTotal, landedTotal: purchaseTotal + freight - discount, rows, tooLarge: discount > purchaseTotal + freight };
}

// ---------------------------------------------------------------- khung trang
const backArrow = (label = 'Quay lại') => `<button type="button" class="t7-appbar__back" aria-label="${esc(label)}">${icon('arrowLeft')}</button>`;
const backChevron = () => `<button type="button" class="t7-appbar__back" aria-label="Quay lại">${icon('chevronLeft')}</button>`;
/** VPageScaffold với contentMaxWidth tuỳ trang (desktop 1200 hoặc mặc định 720). */
function page(v, { title, subtitle = '', leading = '', actions = '', body, wide1200 = false, fabHtml = '', bottom = '' }) {
  const w = v.width >= 1024 ? Math.min(1120, v.width - 84) : v.width;
  const html = scaffold({ appbar: appBar(title, { subtitle, leading, actions }), body, placeWidth: w, windowWidth: v.width, fabHtml, bottomBar: bottom });
  return wide1200 && v.width >= 1024 ? html.replace(/max-width:720px/g, 'max-width:1200px') : html;
}
const scroll = (inner) => `<div class="t7-scroll t7-pad16">${inner}</div>`;
const mono = (t) => `<span class="t7-mono">${esc(t)}</span>`;

// ---------------------------------------------------------------- SCR-007 danh sách phiếu nhận
function recordCard(r) {
  return `<div class="t7-card t7-card--pad t7rc-card"><b class="t7rc-l">${esc(r.no)} · ${esc(r.supplier)}</b><span class="t7rc-s">${r.lines} dòng${r.lots ? ` (${r.lots} lô)` : ' (không theo lô)'}</span><b class="t7rc-amt">${vnd(r.total)}</b><small class="t7rc-c">${esc(r.date)} · ${esc(r.by)}</small></div>`;
}
function recordTable(rows) {
  const h = ['Số phiếu', 'Nhà cung cấp', 'Dòng / Lô', 'Tổng giá gốc', 'Ngày nhận', 'Người nhận'];
  return `<table class="t7rc-table"><thead><tr>${h.map((x, i) => `<th${i === 3 ? ' class="is-num"' : ''}>${x}</th>`).join('')}</tr></thead><tbody>${rows.map((r) => `<tr><td><b>${esc(r.no)}</b></td><td>${esc(r.supplier)}</td><td>${r.lines} dòng / ${r.lots ? `${r.lots} lô` : 'không theo lô'}</td><td class="is-num"><b class="t7rc-amt">${vnd(r.total)}</b></td><td>${esc(r.date)}</td><td>${esc(r.by)}</td></tr>`).join('')}</tbody></table>`;
}
/** state: loaded | supplier | search | no-result | empty | loading | error */
export function receiptListPage(state, v) {
  if (v.width < 1024) return mobileReceiptList(state);
  const sup = state === 'supplier' ? SUPPLIERS[0] : null;
  let rows = RECEIPTS;
  if (sup) rows = rows.filter((r) => r.supplier === sup.name);
  if (state === 'search') rows = rows.filter((r) => r.no.includes('1128'));
  if (state === 'no-result') rows = [];
  const dropdown = `<span class="t7rc-dd">${esc(sup ? sup.name : 'Tất cả NCC')}${icon('chevronDown')}</span>`;
  const head = `<div class="t7rc-filter">${searchBar({ hint: 'Tìm theo số phiếu, chứng từ, NCC...', value: state === 'search' ? '1128' : state === 'no-result' ? 'xyz' : '' })}${dropdown}</div><i class="t7-gap" style="height:16px"></i>`;
  let content;
  if (state === 'loading') content = '<div class="t7rc-center"><span class="t7-spin t7-spin--material"></span></div>';
  else if (state === 'error') content = `<div class="t7rc-center"><p class="t7-body14">Không tải được danh sách phiếu nhận.</p><i class="t7-gap" style="height:8px"></i>${button('Thử lại', { size: 'small' })}</div>`;
  else if (state === 'empty') content = '<div class="t7rc-center t7rc-center--32"><p class="t7-body14">Chưa có phiếu nhận hàng nào.</p></div>';
  else if (!rows.length) content = '<div class="t7rc-center t7rc-center--32"><p class="t7-body14">Không tìm thấy phiếu nhận phù hợp.</p></div>';
  else content = v.width >= 900 ? recordTable(rows) : `<div class="t7-stack8">${rows.map(recordCard).join('')}</div>`;
  const fab = `<button type="button" class="t7rc-fab">${icon('plus')}<span>Nhận hàng</span></button>`;
  return page(v, {
    title: 'Phiếu nhận hàng', subtitle: sup ? `Nhà cung cấp: ${sup.name}` : '', leading: backArrow('Quay về Kho'),
    actions: `<span class="t7rc-act">${button('Nhận hàng', { size: 'small' })}</span>`, wide1200: true,
    body: scroll(`${state === 'empty' ? `<div class="t7rc-filter">${searchBar({ hint: 'Tìm theo số phiếu, chứng từ, NCC...' })}</div><i class="t7-gap" style="height:16px"></i>` : head}${content}`), fabHtml: fab,
  });
}

/**
 * SCR-007 iPhone (chốt Impeccable Live 2026-12-04, PA3 "Sổ nhận hàng"). App bar "Phiếu nhận hàng" (+ phụ đề "Nhà cung cấp: …" khi lọc)
 * + nút tròn xanh "+" (Nhận hàng) — bỏ nút nổi. Dải trắng: chỉ ô tìm nền xám (người dùng bỏ bộ lọc NCC; lọc theo NCC chỉ khi mở từ hồ sơ NCC).
 * Tên NCC rút gọn (bỏ "Công ty TNHH / CP", "Đại lý").
 * Câu "n phiếu · mới nhất trước"; danh sách liền hết bề ngang: ô ngày (ngày mono 17 + "Th12") · NCC (tên rút gọn) / số phiếu mono / "n dòng · n lô · người nhận" · tổng mono.
 */
const shortSupplier = (s) => s.replace(/^Công ty (TNHH|CP) /, '').replace(/^Đại lý /, '');
function mobileReceiptList(state) {
  const sup = state === 'supplier' ? SUPPLIERS[0] : null;
  let rows = RECEIPTS;
  if (sup) rows = rows.filter((r) => r.supplier === sup.name);
  if (state === 'search') rows = rows.filter((r) => r.no.includes('1128'));
  if (state === 'no-result') rows = [];
  const query = state === 'search' ? '1128' : state === 'no-result' ? 'xyz' : '';
  const clear = query ? `<button type="button" class="t7rcm-clear" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '';
  const tools = `<div class="t7rcm-tools"><label class="t7rcm-search">${icon('search')}<input type="search" value="${esc(query)}" placeholder="Số phiếu, chứng từ, nhà cung cấp">${clear}</label></div>`;
  const msg = (t, extra = '') => `<div class="t7rcm-msg"><p>${esc(t)}</p>${extra}</div>`;
  let content;
  if (state === 'loading') content = '<div class="t7rcm-msg"><span class="t7-spin t7-spin--material"></span></div>';
  else if (state === 'error') content = msg('Không tải được danh sách phiếu nhận.', button('Thử lại', { size: 'small' }));
  else if (state === 'empty') content = msg('Chưa có phiếu nhận hàng nào.');
  else if (!rows.length) content = msg('Không tìm thấy phiếu nhận phù hợp.');
  else content = `<p class="t7rcm-cap">${rows.length} phiếu · mới nhất trước</p><ul class="t7rcm-list">${rows.map((r) => `<li role="button"><span class="t7rcm-date"><b class="t7-mono">${r.date.slice(0, 2)}</b><small>Th${+r.date.slice(3, 5)}</small></span>
      <div class="t7rcm-txt"><b>${esc(shortSupplier(r.supplier))}</b><span class="t7-mono">${esc(r.no)}</span><span>${r.lines} dòng · ${r.lots ? `${r.lots} lô` : 'không theo lô'} · ${esc(r.by)}</span></div>
      <b class="t7rcm-amt t7-mono">${vnd(r.total)}</b></li>`).join('')}</ul>`;
  const add = `<button type="button" class="t7rcm-add" aria-label="Nhận hàng">${icon('plus')}</button>`;
  return `<div class="t7-page t7rcm">${appBar('Phiếu nhận hàng', { subtitle: sup ? `Nhà cung cấp: ${sup.name}` : '', leading: backArrow('Quay về Kho'), actions: add })}
    ${tools}<div class="t7-scroll t7rcm-scroll">${content}</div></div>`;
}

// ---------------------------------------------------------------- SCR-008 thông tin nhận hàng
const pickerInput = (value, hint, { error = false } = {}) => `<span class="t7-input t7rc-picker${error ? ' is-invalid' : ''}"><input type="text" readonly value="${esc(value)}" placeholder="${esc(hint)}"><i class="t7rc-drop">${icon('chevronDown')}</i></span>`;
/** state: empty | supplier-error | filled | loading | load-failed | discard */
export function receiptHeaderPage(state, v) {
  if (state === 'loading') return `<div class="t7-page"><div class="t7-scroll t7-vcenter t7-pad16">${invLoading()}</div></div>`;
  if (state === 'load-failed') return `<div class="t7-page"><div class="t7-scroll t7-vcenter">${invEmpty({ title: 'Không thể tải dữ liệu', desc: 'Vui lòng kiểm tra lại kết nối và thử lại.', action: 'Thử lại', fill: false })}</div></div>`;
  const filled = state === 'filled' || state === 'discard';
  const s = SUPPLIERS[0];
  const body = `
    <div class="t7-field${state === 'supplier-error' ? ' is-invalid' : ''}">${fieldLabel('Nhà cung cấp', true)}${pickerInput(filled ? `${s.name} (${s.code})` : '', 'Chọn nhà cung cấp', { error: state === 'supplier-error' })}${state === 'supplier-error' ? '<span class="t7-error">Chọn nhà cung cấp trong danh sách.</span>' : ''}</div>
    <i class="t7-gap" style="height:16px"></i>
    <div class="t7-field">${fieldLabel('Số chứng từ')}${input({ value: filled ? 'HĐ 0001523' : '', hint: 'VD: HĐ 0001523' })}${fieldDesc('Số hoá đơn hoặc phiếu giao hàng từ nhà cung cấp (nếu có).')}</div>
    <i class="t7-gap" style="height:24px"></i>${button('Tiếp tục', { full: true })}`;
  return page(v, { title: 'Thông tin nhận hàng', leading: backArrow(), body: scroll(body) });
}
/** Sheet "Bỏ phiếu đang lập?" (showVAdaptiveSheet). */
export const discardSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all"><p class="t7-body2 t7rc-dark">Thông tin và các dòng hàng đã nhập sẽ mất.</p><i class="t7-gap" style="height:16px"></i>${button('Bỏ phiếu', { tone: 'danger', full: true })}<i class="t7-gap" style="height:8px"></i>${button('Ở lại', { variant: 'secondary', full: true })}</div>`, { title: 'Bỏ phiếu đang lập?' });
/** Sheet chọn nhà cung cấp. */
export const supplierSheet = (w) => adaptiveSheet(w, `<div class="t7rc-sheetlist">${SUPPLIERS.map((s, i) => listRow({ title: s.name, subtitle: s.code ? `Mã: ${s.code}` : '', nav: false, trailing: i === 0 ? `<i class="t7rc-ok">${icon('check')}</i>` : '' })).join('')}</div>`, { title: 'Chọn nhà cung cấp' });

// ---------------------------------------------------------------- SCR-009 hàng thực nhận + SCR-084 chi tiết dòng
function lineRow(l, selected) {
  const reason = invalidReason(l);
  const sub = offerSummary(l);
  return `<div class="t7rc-line${selected ? ' is-selected' : ''}${reason ? ' is-todo' : ''}"><div class="t7rc-line__top"><span><b>${esc(l.name)}</b><small>${esc(l.code)} · ${esc(l.unit)}</small></span><span class="t7rc-line__r"><b>${totalQty(l)} ${esc(l.unit)}</b><span class="t7-mono">${money(purchaseOf(l))}</span></span></div>${sub ? `<small class="t7rc-line__s">${esc(sub)}</small>` : ''}${reason ? `<small class="t7rc-line__w">${esc(reason)}</small>` : ''}</div>`;
}
const productSearch = () => `<span class="t7-input t7rc-psearch"><i>${icon('search')}</i><input type="text" readonly placeholder="Tìm tên, mã sản phẩm hoặc mã vạch"><i class="t7rc-drop">${icon('chevronDown')}</i></span>`;
const reasonFooter = (label, reason) => `<div class="t7rc-rfoot">${reason ? `<p>${esc(reason)}</p>` : ''}${button(label, { full: true, disabled: !!reason })}</div>`;

/** ReceiptLineEditor. expand: mã lô đang mở; err: lỗi ưu đãi. */
export function lineEditor(l, { expand = 0, hintsLoading = false, freeError = false } = {}) {
  const reason = invalidReason(l);
  const lots = l.lotTracked
    ? `<p class="t7rc-sub">Các lô thực nhận</p><i class="t7-gap" style="height:8px"></i>${l.lots.map((x, i) => {
      const parts = [x.code || `Lô ${i + 1}`]; if (x.exp) parts.push(`HSD ${x.exp}`); parts.push(x.qty ? `${x.qty} ${l.unit}` : 'Chưa hoàn tất');
      const open = i === expand;
      return `<div class="t7rc-lot${open ? ' is-open' : ''}"><div class="t7rc-lot__h"><b>${esc(parts.join(' · '))}</b>${icon(open ? 'chevronUp' : 'chevronDown')}</div>${open ? `<hr class="t7-divider"><div class="t7rc-lot__b">
        <div class="t7-field">${fieldLabel('Mã lô', true)}${input({ value: x.code, hint: 'Nhập mã trên bao bì' })}</div><i class="t7-gap" style="height:12px"></i>
        <div class="t7-field${l.expiryRequired && !x.exp ? '' : ''}">${fieldLabel('Hạn dùng', !!l.expiryRequired)}${input({ value: x.exp, hint: 'dd/mm/yyyy' })}${fieldDesc('Ghi như trên bao bì: ngày/tháng/năm, tháng/năm hoặc năm')}</div><i class="t7-gap" style="height:12px"></i>
        ${button('Thêm ngày sản xuất', { variant: 'tertiary' })}<i class="t7-gap" style="height:12px"></i>
        <div class="t7-field">${fieldLabel('Số lượng nhận', true)}${input({ value: x.qty ? String(x.qty) : '', suffix: suffixText(l.unit) })}</div>
        ${l.lots.length > 1 ? `<i class="t7-gap" style="height:12px"></i><div class="t7-start">${button('Xóa lô', { variant: 'tertiary', tone: 'danger' })}</div>` : ''}</div>` : ''}</div><i class="t7-gap" style="height:8px"></i>`;
    }).join('')}${button('Thêm lô khác', { variant: 'secondary', size: 'small', full: true })}`
    : `<div class="t7-field">${fieldLabel('Số lượng nhận', true)}${input({ value: String(totalQty(l)), suffix: suffixText(l.unit) })}</div>`;
  const offer = `<p class="t7rc-sub">Ưu đãi nhà cung cấp</p><i class="t7-gap" style="height:8px"></i>
    ${hintsLoading ? `${skeleton(48, { radius: 12 })}<i class="t7-gap" style="height:8px"></i>` : l.hint ? `${banner('info', l.hint.name, l.hint.lines.join('\n'))}<i class="t7-gap" style="height:8px"></i>` : ''}
    ${l.hint?.kind === 'tier' ? `<div class="t7-field">${fieldLabel('% giảm theo bậc')}${input({ value: String(l.tier ?? ''), suffix: suffixText('%') })}</div><i class="t7-gap" style="height:8px"></i>` : ''}
    <div class="t7-field${freeError ? ' is-invalid' : ''}">${fieldLabel('SL tặng')}${input({ value: String(freeError ? totalQty(l) : l.free), suffix: suffixText(l.unit), invalid: freeError })}${freeError ? '<span class="t7-error">SL tặng phải nhỏ hơn số lượng nhận</span>' : fieldDesc('Gồm trong số lượng nhận ở trên.')}</div>`;
  return `<div class="t7rc-editor">
    <div class="t7-card t7rc-pcard"><i class="t7rc-pic">${icon('mInventory')}</i><span><b>${esc(l.name)}</b><small>${esc(l.code)} · ${esc(l.unit)}</small><button type="button" class="t7rc-link">So sánh nhà cung cấp</button></span><span class="t7-chip t7-chip--neutral t7rc-chip">Đã chọn</span></div>
    <i class="t7-gap" style="height:16px"></i>${lots}
    <i class="t7-gap" style="height:16px"></i><div class="t7-field">${fieldLabel(`Giá mua / ${l.unit}`, true)}<span class="t7-input t7-input--mono"><input type="text" value="${l.price ? plain(l.price) : ''}">${suffixText('đ')}</span>${fieldDesc('Theo hoá đơn, đã gồm VAT.')}</div>
    <i class="t7-gap" style="height:16px"></i>${offer}
    <i class="t7-gap" style="height:16px"></i><div class="t7-card t7rc-sum">${kvRow('Tổng nhận', `${totalQty(l)} ${l.unit}`, { mono: true })}${kvRow('Thành tiền', money(purchaseOf(l)), { mono: true, strong: true })}</div>
    <i class="t7-gap" style="height:16px"></i><div class="t7rc-center0">${button('Xóa khỏi lần nhận', { variant: 'link', tone: 'danger' })}</div>
    <i class="t7-gap" style="height:16px"></i>${reasonFooter('Xong', reason)}</div>`;
}

export const LINE_SETS = {
  first: [{ ...DRAFT_LINES[2], lots: [{ code: '', exp: '', qty: 0 }], price: 0 }],
  several: DRAFT_LINES,
  done: DRAFT_LINES.map((l) => (l.key === 'l3' ? { ...l, lots: [{ code: 'TY2610', exp: '31/10/2028', qty: 12 }] } : l)),
  empty: [],
};
const subtitleOf = () => `${SUPPLIERS[0].name} · HĐ 0001523`;

/** SCR-009. state: first | several | done | empty. Web: K7Split 5 | 7 trong cột 720, cột phải = trình sửa dòng đang chọn. */
export function receiptLinesPage(state, v) {
  const lines = LINE_SETS[state] || LINE_SETS.several;
  const wide = v.width >= 1024;
  const todo = lines.filter((l) => invalidReason(l)).length;
  const reason = !lines.length ? 'Thêm ít nhất một mặt hàng' : todo ? `Còn ${todo} mặt hàng chưa xử lý` : '';
  const sel = lines.find((l) => invalidReason(l)) || lines[0];
  const list = `${productSearch()}<i class="t7-gap" style="height:12px"></i>
    ${lines.length ? `<div class="t7-stack8">${lines.map((l) => lineRow(l, wide && l === sel)).join('')}</div>` : '<p class="t7-body2 t7rc-dark t7-center t7rc-empty">Chưa có mặt hàng nào. Tìm sản phẩm ở trên để thêm.</p>'}
    <i class="t7-gap" style="height:16px"></i>${reasonFooter('Tiếp tục', reason)}`;
  if (!wide) return page(v, { title: 'Hàng thực nhận', subtitle: subtitleOf(), leading: backChevron(), body: scroll(list) });
  const aside = sel ? `<div class="t7rc-aside"><p class="t7rc-aside__h">Chi tiết hàng thực nhận</p><hr class="t7-divider"><div class="t7rc-aside__b">${lineEditor(sel)}</div></div>` : '<div class="t7rc-center"><p class="t7-body14">Chọn mặt hàng bên trái để chỉnh sửa.</p></div>';
  return page(v, { title: 'Hàng thực nhận', subtitle: subtitleOf(), leading: backChevron(), body: `<div class="t7-pad16 t7rc-split"><div class="t7rc-split__a">${list}</div><div class="t7rc-split__b">${aside}</div></div>` });
}

/** SCR-084 (iPhone: trang riêng; web: cột phải của SCR-009). state: lots | untracked | offer-loading | free-error | incomplete */
export function receiptEditorPage(state, v) {
  if (v.width >= 1024) return receiptLinesPage(state === 'incomplete' ? 'first' : 'several', v);
  const l = state === 'incomplete' ? LINE_SETS.first[0] : EDITOR_CASES[state].line;
  return page(v, { title: 'Chi tiết hàng thực nhận', leading: backChevron(), body: `<div class="t7-scroll">${lineEditor(l, { hintsLoading: state === 'offer-loading', freeError: state === 'free-error' })}</div>` });
}
/** Sheet chọn sản phẩm / đơn vị (showVAdaptiveSheet). */
export const productSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all">${input({ hint: 'Tìm tên, mã sản phẩm hoặc mã vạch', prefix: `<i class="t7rc-pfx">${icon('search')}</i>` })}<i class="t7-gap" style="height:12px"></i>
  ${[['Nobivac DHPPi', 'SP-000184 · hộp, lọ'], ['Amox 500', 'SP-000066 · hộp, vỉ'], ['Tylosin 20%', 'SP-000122 · lọ'], ['Frontline Plus chó 10–20kg', 'SP-000203 · tuýp, hộp']].map(([t, s]) => listRow({ title: t, subtitle: s, lead: 'box' })).join('')}</div>`, { title: 'Chọn sản phẩm' });
export const unitSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all">${listRow({ title: 'hộp', subtitle: 'Đơn vị cơ sở' })}${listRow({ title: 'thùng', subtitle: 'Hệ số: 20' })}</div>`, { title: 'Chọn đơn vị nhập' });

// ---------------------------------------------------------------- SCR-010 rà soát
function allocation(b, wide) {
  const strip = `<div class="t7rc-strip">${[['Giá mua', b.purchaseTotal], ['Chi phí (+)', FREIGHT], ['Chiết khấu (-)', DISCOUNT], ['Giá gốc (=)', b.landedTotal]].map(([k, val]) => `<div><small>${k}</small><b class="t7-mono">${vnd(val)}</b></div>`).join('')}</div>`;
  const table = wide
    ? `<table class="t7rc-table t7rc-alloc"><thead><tr>${['Mặt hàng', 'Giá mua', 'Giảm bậc', 'Chi phí', 'Chiết khấu', 'Giá gốc', 'Đơn giá gốc'].map((h, i) => `<th${i ? ' class="is-num"' : ''}>${h}</th>`).join('')}</tr></thead><tbody>${b.rows.map((r) => `<tr><td>${esc(r.l.name)} (${esc(r.l.unit)})</td><td class="is-num">${vnd(r.purchase)}</td><td class="is-num">${r.tier ? `-${vnd(r.tier)}` : '-'}</td><td class="is-num">+${vnd(r.freight)}</td><td class="is-num">-${vnd(r.discount)}</td><td class="is-num"><b>${vnd(r.landed)}</b></td><td class="is-num">${vnd(r.unit)}/${esc(r.l.unit)}</td></tr>`).join('')}</tbody></table>`
    : b.rows.map((r) => `<div class="t7-card t7rc-allocc"><b>${esc(r.l.name)} (${esc(r.l.unit)})</b>${kvRow('Giá mua', vnd(r.purchase))}${r.tier ? kvRow('Giảm bậc', `-${vnd(r.tier)}`) : ''}${kvRow('Chi phí (+)', `+${vnd(r.freight)}`)}${kvRow('Chiết khấu (-)', `-${vnd(r.discount)}`)}${kvRow('Giá gốc', vnd(r.landed), { strong: true })}${kvRow('Đơn giá gốc', `${vnd(r.unit)}/${r.l.unit}`)}</div>`).join('<i class="t7-gap" style="height:8px"></i>');
  return `${strip}${b.tooLarge ? '<i class="t7-gap" style="height:8px"></i><p class="t7-small t7-small--danger">Chiết khấu không được lớn hơn tổng giá mua và chi phí</p>' : ''}<i class="t7-gap" style="height:16px"></i>${table}`;
}
let FREIGHT = 300000; let DISCOUNT = 150000;
/** state: default | attention | network-error | discount-too-large | submitting */
export function receiptReviewPage(state, v) {
  const lines = LINE_SETS.done;
  FREIGHT = 300000; DISCOUNT = state === 'discount-too-large' ? 99000000 : 150000;
  const b = costBreakdown(lines, FREIGHT, DISCOUNT);
  const banners = [
    state === 'attention' ? banner('info', 'Ưu đãi đã cập nhật', 'Nobivac DHPPi giờ được tính vào "Chiết khấu đạt mốc · An Việt 2026" (không đổi giá mua).') : '',
    state === 'network-error' ? banner('error', 'Chưa ghi nhận được do mất kết nối.', '', { footer: button('Thử lại', { size: 'small' }) }) : '',
  ].filter(Boolean).map((x) => `${x}<i class="t7-gap" style="height:8px"></i>`).join('');
  const cards = lines.map((l) => `<div class="t7-card t7-card--pad t7rc-rline"><span><b>${esc(l.name)}</b><small>${totalQty(l)} ${esc(l.unit)} · ${l.lots.length} lô</small>${offerSummary(l) ? `<small class="t7rc-brand">${esc(offerSummary(l))}</small>` : ''}</span>${icon('chevronRight')}</div>`).join('<i class="t7-gap" style="height:8px"></i>');
  const money2 = (label, val, key) => `<div class="t7rc-mf"><b class="t7rc-lbl">${label}</b><span class="t7-input"><input type="text" value="${val}" data-k="${key}">${suffixText('đ')}</span></div>`;
  const body = `${banners}<h3 class="t7-h4">Hàng thực nhận (${lines.length})</h3><i class="t7-gap" style="height:8px"></i>${cards}
    <i class="t7-gap" style="height:16px"></i><h3 class="t7-h4">Chi phí &amp; Chiết khấu</h3><i class="t7-gap" style="height:8px"></i>
    <div class="t7rc-row2">${money2('Chi phí thu mua', FREIGHT, 'f')}${money2('Chiết khấu thương mại', DISCOUNT, 'd')}</div>
    <i class="t7-gap" style="height:16px"></i><h3 class="t7-h4">Phân bổ giá gốc</h3><i class="t7-gap" style="height:8px"></i>${allocation(b, v.width >= 900)}
    <i class="t7-gap" style="height:24px"></i>${button('Ghi nhận', { cls: 't7-btn--lg', loading: state === 'submitting', disabled: b.tooLarge })}<i class="t7-gap" style="height:32px"></i>`;
  return page(v, { title: 'Rà soát nhận hàng', subtitle: subtitleOf(), leading: backChevron(), wide1200: true, body: scroll(body) });
}
/** Sheet chi tiết dòng ở rà soát (receipt_line_sheet.dart). */
export function reviewLineSheet(w) {
  const l = DRAFT_LINES[0];
  const body = `<div class="t7-pad16all"><b class="t7-h4">${esc(l.name)}</b><p class="t7-small">Mã: ${esc(l.code)} · ĐVT: ${esc(l.unit)}</p><i class="t7-gap" style="height:12px"></i>
    <div class="t7-card">${kvRow('Đơn giá mua', vnd(l.price))}${kvRow('SL thanh toán', `${paidQty(l)} ${l.unit}`)}${kvRow('Tổng nhận', `${totalQty(l)} ${l.unit}`)}${kvRow(`Giảm bậc (${l.tier}%)`, `-${vnd(tierOf(l))}`)}${kvRow('Thành tiền mua', vnd(purchaseOf(l)))}</div>
    <i class="t7-gap" style="height:12px"></i><b class="t7-h4">Chi tiết lô (${l.lots.length})</b><i class="t7-gap" style="height:8px"></i>
    ${l.lots.map((x) => `<div class="t7-card">${kvRow('Mã lô', x.code)}${kvRow('Số lượng', `${x.qty} ${l.unit}`)}${kvRow('Hạn sử dụng', x.exp)}</div>`).join('<i class="t7-gap" style="height:8px"></i>')}
    <i class="t7-gap" style="height:16px"></i>${button('Đóng', { variant: 'secondary', full: true })}</div>`;
  return adaptiveSheet(w, body, { title: 'Chi tiết dòng hàng' });
}

// ---------------------------------------------------------------- SCR-012 kết quả (K4ResultPage)
/** state: success | reached */
export function receiptResultPage(state, v) {
  const facts = [kvRow('Số phiếu', 'PN-261201-02', { mono: true }), kvRow('Nhà cung cấp', SUPPLIERS[0].name), kvRow('Số chứng từ', 'HĐ 0001523'), kvRow('Người nhận', 'Phạm Thu Hà'), kvRow('Ngày nhập', '01/12/2026'), kvRow('Số dòng hàng', '3 dòng (3 lô)'), kvRow('Tổng giá gốc', vnd(costBreakdown(LINE_SETS.done, 300000, 150000).landedTotal), { strong: true }),
    ...(state === 'reached' ? [kvRow('Chương trình đạt mốc', 'Chiết khấu đạt mốc · An Việt 2026', { strong: true })] : []),
    kvRow('Nobivac DHPPi', '120 → 180 hộp', { mono: true }), kvRow('Amox 500', '41 → 65 hộp', { mono: true }), kvRow('Tylosin 20%', '14 → 26 lọ', { mono: true })];
  const wide = v.width >= 1024;
  const next = wide ? `<div class="t7-foot t7-foot--web">${button('Xem tồn kho', { variant: 'secondary' })}${button('Nhận tiếp')}</div>` : `<div class="t7-row2 t7-row2--8">${button('Xem tồn kho', { variant: 'secondary', full: true })}${button('Nhận tiếp', { full: true })}</div>`;
  const body = `<i class="t7-gap" style="height:16px"></i><div class="t7rc-k4icon">${icon('checkCircle')}</div><i class="t7-gap" style="height:12px"></i>
    <h2 class="t7rc-k4t">Ghi nhận hàng thành công</h2><i class="t7-gap" style="height:4px"></i><p class="t7-body2 t7-center">Phiếu nhận đã được lưu vào hệ thống và tăng tồn kho.</p>
    <i class="t7-gap" style="height:16px"></i>${kvGroup(facts)}<i class="t7-gap" style="height:16px"></i><div class="t7rc-center0">${button('Xem phiếu PN-261201-02', { variant: 'link' })}</div><i class="t7-gap" style="height:16px"></i>${next}`;
  return page(v, { title: 'Kết quả nhận hàng', leading: backArrow(), body: scroll(body) });
}

// ---------------------------------------------------------------- xem phiếu đã ghi (receipt_detail_page.dart)
/** state: loaded | loading | not-found | error */
export function receiptDetailPage(state, v) {
  if (state !== 'loaded') {
    const msg = { loading: '<span class="t7-spin t7-spin--material"></span>', 'not-found': '<p class="t7-body14">Không tìm thấy phiếu nhận hàng.</p>', error: '<p class="t7-body14">Đã có lỗi xảy ra khi tải phiếu nhận.</p>' }[state];
    return page(v, { title: 'Phiếu nhận PN-261201-01', leading: backChevron(), body: `<div class="t7rc-center t7-grow">${msg}</div>` });
  }
  const lines = DETAIL_LINES; const b = costBreakdown(lines, DETAIL_COST.freight, DETAIL_COST.discount);
  const head = `<div class="t7-card">${kvRow('Số phiếu', 'PN-261201-01', { mono: true })}${kvRow('Nhà cung cấp', SUPPLIERS[0].name)}${kvRow('Số chứng từ NCC', 'HĐ 0001498')}${kvRow('Kho nhập', 'Kho chính')}${kvRow('Ngày nhập', '01/12/2026')}${kvRow('Người nhận', 'Phạm Thu Hà')}</div>`;
  const strip = `<div class="t7rc-strip">${[['Giá mua', b.purchaseTotal], ['Chi phí (+)', DETAIL_COST.freight], ['Chiết khấu (-)', DETAIL_COST.discount], ['Giá gốc (=)', b.landedTotal]].map(([k, val]) => `<div><small>${k}</small><b class="t7-mono">${vnd(val)}</b></div>`).join('')}</div>`;
  const cards = b.rows.map((r) => `<div class="t7-card t7-card--pad"><b class="t7-h4">${esc(r.l.name)} (${esc(r.l.unit)})</b><i class="t7-gap" style="height:4px"></i>
    ${kvRow('Số lượng mua', `${paidQty(r.l)} ${r.l.unit}`)}${r.l.free ? kvRow('Số lượng tặng', `${r.l.free} ${r.l.unit}`) : ''}${kvRow('Đơn giá mua', vnd(r.l.price))}${r.tier ? kvRow('Giảm bậc', `-${vnd(r.tier)}`) : ''}${kvRow('Thành tiền mua', vnd(r.purchase))}${kvRow('Chi phí phân bổ', `+${vnd(r.freight)}`)}${kvRow('Chiết khấu phân bổ', `-${vnd(r.discount)}`)}${kvRow('Giá gốc đã lưu', vnd(r.landed), { strong: true })}${kvRow('Đơn giá gốc', `${vnd(r.unit)}/${r.l.unit}`)}
    ${r.l.lotTracked ? `<i class="t7-gap" style="height:8px"></i><hr class="t7-divider"><i class="t7-gap" style="height:4px"></i><small class="t7rc-cap">Các lô (${r.l.lots.length}):</small>${r.l.lots.map((x) => `<div class="t7rc-lotrow"><span>${esc(x.code)}</span><span>${x.qty} ${esc(r.l.unit)}</span><span class="t7rc-brand">${vnd(r.landed * x.qty / totalQty(r.l))}</span></div>`).join('')}` : ''}</div>`).join('<i class="t7-gap" style="height:8px"></i>');
  const body = `${head}<i class="t7-gap" style="height:16px"></i>${strip}<i class="t7-gap" style="height:16px"></i><h3 class="t7-h4">Danh sách hàng nhận (${lines.length})</h3><i class="t7-gap" style="height:8px"></i>${cards}`;
  return page(v, { title: 'Phiếu nhận PN-261201-01', subtitle: `${SUPPLIERS[0].name} · HĐ: HĐ 0001498 · 01/12/2026`, leading: backArrow(), wide1200: true, body: scroll(body) });
}

