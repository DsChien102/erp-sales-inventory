// SCR-062 / 063 Chính sách tồn & cận hạn — bản web (≥ 1024). Là tab "Chính sách tồn" của trang Kho web (hub-web.js kho()); thẻ có tab con Ngưỡng tồn | Cận hạn.
// Ngưỡng tồn (chốt Impeccable Live 2026-12-02 lần 2, PA2 "Hộp có thước"): bảng CHỈ ĐỌC, bấm dòng (›) mở hộp 560 sửa một sản phẩm —
// số khả dụng lớn + chỉ báo hiện tại, thước 0…max (vùng dưới ngưỡng vàng nhạt, vạch ngưỡng vàng, vạch mục tiêu xanh, chấm khả dụng),
// hai ô Ngưỡng cảnh báo | Mức tồn mục tiêu, dòng "Chỉ báo sau khi lưu: cũ → mới", Huỷ | Lưu (lưu ngay từng sản phẩm).
// Thay bản sửa tại ô + thanh lưu dính đáy + hộp "Lưu n thay đổi?". Cận hạn cùng kiểu (người dùng chốt 2026-12-02): dòng mặc định + bảng số ngày riêng
// chỉ đọc, bấm mở hộp 560 có thước thời gian (webExpiryDialog). Tab Cận hạn lần 2 (Live 2026-12-03 PA2): một bảng mọi sản phẩm theo lô + lọc + ô tìm. iPhone giữ policy.js.
import { badge, button, editCell, esc, icon, skeleton, toast } from './ds.js';
import { PRODUCTS, POLICY, byId } from './data.js';
import { kho, seg } from './hub-web.js';
import { indicatorBadge } from './stock.js';
import { leaveDialog, thresholdRowError } from './policy.js';

const name = (p) => `<span class="t7pw-name"><span><b>${esc(p.name)}</b><small>${esc(p.code)}</small></span></span>`;

/** Tab con Ngưỡng tồn | Cận hạn = nhóm nút viên cấp 2 (cùng kiểu lọc Tồn kho, chốt Live lần 3 PA1). */
const tabsHead = (tab) => `<div class="t7k-tool">${seg([['Ngưỡng tồn', null, tab === 0], ['Cận hạn', null, tab === 1]])}${hint()}</div>`;
const hint = () => `<span class="t7pw-hint">${icon('info')}Thay đổi chính sách không làm đổi số tồn.</span>`;

const EXPIRY = ['expiry', 'expiry-dirty', 'expiry-error', 'expiry-unset', 'expiry-empty', 'expiry-product'];
/** Ca có hộp sửa ngưỡng đang mở: state → { id, t, g }. */
const EDIT = { 'thresholds-dirty': { id: 'amx', t: '20', g: '60' }, edit: { id: 'amx', t: '20', g: '60' }, impact: { id: 'amx', t: '20', g: '60' }, 'thresholds-error': { id: 'amx', t: '20', g: '10' } };

function thresholdTab(s, readOnly, selId = null) {
  const allSet = s === 'unset-empty';
  const filter = s === 'unset' || allSet ? 'unset' : 'all';
  let list = PRODUCTS.map((p) => (allSet && p.threshold == null ? { ...p, threshold: 3, target: 12 } : p));
  const nUnset = list.filter((p) => p.threshold == null).length;
  if (filter === 'unset') list = list.filter((p) => p.threshold == null);
  const val = (v, p) => (v == null ? '<span class="t7pw-unset">Chưa đặt</span>' : `<span class="t7-mono">${v} ${esc(p.uom)}</span>`);
  const rows = list.map((p) => `<tr${p.id === selId ? ' class="is-selected"' : ''}><td>${name(p)}</td><td class="is-num"><span class="t7-mono">${p.available} ${esc(p.uom)}</span></td><td class="is-num">${val(p.threshold, p)}</td><td class="is-num">${val(p.target, p)}</td><td>${indicatorBadge(p)}</td><td class="t7pw-chev">${readOnly ? '' : icon('chevronRight')}</td></tr>`).join('');
  const table = list.length
    ? `<table class="t7sw-table t7pw-ro${readOnly ? '' : ' t7sw-table--click'}"><thead><tr><th>Sản phẩm</th><th class="is-num">Khả dụng</th><th class="is-num">Ngưỡng cảnh báo</th><th class="is-num">Mức tồn mục tiêu</th><th>Chỉ báo</th><th></th></tr></thead><tbody>${rows}</tbody></table>`
    : `<div class="t7sw-none"><b>Không còn sản phẩm nào chưa có ngưỡng</b><span>Mọi sản phẩm đã có ngưỡng cảnh báo.</span>${button('Xem tất cả', { variant: 'secondary' })}</div>`;
  // Chốt Live 2026-12-02 (PA1): tab con + lọc chung một hàng (ngăn bằng vạch), nhắc "không đổi số tồn" xuống chân bảng.
  const tool = `<div class="t7k-tool"><div class="t7p2-left">${seg([['Ngưỡng tồn', null, true], ['Cận hạn', null, false]])}<span class="t7p2-sep"></span>${seg([['Tất cả', PRODUCTS.length, filter === 'all'], ['Chưa có ngưỡng', nUnset, filter === 'unset']])}</div></div>`;
  const foot = `<footer class="t7sw-foot t7p2-foot">${hint()}${readOnly ? '' : '<span>Bấm một dòng để sửa ngưỡng</span>'}</footer>`;
  return `${tool}${table}${foot}`;
}

/**
 * Hộp sửa ngưỡng một sản phẩm (web, chốt Live 2026-12-02 PA2). Lỗi theo thresholdRowError (cả hai ô trống mà đã có ngưỡng, thiếu một ô, mục tiêu < ngưỡng)
 * → ô mục tiêu đỏ, "Lưu" mờ; cả hai ô trống khi chưa có ngưỡng → "Lưu" mờ, không lỗi.
 */
export function webThresholdDialog({ id, t = '', g = '', alert = '' }) {
  const p = byId(id);
  const err = thresholdRowError(t, g, p.threshold != null);
  const empty = !String(t).trim() && !String(g).trim();
  const blocked = empty || !!err;
  const after = { ...p, threshold: Number(t), target: Number(g) };
  const tn = String(t).trim() ? Number(t) : null; const gn = String(g).trim() ? Number(g) : null;
  const max = Math.max(gn ?? 0, tn ?? 0, p.available, 1) * 1.15;
  const pct = (n) => `${Math.min(100, (n / max) * 100).toFixed(1)}%`;
  const ruler = `<div class="t7pwd-ruler" aria-hidden="true"><div class="t7pwd-track">${tn != null ? `<i class="t7pwd-low" style="width:${pct(tn)}"></i><i class="t7pwd-tick t7pwd-tick--t" style="left:${pct(tn)}"><em>Ngưỡng ${tn}</em></i>` : ''}${gn != null && !err ? `<i class="t7pwd-tick t7pwd-tick--g" style="left:${pct(gn)}"><em>Mục tiêu ${gn}</em></i>` : ''}<b class="t7pwd-now" style="left:${pct(p.available)}"><em>Khả dụng ${p.available}</em></b></div><div class="t7pwd-scale"><span>0</span><span>${Math.round(max)} ${esc(p.uom)}</span></div></div>`;
  const f = (label, v, extra = {}) => `<label class="t7pwd-f"><span>${esc(label)}</span>${editCell({ value: v, unit: p.uom, wide: true, ...extra })}</label>`;
  const change = blocked ? '' : `<div class="t7pwd-chg"><span>Chỉ báo sau khi lưu</span>${indicatorBadge(p)}${icon('arrowRight')}${indicatorBadge(after)}</div>`;
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t7pa t7pa--560" role="dialog" aria-modal="true" aria-label="Sửa ngưỡng ${esc(p.name)}">
    <header class="t7pa-h"><div><h2>${esc(p.name)}</h2><p>${esc(p.code)}</p></div><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t7pa-b">${alert}<div class="t7pwd-now-row"><span><b class="t7-mono">${p.available}</b> ${esc(p.uom)} khả dụng</span>${indicatorBadge(p)}</div>${ruler}
      <div class="t7pwd-fields">${f('Ngưỡng cảnh báo', t, { focus: !err })}${f('Mức tồn mục tiêu', g, { error: err || '' })}</div>${change}</div>
    <footer class="t7pa-f t7pa-f--end">${button('Huỷ', { variant: 'secondary' })}${button('Lưu', { disabled: blocked })}</footer></section></div>`;
}

/** Ca tab Cận hạn có hộp sửa đang mở: state → { id (null = mặc định), days }. */
const EXPIRY_EDIT = { 'expiry-dirty': { id: null, days: '45' }, 'expiry-error': { id: null, days: '0' }, 'expiry-unset': { id: null, days: '' }, 'expiry-product': { id: 'nob', days: '60' } };

/**
 * Tab Cận hạn web (chốt Impeccable Live 2026-12-03 PA2 "Một bảng mọi sản phẩm theo lô"): hàng công cụ tab con | lọc Tất cả · Số ngày riêng ·
 * Có lô cận hạn / hết hạn + ô tìm (tên, mã SP hoặc mã lô); dòng "Số ngày cận hạn mặc định" + nút Sửa (mở webExpiryDialog mặc định);
 * bảng mọi sản phẩm theo lô: số ngày áp dụng ("30 ngày · mặc định" mờ | "60 ngày" + nhãn Riêng), lô gần hạn nhất + HSD, Còn, trạng thái
 * (Cận hạn / Đã hết hạn / Còn xa, "+n lô"); bấm dòng mở hộp sửa số ngày riêng — thay nút + hộp "Thêm sản phẩm" (web không còn).
 * Thêm cho web so với Flutter: liệt kê mọi sản phẩm theo lô, cột lô / còn / trạng thái, lọc, ô tìm.
 */
function expiryTab(s, readOnly, selId) {
  const ov = s === 'expiry-empty' ? [] : POLICY.overrides;
  const own = Object.fromEntries(ov.map((o) => [o.id, Number(o.days)]));
  const def = Number(POLICY.defaultDays);
  const tracked = PRODUCTS.filter((p) => p.lotTracked);
  const lotsOf = (p) => p.lots.map((l) => ({ ...l, left: daysLeft(l.expiry) })).sort((a, b) => a.left - b.left);
  const status = (l, d) => (l.left < 0 ? 'expired' : l.left <= d ? 'near' : 'ok');
  const TONE = { near: ['Cận hạn', 'warning'], expired: ['Đã hết hạn', 'danger'], ok: ['Còn xa', 'neutral'] };
  const rowsData = tracked.map((p) => {
    const d = own[p.id] ?? def; const ls = lotsOf(p);
    const l = ls.find((x) => x.left >= 0 && status(x, d) === 'near') || ls[0];
    const st = !l ? null : ls.some((x) => x.left < 0) ? 'expired' : status(l, d);
    return { p, d, ls, l, st };
  });
  const nAlert = rowsData.filter((r) => r.st === 'near' || r.st === 'expired').length;
  const chev = readOnly ? '' : icon('chevronRight');
  const rows = rowsData.map(({ p, d, ls, l, st }) => `<tr${p.id === selId ? ' class="is-selected"' : ''}><td>${name(p)}</td>
    <td>${own[p.id] != null ? `<span class="t7pe-own"><b class="t7-mono">${d} ngày</b>${badge('Riêng', { tone: 'info', small: true })}</span>` : `<span class="t7pe-inh t7-mono">${d} ngày · mặc định</span>`}</td>
    <td>${l ? `<span class="t7sw-name"><b class="t7-mono t7pe-lc">${esc(l.code)}</b><small>HSD ${esc(l.expiry)}</small></span>` : '<span class="t7pw-unset">Chưa có lô</span>'}</td>
    <td class="is-num t7-mono">${l ? (l.left < 0 ? `quá ${-l.left} ngày` : `${l.left} ngày`) : '—'}</td>
    <td>${st ? badge(TONE[st][0], { tone: TONE[st][1], small: true }) : ''}${ls.length > 1 ? `<small class="t7pe-more">+${ls.length - 1} lô</small>` : ''}</td><td class="t7pw-chev">${chev}</td></tr>`).join('');
  const filters = seg([['Tất cả', tracked.length, true], ['Số ngày riêng', ov.length, false], ['Có lô cận hạn / hết hạn', nAlert, false]]);
  const search = `<div class="t7rr-right"><label class="t7hw-search t7rr-search t7pe-search">${icon('search')}<input type="search" placeholder="Tên, mã sản phẩm hoặc mã lô"><kbd>/</kbd></label></div>`;
  const tool = `<div class="t7k-tool"><div class="t7p2-left">${seg([['Ngưỡng tồn', null, false], ['Cận hạn', null, true]])}<span class="t7p2-sep"></span>${filters}</div>${search}</div>`;
  const defRow = `<div class="t7pe-def${selId === null ? ' is-selected' : ''}"><div><b>Số ngày cận hạn mặc định</b><small>Áp cho mọi sản phẩm không có số ngày riêng.</small></div><b class="t7-mono t7pe-v">${def} ngày</b>${readOnly ? '' : button('Sửa', { variant: 'secondary', size: 'small' })}</div>`;
  const table = `<table class="t7sw-table t7pw-ro t7pe-t${readOnly ? '' : ' t7sw-table--click'}"><thead><tr><th>Sản phẩm theo lô</th><th>Số ngày cận hạn</th><th>Lô gần hạn nhất</th><th class="is-num">Còn</th><th>Trạng thái</th><th></th></tr></thead><tbody>${rows}</tbody></table>`;
  const foot = `<footer class="t7sw-foot t7p2-foot">${hint()}${readOnly ? '' : '<span>Bấm một dòng để đặt số ngày riêng cho sản phẩm</span>'}</footer>`;
  return `${tool}${defRow}${table}${foot}`;
}

/** Số ngày từ hôm nay (01/12/2026) đến HSD; "mm/yyyy" tính cuối tháng. */
const TODAY = Date.UTC(2026, 11, 1);
export function daysLeft(expiry) {
  const a = expiry.split('/').map(Number);
  const t = a.length === 3 ? Date.UTC(a[2], a[1] - 1, a[0]) : Date.UTC(a[1], a[0], 0);
  return Math.round((t - TODAY) / 86400000);
}

/**
 * Hộp sửa số ngày cận hạn (web, 2026-12-02, cùng kiểu hộp có thước của Ngưỡng tồn — người dùng chốt đổi cả tab Cận hạn).
 * id = null → số ngày mặc định (áp cho lô của mọi sản phẩm không có số ngày riêng); id → số ngày riêng của sản phẩm (+ "Dùng mặc định").
 * Thước thời gian Hôm nay → max: vùng cận hạn vàng nhạt tới vạch số ngày, chấm từng lô còn hạn; dòng "Lô cận hạn sau khi lưu".
 */
export function webExpiryDialog({ id = null, days = '' }) {
  const p = id ? byId(id) : null;
  const taken = POLICY.overrides.map((o) => o.id);
  const lots = (p ? [p] : PRODUCTS.filter((x) => x.lotTracked && !taken.includes(x.id)))
    .flatMap((x) => x.lots.filter((l) => !l.expired).map((l) => ({ ...l, p: x, left: daysLeft(l.expiry) })))
    .sort((a, b) => a.left - b.left);
  const err = days !== '' && !(Number(days) > 0) ? 'Số ngày cận hạn phải lớn hơn 0.' : '';
  const n = days === '' || err ? null : Number(days);
  const cur = Number(p ? POLICY.overrides.find((o) => o.id === id)?.days ?? POLICY.defaultDays : POLICY.defaultDays);
  const max = Math.max(n ?? 0, cur, lots[0]?.left ?? 0, 30) * 1.5;
  const pct = (d) => `${Math.min(100, (d / max) * 100).toFixed(1)}%`;
  const inScale = lots.filter((l) => l.left <= max);
  const far = lots.length - inScale.length;
  const ruler = `<div class="t7pwd-ruler" aria-hidden="true"><div class="t7pwd-track">${n != null ? `<i class="t7pwd-low" style="width:${pct(n)}"></i><i class="t7pwd-tick t7pwd-tick--t" style="left:${pct(n)}"><em>${n} ngày</em></i>` : ''}${inScale.map((l) => `<b class="t7pwd-lot${n != null && l.left <= n ? ' is-near' : ''}" style="left:${pct(l.left)}"><em>${esc(l.code)}</em></b>`).join('')}</div><div class="t7pwd-scale"><span>Hôm nay</span><span>${Math.round(max)} ngày${far ? ` · ${far} lô xa hơn` : ''}</span></div></div>`;
  const near = n == null ? [] : lots.filter((l) => l.left <= n);
  const result = err ? '' : n == null
    ? '<div class="t7pwd-chg"><span>Chưa đặt: không đánh dấu lô cận hạn.</span></div>'
    : `<div class="t7pwd-chg t7pwd-chg--list"><span>Lô cận hạn sau khi lưu</span>${near.length ? `<ul>${near.map((l) => `<li><b class="t7-mono">${esc(l.code)}</b>${p ? '' : ` · ${esc(l.p.name)}`} · HSD ${esc(l.expiry)} · còn ${l.left} ngày</li>`).join('')}</ul>` : '<p>Không có lô nào trong khoảng này.</p>'}</div>`;
  const head = p
    ? `<div><h2>${esc(p.name)}</h2><p>${esc(p.code)} · Số ngày cận hạn riêng</p></div>`
    : `<div><h2>Số ngày cận hạn mặc định</h2><p>Áp cho mọi sản phẩm không có số ngày riêng.</p></div>`;
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t7pa t7pa--560" role="dialog" aria-modal="true" aria-label="${p ? `Sửa số ngày cận hạn ${esc(p.name)}` : 'Sửa số ngày cận hạn mặc định'}">
    <header class="t7pa-h">${head}<button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t7pa-b">${ruler}
      <div class="t7pwd-fields"><label class="t7pwd-f"><span>Số ngày cận hạn</span>${editCell({ value: days, unit: 'ngày', wide: true, error: err, focus: !err })}</label>${p ? `<span class="t7pwd-def">Mặc định: ${POLICY.defaultDays} ngày</span>` : ''}</div>${result}</div>
    <footer class="t7pa-f">${p ? button(`Dùng mặc định`, { variant: 'tertiary' }) : ''}<span></span>${button('Huỷ', { variant: 'secondary' })}${button('Lưu', { disabled: !!err })}</footer></section></div>`;
}

/**
 * SCR-062 / 063 web: tab "Chính sách tồn" của trang Kho. Trả { page, overlay }.
 * state như policy.js + ca sheet: edit | impact | thresholds-dirty | thresholds-error → hộp sửa ngưỡng Amox đang mở (web không có lưu hàng loạt nên
 * không có hộp "Lưu n thay đổi?"; tác động nằm trong hộp); conflict | save-error → báo trong hộp; leave. (add-product chỉ iPhone: web chọn sản phẩm ngay trên bảng Cận hạn.)
 * opts.edit = { id, t, g } mở hộp cho sản phẩm khác (webThresholdSingle).
 */
export function webPolicyPage(state, { edit = null } = {}) {
  const card = (inner) => `<section class="t7hw-card t7pw-card">${inner}</section>`;
  const center = (ic, tone, title, desc, action) => card(`<div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(title)}</b><p>${esc(desc)}</p>${action}</div>`);
  const wrap = (body, overlay = '') => ({ page: kho(state === 'staff' ? 'staff' : 'loaded', 'setup', state !== 'staff', body), overlay });
  if (state === 'loading') return wrap(card(`${tabsHead(0)}<div class="t7hw1-skel">${[1, 2, 3, 4].map(() => skeleton(48, { radius: 8 })).join('')}</div>`));
  if (state === 'denied') return wrap(center('lock', '', 'Bạn chưa có quyền xem hoặc thay đổi chính sách tồn', 'Liên hệ chủ cửa hàng nếu cần.', button('Về Kho', { variant: 'secondary' })));
  if (state === 'error') return wrap(center('error', 'danger', 'Không thể tải chính sách', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', button('Thử lại', { variant: 'secondary' })));
  const readOnly = state === 'staff';
  const tab = EXPIRY.includes(state) ? 1 : 0;
  const top = [
    readOnly ? `<div class="t7pw-note t7pw-note--info">${icon('info')}<span><b>Chỉ chủ cửa hàng thay đổi được chính sách.</b> Bạn có thể xem các mức hiện tại.</span></div>` : '',
  ].join('');
  const alert = {
    conflict: `<div class="t7sw-stale">${icon('alert')}<span><b>Chính sách vừa được cập nhật.</b> Tải lại giá trị hiện hành trước khi lưu thay đổi.</span>${button('Tải lại', { variant: 'secondary', size: 'small' })}</div>`,
    'save-error': `<div class="t7sd-alert">${icon('error')}<span><b>Chưa lưu được chính sách.</b> Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.</span></div>`,
  }[state] || '';
  const dlg = readOnly ? null : edit || EDIT[state] || (alert ? { id: 'amx', t: '20', g: '60' } : null);
  const xdlg = readOnly ? null : EXPIRY_EDIT[state] || null;
  const body = `${top}${card(`${tab === 0 ? thresholdTab(state, readOnly, dlg?.id) : expiryTab(state, readOnly, xdlg ? xdlg.id : undefined)}`)}`;
  const toastHtml = state === 'toast-saved' ? toast('success', `Đã lưu chính sách · Lần ${POLICY.revision + 1}`, '', { bottom: 24 }) : '';
  let overlay = toastHtml;
  if (dlg) overlay = webThresholdDialog({ ...dlg, alert });
  if (xdlg) overlay = webExpiryDialog(xdlg);
  if (state === 'leave') overlay = leaveDialog(true);
  return wrap(body, overlay);
}

/** "Sửa ngưỡng" / "Đặt ngưỡng" từ hộp Chi tiết tồn (người dùng chốt 2026-12-02): web chỉ sửa ngưỡng ở tab Chính sách tồn —
 *  mở tab đó với hộp sửa ngưỡng của đúng sản phẩm (chốt Live 2026-12-02 PA2). Thay trang /warehouse/stock-policy/product/:id.
 *  state: default | filled | error | staff | loading | denied | not-found */
export function webThresholdSingle(state) {
  if (state === 'loading' || state === 'denied' || state === 'staff') return webPolicyPage(state);
  if (state === 'not-found') {
    const r = webPolicyPage('thresholds');
    return { ...r, overlay: toast('danger', 'Không tìm thấy sản phẩm', 'Sản phẩm có thể đã bị xoá hoặc ngừng theo dõi tồn.', { bottom: 24 }) };
  }
  const E = { default: { id: 'oxy' }, filled: { id: 'oxy', t: '5', g: '20' }, error: { id: 'amx', t: '50', g: '30' } }[state];
  return webPolicyPage('thresholds', { edit: E });
}
