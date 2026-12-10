// Đợt 4 · Giá vốn (G5, BJ-13 / BJ-14) — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/costing/{cost_overview_page, cost_method_sheet, cost_run_page, cost_run_blocks,
//   cost_run_sheets, cost_run_detail_sheet, cost_result_page, cost_versions_sheet}.dart, logic/costing/costing_rules.dart,
//   patterns/{k6_task_list, k4_result_page, inventory_footer}.dart
// Route /warehouse/costing/* trong StoreShell (web thanh bên, bó 1120), ngoài nhánh tab (iPhone không thanh dưới).
// VPageScaffold 072 / 074: web contentMaxWidth fullWidth (kín cột 1120); 077 (K4ResultPage): mặc định + hộp 720 trên web.
import { closeBtn, mobileSwitch, mobileTabPage, VALUE_TABS } from './ds.js';
import { adaptiveSheet, appBar, badge, banner, button, esc, filterChips, icon, invDenied, invEmpty, invLoading, invStale,
  kvGroup, kvRow, listRow, scaffold, section, table, toast } from './ds.js';
import { byId } from './data.js';

// ---------------------------------------------------------------- hàm thuần (costing_rules.dart)
const pad2 = (n) => String(n).padStart(2, '0');
/** MoneyFormatter.formatMinorPlain: nhóm 3 bằng dấu chấm, âm → "-". */
export const groupPlain = (v) => `${v < 0 ? '-' : ''}${String(Math.abs(Math.round(v))).replace(/\B(?=(\d{3})+(?!\d))/g, '.')}`;
/** periodLabel: "MM/yyyy". month = [năm, tháng]. */
export const periodLabel = ([y, m]) => `${pad2(m)}/${y}`;
/** runTitle */
export const runTitle = (kind, month) => (kind === 'PERIOD_CLOSE' ? `Chốt kỳ ${periodLabel(month)}` : `Cập nhật giá vốn ${periodLabel(month)}`);
/** signedMoney: 0 → "0 đ"; dương "+1.234 đ"; âm "−1.234 đ" (U+2212). */
export const signedMoney = (v) => (v === 0 ? '0 đ' : `${v > 0 ? '+' : '−'}${groupPlain(Math.abs(v))} đ`);
/** moneyWithSpace: "1.234 đ" / "−1.234 đ". */
export const moneyWithSpace = (v) => `${v < 0 ? '−' : ''}${groupPlain(Math.abs(v))} đ`;
/** formatUnitCostOrTemp */
export const unitOrTemp = (u, uom) => (u == null ? 'Giá tạm' : `${moneyWithSpace(Math.round(u))}/${uom}`);
/** methodCopy → [nhãn, câu]. */
export const methodCopy = (m) => (m === 'PERIODIC'
  ? ['Bình quân cuối kỳ', 'giá vốn mỗi sản phẩm là giá trung bình của tồn đầu kỳ và hàng nhập cả kỳ.']
  : ['Bình quân liên hoàn', 'giá vốn tính lại sau mỗi lần nhập.']);
/** runStatus(CostRunRow) → { label, tone, subtitle }. */
export function runStatus(r) {
  switch (r.status) {
    case 'READY_FOR_REVIEW': return { label: 'Sẵn sàng công bố', tone: 'success', subtitle: `${r.productCount} sản phẩm · đã tính, chờ công bố` };
    case 'PUBLISHED': return { label: 'Đã công bố', tone: 'success', subtitle: r.publishedAt ? `Công bố ${r.publishedAt}` : 'Đã công bố' };
    case 'STALE': return { label: 'Cần tính lại', tone: 'warning', subtitle: `${r.productCount} sản phẩm · dữ liệu đã đổi` };
    default: return { label: 'Cần xử lý', tone: 'warning', subtitle: `${r.blockerCount} việc cần xử lý` };
  }
}
/** blockerView(CostBlocker) → { title, detail, action }. */
export function blockerView(b) {
  const p = b.period ? periodLabel(b.period) : '';
  switch (b.code) {
    case 'PREVIOUS_PERIOD_OPEN': return { title: `Kỳ ${p} chưa chốt`, action: `Chốt kỳ ${p}` };
    case 'PERIOD_NOT_ENDED': return { title: `Tháng ${p} chưa kết thúc`, action: 'Cập nhật giữa kỳ' };
    case 'STOCKTAKE_OPEN': return { title: 'Có phiên kiểm kê chưa ghi nhận', action: 'Mở kiểm kê' };
    case 'RUN_PENDING_REVIEW': return { title: 'Đã có lần tính chờ công bố', action: 'Mở lần tính' };
    case 'LEDGER_MISMATCH': return { title: `Sổ số lượng và sổ giá trị không khớp (${b.productCount ?? 0} sản phẩm)`, detail: 'Liên hệ hỗ trợ; không tự sửa.' };
    default: return { title: 'Không có biến động mới từ lần công bố trước' };
  }
}
/** _fmtQty của sheet Chi tiết tính: số nguyên giữ nguyên, lẻ → toStringAsFixed(2) (dấu chấm — khác formatQuantity). */
const fmtQty = (q) => (Number.isInteger(q) ? String(q) : q.toFixed(2));

// ---------------------------------------------------------------- dữ liệu mẫu
const NOV = [2026, 11];
const CUTOFF = '30/11/2026 · 23:59';
/** Dòng lần tính "Chốt kỳ 11/2026" (phương pháp Bình quân liên hoàn như cost.method ở data.js):
 *  [id, tồn đầu (sl, đơn giá), nhập (sl, đơn giá), chiết khấu NCC, xuất bán sl, hao hụt sl, giá tạm đã ghi khi xuất, bình quân liên hoàn cuối kỳ, giá chính thức cũ]. */
const RAW = [
  ['nob', 80, 182000, 71, 188000, 0, 31, 0, 184000, 185000, null],
  ['amx', 50, 95000, 24, 96500, 0, 33, 0, 95500, 95500, 96000],
  ['enro', 6, 61000, 0, 0, 0, 6, 0, 61000, 61000, 62000],
  ['tylo', 14, 73500, 0, 0, 0, 0, 0, 73500, 73500, 74000],
  ['oxy', 0, 0, 31, 49200, 37200, 20, 0, 48000, 48000, 48000],
  ['fro', 18, 127000, 24, 131000, 0, 6, 0, 128000, 129500, 128000],
  ['rc', 25, 342000, 0, 0, 0, 5, 0, 342000, 340000, 342000],
  ['wk', 0, 0, 96, 14600, 0, 0, 0, 14600, 14600, 14500],
];
/** CostRunLineView: chênh lệch dòng = (bình quân cuối − giá tạm) × số xuất; giá trị tồn cuối = phần còn lại để kiểm cân bằng khớp. */
export const RUN_LINES = RAW.map(([id, oq, ou, iq, iu, rebate, sq, lq, prov, mov, old]) => {
  const p = byId(id);
  const openingValue = oq * ou; const inboundValue = iq * iu;
  const saleRec = sq * prov; const lossRec = lq * prov;
  const cogsTrueUp = sq * (mov - prov); const lossTrueUp = lq * (mov - prov);
  const closingQty = oq + iq - sq - lq;
  const closingValueAfter = openingValue + inboundValue - rebate - saleRec - cogsTrueUp - lossRec - lossTrueUp;
  const periodicAvg = oq + iq ? Math.round((openingValue + inboundValue - rebate) / (oq + iq)) : null;
  return { id, name: p.name, code: p.code, uom: p.uom, openingQty: oq, openingValue, inboundQty: iq, inboundValue, rebateValue: rebate, saleQty: sq, saleValueRecorded: saleRec, cogsTrueUp,
    lossQty: lq, lossValueRecorded: lossRec, lossTrueUp, closingQty, closingValueAfter, movingAvgEnd: mov, periodicAvg,
    oldOfficial: old, newUnitCost: mov, changed: old !== mov, lineAdjust: cogsTrueUp + lossTrueUp, balanceDiff: 0 };
});
const sum = (f) => RUN_LINES.reduce((s, l) => s + f(l), 0);
export const TOTALS = {
  closingValue: sum((l) => l.closingValueAfter),
  cogsValue: sum((l) => l.saleValueRecorded + l.cogsTrueUp),
  cogsAdjust: sum((l) => l.cogsTrueUp),
  valueAdjust: -sum((l) => l.lossTrueUp + l.cogsTrueUp),
};
/** Đối chiếu theo phương pháp còn lại (Bình quân cuối kỳ). */
const ALT = { method: 'PERIODIC', closingValue: sum((l) => l.closingQty * (l.periodicAvg ?? 0)), cogsValue: sum((l) => l.saleQty * (l.periodicAvg ?? 0)) };
const METHOD = 'MOVING';
const CHANGED = RUN_LINES.filter((l) => l.changed).length;

/** CostRunRow của SCR-072. */
const ROWS = {
  ready: { kind: 'PERIOD_CLOSE', month: NOV, status: 'READY_FOR_REVIEW', productCount: 8, valueAdjust: TOTALS.valueAdjust },
  blocked: { kind: 'PERIOD_CLOSE', month: NOV, status: 'BLOCKED', blockerCount: 2, valueAdjust: null },
  stale: { kind: 'MID_PERIOD', month: [2026, 12], status: 'STALE', productCount: 3, valueAdjust: -42000 },
  p10: { kind: 'PERIOD_CLOSE', month: [2026, 10], status: 'PUBLISHED', publishedAt: '03/11/2026', valueAdjust: 118500 },
  m10: { kind: 'MID_PERIOD', month: [2026, 10], status: 'PUBLISHED', publishedAt: '16/10/2026', valueAdjust: -26000 },
  p09: { kind: 'PERIOD_CLOSE', month: [2026, 9], status: 'PUBLISHED', publishedAt: '02/10/2026', valueAdjust: 0 },
};
const DONE = [ROWS.p10, ROWS.m10, ROWS.p09];

// ---------------------------------------------------------------- khung
const back = (label = 'Quay lại') => `<button type="button" class="t7-appbar__back" aria-label="${esc(label)}">${icon('arrowLeft')}</button>`;
/** VPageScaffold: web fullWidth (kín cột 1120), iPhone mặc định. bottom = thanh đáy (đệm 16 / 12). */
function page(v, { title, subtitle = '', leading = back(), actions = '', body, bottom = '' }) {
  const wide = v.width >= 1024;
  const html = scaffold({ appbar: appBar(title, { subtitle, leading, actions }), body, bottomBar: bottom, placeWidth: wide ? 100000 : v.width, windowWidth: v.width });
  return wide ? html.replace(/max-width:[0-9]+px/g, '') : html;
}
const scroll = (inner) => `<div class="t7-scroll t7-pad16">${inner}</div>`;
const center = (inner) => `<div class="t7-scroll t7-pad16 t7-vcenter">${inner}</div>`;
const gap = (h) => `<i class="t7-gap" style="height:${h}px"></i>`;
/** VKeyValueGroup có title: H4 w700 đệm 12 / 12 / 12 / 4. */
const kvTitled = (title, rows) => kvGroup(rows).replace('<div class="t7-kvg">', `<div class="t7-kvg"><b class="t7st-kvt">${esc(title)}</b>`);
/** InventoryFooter (inventory_footer.dart): web hàng canh phải khe 12; iPhone 1 nút full / 2 nút chia đều / ≥ 3 hoặc nhãn > 17 → dọc, chính trên. */
function footer(actions, wide) {
  const b = (a, full) => button(a.label, { variant: a.primary ? 'primary' : 'secondary', full });
  if (wide) return `<div class="t7-foot t7-foot--web${actions.length >= 3 ? ' t7cg-wrap' : ''}">${actions.map((a) => b(a, false)).join('')}</div>`;
  if (actions.length === 1) return b(actions[0], true);
  if (actions.length >= 3 || actions.some((a) => a.label.length > 17)) return `<div class="t7-stack8">${[...actions.filter((a) => a.primary), ...actions.filter((a) => !a.primary)].map((a) => b(a, true)).join('')}</div>`;
  return `<div class="t7-row2 t7-row2--8">${actions.map((a) => b(a, true)).join('')}</div>`;
}

// ---------------------------------------------------------------- SCR-072 Giá vốn
const OVERVIEW = {
  todo: { runs: [ROWS.ready, ...DONE], locked: true, pending: true, filter: 'todo' },
  attention: { runs: [ROWS.blocked, ROWS.stale, ...DONE], locked: true, pending: false, filter: 'todo' },
  done: { runs: [ROWS.ready, ...DONE], locked: true, pending: true, filter: 'done' },
  'todo-empty': { runs: DONE, locked: true, pending: false, filter: 'todo' },
  first: { runs: [], locked: false, pending: false, filter: 'todo' },
};
// SCR-072 iPhone (chốt Impeccable Live 2026-12-05, PA1 "Việc cần làm nổi lên" — CSS .t7gv): dải trắng phân đoạn Cần làm n | Đã công bố n;
// Cần làm: mỗi lần tính một thẻ lớn (badge + ›, tiêu đề 20, phụ đề, kẻ ngang "Chênh lệch sẽ ghi" số mono lớn) + câu ⓘ khi có lần chờ công bố;
// Đã công bố: nhóm dòng tên | "Công bố dd/mm" + số chênh lệch phải; chưa có lần tính: không phân đoạn, trạng thái trống; đáy nút như cũ.
function mobileCostOverview(d, todo, done, acts) {
  // "Đổi" phương pháp (khi chưa công bố lần đầu) nằm ở dòng Phương pháp giá vốn trong trang, không trên app bar (chốt Live 2026-12-05 PA1).
  const bar = appBar('Giá trị kho', { subtitle: `Giá vốn: ${methodCopy(METHOD)[0]}`, leading: back('Quay về Kho') });
  const adj = (r) => (r.valueAdjust != null ? signedMoney(r.valueAdjust) : '—');
  let tools = '';
  let body;
  const [mLabel, mSentence] = methodCopy(METHOD);
  const policy = d.locked ? '' : `<h3 class="t7gv-sec">Chính sách</h3><button type="button" class="t7gv-pol"><span><small>Phương pháp giá vốn</small><b>${mLabel}</b><em>${esc(mSentence[0].toUpperCase() + mSentence.slice(1))}</em></span><i>Đổi ${icon('chevronRight')}</i></button>
    <p class="t7gv-hint">${icon('info')}<span>Chỉ đổi được trước lần công bố giá vốn đầu tiên.</span></p>`;
  // Chưa có lần tính (chốt Live 2026-12-05 PA1 "Trống trước, phương pháp sau"): thẻ trống + nhóm Chính sách có dòng Đổi ›.
  if (todo.length + done.length === 0) body = `<div class="t7gv-first"><span class="t7gv-fic">${icon('coins')}</span><b>Không có công việc giá vốn</b><span>Chưa có phạm vi cần cập nhật hoặc chốt kỳ.</span></div>${policy}`;
  else {
    const segs = [['todo', 'Cần làm', todo.length], ['done', 'Đã công bố', done.length]];
    tools = `<div class="t7gv-tools"><div class="t7gv-seg" role="tablist">${segs.map(([k, t, n]) => `<button type="button" role="tab" aria-selected="${k === d.filter}"${k === d.filter ? ' class="is-on"' : ''}>${t} <b>${n}</b></button>`).join('')}</div></div>`;
    const rows = d.filter === 'done' ? done : todo;
    const group = (list) => `<ul class="t7gv-group">${list.map((r) => { const m = runStatus(r); return `<li role="button"><div class="t7gv-t"><b>${esc(runTitle(r.kind, r.month))}</b><span>${esc(m.subtitle)}</span></div><b class="t7-mono t7gv-n">${esc(adj(r))}</b>${icon('chevronRight')}</li>`; }).join('')}</ul>`;
    // Hết việc (chốt Live 2026-12-05 PA1): thẻ ✓ + "Công bố gần nhất" (một dòng bấm được) + "Xem tất cả ›".
    if (!rows.length && d.filter === 'todo') body = `<div class="t7gv-done">${icon('checkCircle')}<b>Không còn việc cần làm</b><span>Chọn mục khác để xem thêm.</span></div>
      ${done.length ? `<h3 class="t7gv-sec">Công bố gần nhất</h3>${group(done.slice(0, 1))}` : ''}<button type="button" class="t7gv-all">Xem tất cả ${icon('chevronRight')}</button>`;
    else if (!rows.length) body = `<div class="t7gv-empty">${invEmpty({ title: 'Chưa có kỳ nào được công bố', desc: 'Chọn mục khác để xem thêm.', action: 'Xem tất cả', fill: false })}</div>`;
    else if (d.filter === 'done') body = group(rows);
    else {
      body = rows.map((r) => { const m = runStatus(r); return `<button type="button" class="t7gv-task"><div class="t7gv-th">${badge(m.label, { tone: m.tone })}${icon('chevronRight')}</div>
        <b class="t7gv-tt">${esc(runTitle(r.kind, r.month))}</b><span class="t7gv-ts">${esc(m.subtitle)}</span><div class="t7gv-adj"><span>Chênh lệch sẽ ghi</span><b class="t7-mono">${esc(adj(r))}</b></div></button>`; }).join('');
      if (rows.some((r) => r.status === 'READY_FOR_REVIEW')) body += `<p class="t7gv-note">${icon('info')}<span>Mở lần tính để xem từng sản phẩm trước khi công bố.</span></p>`;
    }
  }
  return `<div class="t7-page t7gv">${bar}${mobileSwitch(VALUE_TABS, 0)}${tools}<div class="t7-scroll t7gv-scroll">${body}</div><div class="t7gv-bottom">${footer(acts, false)}</div></div>`;
}
/** state: todo | attention | done | todo-empty | first | loading | denied | error (+ method-sheet ở main.js) */
export function costOverviewPage(state, v) {
  const wide = v.width >= 1024;
  const base = { title: 'Giá vốn', leading: back('Quay về Kho') };
  if (!wide && state === 'loading') return mobileTabPage('Giá trị kho', mobileSwitch(VALUE_TABS, 0), scroll(invLoading(['row', 'row', 'row'])));
  if (!wide && state === 'error') return mobileTabPage('Giá trị kho', mobileSwitch(VALUE_TABS, 0), center(invEmpty({ title: 'Không tải được dữ liệu giá vốn', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })));
  if (state === 'loading') return page(v, { ...base, body: `<div class="t7-pad16">${invLoading(['row', 'row', 'row'])}</div>` });
  if (state === 'error') return page(v, { ...base, body: center(invEmpty({ title: 'Không tải được dữ liệu giá vốn', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  const d = OVERVIEW[state] || OVERVIEW.todo;
  const todo = d.runs.filter((r) => r.status !== 'PUBLISHED' && r.status !== 'SUPERSEDED');
  const done = d.runs.filter((r) => r.status === 'PUBLISHED');
  const acts = [];
  if (!d.pending) acts.push({ label: 'Cập nhật giữa kỳ' });
  // Nút chốt kỳ (rà luồng 2026-12-06): kỳ 11/2026 đang có lần tính chưa công bố → "Tiếp tục chốt kỳ" mở lần tính đó; đã công bố → ẩn.
  const run11 = d.runs.find((r) => r.kind === 'PERIOD_CLOSE' && r.month[0] === NOV[0] && r.month[1] === NOV[1]);
  if (!run11) acts.push({ label: 'Chốt kỳ 11/2026', primary: true });
  else if (run11.status !== 'PUBLISHED') acts.push({ label: 'Tiếp tục chốt kỳ 11/2026', primary: true });
  if (!wide) return mobileCostOverview(d, todo, done, acts);
  const rows = d.filter === 'done' ? done : todo;
  let content;
  if (todo.length + done.length === 0) content = invEmpty({ title: 'Không có công việc giá vốn', desc: 'Chưa có phạm vi cần cập nhật hoặc chốt kỳ.', fill: false });
  else {
    const chips = filterChips([['todo', 'Cần làm', todo.length], ['done', 'Đã công bố', done.length]], d.filter);
    let list;
    if (!rows.length) list = invEmpty({ title: d.filter === 'done' ? 'Chưa có kỳ nào được công bố' : 'Không còn việc cần làm', desc: 'Chọn mục khác để xem thêm.', action: 'Xem tất cả', fill: false });
    else if (wide) list = table([{ label: 'Lần tính' }, { label: 'Kỳ' }, { label: 'Phạm vi' }, { label: 'Chênh lệch sẽ ghi', numeric: true }, { label: 'Tình trạng' }],
      rows.map((r) => { const m = runStatus(r); return [`<span class="t7cg-c500">${esc(runTitle(r.kind, r.month))}</span>`, `<span class="t7-mono">${periodLabel(r.month)}</span>`, '<span class="t7cg-c2">Toàn bộ sản phẩm</span>',
        `<span class="t7-mono">${r.valueAdjust != null ? esc(signedMoney(r.valueAdjust)) : '—'}</span>`, badge(m.label, { tone: m.tone })]; }), { cls: 't7-table--click' });
    else list = `<div class="t7-stack8">${rows.map((r) => { const m = runStatus(r); return listRow({ title: runTitle(r.kind, r.month), subtitle: m.subtitle, trailing: badge(m.label, { tone: m.tone }) }); }).join('')}</div>`;
    content = `${chips}${gap(12)}${list}`;
  }
  return page(v, { ...base, subtitle: `Chính sách: ${methodCopy(METHOD)[0]}`, actions: d.locked ? '' : button('Đổi', { variant: 'tertiary' }), body: scroll(content), bottom: footer(acts, wide) });
}
/** Sheet "Chọn phương pháp giá vốn" (VChoiceList + câu + Quay lại | Lưu — Lưu mờ khi chưa đổi). */
export function costMethodSheet(w, { selected = 'MOVING' } = {}) {
  const cap = (s) => s[0].toUpperCase() + s.slice(1);
  // iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS + ✓" — CSS .t7pm, cùng khung sheet Mặt hàng khớp / Lịch sử giá vốn):
  // nền canvas, tiêu đề + phụ đề "Chỉ đổi được…" + nút × tròn; nhóm 2 dòng tên + câu, ✓ phải ở dòng đang chọn; một nút Lưu (mờ khi chưa đổi).
  if (w < 1024) {
    const rows = ['MOVING', 'PERIODIC'].map((m) => `<li role="radio" aria-checked="${m === selected}"><div><b>${methodCopy(m)[0]}</b><span>${esc(cap(methodCopy(m)[1]))}</span></div><i>${m === selected ? icon('check') : ''}</i></li>`).join('');
    return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7pm" role="dialog" aria-modal="true" aria-label="Chọn phương pháp giá vốn"><div class="sh-sheet__handle" aria-hidden="true"></div>
      <div class="t7pm-head"><div><h2>Chọn phương pháp giá vốn</h2><p>Chỉ đổi được trước lần công bố giá vốn đầu tiên.</p></div><button type="button" class="t7pm-x" aria-label="Đóng">${icon('close')}</button></div>
      <div class="t7pm-body"><ul class="t7pm-group" role="radiogroup">${rows}</ul></div><div class="t7pm-act">${button('Lưu', { full: true, disabled: selected === METHOD })}</div></section></div>`;
  }
  const choices = ['MOVING', 'PERIODIC'].map((m) => `<div class="t7st-choice" role="radio" aria-checked="${m === selected}"><span class="t7-choice__hit"><span class="t7-radio${m === selected ? ' is-on' : ''}"></span></span><span><b>${methodCopy(m)[0]}</b><small>${esc(cap(methodCopy(m)[1]))}</small></span></div>`).join('');
  const body = `<div class="t7-pad16all"><div class="t7st-choices">${choices}</div>${gap(12)}<p class="t7-small">Chỉ đổi được trước lần công bố giá vốn đầu tiên.</p>${gap(16)}
    <div class="t7-row2 t7-row2--8">${button('Quay lại', { variant: 'secondary', full: true })}${button('Lưu', { full: true, disabled: selected === METHOD })}</div></div>`;
  return adaptiveSheet(w, body, { title: 'Chọn phương pháp giá vốn' });
}

// ---------------------------------------------------------------- SCR-074 Chốt kỳ / Cập nhật giá vốn
/** CostMethodBlock: VSection "Phương pháp" — nhãn w600 + " — câu"; câu nhỏ; (nút secondary "Xem đối chiếu theo …"). */
function methodBlock(method, alt = null) {
  const [label, sentence] = methodCopy(method);
  return section('Phương pháp', `<p class="t7cg-method"><b>${label}</b> — ${esc(sentence)}</p>${gap(8)}<p class="t7-small">Theo chính sách của cửa hàng; không đổi theo lần tính.</p>
    ${alt ? `${gap(12)}<div class="t7-start">${button(`Xem đối chiếu theo ${methodCopy(alt)[0]}`, { variant: 'secondary' })}</div>` : ''}`);
}
const metricCards = () => `<div class="t7cg-metrics">${[['Giá trị tồn cuối', TOTALS.closingValue], ['Giá vốn xuất', TOTALS.cogsValue]].map(([k, val]) => `<div><small>${k}</small><b class="t7-mono">${esc(moneyWithSpace(val))}</b></div>`).join('')}</div>`;
const writesBlock = () => section('Thay đổi sẽ ghi khi công bố', `<p class="t7-small">Chỉ phần chênh lệch dưới đây được ghi; chứng từ lịch sử không bị sửa.</p>${gap(12)}
  ${kvGroup([kvRow('Điều chỉnh giá vốn xuất', signedMoney(TOTALS.cogsAdjust), { mono: true }), kvRow('Điều chỉnh giá trị tồn', signedMoney(TOTALS.valueAdjust), { mono: true })])}`);
/** CostProductMobileRow: VListRow (không chevron) "cũ → mới" / "Giữ …"; trailing số điều chỉnh hoặc badge "Không đổi". */
const productRow = (l) => listRow({
  title: l.name, nav: false,
  subtitle: l.changed ? `${unitOrTemp(l.oldOfficial, l.uom)} → ${moneyWithSpace(l.newUnitCost)}/${l.uom}` : `Giữ ${unitOrTemp(l.oldOfficial, l.uom)}`,
  trailing: l.lineAdjust !== 0 ? `<b class="t7-mono t7cg-adj">${esc(signedMoney(l.lineAdjust))}</b>` : badge('Không đổi'),
});
function productsBlock(wide) {
  let inner;
  if (wide) inner = table([{ label: 'Sản phẩm' }, { label: 'Giá vốn cũ', numeric: true }, { label: 'Giá vốn mới', numeric: true }, { label: 'Chênh lệch', numeric: true }],
    RUN_LINES.map((l) => [`<div class="t7-cellname"><b>${esc(l.name)}</b><small>${esc(l.code)}</small></div>`, `<span class="t7-mono">${esc(unitOrTemp(l.oldOfficial, l.uom))}</span>`,
      `<span class="t7-mono">${l.changed ? esc(`${moneyWithSpace(l.newUnitCost)}/${l.uom}`) : '—'}</span>`, l.lineAdjust !== 0 ? `<span class="t7-mono">${esc(signedMoney(l.lineAdjust))}</span>` : badge('Không đổi')]));
  else {
    const top = RUN_LINES.filter((l) => l.lineAdjust !== 0).slice(0, 3);
    inner = `<div class="t7cg-rows">${(top.length ? top : RUN_LINES.slice(0, 3)).map(productRow).join('<hr>')}</div>${gap(12)}${button(`Xem ${RUN_LINES.length} sản phẩm`, { variant: 'secondary', full: true })}`;
  }
  return section('Theo sản phẩm', `${inner}${gap(12)}<div class="${wide ? 't7-start' : ''}">${button('Xem chi tiết tính', { variant: 'secondary', full: !wide })}</div>`);
}
/** CostBlockerList: hộp viền bo 12; mỗi dòng icon cảnh báo 20 vàng + tiêu đề 14 w600 (+ chi tiết 13) + nút secondary (web bên phải, iPhone dưới). */
function blockerList(blockers, wide) {
  const row = (b) => { const bv = blockerView(b); const act = bv.action ? button(bv.action, { variant: 'secondary' }) : '';
    return `<div class="t7cg-blk${wide ? ' t7cg-blk--web' : ''}"><i class="t7cg-blk__ic">${icon('alert')}</i><div class="t7cg-blk__t"><b>${esc(bv.title)}</b>${bv.detail ? `<small>${esc(bv.detail)}</small>` : ''}${!wide && act ? `<span>${act}</span>` : ''}</div>${wide && act ? act : ''}</div>`; };
  return `<div class="t7cg-blks">${blockers.map(row).join('<hr>')}</div>`;
}
/** Thanh đáy có "Bỏ lần tính" (tertiary đỏ) + nút chính (web canh phải; iPhone nút chính giãn). */
const discardBar = (wide, label) => (wide
  ? `<div class="t7-foot t7-foot--web">${button('Bỏ lần tính', { variant: 'tertiary', tone: 'danger' })}${button(label)}</div>`
  : `<div class="t7cg-dbar">${button('Bỏ lần tính', { variant: 'tertiary', tone: 'danger' })}${button(label, { full: true })}</div>`);

// SCR-074 iPhone · Sẵn sàng (chốt Impeccable Live 2026-12-05, PA1 "Ghi gì khi công bố lên đầu" — CSS .t7crm): app bar + ⋯ (Bỏ lần tính trong menu);
// thẻ đầu: badge Sẵn sàng công bố | phương pháp, "Thay đổi sẽ ghi khi công bố" 2 ô số lớn (âm màu vàng) + câu; 2 ô Giá trị tồn cuối · Giá vốn xuất;
// "Theo sản phẩm" n có điều chỉnh · n không: nhóm dòng có điều chỉnh (cũ → mới mono) + "Xem n sản phẩm ›" (sheet Theo sản phẩm);
// nhóm dòng Xem chi tiết tính · Xem đối chiếu theo …; đáy một nút Công bố giá vốn.
// Đã công bố (rà luồng 2026-12-06, published = true): mở từ dòng "Đã công bố" / sheet Lịch sử giá vốn — chỉ đọc: badge Đã công bố + giờ công bố, "Đã ghi khi công bố", không ⋯, không thanh đáy.
function mobileCostRunReady(subtitle, published = false) {
  const more = published ? '' : `<button type="button" class="t7crm-more" aria-label="Thao tác khác: Bỏ lần tính">${icon('moreVert')}</button>`;
  const bar = appBar(runTitle('PERIOD_CLOSE', NOV), { subtitle, leading: back('Quay về Giá vốn'), actions: more });
  const adj = RUN_LINES.filter((l) => l.lineAdjust !== 0);
  const neg = (v) => (v < 0 ? ' is-neg' : '');
  const row = (l) => `<li><div class="t7crm-t"><b>${esc(l.name)}</b><span class="t7-mono">${esc(`${unitOrTemp(l.oldOfficial, l.uom)} → ${moneyWithSpace(l.newUnitCost)}/${l.uom}`)}</span></div><b class="t7-mono t7crm-adj${neg(l.lineAdjust)}">${esc(signedMoney(l.lineAdjust))}</b></li>`;
  const body = `<section class="t7crm-hero"><div class="t7crm-hh">${badge(published ? 'Đã công bố' : 'Sẵn sàng công bố', { tone: 'success' })}<span>${published ? 'Công bố 01/12/2026 · 09:41' : methodCopy(METHOD)[0]}</span></div><h3>${published ? 'Đã ghi khi công bố' : 'Thay đổi sẽ ghi khi công bố'}</h3>
    <dl><div><dt>Điều chỉnh giá vốn xuất</dt><dd class="t7-mono${neg(TOTALS.cogsAdjust)}">${esc(signedMoney(TOTALS.cogsAdjust))}</dd></div><div><dt>Điều chỉnh giá trị tồn</dt><dd class="t7-mono${neg(TOTALS.valueAdjust)}">${esc(signedMoney(TOTALS.valueAdjust))}</dd></div></dl>
    <p>${published ? `${methodCopy(METHOD)[0]} · chỉ phần chênh lệch được ghi; chứng từ lịch sử không bị sửa.` : 'Chỉ phần chênh lệch dưới đây được ghi; chứng từ lịch sử không bị sửa.'}</p></section>
    <div class="t7crm-two"><div><small>Giá trị tồn cuối</small><b class="t7-mono">${esc(moneyWithSpace(TOTALS.closingValue))}</b></div><div><small>Giá vốn xuất</small><b class="t7-mono">${esc(moneyWithSpace(TOTALS.cogsValue))}</b></div></div>
    <h3 class="t7crm-sec">Theo sản phẩm <span>${adj.length} có điều chỉnh · ${RUN_LINES.length - adj.length} không</span></h3>
    <ul class="t7crm-group">${adj.map(row).join('')}<li role="button" class="t7crm-all"><span>Xem ${RUN_LINES.length} sản phẩm</span>${icon('chevronRight')}</li></ul>
    <ul class="t7crm-links"><li role="button">${icon('list')}<span>Xem chi tiết tính</span>${icon('chevronRight')}</li><li role="button">${icon('swapVert')}<span>Xem đối chiếu theo ${methodCopy(ALT.method)[0]}</span>${icon('chevronRight')}</li></ul>`;
  return `<div class="t7-page t7crm">${bar}<div class="t7-scroll t7crm-scroll">${body}</div>${published ? '' : `<div class="t7crm-bottom">${button('Công bố giá vốn', { full: true })}</div>`}</div>`;
}
// SCR-074 iPhone · Lần tính mới (chốt Impeccable Live 2026-12-05, PA2 "Ba bước" — CSS .t7cdm): dải trắng ① Tính giá vốn — ② Rà soát — ③ Công bố (bước 1 sáng);
// tiêu đề "Tính giá vốn kỳ 11/2026" + câu (chữ như web draft); nhóm Kỳ · Phạm vi · Thời điểm chốt; dòng ⓘ phương pháp; đáy "Tính giá vốn".
/** Dải ba bước iPhone SCR-074 (Tính giá vốn → Rà soát → Công bố); first = 'on' | 'warn' (bước 1 dấu ! vàng khi bị chặn). */
const runSteps = (first = 'on') => `<div class="t7cdm-steps">${['Tính giá vốn', 'Rà soát', 'Công bố'].map((t, i) => (i === 0
  ? `<div class="is-${first}" aria-current="step"><i>${first === 'warn' ? '!' : 1}</i><span>${t}</span></div>`
  : `<div><i>${i + 1}</i><span>${t}</span></div>`)).join('<b aria-hidden="true"></b>')}</div>`;
const methodLine = () => { const [l, sen] = methodCopy(METHOD); return `<p class="t7cdm-m">${icon('info')}<span><b>${l}</b> — ${esc(sen)} Theo chính sách của cửa hàng; không đổi theo lần tính.</span></p>`; };
function mobileCostRunDraft() {
  const bar = appBar(runTitle('PERIOD_CLOSE', NOV), { leading: back('Quay về Giá vốn') });
  const facts = [['Kỳ', periodLabel(NOV), true], ['Phạm vi', 'Toàn bộ sản phẩm'], ['Thời điểm chốt', CUTOFF, true]];
  const [mLabel, mSentence] = methodCopy(METHOD);
  const body = `<h2 class="t7cdm-h">Tính giá vốn kỳ ${periodLabel(NOV)}</h2><p class="t7cdm-p">Hệ thống tính giá vốn cho ${RUN_LINES.length} sản phẩm đến thời điểm chốt. Bạn rà soát kết quả trước khi công bố.</p>
    <ul class="t7cdm-group">${facts.map(([k, val, m]) => `<li><span>${k}</span><b${m ? ' class="t7-mono"' : ''}>${esc(val)}</b></li>`).join('')}</ul>
    <p class="t7cdm-m">${icon('info')}<span><b>${mLabel}</b> — ${esc(mSentence)} Theo chính sách của cửa hàng; không đổi theo lần tính.</span></p>`;
  return `<div class="t7-page t7cdm">${bar}${runSteps()}<div class="t7-scroll t7cdm-scroll">${body}</div><div class="t7cdm-bottom">${button('Tính giá vốn', { full: true })}</div></div>`;
}
// SCR-074 iPhone · Bị chặn / Đã gỡ chặn (chốt Impeccable Live 2026-12-05, PA1 "Ba bước + việc chặn" — CSS .t7cdm + .t7cbm): app bar + ⋯ (Bỏ lần tính trong menu);
// dải ba bước, bước 1 dấu ! vàng khi còn chặn; tiêu đề "Chưa công bố được" + câu; nhóm việc chặn (icon vàng, tiêu đề, chi tiết, nút viên hành động phải);
// dòng ⓘ phương pháp; đáy "Còn n việc chặn" + Tính lại. Đã gỡ chặn: bước 1 thường, "Đã xử lý hết việc chặn" + "Tính lại để có kết quả mới.", không nhóm.
function mobileCostRunBlocked(subtitle, blockers) {
  const more = `<button type="button" class="t7cbm-more" aria-label="Thao tác khác: Bỏ lần tính">${icon('moreVert')}</button>`;
  const bar = appBar(runTitle('PERIOD_CLOSE', NOV), { subtitle, leading: back('Quay về Giá vốn'), actions: more });
  const n = blockers.length;
  const head = n ? `<h2 class="t7cdm-h">Chưa công bố được</h2><p class="t7cdm-p">Xử lý ${n} việc dưới đây rồi tính lại.</p>` : '<h2 class="t7cdm-h">Đã xử lý hết việc chặn</h2><p class="t7cdm-p">Tính lại để có kết quả mới.</p>';
  const list = n ? `<ul class="t7cbm-group">${blockers.map((b) => { const bv = blockerView(b); return `<li><i class="t7cbm-ic">${icon('alert')}</i><div><b>${esc(bv.title)}</b>${bv.detail ? `<span>${esc(bv.detail)}</span>` : ''}</div>${bv.action ? `<button type="button" class="t7cbm-act">${esc(bv.action)}</button>` : ''}</li>`; }).join('')}</ul>` : '';
  const bottom = `${n ? `<p class="t7cbm-why">Còn ${n} việc chặn</p>` : ''}${button('Tính lại', { full: true })}`;
  return `<div class="t7-page t7cdm t7cbm">${bar}${runSteps(n ? 'warn' : 'on')}<div class="t7-scroll t7cdm-scroll">${head}${list}${methodLine()}</div><div class="t7cdm-bottom">${bottom}</div></div>`;
}
/** state: draft | calculating | ready | published | blocked | blocked-cleared | stale | superseded | publish-error | error (+ sheet ở main.js) */
export function costRunPage(state, v) {
  const wide = v.width >= 1024;
  const title = runTitle('PERIOD_CLOSE', NOV);
  const subtitle = `${RUN_LINES.length} sản phẩm · Thời điểm chốt ${CUTOFF}`;
  const base = { title, leading: back('Quay về Giá vốn') };
  if (state === 'draft' && !wide) return mobileCostRunDraft();
  if (state === 'published' && !wide) return mobileCostRunReady(subtitle, true);
  if (state === 'draft') return page(v, { ...base, body: scroll(`${kvGroup([kvRow('Kỳ', periodLabel(NOV), { mono: true }), kvRow('Phạm vi', 'Toàn bộ sản phẩm')])}${gap(16)}${methodBlock('MOVING')}`), bottom: footer([{ label: 'Tính giá vốn', primary: true }], wide) });
  if (state === 'calculating') return page(v, { ...base, body: `<div class="t7-pad16">${invLoading(['heading', 'card', 'card'])}${gap(12)}<p class="t7-small">Có thể rời màn hình. Kết quả được lưu trong cùng lần tính.</p></div>` });
  if (state === 'error') return page(v, { ...base, body: center(invEmpty({ title: 'Không tải được lần tính giá vốn', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  if (state === 'superseded') return page(v, { ...base, subtitle, body: scroll(invStale('Lần tính đã được thay', 'Lần tính này đã bị bỏ hoặc thay bằng lần tính kế tiếp.', 'Về giá vốn')) });
  if (state === 'stale') return page(v, { ...base, subtitle, body: scroll(`${invStale('Dữ liệu đầu vào đã thay đổi', 'Kết quả cũ được giữ để truy vết nhưng không còn đủ điều kiện công bố.', 'Tạo lần tính kế tiếp')}${gap(16)}${methodBlock(METHOD)}`) });
  if (state === 'blocked' || state === 'blocked-cleared') {
    const blockers = state === 'blocked' ? [{ code: 'STOCKTAKE_OPEN' }, { code: 'LEDGER_MISMATCH', productCount: 1 }] : [];
    if (!wide) return mobileCostRunBlocked(subtitle, blockers);
    const head = blockers.length ? banner('warning', 'Chưa công bố được', `Xử lý ${blockers.length} việc dưới đây rồi tính lại.`) : banner('info', 'Đã xử lý hết việc chặn', 'Tính lại để có kết quả mới.');
    return page(v, { ...base, subtitle, body: scroll(`${head}${blockers.length ? `${gap(12)}${blockerList(blockers, wide)}` : ''}${gap(16)}${methodBlock(METHOD)}`), bottom: discardBar(wide, 'Tính lại') });
  }
  // ready (READY_FOR_REVIEW): iPhone mobileCostRunReady; web K7Split wideMain (7 | 5).
  if (!wide) {
    const html = mobileCostRunReady(subtitle);
    return state === 'publish-error' ? { html, toastHtml: toast('danger', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', '', { bottom: 96 }) } : html;
  }
  const main = `${metricCards()}${gap(16)}${writesBlock()}${gap(16)}${productsBlock(wide)}${gap(16)}${methodBlock(METHOD, ALT.method)}`;
  const aside = kvTitled('Tóm tắt', [kvRow('Kỳ', periodLabel(NOV), { mono: true }), kvRow('Phạm vi', 'Toàn bộ sản phẩm'), kvRow('Thời điểm chốt', CUTOFF, { mono: true }), kvRow('Phương pháp', methodCopy(METHOD)[0])]);
  const body = wide ? `<div class="t7-split75"><div class="t7-split75__main">${main}</div><div class="t7-split75__aside">${aside}</div></div>` : main;
  const html = page(v, { ...base, subtitle, body: scroll(body), bottom: discardBar(wide, 'Công bố giá vốn') });
  return state === 'publish-error' ? { html, toastHtml: toast('danger', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', '', { bottom: wide ? 88 : 96 }) } : html;
}
/** Sheet "Công bố giá vốn?". iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7pbm, cùng khung sheet Chọn phương pháp):
 * nền canvas, tiêu đề + câu làm phụ đề + nút × tròn; nhóm "Sẽ ghi khi công bố" (2 dòng điều chỉnh, âm màu vàng) + nhóm "Lần tính" (Kỳ ghi nhận · Phạm vi · Phương pháp); một nút Công bố giá vốn. */
function mobilePublishSheet() {
  const rows = (list) => `<ul class="t7pbm-group">${list.map(([k, val, cls]) => `<li><span>${k}</span><b class="${cls}">${esc(val)}</b></li>`).join('')}</ul>`;
  const neg = (v) => `t7-mono${v < 0 ? ' is-neg' : ''}`;
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7pbm" role="dialog" aria-modal="true" aria-label="Công bố giá vốn?"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7pbm-head"><div><h2>Công bố giá vốn?</h2><p>Kết quả đã rà soát sẽ có hiệu lực. Hệ thống chỉ ghi phần chênh lệch, không sửa chứng từ lịch sử.</p></div><button type="button" class="t7pbm-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7pbm-body"><h3 class="t7pbm-sec">Sẽ ghi khi công bố</h3>${rows([['Điều chỉnh giá vốn xuất', signedMoney(TOTALS.cogsAdjust), neg(TOTALS.cogsAdjust)], ['Điều chỉnh giá trị tồn', signedMoney(TOTALS.valueAdjust), neg(TOTALS.valueAdjust)]])}
    <h3 class="t7pbm-sec">Lần tính</h3>${rows([['Kỳ ghi nhận', periodLabel(NOV), 't7-mono'], ['Phạm vi', 'Toàn bộ sản phẩm', ''], ['Phương pháp', methodCopy(METHOD)[0], '']])}</div>
    <div class="t7pbm-act">${button('Công bố giá vốn', { full: true })}</div></section></div>`;
}
export const costPublishSheet = (w) => (w < 1024 ? mobilePublishSheet() : adaptiveSheet(w, `<div class="t7-pad16all"><p class="t7-body2 t7cg-p">Kết quả đã rà soát sẽ có hiệu lực. Hệ thống chỉ ghi phần chênh lệch, không sửa chứng từ lịch sử.</p>${gap(12)}
  ${kvGroup([kvRow('Kỳ ghi nhận', periodLabel(NOV), { mono: true }), kvRow('Phạm vi', 'Toàn bộ sản phẩm'), kvRow('Phương pháp', methodCopy(METHOD)[0]), kvRow('Điều chỉnh giá vốn xuất', signedMoney(TOTALS.cogsAdjust), { mono: true }), kvRow('Điều chỉnh giá trị tồn', signedMoney(TOTALS.valueAdjust), { mono: true })])}
  ${gap(16)}<div class="t7-row2 t7-row2--8">${button('Quay lại', { variant: 'secondary', full: true })}${button('Công bố giá vốn', { full: true })}</div></div>`, { title: 'Công bố giá vốn?' }));
/** Sheet "Đối chiếu theo …". */
export const costCompareSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all"><p class="t7-small">Chỉ để đối chiếu; không dùng để công bố.</p>${gap(12)}
  ${kvGroup([kvRow('Giá trị tồn cuối', moneyWithSpace(ALT.closingValue), { mono: true }), kvRow('Giá vốn xuất', moneyWithSpace(ALT.cogsValue), { mono: true })])}${gap(16)}${button('Đóng', { variant: 'secondary', full: true })}</div>`,
{ title: `Đối chiếu theo ${methodCopy(ALT.method)[0]}` });
/** Sheet "Theo sản phẩm" (chỉ iPhone mở được — web có bảng đủ dòng). iPhone (chốt Impeccable Live 2026-12-05, PA2 "Phân đoạn" — CSS .t7psm):
 * nền canvas, tiêu đề + "n sản phẩm" + nút × tròn; phân đoạn Có điều chỉnh n | Tất cả n; nhóm dòng tên | cũ → mới (mono nhỏ), phải số chênh lệch (âm vàng) hoặc "Không đổi" xám; bỏ nút Đóng. */
function mobileProductsSheet(filter = 'adj') {
  const adj = RUN_LINES.filter((l) => l.lineAdjust !== 0);
  const list = filter === 'adj' ? adj : RUN_LINES;
  const sub = (l) => (l.changed ? `${unitOrTemp(l.oldOfficial, l.uom)} → ${moneyWithSpace(l.newUnitCost)}/${l.uom}` : `Giữ ${unitOrTemp(l.oldOfficial, l.uom)}`);
  const right = (l) => (l.lineAdjust !== 0 ? `<b class="t7-mono${l.lineAdjust < 0 ? ' is-neg' : ''}">${esc(signedMoney(l.lineAdjust))}</b>` : '<em>Không đổi</em>');
  const segs = [['adj', 'Có điều chỉnh', adj.length], ['all', 'Tất cả', RUN_LINES.length]].map(([k, t, n]) => `<button type="button" role="tab" aria-selected="${k === filter}"${k === filter ? ' class="is-on"' : ''}>${t} <b>${n}</b></button>`).join('');
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7psm" role="dialog" aria-modal="true" aria-label="Theo sản phẩm"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7psm-head"><div><h2>Theo sản phẩm</h2><p>${RUN_LINES.length} sản phẩm</p></div><button type="button" class="t7psm-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7psm-seg" role="tablist">${segs}</div><div class="t7psm-body"><ul class="t7psm-group">${list.map((l) => `<li><div><b>${esc(l.name)}</b><span class="t7-mono">${esc(sub(l))}</span></div>${right(l)}</li>`).join('')}</ul></div></section></div>`;
}
export const costProductsSheet = (w) => (w < 1024 ? mobileProductsSheet() : adaptiveSheet(w, `<div class="t7-pad16all"><div class="t7cg-rows">${RUN_LINES.map(productRow).join('<hr>')}</div>${gap(16)}${button('Đóng', { variant: 'secondary', full: true })}</div>`, { title: 'Theo sản phẩm' }));
/** Sheet "Chi tiết tính" iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7dtm): nền canvas, tiêu đề + "n sản phẩm · badge Kiểm cân bằng" + nút × tròn;
 * công thức cân bằng (ⓘ) trên cùng; mỗi sản phẩm một nhóm có tiêu đề tên | điều chỉnh (âm vàng) và 8 dòng Tồn đầu…Bình quân cuối kỳ; bỏ nút Đóng; thân cuộn trong sheet. */
function mobileDetailSheet() {
  const diff = sum((l) => l.balanceDiff);
  const qm = (q, m, uom) => `${fmtQty(q)} ${uom} · ${moneyWithSpace(m)}`;
  const rows = (l) => [['Tồn đầu', qm(l.openingQty, l.openingValue, l.uom)], ['Nhập', qm(l.inboundQty, l.inboundValue, l.uom)], ['Chiết khấu NCC', moneyWithSpace(l.rebateValue)],
    ['Xuất bán', qm(l.saleQty, l.saleValueRecorded + l.cogsTrueUp, l.uom)], ['Hao hụt', qm(l.lossQty, l.lossValueRecorded + l.lossTrueUp, l.uom)], ['Tồn cuối', qm(l.closingQty, l.closingValueAfter, l.uom)],
    ['Bình quân liên hoàn', `${moneyWithSpace(l.movingAvgEnd)}/${l.uom}`], ['Bình quân cuối kỳ', l.periodicAvg != null ? `${moneyWithSpace(l.periodicAvg)}/${l.uom}` : '—']];
  const groups = RUN_LINES.map((l) => `<div class="t7dtm-g"><h3><span>${esc(l.name)}</span><b class="t7-mono${l.lineAdjust < 0 ? ' is-neg' : ''}">${esc(signedMoney(l.lineAdjust))}</b></h3><ul class="t7dtm-group">${rows(l).map(([k, v]) => `<li><span>${k}</span><b class="t7-mono">${esc(v)}</b></li>`).join('')}</ul></div>`).join('');
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7dtm" role="dialog" aria-modal="true" aria-label="Chi tiết tính"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7dtm-head"><div><h2>Chi tiết tính</h2><p>${RUN_LINES.length} sản phẩm · ${badge(diff === 0 ? 'Kiểm cân bằng: Khớp' : `Kiểm cân bằng: Lệch ${signedMoney(diff)}`, { tone: diff === 0 ? 'success' : 'warning', small: true })}</p></div><button type="button" class="t7dtm-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7dtm-body"><p class="t7dtm-form">${icon('info')}<span>Tồn đầu + Nhập − Chiết khấu NCC = Giá vốn xuất + Hao hụt + Tồn cuối</span></p>${groups}</div></section></div>`;
}
/** Sheet "Chi tiết tính": web bảng 10 cột cuộn ngang (dòng Tổng); iPhone mỗi sản phẩm một VKeyValueGroup có title. Badge cân bằng + công thức. */
export function costDetailSheet(w) {
  const wide = w >= 1024;
  if (!wide) return mobileDetailSheet();
  const qm = (q, m) => `<span class="t7cg-qm"><span class="t7-mono">${fmtQty(q)}</span><small class="t7-mono">${esc(moneyWithSpace(m))}</small></span>`;
  const mc = (m, bold = false) => `<span class="t7-mono${bold ? ' t7cg-b' : ''}">${esc(moneyWithSpace(m))}</span>`;
  const tot = { o: sum((l) => l.openingValue), i: sum((l) => l.inboundValue), r: sum((l) => l.rebateValue), s: TOTALS.cogsValue, x: sum((l) => l.lossValueRecorded + l.lossTrueUp), c: TOTALS.closingValue, a: sum((l) => l.lineAdjust) };
  let inner;
  if (wide) {
    const rows = RUN_LINES.map((l) => [`<b class="t7cg-pn">${esc(l.name)}</b>`, qm(l.openingQty, l.openingValue), qm(l.inboundQty, l.inboundValue), mc(l.rebateValue), qm(l.saleQty, l.saleValueRecorded + l.cogsTrueUp),
      qm(l.lossQty, l.lossValueRecorded + l.lossTrueUp), qm(l.closingQty, l.closingValueAfter), mc(l.movingAvgEnd), l.periodicAvg != null ? mc(l.periodicAvg) : '—', `<span class="t7-mono">${esc(signedMoney(l.lineAdjust))}</span>`]);
    rows.push(['<b class="t7cg-pn t7cg-tot">Tổng</b>', mc(tot.o, true), mc(tot.i, true), mc(tot.r, true), mc(tot.s, true), mc(tot.x, true), mc(tot.c, true), '—', '—', `<span class="t7-mono t7cg-b">${esc(signedMoney(tot.a))}</span>`]);
    inner = `<div class="t7cg-hscroll">${table(['Sản phẩm', 'Tồn đầu', 'Nhập', 'Chiết khấu NCC', 'Xuất bán', 'Hao hụt', 'Tồn cuối', 'Bình quân liên hoàn', 'Bình quân cuối kỳ', 'Điều chỉnh'].map((label, i) => ({ label, numeric: i > 0 })), rows, { cls: 't7cg-dtable' })}</div>`;
  } else {
    const kv = (l) => [kvRow('Tồn đầu', `${fmtQty(l.openingQty)} ${l.uom} · ${moneyWithSpace(l.openingValue)}`, { mono: true }), kvRow('Nhập', `${fmtQty(l.inboundQty)} ${l.uom} · ${moneyWithSpace(l.inboundValue)}`, { mono: true }),
      kvRow('Chiết khấu NCC', moneyWithSpace(l.rebateValue), { mono: true }), kvRow('Xuất bán', `${fmtQty(l.saleQty)} ${l.uom} · ${moneyWithSpace(l.saleValueRecorded + l.cogsTrueUp)}`, { mono: true }),
      kvRow('Hao hụt', `${fmtQty(l.lossQty)} ${l.uom} · ${moneyWithSpace(l.lossValueRecorded + l.lossTrueUp)}`, { mono: true }), kvRow('Tồn cuối', `${fmtQty(l.closingQty)} ${l.uom} · ${moneyWithSpace(l.closingValueAfter)}`, { mono: true }),
      kvRow('Bình quân liên hoàn', `${moneyWithSpace(l.movingAvgEnd)}/${l.uom}`, { mono: true }), kvRow('Bình quân cuối kỳ', l.periodicAvg != null ? `${moneyWithSpace(l.periodicAvg)}/${l.uom}` : '—', { mono: true }), kvRow('Điều chỉnh', signedMoney(l.lineAdjust), { mono: true })];
    inner = `<div class="t7-stack12">${RUN_LINES.map((l) => kvTitled(l.name, kv(l))).join('')}</div>`;
  }
  const diff = sum((l) => l.balanceDiff);
  const body = `<div class="t7-pad16all">${inner}${gap(12)}<div class="t7-start">${badge(diff === 0 ? 'Kiểm cân bằng: Khớp' : `Kiểm cân bằng: Lệch ${signedMoney(diff)}`, { tone: diff === 0 ? 'success' : 'warning' })}</div>${gap(8)}
    <p class="t7-small">Tồn đầu + Nhập − Chiết khấu NCC = Giá vốn xuất + Hao hụt + Tồn cuối</p>${gap(16)}<div class="${wide ? 't7-start' : ''}">${button('Đóng', { variant: 'secondary', full: !wide })}</div></div>`;
  return adaptiveSheet(w, body, { title: 'Chi tiết tính' });
}

// ---------------------------------------------------------------- SCR-077 Kết quả công bố (K4ResultPage)
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Biên lai" — cùng kiểu Kết quả kiểm kê .t7kq; CSS thêm .t7kgm): phiếu trắng trên nền canvas —
 * ✓ tròn xanh (Chưa công bố: ! vàng), tiêu đề + câu; 2 ô Điều chỉnh giá vốn xuất | giá trị tồn (âm vàng); đường cắt; "n sản phẩm có điều chỉnh" (tên, cũ → mới, số chênh);
 * meta Kỳ ghi nhận · Phương pháp · Sản phẩm có giá vốn mới · Công bố lúc. Dưới phiếu link "Xem báo cáo lãi gộp ›"; đáy Về giá vốn | Xem báo cáo tồn (Chưa công bố: chỉ Về giá vốn).
 */
function mobileCostResult(state) {
  const warn = state === 'not-published';
  const neg = (x) => (x < 0 ? ' is-neg' : '');
  const adj = RUN_LINES.filter((l) => l.lineAdjust !== 0);
  const title = warn ? 'Chưa công bố giá vốn' : `Đã công bố giá vốn ${periodLabel(NOV)}`;
  const desc = warn ? 'Không có điều chỉnh hoặc phiên bản giá vốn mới.' : 'Phần chênh lệch đã được ghi và giá vốn chính thức mới đã có hiệu lực.';
  const two = warn ? '' : `<dl class="t7kgm-two"><div><dt>Điều chỉnh giá vốn xuất</dt><dd class="t7-mono${neg(TOTALS.cogsAdjust)}">${esc(signedMoney(TOTALS.cogsAdjust))}</dd></div><div><dt>Điều chỉnh giá trị tồn</dt><dd class="t7-mono${neg(TOTALS.valueAdjust)}">${esc(signedMoney(TOTALS.valueAdjust))}</dd></div></dl>`;
  const mid = warn ? '' : `<div class="t7kq-cut" aria-hidden="true"></div><div class="t7kq-mid"><h3>${adj.length} sản phẩm có điều chỉnh</h3><ul>${adj.map((l) => `<li><div class="t7kq-ct"><b>${esc(l.name)}</b><span class="t7-mono t7kgm-sub">${esc(`${unitOrTemp(l.oldOfficial, l.uom)} → ${moneyWithSpace(l.newUnitCost)}/${l.uom}`)}</span></div><b class="t7-mono t7kgm-n${neg(l.lineAdjust)}">${esc(signedMoney(l.lineAdjust))}</b></li>`).join('')}</ul></div>`;
  const meta = warn ? [['Kỳ ghi nhận', periodLabel(NOV), true]] : [['Kỳ ghi nhận', periodLabel(NOV), true], ['Phương pháp', methodCopy(METHOD)[0]], ['Sản phẩm có giá vốn mới', String(CHANGED), true], ['Công bố lúc', '01/12/2026 · 09:41', true]];
  const slip = `<article class="t7kq-slip"><div class="t7kq-top"><span class="t7kq-ic${warn ? ' is-warn' : ''}">${icon(warn ? 'alert' : 'check')}</span><h2>${esc(title)}</h2><p>${esc(desc)}</p>${two}</div>${mid}
    <dl class="t7kq-meta">${meta.map(([k, val, m]) => `<div><dt>${k}</dt><dd${m ? ' class="t7-mono"' : ''}>${esc(val)}</dd></div>`).join('')}</dl></article>`;
  const link = warn ? '' : `<button type="button" class="t7kgm-link">Xem báo cáo lãi gộp ${icon('chevronRight')}</button>`;
  const acts = warn ? button('Về giá vốn', { full: true }) : `<div class="t7kq-acts">${button('Về giá vốn', { variant: 'secondary', full: true })}${button('Xem báo cáo tồn', { full: true })}</div>`;
  return `<div class="t7-page t7kq t7kgm">${appBar('Kết quả công bố giá vốn', { leading: closeBtn() })}<div class="t7-scroll t7kq-scroll">${slip}${link}</div><div class="t7kq-bottom">${acts}</div></div>`;
}
/** state: published | not-published | loading | denied | error */
export function costResultPage(state, v) {
  const wide = v.width >= 1024;
  if (!wide && (state === 'published' || state === 'not-published')) return mobileCostResult(state);
  const T = 'Kết quả công bố giá vốn';
  const k4page = (body) => scaffold({ appbar: appBar(T, { leading: wide ? back() : closeBtn() }), body, placeWidth: wide ? 1120 : v.width, windowWidth: v.width });
  if (state === 'loading') return k4page(`<div class="t7-pad16">${invLoading(['heading', 'card', 'row'])}</div>`);
  if (state === 'error') return k4page(center(invEmpty({ title: 'Không tải được kết quả công bố giá vốn', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })));
  const warn = state === 'not-published';
  const title = warn ? 'Chưa công bố giá vốn' : `Đã công bố giá vốn ${periodLabel(NOV)}`;
  const desc = warn ? 'Không có điều chỉnh hoặc phiên bản giá vốn mới.' : 'Phần chênh lệch đã được ghi và giá vốn chính thức mới đã có hiệu lực.';
  const facts = warn ? [kvRow('Kỳ ghi nhận', periodLabel(NOV), { mono: true })]
    : [kvRow('Kỳ ghi nhận', periodLabel(NOV), { mono: true }), kvRow('Phương pháp', methodCopy(METHOD)[0]), kvRow('Sản phẩm có giá vốn mới', String(CHANGED), { mono: true }),
      kvRow('Điều chỉnh giá vốn xuất', signedMoney(TOTALS.cogsAdjust), { mono: true }), kvRow('Điều chỉnh giá trị tồn', signedMoney(TOTALS.valueAdjust), { mono: true }), kvRow('Công bố lúc', '01/12/2026 · 09:41', { mono: true })];
  const next = warn ? [{ label: 'Về giá vốn', primary: true }] : [{ label: 'Về giá vốn' }, { label: 'Xem báo cáo lãi gộp' }, { label: 'Xem báo cáo tồn', primary: true }];
  const body = `${gap(16)}<div class="t7rc-k4icon${warn ? ' t7st-k4warn' : ''}">${icon(warn ? 'alert' : 'checkCircle')}</div>${gap(12)}<h2 class="t7rc-k4t">${esc(title)}</h2>${gap(4)}<p class="t7-body2 t7-center">${esc(desc)}</p>
    ${gap(16)}${kvGroup(facts)}${gap(16)}${footer(next, wide)}`;
  return k4page(scroll(body));
}

// ---------------------------------------------------------------- Sheet "Lịch sử giá vốn" (mở từ SCR-003, chỉ chủ cửa hàng)
/** Phiên bản giá vốn chính thức của Royal Canin Mini Adult 2kg (rc, chính thức 342.000đ/gói ở data.js). */
export const VERSIONS = [['342.000 đ', 'MOVING', '03/11/2026', 'GV-2610-C'], ['338.500 đ', 'MOVING', '16/10/2026', 'GV-2610-G'], ['335.000 đ', 'MOVING', '02/10/2026', 'GV-2609-C']];
/**
 * Sheet iPhone (chốt Impeccable Live 2026-12-04, PA2 "Danh sách nhóm iOS"): nền canvas; đầu "Lịch sử giá vốn" + "Tên SP · giá chính thức theo đvt" | ×.
 * Nhóm trắng bo 12: mỗi lần công bố một dòng — giá mono 15 w700 "/đvt" (+ badge "Đang dùng" ở lần mới nhất), dưới "Chốt kỳ / Giữa kỳ mm/yyyy · ngày công bố";
 * phải: thay đổi so với lần trước (+đ, %; lần cũ nhất "Lần đầu công bố") + ›. Câu ⓘ phương pháp. Không nút "Đóng" ở chân.
 */
function mobileCostVersionsSheet(state, p) {
  const uom = p.uom;
  const handle = '<div class="sh-sheet__handle" aria-hidden="true"></div>';
  const head = `<div class="t7cv-mhead"><div><h2>Lịch sử giá vốn</h2><p>${esc(p.name)} · giá chính thức theo ${esc(uom)}</p></div><button type="button" class="t7cv-x" aria-label="Đóng">${icon('close')}</button></div>`;
  let content;
  if (state === 'loading') content = `<div class="t7cv-mgroup t7cv-mpad">${invLoading(['row', 'row', 'row'])}</div>`;
  else if (state === 'error') content = `<div class="t7cv-mgroup t7cv-mpad">${invEmpty({ title: 'Không tải được lịch sử giá vốn', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })}</div>`;
  else if (state === 'empty') content = `<div class="t7cv-mgroup t7cv-mempty"><b>Chưa có giá vốn chính thức</b><span>Sản phẩm đang dùng giá tạm theo ${esc(methodCopy(p.cost.method)[0].toLowerCase())} cho tới lần công bố đầu tiên.</span></div>`;
  else {
    const num = (x) => Number(x.replace(/\D/g, ''));
    content = `<ul class="t7cv-mgroup">${VERSIONS.map(([c, , d, code], i) => {
      const [, yymm, k] = code.match(/GV-(\d{4})-([CG])/);
      const run = `${k === 'C' ? 'Chốt kỳ' : 'Giữa kỳ'} ${yymm.slice(2)}/20${yymm.slice(0, 2)}`;
      const prev = VERSIONS[i + 1];
      const diff = prev ? num(c) - num(prev[0]) : null;
      const change = diff == null ? '<span class="t7cv-mfirst">Lần đầu công bố</span>'
        : `<span class="t7cv-mdelta"><b class="t7-mono">${signedMoney(diff)}</b><small>${diff >= 0 ? '+' : '−'}${(Math.abs(diff) / num(prev[0]) * 100).toFixed(1).replace('.', ',')}%</small></span>`;
      return `<li role="button"><div class="t7cv-mtxt"><b class="t7-mono">${c}/${esc(uom)}${i === 0 ? ' <span class="t7-badge t7-badge--sm t7-badge--success">Đang dùng</span>' : ''}</b><span>${run} · ${d}</span></div>${change}<i class="t7cv-mchev">${icon('chevronRight')}</i></li>`;
    }).join('')}</ul>
    <p class="t7cv-mnote">${icon('info')}<span>Phương pháp ${esc(methodCopy(p.cost.method)[0])}. Bấm một lần để xem lần tính đã công bố.</span></p>`;
  }
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7cv-m" role="dialog" aria-modal="true" aria-label="Lịch sử giá vốn">${handle}${head}<div class="t7cv-mbody">${content}</div></section></div>`;
}

/** state: list | empty | loading | error. uom: đơn vị sản phẩm. product: SP mở sheet (iPhone dùng tên + đvt). */
export function costVersionsSheet(w, state, uom = 'gói', product = null) {
  if (w < 1024 && product) return mobileCostVersionsSheet(state, product);
  let content;
  if (state === 'loading') content = invLoading(['row', 'row', 'row']);
  else if (state === 'error') content = invEmpty({ title: 'Không tải được lịch sử giá vốn', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false });
  else if (state === 'empty') content = '<p class="t7cg-p">Chưa có giá vốn chính thức</p>';
  else content = `<div class="t7cg-rows">${VERSIONS.map(([c, m, d, code]) => listRow({ title: `${c}/${uom}`, subtitle: `${methodCopy(m)[0]} · Công bố ${d} · ${code}`, nav: false })).join('<hr>')}</div>`;
  return adaptiveSheet(w, `<div class="t7-pad16all">${content}${gap(16)}${button('Đóng', { variant: 'secondary', full: true })}</div>`, { title: 'Lịch sử giá vốn' });
}

