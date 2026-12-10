// Tab "Giá trị kho" của trang Kho web (≥ 1024) — chốt Impeccable Live 2026-12-02 lần 2 (PA1 "Việc cần làm lên đầu"; thay PA2 hai thẻ cùng ngày).
// iPhone giữ trang khu vực + costing.js / supplier.js. Web không còn trang "Giá vốn" riêng: các ca SCR-072 vẽ trong tab này
// (ca "Cần xử lý" chốt Live 2026-12-02 PA1 "Việc chặn lên dải": thẻ lớn "Chốt kỳ … đang bị chặn" liệt kê việc chặn kèm nút, chiếm 2 hàng của lưới).
//   Trên: "Cần bạn xử lý n" — lưới 2 cột thẻ việc (biểu tượng, tiêu đề + mô tả, nút phụ làm ngay):
//     Công bố giá vốn kỳ 11/2026 (→ Xem và công bố) · Ghi nhận chiết khấu đạt mốc (→ Ghi nhận).
//   Dưới: hai thẻ xếp chồng (cạnh nhau quá chật ở cột 1120) — "Giá vốn" (chính sách + nút phụ "Chốt kỳ 11/2026"; bảng Lần tính + phụ đề · Chênh lệch giá trị kho · Tình trạng · ›,
//     gồm lần chờ công bố và 3 lần đã công bố) | "Chương trình nhà cung cấp" (nút phụ "+ Tạo chương trình"; bảng Chương trình (NCC · loại) ·
//     Ưu đãi / tiến độ · Trạng thái · ›; chân "Xem tất cả n chương trình ›").
import { badge, button, esc, icon, skeleton } from './ds.js';
import { kho } from './hub-web.js';
import { blockerView, runStatus, runTitle, signedMoney } from './costing.js';
import { KIND_SHORT, PROGRAMS, STATUS, SUPPLIERS, formatProgramQuantity, programSummary } from './supplier.js';

// Lần tính mẫu (như costing.js ROWS).
const R = {
  ready: { kind: 'PERIOD_CLOSE', month: [2026, 11], status: 'READY_FOR_REVIEW', productCount: 8, valueAdjust: -30000 },
  blocked: { kind: 'PERIOD_CLOSE', month: [2026, 11], status: 'BLOCKED', blockerCount: 2, valueAdjust: null },
  stale: { kind: 'MID_PERIOD', month: [2026, 12], status: 'STALE', productCount: 3, valueAdjust: -42000 },
};
const DONE = [
  { kind: 'PERIOD_CLOSE', month: [2026, 10], status: 'PUBLISHED', publishedAt: '03/11/2026', valueAdjust: 118500 },
  { kind: 'MID_PERIOD', month: [2026, 10], status: 'PUBLISHED', publishedAt: '16/10/2026', valueAdjust: -26000 },
  { kind: 'PERIOD_CLOSE', month: [2026, 9], status: 'PUBLISHED', publishedAt: '02/10/2026', valueAdjust: 0 },
];
const BLOCKERS = [{ code: 'STOCKTAKE_OPEN' }, { code: 'LEDGER_MISMATCH', productCount: 1 }].map(blockerView);
/** Ca SCR-072 (costing.js OVERVIEW): runs, pending (có lần tính chờ công bố → không "Cập nhật giữa kỳ"), locked (đã công bố lần đầu → không "Đổi"). */
const CASES = {
  todo: { runs: [R.ready, ...DONE], pending: true, locked: true },
  done: { runs: [R.ready, ...DONE], pending: true, locked: true },
  attention: { runs: [R.blocked, R.stale, ...DONE], pending: false, locked: true },
  'todo-empty': { runs: DONE, pending: false, locked: true },
  // Vừa công bố Chốt kỳ 11/2026 (cost-result-web.js): kỳ đã chốt → không còn nút chốt kỳ (rà luồng 2026-12-06).
  published: { runs: [{ kind: 'PERIOD_CLOSE', month: [2026, 11], status: 'PUBLISHED', publishedAt: '01/12/2026 · 09:41', valueAdjust: -30000 }, ...DONE], pending: false, locked: true },
  first: { runs: [], pending: false, locked: false },
};
const plus = (l, opt = {}) => button(l, opt).replace(`<span>${l}</span>`, `${icon('plus')}<span>${l}</span>`);
const chev = `<td class="t7sw-chev">${icon('chevronRight')}</td>`;
const small = (l, v = 'secondary') => button(l, { variant: v, size: 'small' });
const progress = (p) => (p.kind === 'REBATE'
  ? `<span class="t7vl-prog"><i><b style="width:${Math.round(Math.min(1, p.progress / p.target) * 100)}%"></b></i><small class="t7-mono">${formatProgramQuantity(p.progress)} / ${formatProgramQuantity(p.target)} ${esc(p.uom)}</small></span>`
  : `<small class="t7vl-s">${esc(programSummary(p))}</small>`);
const task = (ic, tone, t, d, act) => `<div class="t7vp1-task"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><span class="t7rn-t"><b>${esc(t)}</b><small>${esc(d)}</small></span>${act}</div>`;
const blockCard = (r) => `<div class="t7ca1-block"><header><span class="t7hw-ic t7hw-ic--warn">${icon('calendar')}</span><span class="t7rn-t"><b>${esc(runTitle(r.kind, r.month))} đang bị chặn</b><small>Xử lý ${BLOCKERS.length} việc dưới đây rồi chốt kỳ</small></span></header>
  <ul class="t7ca-bl">${BLOCKERS.map((b) => `<li><span class="t7ca-bi">${icon('alert')}</span><span><b>${esc(b.title)}</b>${b.detail ? `<small>${esc(b.detail)}</small>` : ''}</span>${b.action ? small(b.action) : ''}</li>`).join('')}</ul></div>`;

/** Tab Giá trị kho (chỉ chủ cửa hàng — khu valuation ownerOnly). state = ca SCR-072: todo | done | attention | todo-empty | first | loading | denied | error. */
export function webValuationPage(state = 'todo') {
  let over = {};
  const wrap = (inner) => kho('loaded', 'valuation', true, inner, over);
  const head = (acts) => `<header class="t7vl-head"><div><h2>Giá vốn</h2><span class="t7vl-pol">${icon('info')}Chính sách: <b>Bình quân liên hoàn</b>${acts.change ? ' · <a class="t7hw-link">Đổi</a>' : ''}</span></div><span class="t7ca-acts">${acts.mid ? button('Cập nhật giữa kỳ', { variant: 'tertiary' }) : ''}${acts.close ? button(acts.close, { variant: 'secondary' }) : ''}</span></header>`;
  const center = (ic, tone, t, d, act = '') => `<div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b><p>${esc(d)}</p>${act}</div>`;
  const live = [...PROGRAMS.filter((p) => p.status === 'REACHED'), ...PROGRAMS.filter((p) => p.status === 'ACTIVE')];
  const reached = PROGRAMS.find((p) => p.status === 'REACHED');
  const progRows = live.map((p) => `<tr><td><b class="t7vl-b">${esc(p.name)}</b><small class="t7vl-s">${esc(SUPPLIERS[p.sup])} · ${KIND_SHORT[p.kind]}</small></td><td>${progress(p)}</td><td>${badge(STATUS[p.status][0], { tone: STATUS[p.status][1] })}</td>${chev}</tr>`).join('');
  const prog = `<section class="t7hw-card"><header class="t7vl-head"><div><h2>Chương trình nhà cung cấp</h2><span class="t7vl-pol">${live.length} đang chạy hoặc đạt mốc</span></div>${plus('Tạo chương trình', { variant: 'secondary' })}</header>
    <table class="t7sw-table t7sw-table--click t7vl-table"><thead><tr><th>Chương trình</th><th>Ưu đãi / tiến độ</th><th>Trạng thái</th><th></th></tr></thead><tbody>${progRows}</tbody></table>
    <footer class="t7vl-more"><a>Xem tất cả ${PROGRAMS.length} chương trình ${icon('chevronRight')}</a></footer></section>`;
  const reachedTask = task('coins', 'warn', 'Ghi nhận chiết khấu đạt mốc', `${reached.name} · ${formatProgramQuantity(reached.progress)} / ${formatProgramQuantity(reached.target)} ${reached.uom}, ${reached.pct}%`, small('Ghi nhận'));
  const page = (tasks, cost, listCls = '') => wrap(`${tasks.length ? `<section class="t7vp1-todo"><h2>Cần bạn xử lý <em>${tasks.length}</em></h2><div class="t7vp1-list${listCls}">${tasks.join('')}</div></section>` : ''}<div class="t7vp1-2">${cost}${prog}</div>`);

  if (state === 'loading') return wrap(`<section class="t7hw-card">${head({})}${skeleton(56, { radius: 0 }).repeat(3)}</section>`);
  if (state === 'error') return wrap(`<section class="t7hw-card">${center('error', 'danger', 'Không tải được dữ liệu giá vốn', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' }))}</section>`);

  const d = CASES[state] || CASES.todo;
  const tasks = [];
  const ready = d.runs.find((r) => r.status === 'READY_FOR_REVIEW');
  const blocked = d.runs.find((r) => r.status === 'BLOCKED');
  const stale = d.runs.find((r) => r.status === 'STALE');
  if (blocked) tasks.push(blockCard(blocked));
  if (ready) tasks.push(task('calendar', '', `Công bố giá vốn kỳ ${runTitle(ready.kind, ready.month).replace('Chốt kỳ ', '')}`, `${ready.productCount} sản phẩm · chênh lệch ${signedMoney(ready.valueAdjust)}`, small('Xem và công bố')));
  if (stale) tasks.push(task('refresh', 'warn', `${runTitle(stale.kind, stale.month)} cần tính lại`, `${stale.productCount} sản phẩm · dữ liệu đã đổi sau lần tính`, small('Mở lần tính')));
  tasks.push(reachedTask);
  // Nút chốt kỳ (rà luồng 2026-12-06): kỳ 11/2026 đang có lần tính chưa công bố → mở lần tính đó; đã công bố → ẩn.
  const run11 = d.runs.find((r) => r.kind === 'PERIOD_CLOSE' && r.month[0] === 2026 && r.month[1] === 11);
  const acts = { mid: !d.pending, close: !run11 ? 'Chốt kỳ 11/2026' : run11.status === 'PUBLISHED' ? '' : 'Tiếp tục chốt kỳ 11/2026', change: !d.locked };
  over = { valuation: tasks.length };
  let table;
  if (!d.runs.length) table = center('coins', '', 'Không có công việc giá vốn', 'Chưa có phạm vi cần cập nhật hoặc chốt kỳ.');
  else table = `<table class="t7sw-table t7sw-table--click t7vl-table"><thead><tr><th>Lần tính</th><th class="is-num">Chênh lệch giá trị kho</th><th>Tình trạng</th><th></th></tr></thead><tbody>${d.runs.map((r) => { const m = runStatus(r); return `<tr><td><b class="t7vl-b">${esc(runTitle(r.kind, r.month))}</b><small class="t7vl-s">${esc(m.subtitle)}</small></td><td class="is-num"><span class="t7-mono">${r.valueAdjust != null ? esc(signedMoney(r.valueAdjust)) : '—'}</span></td><td>${badge(m.label, { tone: m.tone })}</td>${chev}</tr>`; }).join('')}</tbody></table>`;
  return page(tasks, `<section class="t7hw-card">${head(acts)}${table}</section>`, blocked ? ' t7ca1-list' : '');
}
