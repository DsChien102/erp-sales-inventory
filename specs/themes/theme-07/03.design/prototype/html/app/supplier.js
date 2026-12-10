// Đợt 5 · Chương trình NCC (G5-2b, G5-5b) — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/supplier_program/{program_list_page, program_row_below, program_filter_sheet, program_form_page,
//   program_tier_rows, program_product_picker_sheet, program_end_sheet, program_detail_page}.dart,
//   presentation/supplier_rebate/{projected_cost_section, recorded_rebate_section, rebate_record_page, rebate_allocation_view,
//   rebate_confirm_sheet, rebate_result_page, supplier_compare_page}.dart, logic/supplier_program/supplier_program_rules.dart, logic/supplier_rebate/rebate_rules.dart
// P1 danh sách · P2 tạo / sửa · P3 chi tiết · P4 ghi nhận chiết khấu (+ kết quả K4) · P5 so sánh NCC (/warehouse/stock/:id/suppliers).
// Mọi route nằm trong StoreShell (web thanh bên, bó 1120), ngoài nhánh tab (iPhone không thanh dưới).
// Khối "Chương trình ưu đãi" trên chi tiết NCC (supplier_programs_section.dart) thuộc trang đối tác Theme 3 — không vẽ ở đây.
import { closeBtn, mobileSwitch, mobileTabPage, VALUE_TABS } from './ds.js';
import { adaptiveSheet, appBar, badge, banner, button, checkbox, chip, datePicker, esc, fieldDesc, fieldLabel, filterChips, icon, input,
  invEmpty, invLoading, invLocked, invStale, kvGroup, kvRow, listRow, radio, scaffold, searchBar, select, suffixText, table, textArea } from './ds.js';
import { byId } from './data.js';
import { groupPlain } from './costing.js';

// ---------------------------------------------------------------- hàm thuần (supplier_program_rules.dart, rebate_rules.dart)
/** formatProgramQuantity: nghìn bằng dấu chấm, lẻ tối đa 3 chữ số sau dấu phẩy. */
export function formatProgramQuantity(q) {
  if (Number.isInteger(q)) return groupPlain(q);
  const [i, f] = q.toFixed(3).replace(/0+$/, '').split('.');
  return f ? `${groupPlain(Number(i))},${f}` : groupPlain(Number(i));
}
/** formatPercent: bỏ số 0 thừa, dấu phẩy thập phân. */
export const formatPercent = (p) => (Number.isInteger(p) ? String(p) : p.toFixed(2).replace(/0+$/, '').replace(/\.$/, '').replace('.', ','));
export const STATUS = { ACTIVE: ['Đang chạy', 'info'], REACHED: ['Đạt mốc', 'warning'], RECORDED: ['Đã ghi nhận', 'success'], ENDED: ['Kết thúc', 'neutral'] };
export const KIND_SHORT = { TIER: 'Giảm theo bậc', BXGY: 'Mua X tặng Y', REBATE: 'Chiết khấu đạt mốc' };
export const KIND_LONG = { TIER: 'Giảm giá theo bậc số lượng', BXGY: 'Mua X tặng Y', REBATE: 'Chiết khấu đạt mốc số lượng tích luỹ' };
/** programSummary(row). */
export function programSummary(r) {
  const u = r.uom ? ` ${r.uom}` : '';
  if (r.kind === 'TIER') return r.tiers.map(([q, p], i) => (i === 0 ? `Từ ${formatProgramQuantity(q)}${u} giảm ${formatPercent(p)}%` : `từ ${formatProgramQuantity(q)} giảm ${formatPercent(p)}%`)).join(' · ');
  if (r.kind === 'BXGY') return `Mua ${formatProgramQuantity(r.buy)} tặng ${formatProgramQuantity(r.free)}${u}`;
  return `Đạt ${formatProgramQuantity(r.target)}${u} giảm ${formatPercent(r.pct)}% tổng tiền mua`;
}
/** parseMoneyInput: bỏ khoảng trắng, dấu chấm, "đ". */
export const parseMoneyInput = (raw) => { const c = raw.replace(/[\s.đĐ]/g, ''); return c && /^[0-9]+$/.test(c) ? Number(c) : null; };
const vnd = (v) => (v == null ? '—' : `${groupPlain(v)} đ`);

// ---------------------------------------------------------------- dữ liệu mẫu
export const SUPPLIERS = { av: 'Công ty TNHH Thú y An Việt', md: 'Đại lý Thuốc thú y Minh Dũng', pn: 'Công ty CP Dược thú y Phương Nam', rcv: 'Royal Canin Việt Nam', vm: 'Công ty CP Vemedim' };
/** ProgramRow. receipts: [ngày, sl mua, tiền mua] (phiếu đã tính, loại 3). */
export const PROGRAMS = [
  { id: 'av-rebate', name: 'Chiết khấu đạt mốc · An Việt 2026', sup: 'av', kind: 'REBATE', status: 'REACHED', start: '01/09/2026', products: ['nob', 'amx'], uom: 'hộp', target: 300, pct: 3, progress: 312,
    receipts: [['15/09/2026', 150, 150 * 182000], ['12/10/2026', 62, 62 * 95000], ['20/10/2026', 65, 65 * 184000], ['01/12/2026', 35, 35 * 180000]], locked: true }, // Rà luồng 2026-12-07 (người dùng chốt): tính cả PN-261201-01 (Nobivac 35 hộp)
  { id: 'md-tier', name: 'Giảm theo bậc Amox · Minh Dũng', sup: 'md', kind: 'TIER', status: 'ACTIVE', start: '15/11/2026', products: ['amx'], uom: 'hộp', tiers: [[100, 3], [300, 5]], progress: 0, locked: false, note: 'Áp cho đơn đặt qua Zalo của đại lý.' },
  { id: 'pn-bxgy', name: 'Mua 10 tặng 1 Frontline', sup: 'pn', kind: 'BXGY', status: 'ACTIVE', start: '01/11/2026', products: ['fro'], uom: 'tuýp', buy: 10, free: 1, progress: 0, locked: true },
  { id: 'rcv-rebate', name: 'Tích luỹ Royal Canin Q4', sup: 'rcv', kind: 'REBATE', status: 'ACTIVE', start: '01/10/2026', products: ['rc'], uom: 'gói', target: 200, pct: 2, progress: 140,
    receipts: [['05/10/2026', 60, 60 * 342000], ['02/11/2026', 50, 50 * 342000], ['20/11/2026', 30, 30 * 342000]], locked: true },
  { id: 'pn-rebate-q3', name: 'Chiết khấu đạt mốc Q3 · Phương Nam', sup: 'pn', kind: 'REBATE', status: 'RECORDED', start: '01/07/2026', products: ['amx'], uom: 'hộp', target: 60, pct: 3, progress: 62,
    receipts: [['10/07/2026', 30, 30 * 95000], ['22/08/2026', 32, 32 * 95000]], locked: true,
    rebate: { doc: 'CK-PN-2609', date: '30/09/2026', amount: 176700, inv: 56700, cogs: 120000, at: '18/11/2026 14:05', reason: null } },
  { id: 'av-tier-old', name: 'Giảm theo bậc Nobivac 2025', sup: 'av', kind: 'TIER', status: 'ENDED', start: '01/03/2025', ended: '31/08/2026', products: ['nob'], uom: 'hộp', tiers: [[50, 2]], progress: 0, locked: true },
];
export const prog = (id) => PROGRAMS.find((p) => p.id === id);
const baseOf = (p) => (p.receipts || []).reduce((s, r) => s + r[2], 0);

// ---------------------------------------------------------------- khung
const back = (label = 'Quay lại') => `<button type="button" class="t7-appbar__back" aria-label="${esc(label)}">${icon('arrowLeft')}</button>`;
/** VPageScaffold. full: web fullWidth (kín cột 1120); không: mặc định (720 trên web). */
function page(v, { title, subtitle = '', leading = back(), actions = '', body, bottom = '', full = false }) {
  const wide = v.width >= 1024;
  const html = scaffold({ appbar: appBar(title, { subtitle, leading, actions }), body, bottomBar: bottom, placeWidth: wide ? 1120 : v.width, windowWidth: v.width });
  return wide && full ? html.replace(/max-width:[0-9]+px/g, '') : html;
}
const scroll = (inner) => `<div class="t7-scroll t7-pad16">${inner}</div>`;
const center = (inner) => `<div class="t7-scroll t7-pad16 t7-vcenter">${inner}</div>`;
const gap = (h) => `<i class="t7-gap" style="height:${h}px"></i>`;
const section = (title, inner, trailing = '') => `<section class="t7-section">${trailing ? `<div class="t7-section__head"><h2 class="t7-section__title">${esc(title)}</h2>${trailing}</div>` : `<h2 class="t7-section__title">${esc(title)}</h2>`}${inner}</section>`;
const field = (label, control, { required = false, error = '', desc = '' } = {}) => `<div class="t7-field${error ? ' is-invalid' : ''}">${fieldLabel(label, required)}${control}${desc ? fieldDesc(desc) : ''}${error ? `<span class="t7-error">${esc(error)}</span>` : ''}</div>`;
const err = (t) => `<p class="t7sp-err">${esc(t)}</p>`;
/** InventoryFooter (web canh phải; iPhone 1 nút full / 2 nút chia đều / nhãn > 17 → dọc, chính trên). */
function footer(actions, wide) {
  const b = (a, full) => button(a.label, { variant: a.primary ? 'primary' : 'secondary', full, disabled: a.disabled });
  if (wide) return `<div class="t7-foot t7-foot--web">${actions.map((a) => b(a, false)).join('')}</div>`;
  if (actions.length === 1) return b(actions[0], true);
  if (actions.length >= 3 || actions.some((a) => a.label.length > 17)) return `<div class="t7-stack8">${[...actions.filter((a) => a.primary), ...actions.filter((a) => !a.primary)].map((a) => b(a, true)).join('')}</div>`;
  return `<div class="t7-row2 t7-row2--8">${actions.map((a) => b(a, true)).join('')}</div>`;
}
/** VProgress (cao 8, hoặc 6 ở dòng danh sách). */
const progress = (ratio, h = 8) => `<span class="t7sp-prog" style="height:${h}px"><i style="width:${Math.round(Math.min(1, ratio) * 100)}%"></i></span>`;
/** ProgramRowBelow: loại 3 → thanh tiến độ 6 + "a / b đvt" mono; khác → tóm tắt 13 secondary. */
const rowBelow = (p) => (p.kind === 'REBATE'
  ? `<span class="t7sp-below">${progress(p.progress / p.target, 6)}<small class="t7-mono">${formatProgramQuantity(p.progress)} / ${formatProgramQuantity(p.target)} ${esc(p.uom)}</small></span>`
  : `<small class="t7sp-sum">${esc(programSummary(p))}</small>`);
const statusBadge = (p) => badge(STATUS[p.status][0], { tone: STATUS[p.status][1] });

// ---------------------------------------------------------------- P1 Chương trình NCC
/** state: active | reached | supplier-filter | filter-empty | empty | supplier-sheet | loading | error (supplier-sheet / product-sheet ở main.js) */
export function programListPage(state, v) {
  const wide = v.width >= 1024;
  const base = { title: 'Chương trình NCC', leading: back('Quay về Kho'), full: true };
  const create = wide ? button('Tạo chương trình').replace('<span>', `${icon('plus')}<span>`) : '';
  const foot = wide ? '' : footer([{ label: 'Tạo chương trình', primary: true }], false);
  if (!wide && ['loading', 'error', 'empty'].includes(state)) {
    const body = { loading: `<div class="t7-scroll t7-pad16">${invLoading(['search', 'row', 'row', 'row'])}</div>`,
      error: center(invEmpty({ title: 'Không tải được danh sách', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })),
      empty: center(invEmpty({ title: 'Chưa có chương trình nhà cung cấp', desc: 'Khai báo ưu đãi của nhà cung cấp để áp khi nhận hàng.', fill: false })) }[state];
    return mobileTabPage('Giá trị kho', mobileSwitch(VALUE_TABS, 1), body, { cls: 't7pgm', bottom: state === 'empty' ? `<div class="t7pgm-bottom">${button('Tạo chương trình', { full: true })}</div>` : '' });
  }
  if (state === 'loading') return page(v, { ...base, body: `<div class="t7-pad16">${invLoading(['search', 'row', 'row', 'row'])}</div>` });
  if (state === 'error') return page(v, { ...base, body: center(invEmpty({ title: 'Không tải được danh sách', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  if (state === 'empty') return page(v, { ...base, actions: create, bottom: foot, body: center(invEmpty({ title: 'Chưa có chương trình nhà cung cấp', desc: 'Khai báo ưu đãi của nhà cung cấp để áp khi nhận hàng.', action: 'Tạo chương trình', fill: false })) });
  const supplier = state === 'supplier-filter' || state === 'filter-empty' ? (state === 'filter-empty' ? 'vm' : 'pn') : null;
  if (!wide) return mobileProgramList(state, supplier);
  const filter = state === 'reached' ? 'REACHED' : 'ACTIVE';
  const dim = PROGRAMS.filter((p) => !supplier || p.sup === supplier);
  const rows = dim.filter((p) => p.status === filter);
  const dims = `<div class="t7sp-dims">${chip(`NCC: ${supplier ? SUPPLIERS[supplier] : 'Tất cả'} ▾`, { tone: supplier ? 'primary' : 'neutral' })}${chip('Sản phẩm: Tất cả ▾')}</div>`;
  const chips = filterChips(Object.keys(STATUS).map((s) => [s, STATUS[s][0], dim.filter((p) => p.status === s).length]), filter);
  const search = searchBar({ hint: 'Tìm tên chương trình' });
  let list;
  if (!rows.length) list = invEmpty({ title: 'Không có chương trình phù hợp', desc: 'Thử bộ lọc khác.', action: 'Xóa bộ lọc', fill: false });
  else if (wide) list = table([{ label: 'Tên' }, { label: 'Nhà cung cấp' }, { label: 'Loại' }, { label: 'Ưu đãi' }, { label: 'Trạng thái' }],
    rows.map((p) => [`<b class="t7sp-name">${esc(p.name)}</b>`, `<span class="t7-cell14">${esc(SUPPLIERS[p.sup])}</span>`, `<span class="t7sp-c2">${KIND_SHORT[p.kind]}</span>`, rowBelow(p), statusBadge(p)]), { cls: 't7-table--click' });
  else list = `<div class="t7-stack8">${rows.map((p) => listRow({ title: p.name, subtitle: `${SUPPLIERS[p.sup]} · ${KIND_SHORT[p.kind]}`, below: rowBelow(p), trailing: statusBadge(p) })).join('')}</div>`;
  const body = wide ? `<div class="t7sp-row">${search}${dims}</div>${gap(12)}${chips}${gap(12)}${list}` : `${search}${gap(12)}${dims}${gap(12)}${chips}${gap(12)}${list}`;
  return page(v, { ...base, actions: create, bottom: foot, body: scroll(body) });
}
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7pgm): dải trắng trên = ô tìm + nút lọc (gộp chip NCC / Sản phẩm; đang lọc → nút xanh + chip "NCC: … ×");
 * dải viên trạng thái có số đếm (viên chọn nền đậm); nhóm trắng: biểu tượng loại, tên, "NCC · loại", ưu đãi chữ xanh hoặc thanh tích luỹ "a / b đvt", ›; bỏ badge trạng thái (đã lọc theo viên). Đáy "Tạo chương trình".
 */
const KIND_ICON = { TIER: 'tag', BXGY: 'box', REBATE: 'trendingUp' };
function mobileProgramList(state, supplier) {
  const filter = state === 'reached' ? 'REACHED' : 'ACTIVE';
  const dim = PROGRAMS.filter((p) => !supplier || p.sup === supplier);
  const rows = dim.filter((p) => p.status === filter);
  const below = (p) => (p.kind === 'REBATE'
    ? `<span class="t7pgm-prog"><span class="t7pgm-bar"><i style="width:${Math.round(Math.min(1, p.progress / p.target) * 100)}%"></i></span><small class="t7-mono">${formatProgramQuantity(p.progress)} / ${formatProgramQuantity(p.target)} ${esc(p.uom)}</small></span>`
    : `<small class="t7pgm-sum">${esc(programSummary(p))}</small>`);
  const tools = `<div class="t7pgm-tools"><div class="t7pgm-search">${icon('search')}<span>Tìm tên chương trình</span></div><button type="button" class="t7pgm-filter${supplier ? ' is-on' : ''}" aria-label="Lọc theo NCC, sản phẩm">${icon('filter')}</button></div>`;
  const active = supplier ? `<div class="t7pgm-active"><button type="button" class="t7pgm-chip">NCC: ${esc(SUPPLIERS[supplier])} ${icon('close')}</button></div>` : '';
  const pills = `<div class="t7pgm-pills" role="tablist">${Object.keys(STATUS).map((s) => `<button type="button" role="tab" aria-selected="${s === filter}"${s === filter ? ' class="is-on"' : ''}>${STATUS[s][0]} <b>${dim.filter((p) => p.status === s).length}</b></button>`).join('')}</div>`;
  const list = rows.length
    ? `<ul class="t7pgm-group">${rows.map((p) => `<li role="button"><span class="t7pgm-kic">${icon(KIND_ICON[p.kind])}</span><div class="t7pgm-t"><b>${esc(p.name)}</b><span>${esc(SUPPLIERS[p.sup])} · ${KIND_SHORT[p.kind]}</span>${below(p)}</div>${icon('chevronRight')}</li>`).join('')}</ul>`
    : `<div class="t7pgm-empty">${invEmpty({ title: 'Không có chương trình phù hợp', desc: 'Thử bộ lọc khác.', action: 'Xóa bộ lọc', fill: false })}</div>`;
  return `<div class="t7-page t7pgm">${appBar('Giá trị kho', { leading: back('Quay về Kho') })}${mobileSwitch(VALUE_TABS, 1)}<div class="t7pgm-top">${tools}${active}${pills}</div>
    <div class="t7-scroll t7pgm-scroll">${list}</div><div class="t7pgm-bottom">${button('Tạo chương trình', { full: true })}</div></div>`;
}
/** Sheet lọc NCC / sản phẩm (showProgramFilterSheet): ô "Tìm kiếm" + "Tất cả" + VListRow selection. */
export function programFilterSheet(w, kind = 'supplier') {
  const items = kind === 'supplier' ? Object.entries(SUPPLIERS).map(([id, name]) => [id, name, '']) : ['nob', 'amx', 'fro', 'rc'].map((id) => { const p = byId(id); return [id, p.name, `${p.code} · ${p.uom}`]; });
  const sel = kind === 'supplier' ? 'pn' : null;
  const rows = [listRow({ title: 'Tất cả', nav: false, selected: sel == null, trailing: sel == null ? `<i class="t7sp-check">${icon('check')}</i>` : '' }),
    ...items.map(([id, t, s]) => listRow({ title: t, subtitle: s, nav: false, selected: sel === id, trailing: sel === id ? `<i class="t7sp-check">${icon('check')}</i>` : '' }))].join('');
  return adaptiveSheet(w, `<div class="t7-pad16all">${searchBar({ hint: 'Tìm kiếm' })}${gap(12)}${rows}</div>`, { title: kind === 'supplier' ? 'Nhà cung cấp' : 'Sản phẩm' });
}

// ---------------------------------------------------------------- P2 Tạo / sửa chương trình
export const FORMS = {
  new: { kind: 'TIER', tiers: [['', '']], products: [] },
  'from-compare': { sup: 'vm', kind: 'TIER', name: '', products: ['nob'], tiers: [['', '']] }, // ?supplierId=&productId= từ So sánh NCC
  tier: { sup: 'md', kind: 'TIER', name: 'Giảm theo bậc Amox · Minh Dũng', products: ['amx'], tiers: [['100', '3'], ['300', '5']] },
  bxgy: { sup: 'vm', kind: 'BXGY', name: 'Mua 12 tặng 1 Nobivac', products: ['nob'], buy: '12', free: '1' },
  rebate: { sup: 'vm', kind: 'REBATE', name: 'Tích luỹ Vemedim 2027', products: ['nob', 'amx'], target: '500', pct: '2,5' },
  errors: { kind: 'TIER', tiers: [['300', '5'], ['100', '3']], products: [], submitted: true },
  overlap: { sup: 'av', kind: 'TIER', name: '', products: [], tiers: [['', '']], overlap: 'av-rebate' },
  'mixed-uom': { sup: 'vm', kind: 'REBATE', name: 'Tích luỹ Vemedim 2027', products: ['nob', 'fro'], target: '500', pct: '2,5', submitted: true },
  edit: { edit: 'md-tier' },
};
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7pfm): nền canvas, mỗi trường một nhóm trắng có nhãn nhỏ (* đỏ) ở trên, lỗi đỏ dưới nhóm.
 * Nhà cung cấp = dòng › (Sửa: chỉ đọc); Loại ưu đãi = 3 dòng biểu tượng + ví dụ, dòng chọn ✓ (Sửa: một dòng chỉ đọc); Tên = ô trong nhóm; Sản phẩm = dòng tên + "mã · đvt" + × và "+ Chọn sản phẩm";
 * NCC đang có chương trình (PA1 "Ô vàng gọn", Live 2026-12-05): ô vàng nhỏ — ! + "Đang có chương trình "…". Kết thúc trước khi tạo mới." + "Xem" gạch chân bên phải.
 * Tham số theo loại (Bậc giảm giá "Từ … giảm … %" + "+ Thêm bậc" / Mua X tặng Y / Mốc chiết khấu + câu vượt mốc); nhóm "Khác": Ngày bắt đầu ›, Ghi chú. Đáy một nút "Lưu" (bỏ Huỷ — dùng ‹).
 */
const KIND_EX = { TIER: 'VD: từ 100 hộp giảm 3%', BXGY: 'VD: mua 10 tặng 1', REBATE: 'VD: đạt 300 hộp giảm 3% tổng tiền mua' };
function mobileProgramForm(f, title) {
  const sub = !!f.submitted;
  const uoms = [...new Set(f.products.map((id) => byId(id).uom))];
  const uom = uoms.length === 1 ? uoms[0] : '';
  const req = '<i class="t7pfm-req">*</i>';
  const sec = (t, r = true) => `<h3 class="t7pfm-sec">${t}${r ? ` ${req}` : ''}</h3>`;
  const errP = (t) => (t ? `<p class="t7pfm-err">${esc(t)}</p>` : '');
  const box = (val, sfx, { invalid = false, pct = false } = {}) => `<span class="t7pfm-in${pct ? ' is-pct' : ''}${invalid ? ' is-invalid' : ''}">${val ? `<span class="t7-mono">${esc(val)}</span>` : '<span class="t7pfm-ph">0</span>'}${sfx ? `<em>${esc(sfx)}</em>` : ''}</span>`;
  const x = (label) => `<button type="button" class="t7pfm-x" aria-label="${label}">${icon('close')}</button>`;
  const add = (t) => `<li role="button" class="t7pfm-add">${icon('plus')}<span>${t}</span></li>`;
  const parts = [];
  parts.push(sec('Nhà cung cấp', !f.edit), f.edit ? `<ul class="t7pfm-group"><li><span>${esc(SUPPLIERS[f.sup])}</span></li></ul>`
    : `<ul class="t7pfm-group${sub && !f.sup ? ' is-invalid' : ''}"><li role="button" class="t7pfm-nav">${f.sup ? `<span>${esc(SUPPLIERS[f.sup])}</span>` : '<span class="t7pfm-ph">Chọn nhà cung cấp</span>'}${icon('chevronRight')}</li></ul>`, errP(sub && !f.sup ? 'Chọn nhà cung cấp' : ''));
  if (f.overlap) { const o = prog(f.overlap); parts.push(`<div class="t7pfm-warn" role="status">${icon('alert')}<p><b>Đang có chương trình "${esc(o.name)}".</b> Kết thúc trước khi tạo mới.</p><button type="button">Xem</button></div>`); }
  parts.push(sec('Loại ưu đãi', !f.edit), `<ul class="t7pfm-group">${(f.edit ? [f.kind] : ['TIER', 'BXGY', 'REBATE']).map((k) => `<li${f.edit ? '' : ` role="radio" aria-checked="${k === f.kind}"`} class="t7pfm-kind${k === f.kind ? ' is-on' : ''}"><span class="t7pfm-kic">${icon(KIND_ICON[k])}</span><div><b>${KIND_LONG[k]}</b>${f.edit ? '' : `<small>${KIND_EX[k]}</small>`}</div>${k === f.kind && !f.edit ? `<span class="t7pfm-ck">${icon('check')}</span>` : ''}</li>`).join('')}</ul>`);
  parts.push(sec('Tên chương trình'), `<ul class="t7pfm-group${sub && !f.name ? ' is-invalid' : ''}"><li class="t7pfm-field">${f.name ? `<span>${esc(f.name)}</span>` : '<span class="t7pfm-ph">VD: Giảm theo bậc Amox · Minh Dũng</span>'}</li></ul>`, errP(sub && !f.name ? 'Nhập tên chương trình' : ''));
  const prodErr = !sub ? '' : !f.products.length ? 'Chọn ít nhất một sản phẩm' : uoms.length > 1 ? `Các sản phẩm phải cùng đơn vị tính cơ sở (${byId(f.products[0]).uom})` : '';
  parts.push(sec('Sản phẩm'), `<ul class="t7pfm-group${prodErr ? ' is-invalid' : ''}">${f.products.map((id) => { const p = byId(id); return `<li class="t7pfm-prod"><div><b>${esc(p.name)}</b><small class="t7-mono">${esc(p.code)} · ${esc(p.uom)}</small></div>${x('Xoá sản phẩm')}</li>`; }).join('')}${add('Chọn sản phẩm')}</ul>`, errP(prodErr));
  if (f.kind === 'TIER') {
    const tierErr = (i) => {
      if (!sub) return '';
      const [q, pc] = f.tiers[i];
      if (!q || !pc) return 'Nhập số lượng và mức giảm';
      if (i > 0 && Number(q) <= Number(f.tiers[i - 1][0])) return 'Số lượng bậc sau phải lớn hơn bậc trước';
      return '';
    };
    const errs = f.tiers.map((_, i) => tierErr(i));
    parts.push(sec('Bậc giảm giá', false), `<ul class="t7pfm-group">${f.tiers.map(([q, pc], i) => `<li class="t7pfm-row${errs[i] ? ' is-invalid' : ''}"><span>Từ</span>${box(q, uom, { invalid: !!errs[i] })}<span>giảm</span>${box(pc, '%', { invalid: !!errs[i], pct: true })}${f.tiers.length > 1 ? x('Xoá bậc') : ''}${errs[i] ? `<p class="t7pfm-err t7pfm-err--in">${esc(errs[i])}</p>` : ''}</li>`).join('')}${f.tiers.length < 5 ? add('Thêm bậc') : ''}</ul>`);
  } else if (f.kind === 'BXGY') parts.push(sec('Mua X tặng Y', false), `<ul class="t7pfm-group"><li class="t7pfm-row"><span>Mua</span>${box(f.buy, '')}<span>tặng</span>${box(f.free, uom)}</li></ul>`);
  else parts.push(sec('Mốc chiết khấu', false), `<ul class="t7pfm-group"><li class="t7pfm-row"><span>Mốc</span>${box(f.target, uom)}<span>Chiết khấu</span>${box(f.pct, '%', { pct: true })}</li></ul><p class="t7pfm-hint">Số lượng vượt mốc vẫn tính vào căn cứ chiết khấu.</p>`);
  parts.push(sec('Khác', false), `<ul class="t7pfm-group"><li role="button" class="t7pfm-nav"><span>Ngày bắt đầu</span><b class="t7-mono">${f.edit ? '15/11/2026' : '01/12/2026'}</b>${icon('chevronRight')}</li><li class="t7pfm-field t7pfm-note">${f.note ? `<span>${esc(f.note)}</span>` : '<span class="t7pfm-ph">Ghi chú</span>'}</li></ul>`);
  return `<div class="t7-page t7pfm">${appBar(title, { leading: back() })}<div class="t7-scroll t7pfm-scroll">${parts.join('')}</div><div class="t7pfm-bottom">${button('Lưu', { full: true, disabled: !!f.overlap })}</div></div>`;
}
/** state: new | tier | bxgy | rebate | errors | overlap | mixed-uom | edit | locked | loading | error (+ product-sheet / end-sheet ở main.js) */
export function programFormPage(state, v) {
  const wide = v.width >= 1024;
  const isEdit = state === 'edit' || state === 'locked';
  const title = isEdit ? 'Sửa chương trình' : 'Tạo chương trình';
  if (state === 'loading') return page(v, { title, body: `<div class="t7-pad16">${invLoading(['card', 'row', 'row'])}</div>` });
  if (state === 'error') return page(v, { title, body: center(invEmpty({ title: 'Không tải được chương trình', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  if (state === 'locked') return page(v, { title, body: `<div class="t7-pad16 t7-stackcol">${invLocked('Chương trình đã có phiếu nhận gắn nên không sửa được tham số.', '')}${gap(12)}${button('Kết thúc chương trình', { variant: 'secondary', tone: 'danger', full: true })}</div>` });
  let f = FORMS[state] || FORMS.new;
  if (f.edit) { const p = prog(f.edit); f = { sup: p.sup, kind: p.kind, name: p.name, products: p.products, tiers: p.tiers.map(([q, x]) => [String(q), String(x)]), note: p.note, edit: true }; }
  if (!wide) return mobileProgramForm(f, title);
  const sub = !!f.submitted;
  const uoms = [...new Set(f.products.map((id) => byId(id).uom))];
  const uom = uoms.length === 1 ? uoms[0] : '';
  const parts = [];
  if (f.edit) parts.push(kvGroup([kvRow('Nhà cung cấp', SUPPLIERS[f.sup])]));
  else parts.push(field('Nhà cung cấp', select({ value: f.sup ? SUPPLIERS[f.sup] : '', hint: 'Chọn nhà cung cấp' }), { required: true, error: sub && !f.sup ? 'Chọn nhà cung cấp' : '' }));
  parts.push(gap(12));
  if (f.overlap) {
    const o = prog(f.overlap);
    parts.push(banner('warning', `NCC này đang có chương trình "${o.name}".`, 'Kết thúc chương trình đó trước khi tạo chương trình mới.', { footer: button('Xem chương trình', { variant: 'secondary' }) }), gap(12));
  }
  if (f.edit) parts.push(kvGroup([kvRow('Loại ưu đãi', KIND_LONG[f.kind])]));
  else parts.push(field('Loại ưu đãi', `<div class="t7st-choices">${['TIER', 'BXGY', 'REBATE'].map((k) => `<div class="t7st-choice" role="radio" aria-checked="${k === f.kind}">${radio(k === f.kind)}<span><b>${KIND_LONG[k]}</b></span></div>`).join('')}</div>`, { required: true }));
  parts.push(gap(12), field('Tên chương trình', input({ value: f.name || '', invalid: sub && !f.name }), { required: true, error: sub && !f.name ? 'Nhập tên chương trình' : '' }), gap(12));
  const prodErr = !sub ? '' : !f.products.length ? 'Chọn ít nhất một sản phẩm' : uoms.length > 1 ? `Các sản phẩm phải cùng đơn vị tính cơ sở (${byId(f.products[0]).uom})` : '';
  const prodRows = f.products.map((id) => { const p = byId(id); return `${listRow({ title: p.name, subtitle: `${p.code} · ${p.uom}`, nav: false, trailing: `<button type="button" class="t7-icon-btn t7sp-x" aria-label="Xoá sản phẩm">${icon('close')}</button>` })}${gap(4)}`; }).join('');
  parts.push(field('Sản phẩm', `${prodRows}<div class="t7-start">${button('Chọn sản phẩm', { variant: 'secondary' }).replace('<span>', `${icon('plus')}<span>`)}</div>`, { required: true, error: prodErr }), gap(16));
  const num = (val, sfx, invalid = false) => input({ value: val, invalid, suffix: sfx ? suffixText(sfx) : '' });
  let params;
  if (f.kind === 'TIER') {
    const tierErr = (i) => {
      if (!sub) return '';
      const [q, p] = f.tiers[i];
      if (!q || !p) return 'Nhập số lượng và mức giảm';
      if (i > 0 && Number(q) <= Number(f.tiers[i - 1][0])) return 'Số lượng bậc sau phải lớn hơn bậc trước';
      return '';
    };
    params = `${f.tiers.map(([q, p], i) => { const e = tierErr(i); return `<div class="t7sp-tier"><div class="t7sp-prow"><span>Từ</span>${num(q, uom, !!e)}<span>giảm</span>${num(p, '%', !!e)}${f.tiers.length > 1 ? `<button type="button" class="t7-icon-btn t7sp-x" aria-label="Xoá bậc">${icon('close')}</button>` : ''}</div>${e ? err(e) : ''}</div>`; }).join(gap(8))}
      ${f.tiers.length < 5 ? `${gap(8)}<div class="t7-start">${button('Thêm bậc', { variant: 'tertiary' }).replace('<span>', `${icon('plus')}<span>`)}</div>` : ''}`;
  } else if (f.kind === 'BXGY') params = `<div class="t7sp-prow"><span>Mua</span>${num(f.buy, '')}<span>tặng</span>${num(f.free, uom)}</div>`;
  else params = `<div class="t7sp-prow"><span>Mốc</span>${num(f.target, uom)}<span>Chiết khấu</span>${num(f.pct, '%')}</div>${gap(8)}<p class="t7-small">Số lượng vượt mốc vẫn tính vào căn cứ chiết khấu.</p>`;
  parts.push(section('Tham số', params), gap(16), datePicker({ label: 'Ngày bắt đầu', value: f.edit ? '15/11/2026' : '01/12/2026' }), gap(12), field('Ghi chú', textArea({ value: f.note || '' })));
  const body = `<div class="t7sp-w720">${parts.join('')}</div>`;
  return page(v, { title, body: scroll(body), bottom: footer([{ label: 'Huỷ' }, { label: 'Lưu', primary: true, disabled: !!f.overlap }], wide) });
}
/** Sheet chọn sản phẩm (nhiều: ô tick + "Xong"; Mua X tặng Y: một, bấm là chọn). */
export function productPickerSheet(w, { multiple = true } = {}) {
  const sel = ['nob', 'amx'];
  const rows = ['nob', 'amx', 'tylo', 'fro', 'rc', 'wk'].map((id) => { const p = byId(id); const on = multiple && sel.includes(id);
    return listRow({ title: p.name, subtitle: `${p.code} · ${p.uom}`, nav: false, selected: on, trailing: multiple ? checkbox('', on) : '' }); }).join('');
  return adaptiveSheet(w, `<div class="t7-pad16all">${searchBar({ hint: 'Tìm sản phẩm' })}${gap(12)}${rows}${multiple ? `${gap(16)}${button('Xong', { full: true })}` : ''}</div>`, { title: 'Chọn sản phẩm' });
}
/** Sheet "Kết thúc chương trình "…"?". */
export const programEndSheet = (w, name) => adaptiveSheet(w, `<div class="t7-pad16all"><p class="t7sp-p">Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được.</p>${gap(16)}
  <div class="t7-row2 t7-row2--8">${button('Huỷ', { variant: 'secondary', full: true })}${button('Kết thúc', { full: true, tone: 'danger' })}</div></div>`, { title: `Kết thúc chương trình "${name}"?` });

// ---------------------------------------------------------------- P3 Chi tiết chương trình
const DETAIL = { 'active-rebate': 'rcv-rebate', reached: 'av-rebate', tier: 'md-tier', bxgy: 'pn-bxgy', recorded: 'pn-rebate-q3', ended: 'av-tier-old', 'projected-short': 'rcv-rebate', 'end-error': 'md-tier' };
/** Khối "Giá vốn dự kiến" (loại 3 đang chạy). extra: số mua thêm. */
function projectedSection(p, extra) {
  const pr = byId(p.products[0]);
  const price = 342000; const onHand = pr.physical; const avgNow = pr.cost.moving;
  const base = baseOf(p) + extra * price;
  const reach = p.progress + extra >= p.target;
  const est = Math.round(base * p.pct / 100);
  const avgProj = Math.round((onHand * avgNow + extra * price - (reach ? est : 0)) / (onHand + extra));
  const note = reach ? `<p class="t7sp-ok">${icon('checkCircle')}<span>Đạt mốc ${formatProgramQuantity(p.target)} ${esc(pr.uom)} sau lần mua này</span></p>` : `<p class="t7-small">Còn thiếu ${formatProgramQuantity(p.target - p.progress - extra)} ${esc(pr.uom)} để đạt mốc</p>`;
  const kv = kvGroup([...(reach ? [kvRow('Chiết khấu ước tính', vnd(est), { mono: true })] : []), kvRow('Bình quân hiện tại', `${vnd(avgNow)}/${pr.uom}`, { mono: true }), kvRow('Bình quân dự kiến', `${vnd(avgProj)}/${pr.uom}`, { mono: true })]);
  return section('Giá vốn dự kiến', `${field('Mua thêm', input({ value: String(extra), suffix: suffixText(pr.uom) }))}${gap(12)}${field('Đơn giá', input({ value: groupPlain(price), suffix: suffixText(`đ/${pr.uom}`) }), { desc: 'Gồm VAT' })}${gap(12)}${note}${gap(12)}${kv}`, badge('Dự kiến, chưa ghi sổ'));
}
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Tiến độ lên đầu" — CSS .t7pdm): app bar "Chương trình NCC" + ⋯ (Kết thúc chương trình — hành động nguy hiểm giấu trong menu).
 * Thẻ đầu: badge trạng thái · "loại · từ ngày", tên, NCC; loại 3 = số lớn "a / b đvt" + % + thanh + câu trạng thái; loại khác = ưu đãi chữ xanh.
 * Rồi Giá vốn dự kiến (loại 3 đang chạy) · Phiếu đã tính · Chiết khấu đã ghi nhận · Bậc giảm giá · Thông tin · Sản phẩm áp dụng (nhóm iOS).
 * Thanh đáy chỉ khi có hành động chính: Đạt mốc → "Ghi nhận chiết khấu"; chưa có phiếu → "Sửa".
 */
function mobileProgramDetail(state, p) {
  const u = p.uom;
  const grp = (rows) => `<ul class="t7pdm-group">${rows.map(([k, val, m, nav]) => `<li${nav ? ' role="button"' : ''}><span>${k}</span><b${m ? ' class="t7-mono"' : ''}>${val}</b>${nav ? icon('chevronRight') : ''}</li>`).join('')}</ul>`;
  const sec = (t, r = '') => `<h3 class="t7pdm-sec"><span>${t}</span>${r}</h3>`;
  const canEnd = p.status === 'ACTIVE' || p.status === 'REACHED';
  const more = canEnd ? `<button type="button" class="t7pdm-more" aria-label="Thao tác khác: Kết thúc chương trình">${icon('moreVert')}</button>` : '';
  const parts = [];
  if (state === 'end-error') parts.push(`<div class="t7pdm-ban">${banner('error', 'Không kết thúc được chương trình. Thử lại.')}</div>`);
  const when = `${KIND_SHORT[p.kind]} · từ ${p.start}${p.status === 'ENDED' && p.ended ? ` · đến ${p.ended}` : ''}`;
  let heroBody;
  if (p.kind === 'REBATE') {
    const pct = Math.round(p.progress / p.target * 100);
    const line = p.status === 'ACTIVE' ? `Còn <b>${formatProgramQuantity(p.target - p.progress)} ${esc(u)}</b> để đạt mốc · giảm ${formatPercent(p.pct)}% tổng tiền mua`
      : p.status === 'REACHED' ? '<b class="is-warn">Đã đạt mốc, chờ ghi nhận chiết khấu</b>' : esc(programSummary(p));
    heroBody = `<div class="t7pdm-big"><b class="t7-mono">${formatProgramQuantity(p.progress)}</b><span class="t7-mono">/ ${formatProgramQuantity(p.target)} ${esc(u)}</span><em>${pct}%</em></div>
      <span class="t7pdm-bar"><i style="width:${Math.min(100, pct)}%"></i></span><p class="t7pdm-left">${line}</p>`;
  } else heroBody = `<p class="t7pdm-offer">${esc(programSummary(p))}</p>`;
  parts.push(`<section class="t7pdm-hero"><div class="t7pdm-hh">${badge(STATUS[p.status][0], { tone: STATUS[p.status][1], small: true })}<span>${when}</span></div><h2>${esc(p.name)}</h2><p>${esc(SUPPLIERS[p.sup])}</p>${heroBody}</section>`);
  if (p.kind === 'REBATE' && p.status === 'ACTIVE') {
    const extra = state === 'projected-short' ? 40 : 60;
    const pr = byId(p.products[0]); const price = 342000; const avgNow = pr.cost.moving;
    const reach = p.progress + extra >= p.target; const est = Math.round((baseOf(p) + extra * price) * p.pct / 100);
    const avgProj = Math.round((pr.physical * avgNow + extra * price - (reach ? est : 0)) / (pr.physical + extra));
    const note = reach ? `<p class="t7pdm-ok">${icon('checkCircle')}<span>Đạt mốc ${formatProgramQuantity(p.target)} ${esc(u)} sau lần mua này</span></p>` : `<p class="t7pdm-short">Còn thiếu ${formatProgramQuantity(p.target - p.progress - extra)} ${esc(u)} để đạt mốc</p>`;
    const res = [...(reach ? [['Chiết khấu ước tính', `${vnd(est)}`, '']] : []), ['Bình quân hiện tại', `${vnd(avgNow)}/${u}`, ''], ['Bình quân dự kiến', `${vnd(avgProj)}/${u}`, ' class="is-em"']];
    parts.push(sec('Giá vốn dự kiến', badge('Dự kiến, chưa ghi sổ', { small: true })), `<div class="t7pdm-proj"><div class="t7pdm-ins"><label><span>Mua thêm</span><span class="t7pdm-in"><b class="t7-mono">${extra}</b><em>${esc(u)}</em></span></label><label><span>Đơn giá <small>gồm VAT</small></span><span class="t7pdm-in"><b class="t7-mono">${groupPlain(price)}</b><em>đ/${esc(u)}</em></span></label></div>
      ${note}<dl class="t7pdm-res">${res.map(([k, val, c]) => `<div${c}><dt>${k}</dt><dd class="t7-mono">${esc(val)}</dd></div>`).join('')}</dl></div>`);
  }
  if (p.kind === 'REBATE') parts.push(sec(`Phiếu đã tính (${p.receipts.length})`), grp([...p.receipts.map(([d, q, m]) => [`<span class="t7-mono">${d}</span>`, `${formatProgramQuantity(q)} ${esc(u)} · ${vnd(m)}`, 1]), ['<b>Căn cứ chiết khấu</b>', vnd(baseOf(p)), 1]]));
  if (p.status === 'RECORDED') { const r = p.rebate; parts.push(sec('Chiết khấu đã ghi nhận'), grp([['Chứng từ', `${r.doc} · ${r.date}`, 1], ['Số tiền', vnd(r.amount), 1], ['Giảm giá trị tồn', vnd(r.inv), 1], ['Giảm giá vốn hàng đã bán', vnd(r.cogs), 1], ['Ghi nhận lúc', r.at, 1]])); }
  if (p.kind === 'TIER') parts.push(sec('Bậc giảm giá'), grp(p.tiers.map(([q, x]) => [`Từ ${formatProgramQuantity(q)} ${esc(u)}`, `${formatPercent(x)}%`, 1])));
  parts.push(sec('Thông tin'), grp([['Nhà cung cấp', esc(SUPPLIERS[p.sup]), 0, 1], ['Loại', KIND_SHORT[p.kind]], ['Bắt đầu', p.start, 1], ...(p.status === 'ENDED' && p.ended ? [['Kết thúc', p.ended, 1]] : []), ['Ưu đãi', esc(programSummary(p))], ...(p.note ? [['Ghi chú', esc(p.note)]] : [])]));
  parts.push(sec(`Sản phẩm áp dụng (${p.products.length})`), `<ul class="t7pdm-group">${p.products.map((id) => { const x = byId(id); return `<li role="button" class="t7pdm-prod"><div><b>${esc(x.name)}</b><small class="t7-mono">${esc(x.code)} · ${esc(x.uom)}</small></div>${icon('chevronRight')}</li>`; }).join('')}</ul>`);
  const primary = p.status === 'REACHED' ? 'Ghi nhận chiết khấu' : canEnd && !p.locked ? 'Sửa' : '';
  return `<div class="t7-page t7pdm">${appBar('Chương trình NCC', { leading: back(), actions: more })}<div class="t7-scroll t7pdm-scroll">${parts.join('')}</div>${primary ? `<div class="t7pdm-bottom">${button(primary, { full: true })}</div>` : ''}</div>`;
}
/** state: active-rebate | projected-short | reached | tier | bxgy | recorded | ended | end-error | loading | not-found | error (+ end-sheet ở main.js) */
export function programDetailPage(state, v) {
  const wide = v.width >= 1024;
// Rà luồng 2026-12-06 (mục 17): mọi ca của một màn dùng cùng tiêu đề với ca thường.
  const T = wide ? 'Chi tiết chương trình' : 'Chương trình NCC'; // web: tên chương trình chưa có khi đang tải / lỗi
  if (state === 'loading') return page(v, { title: T, body: `<div class="t7-pad16">${invLoading(['card', 'row', 'row'])}</div>` });
  if (state === 'not-found') return page(v, { title: T, body: center(invEmpty({ title: 'Không tìm thấy chương trình', desc: '', action: 'Về danh sách', fill: false })) });
  if (state === 'error') return page(v, { title: T, body: center(invEmpty({ title: 'Không tải được chương trình', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  const p = prog(DETAIL[state] || 'rcv-rebate');
  if (!wide) return mobileProgramDetail(state, p);
  const u = ` ${p.uom}`;
  const info = section('Thông tin', kvGroup([`<div class="t7sp-kvlink">${kvRow('Nhà cung cấp', SUPPLIERS[p.sup])}<i>${icon('chevronRight')}</i></div>`, kvRow('Loại', KIND_SHORT[p.kind]), kvRow('Bắt đầu', p.start),
    ...(p.status === 'ENDED' && p.ended ? [kvRow('Kết thúc', p.ended)] : []), kvRow('Ưu đãi', programSummary(p)), ...(p.note ? [kvRow('Ghi chú', p.note)] : [])]));
  const prods = section(`Sản phẩm áp dụng (${p.products.length})`, p.products.map((id) => { const x = byId(id); return `${listRow({ title: x.name, subtitle: `${x.code} · ${x.uom}` })}${gap(4)}`; }).join(''));
  const parts = [];
  if (state === 'end-error') parts.push(banner('danger', 'Không kết thúc được chương trình. Thử lại.'), gap(12));
  parts.push(`<div class="t7sp-head"><h3>${esc(p.name)}</h3>${statusBadge(p)}</div>`, gap(16), info, gap(16), prods, gap(16));
  if (p.kind === 'TIER') parts.push(section('Bậc giảm giá', kvGroup(p.tiers.map(([q, x]) => kvRow(`Từ ${formatProgramQuantity(q)}${u}`, `${formatPercent(x)}%`, { mono: true })))), gap(16));
  if (p.kind === 'REBATE') {
    const rows = [kvRow('Căn cứ chiết khấu', vnd(baseOf(p)), { mono: true }), ...p.receipts.map(([d, q, m]) => kvRow(d, `${formatProgramQuantity(q)}${u} · ${vnd(m)}`, { mono: true }))];
    parts.push(section('Tiến độ', `${p.status === 'REACHED' ? `${banner('warning', 'Đã đạt mốc, chờ ghi nhận chiết khấu')}${gap(12)}` : ''}<div class="t7sp-below t7sp-below--lg">${progress(p.progress / p.target)}<small class="t7-mono">${formatProgramQuantity(p.progress)} / ${formatProgramQuantity(p.target)}${esc(u)}</small></div>${gap(12)}${kvGroup(rows)}`), gap(16));
    if (p.status === 'ACTIVE') parts.push(projectedSection(p, state === 'projected-short' ? 40 : 60), gap(16));
    if (p.status === 'RECORDED') { const r = p.rebate; parts.push(section('Chiết khấu đã ghi nhận', kvGroup([kvRow('Chứng từ', `${r.doc} · ${r.date}`, { mono: true }), kvRow('Số tiền', vnd(r.amount), { mono: true }), kvRow('Giảm giá trị tồn', vnd(r.inv), { mono: true }), kvRow('Giảm giá vốn hàng đã bán', vnd(r.cogs), { mono: true }), kvRow('Ghi nhận lúc', r.at, { mono: true })])), gap(16)); }
  }
  const canEnd = p.status === 'ACTIVE' || p.status === 'REACHED';
  const acts = [];
  if (canEnd) acts.push({ label: 'Kết thúc chương trình' });
  if (canEnd && !p.locked && p.status !== 'REACHED') acts.push({ label: 'Sửa', primary: true });
  if (p.status === 'REACHED') acts.push({ label: 'Ghi nhận chiết khấu', primary: true });
  return page(v, { title: p.name, body: scroll(`<div class="t7sp-w720">${parts.join('')}</div>`), bottom: acts.length ? footer(acts, wide) : '' });
}

// ---------------------------------------------------------------- P4 Ghi nhận chiết khấu
const AV = prog('av-rebate');
export const REBATE = (() => {
  const base = baseOf(AV); const proposed = Math.round(base * AV.pct / 100);
  /** Phân bổ theo tiền mua; phần tồn = tỷ lệ tồn / đã mua; bình quân mới = (giá trị tồn − phần tồn) / tồn. */
  const alloc = ['nob', 'amx'].map((id) => {
    const p = byId(id);
    const paid = AV.receipts.filter((_, i) => (id === 'amx' ? i === 1 : i !== 1)).reduce((s, r) => s + r[1], 0);
    const money = AV.receipts.filter((_, i) => (id === 'amx' ? i === 1 : i !== 1)).reduce((s, r) => s + r[2], 0);
    const part = Math.round(proposed * money / base);
    const inv = Math.round(part * Math.min(p.physical, paid) / paid);
    const before = p.cost.moving; const after = Math.round((p.physical * before - inv) / p.physical);
    return { id, name: p.name, uom: p.uom, onHand: p.physical, paid, part, inv, cogs: part - inv, before, after };
  });
  return { base, proposed, alloc, inv: alloc.reduce((s, a) => s + a.inv, 0), cogs: alloc.reduce((s, a) => s + a.cogs, 0) };
})();
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA3 "Thanh chia phân bổ" + PA3 "Số tiền lên đầu" — CSS .t7rbm): nền canvas.
 * Thẻ đầu: "Số tiền ghi nhận *" ô số lớn (viền xanh) + hai ô Đề xuất | Chênh (khác đề xuất: âm/dương vàng; bằng: "Bằng đề xuất") + dòng căn cứ "3% × tổng tiền mua · đã mua a / b · NCC" (thay nhóm Căn cứ).
 * Nhóm Chứng từ: Số chứng từ (ô bên phải), Ngày chứng từ ›, khác đề xuất → Lý do khác đề xuất * (ô nhiều dòng); lỗi đỏ dưới nhóm.
 * "Phân bổ <số tiền> (xem trước)" + chú giải ■ tồn ■ giá vốn: phân bổ THEO SỐ TIỀN ĐÃ NHẬP (sửa lỗi bản cũ luôn dùng đề xuất) — thanh hai màu, hai số, bình quân; dòng Tổng; câu ⓘ.
 * Đáy một nút "Ghi nhận <số tiền>" (bỏ Huỷ); Ghi nhận lỗi → banner đỏ trên nút.
 */
function mobileRebateRecord(state) {
  const R = REBATE;
  const sub = state === 'errors';
  const amt = state === 'amount-changed' ? 1400000 : R.proposed;
  const diff = amt - R.proposed;
  const req = '<i class="t7rbm-req">*</i>';
  const sec = (t, r = '') => `<h3 class="t7rbm-sec"><span>${t}</span>${r}</h3>`;
  const alloc = R.alloc.map((a) => {
    const part = Math.round(amt * a.part / R.proposed); const inv = Math.round(part * Math.min(a.onHand, a.paid) / a.paid);
    return { ...a, part, inv, cogs: part - inv, after: Math.round((a.onHand * a.before - inv) / a.onHand) };
  });
  const tInv = alloc.reduce((t, a) => t + a.inv, 0); const tCogs = alloc.reduce((t, a) => t + a.cogs, 0);
  const hero = `<section class="t7rbm-hero"><small>Số tiền ghi nhận ${req}</small><span class="t7rbm-big"><b class="t7-mono">${groupPlain(amt)}</b><em>đ</em></span>
    <dl class="t7rbm-cmp"><div><dt>Đề xuất</dt><dd class="t7-mono">${vnd(R.proposed)}</dd></div><div><dt>Chênh</dt>${diff ? `<dd class="t7-mono is-warn">${diff > 0 ? '+' : '−'}${vnd(Math.abs(diff))}</dd>` : '<dd class="is-same">Bằng đề xuất</dd>'}</div></dl>
    <p class="t7rbm-why">${formatPercent(AV.pct)}% × <span class="t7-mono">${vnd(R.base)}</span> tiền mua · đã mua <span class="t7-mono">${formatProgramQuantity(AV.progress)} / ${formatProgramQuantity(AV.target)} ${AV.uom}</span> · ${esc(SUPPLIERS.av)}</p></section>`;
  const form = `<ul class="t7rbm-group t7rbm-form${sub ? ' is-invalid' : ''}"><li><span>Số chứng từ ${req}</span><span class="t7rbm-in${sub ? ' is-invalid' : ''}">${sub ? '<span class="t7rbm-ph">VD: CK-2026-11</span>' : '<b class="t7-mono">CK-AV-2611</b>'}</span></li>
    <li role="button"><span>Ngày chứng từ ${req}</span><b class="t7-mono t7rbm-v">01/12/2026</b>${icon('chevronRight')}</li>
    ${diff ? `<li class="t7rbm-reason"><span>Lý do khác đề xuất ${req}</span><span class="t7rbm-in t7rbm-area"><span class="t7rbm-ph">VD: NCC trừ hàng trả lại</span></span></li>` : ''}</ul>${sub ? '<p class="t7rbm-err">Nhập số chứng từ</p>' : ''}`;
  const legend = '<span class="t7rbm-lg"><i class="is-inv"></i>tồn <i class="is-cogs"></i>giá vốn</span>';
  const allocHtml = `<ul class="t7rbm-group t7rbm-alloc">${alloc.map((a) => `<li><div class="t7rbm-ah"><b>${esc(a.name)}</b><b class="t7-mono">${vnd(a.part)}</b></div><span class="t7rbm-bar" aria-label="Giảm giá trị tồn ${vnd(a.inv)}, giảm giá vốn ${vnd(a.cogs)}"><i class="is-inv" style="flex:${a.inv}"></i><i class="is-cogs" style="flex:${a.cogs}"></i></span><div class="t7rbm-nums t7-mono"><span>${groupPlain(a.inv)}</span><span>${groupPlain(a.cogs)}</span></div><small class="t7-mono">Bình quân ${groupPlain(a.before)} → ${groupPlain(a.after)} đ/${a.uom}</small></li>`).join('')}
    <li class="t7rbm-tot"><span>Tổng</span><span class="t7-mono">tồn ${groupPlain(tInv)} · giá vốn ${groupPlain(tCogs)}</span></li></ul>`;
  const note = `<p class="t7rbm-note">${icon('info')}<span>Hàng đang tồn được coi là thuộc các lần nhập của chương trình (tối đa số đã mua). Ghi nhận xong không sửa được.</span></p>`;
  const warn = state === 'submit-error' ? `<div class="t7rbm-ban">${banner('error', 'Không ghi nhận được chiết khấu. Thử lại.')}</div>` : '';
  return `<div class="t7-page t7rbm">${appBar('Ghi nhận chiết khấu', { leading: back() })}<div class="t7-scroll t7rbm-scroll">
    ${hero}${sec('Chứng từ')}${form}${sec(`Phân bổ ${vnd(amt)} (xem trước)`, legend)}${allocHtml}${note}</div>
    <div class="t7rbm-bottom">${warn}${button(`Ghi nhận ${vnd(amt)}`, { full: true })}</div></div>`;
}
/** state: default | amount-changed | errors | submit-error | not-owner | not-reached | stale | loading | error (+ confirm-sheet ở main.js) */
export function rebateRecordPage(state, v) {
  const wide = v.width >= 1024;
  const title = 'Ghi nhận chiết khấu';
  if (state === 'loading') return page(v, { title, body: `<div class="t7-pad16">${invLoading(['card', 'row', 'card'])}</div>` });
  if (state === 'error') return page(v, { title, body: center(invEmpty({ title: 'Không tải được chương trình', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  const locked = (t) => page(v, { title, body: `<div class="t7-pad16 t7-stackcol">${invLocked(t, '')}${gap(12)}<div class="t7-start">${button('Về chương trình', { variant: 'secondary' })}</div></div>` });
  if (state === 'not-reached') return locked('Chương trình chưa đạt mốc hoặc đã ghi nhận.');
  if (state === 'stale') return page(v, { title, body: scroll(invStale('Chương trình đã được ghi nhận chiết khấu', '', 'Xem chương trình')) });
  if (!wide) return mobileRebateRecord(state);
  const R = REBATE;
  const sub = state === 'errors';
  const amount = state === 'amount-changed' ? '1.400.000' : groupPlain(R.proposed);
  const showReason = parseMoneyInput(amount) !== R.proposed;
  const basis = section('Căn cứ', kvGroup([kvRow('Nhà cung cấp', SUPPLIERS.av), kvRow('Đã mua', `${formatProgramQuantity(AV.progress)} / ${formatProgramQuantity(AV.target)} ${AV.uom}`, { mono: true }),
    kvRow('Tổng tiền mua', vnd(R.base), { mono: true }), kvRow('Mức chiết khấu', `${formatPercent(AV.pct)}%`, { mono: true }), kvRow('Đề xuất', vnd(R.proposed), { mono: true })]));
  const avg = (a) => `${groupPlain(a.before)} → ${groupPlain(a.after)} đ/${a.uom}`;
  const allocTable = wide
    ? table([{ label: 'Sản phẩm' }, { label: 'Tồn / mua', numeric: true }, { label: 'Chiết khấu', numeric: true }, { label: 'Giảm giá trị tồn', numeric: true }, { label: 'Giảm giá vốn', numeric: true }, { label: 'Bình quân', numeric: true }],
      R.alloc.map((a) => [`<span class="t7-cell14">${esc(a.name)}</span>`, `<span class="t7-mono t7sp-m13">${formatProgramQuantity(a.onHand)} / ${formatProgramQuantity(a.paid)} ${a.uom}</span>`, `<span class="t7-mono t7sp-m13">${vnd(a.part)}</span>`,
        `<span class="t7-mono t7sp-m13">${vnd(a.inv)}</span>`, `<span class="t7-mono t7sp-m13">${vnd(a.cogs)}</span>`, `<span class="t7-mono t7sp-m13">${esc(avg(a))}</span>`]))
    : `<div class="t7-stack8">${R.alloc.map((a) => `<div class="t7-card t7-card--p12"><div class="t7sp-ah"><b>${esc(a.name)}</b><span class="t7-mono">${vnd(a.part)}</span></div>${gap(4)}<p class="t7sp-c13">Tồn ${formatProgramQuantity(a.onHand)} / mua ${formatProgramQuantity(a.paid)} ${a.uom}</p>${gap(8)}
      ${kvGroup([kvRow('Giảm giá trị tồn', vnd(a.inv), { mono: true }), kvRow('Giảm giá vốn hàng đã bán', vnd(a.cogs), { mono: true }), kvRow('Bình quân', avg(a), { mono: true })])}</div>`).join('')}</div>`;
  const alloc = section('Phân bổ (xem trước)', `${allocTable}<hr class="t7-divider t7sp-hr16"><p class="t7sp-tot t7-mono">Tổng  tồn ${groupPlain(R.inv)} · giá vốn ${groupPlain(R.cogs)}</p>`);
  const body = `<div class="t7sp-w720">${basis}${gap(16)}
    ${field('Số chứng từ', input({ value: sub ? '' : 'CK-AV-2611', hint: 'VD: CK-2026-11', invalid: sub }), { required: true, error: sub ? 'Nhập số chứng từ' : '' })}${gap(12)}
    ${datePicker({ label: 'Ngày chứng từ', value: '01/12/2026', required: true })}${gap(12)}
    ${field('Số tiền ghi nhận', input({ value: amount, suffix: suffixText('đ') }), { required: true })}
    ${showReason ? `${gap(12)}${field('Lý do khác đề xuất', textArea({ value: '', invalid: false }), { required: true })}` : ''}${gap(16)}${alloc}${gap(16)}
    ${banner('info', 'Hàng đang tồn được coi là thuộc các lần nhập của chương trình (tối đa số đã mua). Ghi nhận xong không sửa được.')}</div>`;
  const warn = state === 'submit-error' ? `${banner('danger', 'Không ghi nhận được chiết khấu. Thử lại.')}${gap(8)}` : '';
  return page(v, { title, body: scroll(body), bottom: `<div class="t7st-foot">${warn}${footer([{ label: 'Huỷ' }, { label: 'Ghi nhận', primary: true }], wide)}</div>` });
}
/** Sheet "Ghi nhận chiết khấu x đ?". */
export const rebateConfirmSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all"><p class="t7sp-p">Giá trị tồn và bình quân của ${REBATE.alloc.filter((a) => a.inv > 0).length} sản phẩm sẽ giảm. Không hoàn tác được.</p>${gap(16)}
  <div class="t7-row2 t7-row2--8">${button('Huỷ', { variant: 'secondary', full: true })}${button('Ghi nhận', { full: true })}</div></div>`, { title: `Ghi nhận chiết khấu ${vnd(REBATE.proposed)}?` });

/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Biên lai" — cùng kiểu Kết quả kiểm kê / Kết quả công bố; CSS .t7kq + .t7kgm-two):
 * phiếu trắng — ✓, "Đã ghi nhận chiết khấu", "NCC · chương trình", "Số tiền ghi nhận" số lớn, 2 ô Giảm giá trị tồn | Giảm giá vốn đã bán;
 * đường cắt; "Giá vốn đã đổi" (bình quân cũ gạch → mới); meta Chứng từ · Ngày chứng từ (Tồn đã đổi: thêm câu nhỏ cuối phiếu). Đáy Về Kho | Xem chương trình.
 */
function mobileRebateResult(state) {
  const R = REBATE;
  const rows = R.alloc.map((a) => `<li><div class="t7kq-ct"><b>${esc(a.name)}</b><span>Bình quân · ${esc(a.uom)}</span></div><div class="t7kq-cn"><span class="t7-mono" aria-label="${groupPlain(a.before)} thành ${groupPlain(a.after)} đồng"><s>${groupPlain(a.before)}</s>${icon('arrowRight')}<b>${groupPlain(a.after)}</b></span></div></li>`).join('');
  const changed = state === 'stock-changed' ? '<p class="t7kgm-chg">Tồn đã đổi từ lúc xem trước, số đã tính lại theo tồn hiện tại.</p>' : '';
  const slip = `<article class="t7kq-slip"><div class="t7kq-top"><span class="t7kq-ic">${icon('check')}</span><h2>Đã ghi nhận chiết khấu</h2><p>${esc(SUPPLIERS.av)} · ${esc(AV.name)}</p>
    <div class="t7kq-amt"><small>Số tiền ghi nhận</small><b class="t7-mono">${vnd(R.proposed)}</b></div>
    <dl class="t7kgm-two"><div><dt>Giảm giá trị tồn</dt><dd class="t7-mono">${vnd(R.inv)}</dd></div><div><dt>Giảm giá vốn đã bán</dt><dd class="t7-mono">${vnd(R.cogs)}</dd></div></dl></div>
    <div class="t7kq-cut" aria-hidden="true"></div><div class="t7kq-mid"><h3>Giá vốn đã đổi</h3><ul>${rows}</ul></div>
    <dl class="t7kq-meta"><div><dt>Chứng từ</dt><dd class="t7-mono">CK-AV-2611</dd></div><div><dt>Ngày chứng từ</dt><dd class="t7-mono">01/12/2026</dd></div>${changed}</dl></article>`;
  return `<div class="t7-page t7kq t7kgm">${appBar('Kết quả', { leading: closeBtn() })}<div class="t7-scroll t7kq-scroll">${slip}</div>
    <div class="t7kq-bottom"><div class="t7kq-acts">${button('Về Kho', { variant: 'secondary', full: true })}${button('Xem chương trình', { full: true })}</div></div></div>`;
}

/** Kết quả ghi nhận (K4ResultPage "Kết quả"). state: done | stock-changed | loading | error */
export function rebateResultPage(state, v) {
  const wide = v.width >= 1024;
  if (state === 'loading') return page(v, { title: 'Kết quả', leading: wide ? '' : closeBtn(), body: `<div class="t7-pad16">${invLoading(['text', 'card', 'row'])}</div>` });
  if (state === 'error') return page(v, { title: 'Kết quả', leading: wide ? '' : closeBtn(), body: center(invEmpty({ title: 'Không tải được kết quả chiết khấu', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  if (!wide) return mobileRebateResult(state);
  const R = REBATE;
  const facts = [kvRow('Giảm giá trị tồn', vnd(R.inv), { mono: true }), kvRow('Giảm giá vốn hàng đã bán', vnd(R.cogs), { mono: true }), kvRow('Chứng từ', 'CK-AV-2611 · 01/12/2026', { mono: true }),
    ...R.alloc.map((a) => kvRow('Tồn kho đã đổi', `${a.name} ${groupPlain(a.before)} đ/${a.uom} → ${groupPlain(a.after)} đ/${a.uom}`, { mono: true }))];
  const extra = state === 'stock-changed' ? `${gap(16)}<p class="t7-small t7-center">Tồn đã đổi từ lúc xem trước, số đã tính lại theo tồn hiện tại.</p>` : '';
  const body = `${gap(16)}<div class="t7rc-k4icon">${icon('checkCircle')}</div>${gap(12)}<h2 class="t7rc-k4t">Đã ghi nhận chiết khấu</h2>${gap(4)}
    <p class="t7-body2 t7-center">${esc(`${vnd(R.proposed)} từ ${SUPPLIERS.av} cho chương trình "${AV.name}".`)}</p>${gap(16)}${kvGroup(facts)}${extra}${gap(16)}${footer([{ label: 'Về Kho' }, { label: 'Xem chương trình', primary: true }], wide)}`;
  return page(v, { title: 'Kết quả', body: scroll(body) });
}

// ---------------------------------------------------------------- P5 So sánh nhà cung cấp (Nobivac DHPPi)
export const COMPARE = [
  // Rà luồng 2026-12-07 (người dùng chốt): An Việt thêm PN-261201-01 (35 hộp, giá gốc 184.825 đ/hộp, 01/12); Minh Dũng 28/11 là 30 hộp.
  { id: 'av', last: 184825, on: '01/12', avg: 182916, n: 3, paid: 250, free: 0, program: 'av-rebate' },
  { id: 'md', last: 188000, on: '28/11', avg: 188000, n: 1, paid: 30, free: 0, other: 'md-tier' },
  { id: 'vm', last: 181500, on: '14/08', avg: 181500, n: 1, paid: 40, free: 2 },
  { id: 'le', name: 'Mua lẻ / khác', last: 195000, on: '05/08', avg: 195000, n: 1, paid: 5, free: 0, system: true },
];
/** state: default | empty | loading | error */
export function supplierComparePage(state, v) {
  const wide = v.width >= 1024;
  const p = byId('nob');
  const base = { title: 'So sánh nhà cung cấp', leading: back('Quay lại'), full: true };
  if (state === 'loading') return page(v, { ...base, body: `<div class="t7-scroll t7-vcenter">${invLoading()}</div>` });
  if (state === 'error') return page(v, { ...base, body: invEmpty({ title: 'Không tải được so sánh', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại' }) });
  if (state === 'empty') return page(v, { ...base, subtitle: p.name, body: invEmpty({ title: 'Chưa nhập sản phẩm này từ nhà cung cấp nào.', desc: '' }) });
  const unit = (x) => `${groupPlain(x)} đ/${p.uom}`;
  const cheapest = 'vm';
  const name = (r) => `<span class="t7sp-sname"><b>${esc(r.name || SUPPLIERS[r.id])}</b>${r.id === cheapest ? badge('Rẻ nhất', { tone: 'success' }) : ''}</span>`;
  const offer = (r) => {
    if (r.system) return '<small class="t7sp-c2">—</small>';
    if (r.program) { const x = prog(r.program); return listRow({ title: x.name, subtitle: KIND_SHORT[x.kind], below: rowBelow(x), trailing: statusBadge(x), cls: 't7sp-offer' }); }
    if (r.other) return `<div class="t7-start"><small class="t7sp-c2">Đang có chương trình khác: ${esc(prog(r.other).name)}</small>${gap(4)}${button('Xem chương trình', { variant: 'link', size: 'small' })}</div>`;
    return `<div class="t7-start"><small class="t7sp-c2">Ưu đãi: Không có</small>${gap(4)}${button('Thêm ưu đãi', { variant: 'tertiary', size: 'small' }).replace('<span>', `${icon('plus')}<span>`)}</div>`;
  };
  let body;
  if (wide) body = `<div class="t7sp-cmp">${table([{ label: 'Nhà cung cấp', w: '145px' }, { label: 'Giá gốc gần nhất', w: '145px' }, { label: 'Bình quân giá gốc', w: '125px' }, { label: 'Số lần nhập', numeric: true, w: '85px' }, { label: 'SL mua / tặng', w: '125px' }, { label: 'Ưu đãi', w: '295px' }],
    COMPARE.map((r) => [name(r), `<span class="t7sp-c13p">${unit(r.last)} (${r.on})</span>`, `<span class="t7sp-c13p">${unit(r.avg)}</span>`, `<span class="t7sp-c13p">${r.n}</span>`, `<span class="t7sp-c13">${formatProgramQuantity(r.paid)} / ${formatProgramQuantity(r.free)} ${p.uom}</span>`, offer(r)]), { cls: 't7sp-cmptable' })}</div>`;
  else body = mobileCompare(p);
  if (!wide) return page(v, { ...base, subtitle: `${p.name} · giá theo ${p.uom}`, body });
  return page(v, { ...base, subtitle: p.name, body });
}


/**
 * So sánh nhà cung cấp iPhone (chốt Impeccable Live 2026-12-04, PA2 "Thanh so giá"). Câu đầu "Bình quân giá gốc / đvt · thanh ngắn hơn là rẻ hơn".
 * Mỗi NCC một thẻ: tên (+ "Rẻ nhất") · thanh dài theo bình quân giá gốc (8–100% từ rẻ nhất tới đắt nhất; rẻ nhất xanh, còn lại xám) + số bình quân ·
 * "Gần nhất … · ngày" | "n lần nhập · mua (+ tặng) đvt" · ô ưu đãi nền xám (chương trình + badge + tiến độ / "Đang có chương trình khác" + Xem /
 * "Chưa có ưu đãi" + "+ Thêm ưu đãi"). "Mua lẻ / khác" viền đứt, không ưu đãi. Câu ⓘ cách tính rẻ nhất.
 */
function mobileCompare(p) {
  const real = COMPARE.filter((r) => !r.system);
  const min = Math.min(...real.map((r) => r.avg));
  const max = Math.max(...COMPARE.map((r) => r.avg));
  const width = (x) => (max === min ? 100 : 8 + Math.round(((x - min) / (max - min)) * 92));
  const offer = (r) => {
    if (r.system) return '';
    if (r.program) {
      const x = prog(r.program);
      const pct = Math.round(Math.min(1, x.progress / x.target) * 100);
      // Rà luồng 2026-12-06: có nút "Xem" như dòng "Đang có chương trình khác" → Chi tiết chương trình (đạt mốc → Ghi nhận chiết khấu).
      return `<div class="t7scm-off"><div class="t7scm-offt"><b>${esc(x.name)}</b>${badge(STATUS[x.status][0], { tone: STATUS[x.status][1], small: true })}</div>
        <div class="t7scm-prog"><i><b style="width:${pct}%"></b></i><small class="t7-mono">${formatProgramQuantity(x.progress)} / ${formatProgramQuantity(x.target)} ${esc(x.uom)}</small><button type="button" class="t7-linkbtn">Xem</button></div></div>`;
    }
    if (r.other) return `<div class="t7scm-off t7scm-off--line"><small>Đang có chương trình khác: ${esc(prog(r.other).name)}</small><button type="button" class="t7-linkbtn">Xem</button></div>`;
    return `<div class="t7scm-off t7scm-off--line"><small>Chưa có ưu đãi</small><button type="button" class="t7-linkbtn">${icon('plus')} Thêm ưu đãi</button></div>`;
  };
  const card = (r) => {
    const best = !r.system && r.avg === min;
    return `<article class="t7scm-card${r.system ? ' is-sys' : ''}">
      <div class="t7scm-top"><b>${esc(r.name || SUPPLIERS[r.id])}</b>${best ? badge('Rẻ nhất', { tone: 'success', small: true }) : ''}</div>
      <div class="t7scm-bar"><i style="width:${width(r.avg)}%"${best ? ' class="is-best"' : ''}></i><b class="t7-mono">${groupPlain(r.avg)} đ</b></div>
      <div class="t7scm-meta"><span>Gần nhất <span class="t7-mono">${groupPlain(r.last)} đ</span> · ${r.on}</span><span>${r.n} lần nhập · ${formatProgramQuantity(r.paid)}${r.free ? ` + ${formatProgramQuantity(r.free)} tặng` : ''} ${esc(p.uom)}</span></div>
      ${offer(r)}</article>`;
  };
  return `<div class="t7-scroll t7scm">
    <p class="t7scm-cap">Bình quân giá gốc / ${esc(p.uom)} · thanh ngắn hơn là rẻ hơn</p>
    <div class="t7scm-stack">${COMPARE.map(card).join('')}</div>
    <p class="t7scm-note">${icon('info')}<span>Rẻ nhất tính theo bình quân giá gốc các lần nhập. "Mua lẻ / khác" là hàng nhập không gắn nhà cung cấp.</span></p></div>`;
}
