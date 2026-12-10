// SCR-062 / 063 Chính sách tồn & cận hạn (CAP-01 rút gọn) + trang ngưỡng một sản phẩm — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/stock_policy/{stock_policy_page, stock_threshold_tab, near_expiry_tab,
//   threshold_edit_sheet, threshold_impact_sheet, near_expiry_add_sheet, stock_threshold_single_page}.dart
// Thân bó 1024 (web), thanh đáy bó 1024. Tab "Ngưỡng tồn": web sửa tại ô (K7EditCell) + thanh đáy "Huỷ thay đổi | Lưu thay đổi (n)";
// iPhone không có thanh đáy — bấm thẻ mở sheet sửa một sản phẩm (lưu ngay). Tab "Cận hạn": thanh đáy "Lưu thay đổi" ở cả hai khổ.
import { adaptiveSheet, banner, icon, bottomBarBox, button, confirmDialog, esc, filterChips, inventoryFooter, invDenied, invEmpty, invLoading, invLocked, invStale,
  editCell, listRow, segmented, table, toast } from './ds.js';
import { PRODUCTS, POLICY, byId, hasExpired, hasNear, stockIndicators } from './data.js';
import { indicatorBadge, invPage } from './stock.js';

const ROW_ERR = 'Mục tiêu phải lớn hơn hoặc bằng ngưỡng.';
const DAYS_ERR = 'Số ngày cận hạn phải lớn hơn 0.';

/** thresholdRowError */
export function thresholdRowError(t, g, configured) {
  const ts = String(t).trim(); const gs = String(g).trim();
  if (!ts && !gs) return configured ? ROW_ERR : null;
  if (!ts || !gs) return ROW_ERR;
  const ti = Number(ts); const gi = Number(gs);
  if (!Number.isInteger(ti) || !Number.isInteger(gi) || ti < 0 || gi < ti) return ROW_ERR;
  return null;
}

/** Bản nháp web theo ca: { id: [ngưỡng, mục tiêu] }. */
const DRAFTS = {
  'thresholds-dirty': { amx: ['20', '60'], oxy: ['5', '20'] },
  'thresholds-error': { amx: ['20', '10'] },
  'edit-sheet': { amx: ['20', '60'] },
  impact: { amx: ['20', '60'], oxy: ['5', '20'] },
};

const nameCell = (p, dirty) => `<div class="t7-cellname t7-cellname--dot">${dirty ? '<i class="t7-dirty" aria-label="Đã sửa"></i>' : ''}<span><b>${esc(p.name)}</b><small>${esc(p.code)}</small></span></div>`;
const applied = (p, d) => (d ? { ...p, threshold: Number(d[0]), target: Number(d[1]) } : p);

/**
 * iPhone tab Ngưỡng tồn (chốt Impeccable Live 2026-12-05, PA1 "Thước ngưỡng" — CSS .t7thm): chip viên Tất cả n | Chưa có ngưỡng n; nhóm iOS mỗi sản phẩm:
 * tên + nhãn chỉ báo; thước (vùng dưới ngưỡng vàng nhạt, khả dụng xanh / vàng khi ≤ ngưỡng, vạch đen = mục tiêu); "Khả dụng a · Ngưỡng t · Mục tiêu g đvt" mono.
 * Chưa có ngưỡng → "Chưa có ngưỡng · Đặt ngưỡng". Bấm dòng mở sheet sửa (nhân viên: không ›, không "Đặt ngưỡng").
 */
function mobileThresholds(visible, total, unsetCount, filter, readOnly) {
  const chip = (k, t, n) => `<button type="button" aria-pressed="${filter === k}"${filter === k ? ' class="is-on"' : ''}>${t} <b>${n}</b></button>`;
  const chips = `<div class="t7thm-chips">${chip('all', 'Tất cả', total)}${chip('unset', 'Chưa có ngưỡng', unsetCount)}</div>`;
  const nav = readOnly ? '' : icon('chevronRight');
  const ruler = (p) => { const max = Math.max(p.target, p.available, 1) * 1.15; const pc = (n) => Math.min(100, n / max * 100).toFixed(1);
    return `<div class="t7thm-rule" aria-hidden="true"><span class="t7thm-low" style="width:${pc(p.threshold)}%"></span><span class="t7thm-fill${p.available <= p.threshold ? ' is-low' : ''}" style="width:${pc(p.available)}%"></span><i style="left:${pc(p.target)}%"></i></div>`; };
  const row = (p) => (p.threshold == null
    ? `<li${readOnly ? '' : ' role="button"'}><div class="t7thm-t"><b>${esc(p.name)}</b><span class="t7thm-unset">Chưa có ngưỡng${readOnly ? '' : ' · <a>Đặt ngưỡng</a>'}</span></div>${nav}</li>`
    : `<li${readOnly ? '' : ' role="button"'}><div class="t7thm-t"><div class="t7thm-l"><b>${esc(p.name)}</b>${indicatorBadge(p)}</div>${ruler(p)}<span class="t7-mono t7thm-nums">Khả dụng <b>${p.available}</b> · Ngưỡng ${p.threshold} · Mục tiêu ${p.target} ${esc(p.uom)}</span></div>${nav}</li>`);
  const content = visible.length ? `<ul class="t7thm-group">${visible.map(row).join('')}</ul>`
    : invEmpty({ title: 'Không còn sản phẩm nào chưa có ngưỡng', desc: 'Mọi sản phẩm đã có ngưỡng cảnh báo.', action: 'Xem tất cả', fill: false });
  return `<div class="t7thm">${chips}${content}<p class="t7thm-note">Thay đổi chính sách không làm đổi số tồn.</p></div>`;
}

function thresholdTab(state, wide, readOnly) {
  const drafts = DRAFTS[state] || {};
  const allConfigured = state === 'unset-empty';
  const list = PRODUCTS.map((p) => (allConfigured && p.threshold == null ? { ...p, threshold: 3, target: 12 } : p));
  const unsetCount = list.filter((p) => p.threshold == null).length;
  const filter = state === 'unset' || state === 'unset-empty' ? 'unset' : 'all';
  const visible = filter === 'all' ? list : list.filter((p) => p.threshold == null);
  if (!wide) return mobileThresholds(visible, list.length, unsetCount, filter, readOnly);
  const chips = filterChips([['all', 'Tất cả', list.length], ['unset', 'Chưa có ngưỡng', unsetCount]], filter);
  let content;
  if (!visible.length) {
    content = invEmpty({ title: 'Không còn sản phẩm nào chưa có ngưỡng', desc: 'Mọi sản phẩm đã có ngưỡng cảnh báo.', action: 'Xem tất cả', fill: false });
  } else if (wide) {
    content = table([
      { label: 'Sản phẩm' }, { label: 'ĐVT' }, { label: 'Khả dụng', numeric: true }, { label: 'Ngưỡng cảnh báo', numeric: true, w: '168px' }, { label: 'Mức tồn mục tiêu', numeric: true, w: '168px' }, { label: 'Chỉ báo' },
    ], visible.map((p) => {
      const d = drafts[p.id];
      const t = d ? d[0] : p.threshold ?? ''; const g = d ? d[1] : p.target ?? '';
      const err = thresholdRowError(t, g, p.threshold != null);
      return [nameCell(p, !!d), `<span class="t7-cell14">${esc(p.uom)}</span>`, `<span class="t7-mono t7-cell14">${p.available}</span>`,
        editCell({ value: t, unit: p.uom, disabled: readOnly, wide: true }), editCell({ value: g, unit: p.uom, disabled: readOnly, error: err || '', wide: true }),
        indicatorBadge(applied(p, d))];
    }), { cls: 't7-table--edit' });
  } else {
    content = `<div class="t7-stack8">${visible.map((p) => listRow({
      title: p.name, subtitle: p.threshold != null ? `Ngưỡng ${p.threshold} · Mục tiêu ${p.target} ${p.uom}` : 'Chưa có ngưỡng',
      trailing: `<span class="t7-maxw150">${indicatorBadge(p)}</span>`, nav: !readOnly, asCard: true,
    })).join('')}</div>`;
  }
  return `${chips}<i class="t7-gap" style="height:12px"></i>${content}<i class="t7-gap" style="height:12px"></i><p class="t7-note12">Thay đổi chính sách không làm đổi số tồn.</p>`;
}

/**
 * iPhone tab Cận hạn (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7exm): nhóm "Mặc định cho mọi sản phẩm" — dòng Số ngày cận hạn + ô số "n ngày" bên phải;
 * câu dưới ("Lô còn ≤ n ngày tới hạn dùng sẽ được đánh dấu cận hạn." / chưa đặt / lỗi đỏ). Nhóm "Sản phẩm có số ngày riêng n": tên, "mã · mặc định n ngày" | "x ngày" ›
 * (bấm mở — "Dùng mặc định" nằm trong đó, không hiện sẵn), dòng cuối "+ Thêm sản phẩm". Nhân viên: ô xám, không ›, không thêm. Thanh đáy Lưu thay đổi giữ nguyên.
 */
function mobileExpiry(days, daysErr, overrides, readOnly) {
  const set = !!days.trim();
  const cap = daysErr ? `<p class="t7exm-cap is-err">${esc(daysErr)}</p>` : `<p class="t7exm-cap">${set ? `Lô còn ≤ ${esc(days)} ngày tới hạn dùng sẽ được đánh dấu cận hạn.` : 'Chưa đặt: không đánh dấu lô cận hạn.'}</p>`;
  const def = `<h3 class="t7exm-sec">Mặc định cho mọi sản phẩm</h3><ul class="t7exm-group"><li><span class="t7exm-k">Số ngày cận hạn</span><span class="t7exm-in${daysErr ? ' is-err' : ''}${readOnly ? ' is-off' : ''}"><b class="t7-mono">${esc(days)}</b><small>ngày</small></span></li></ul>${cap}`;
  const rows = overrides.map((o) => { const p = byId(o.id); return `<li${readOnly ? '' : ' role="button"'}><div class="t7exm-t"><b>${esc(p.name)}</b><span>${esc(p.code)}${set && !daysErr ? ` · mặc định ${esc(days)} ngày` : ''}</span></div><b class="t7-mono t7exm-v">${esc(o.days)} ngày</b>${readOnly ? '' : icon('chevronRight')}</li>`; }).join('');
  const empty = overrides.length ? '' : '<li class="t7exm-none">Chưa có sản phẩm nào có chính sách riêng.</li>';
  const add = readOnly ? '' : `<li role="button" class="t7exm-add">${icon('plus')}<span>Thêm sản phẩm</span></li>`;
  const own = `<h3 class="t7exm-sec">Sản phẩm có số ngày riêng <span>${overrides.length}</span></h3>${rows || empty || add ? `<ul class="t7exm-group">${rows}${empty}${add}</ul>` : ''}`;
  return `<div class="t7exm">${def}${own}<p class="t7exm-note">Thay đổi chính sách không làm đổi số tồn.</p></div>`;
}

function expiryTab(state, wide, readOnly) {
  const days = { 'expiry-dirty': '45', 'expiry-error': '0', 'expiry-unset': '' }[state] ?? POLICY.defaultDays;
  const overrides = state === 'expiry-empty' ? [] : POLICY.overrides;
  const daysErr = days.trim() && !(Number.isInteger(Number(days)) && Number(days) > 0) ? DAYS_ERR : '';
  if (!wide) return mobileExpiry(days, daysErr, overrides, readOnly);
  const ovRows = overrides.map((o) => ({ p: byId(o.id), days: o.days }));
  const list = !ovRows.length
    ? '<p class="t7-note12 t7-padv8">Chưa có sản phẩm nào có chính sách riêng.</p>'
    : `${wide
      ? table([{ label: 'Sản phẩm' }, { label: 'Số ngày', numeric: true, w: '200px' }, { label: '' }], ovRows.map(({ p, days: dd }) => [
        nameCell(p, false), editCell({ value: dd, unit: 'ngày', disabled: readOnly, wide: true }), `<div class="t7-right">${button('Dùng mặc định', { variant: 'tertiary', disabled: readOnly })}</div>`]), { cls: 't7-table--edit' })
      : `<div class="t7-stack8">${ovRows.map(({ p, days: dd }) => `<div class="t7-card t7-card--pad12"><div class="t7-ovhead"><span><b>${esc(p.name)}</b><small>${esc(p.code)}</small></span>${readOnly ? '' : button('Dùng mặc định', { variant: 'tertiary' })}</div><i class="t7-gap" style="height:8px"></i>${editCell({ value: dd, unit: 'ngày', disabled: readOnly })}</div>`).join('')}</div>`}<i class="t7-gap" style="height:8px"></i>`;
  return `<h3 class="t7-h15">Mặc định cho mọi sản phẩm</h3><i class="t7-gap" style="height:8px"></i>
    <span class="t7-flabel13">Số ngày cận hạn</span><i class="t7-gap" style="height:4px"></i>
    ${editCell({ value: days, unit: 'ngày', error: daysErr, disabled: readOnly, maxW: wide ? 200 : null, wide })}<i class="t7-gap" style="height:4px"></i>
    <p class="t7-note12">${days.trim() ? 'Tính từ ngày hiện tại đến hạn dùng.' : 'Chưa đặt: không đánh dấu lô cận hạn.'}</p>
    <i class="t7-gap" style="height:16px"></i><h3 class="t7-h15">Sản phẩm có chính sách riêng</h3><i class="t7-gap" style="height:8px"></i>
    ${list}${readOnly ? '' : `<i class="t7-gap" style="height:8px"></i><div class="${wide ? 't7-start' : ''}">${button('Thêm sản phẩm', { variant: 'secondary', full: !wide })}</div>`}
    <i class="t7-gap" style="height:12px"></i><p class="t7-note12">Thay đổi chính sách không làm đổi số tồn.</p>`;
}

const EXPIRY_STATES = ['expiry', 'expiry-dirty', 'expiry-error', 'expiry-unset', 'expiry-empty', 'add-product'];

/**
 * SCR-062 / 063. state: thresholds | thresholds-dirty | thresholds-error | unset | unset-empty | expiry | expiry-dirty | expiry-error |
 * expiry-unset | expiry-empty | staff | conflict | save-error | toast-saved | loading | denied | error
 */
export function policyPage(state, v, { base } = {}) {
  const wide = v.width >= 1024;
  const page = (body, bottom = '', toastHtml = '', center = false) => invPage({ title: 'Chính sách tồn & cận hạn', backLabel: 'Quay về Kho', body, wide, maxW: 1024, bottom, toastHtml, center });
  if (state === 'loading') return page(invLoading(['card', 'row', 'row', 'row']));
  if (state === 'error') return page(invEmpty({ title: 'Không thể tải chính sách', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false }), '', '', true);
  const s = base || state;
  const readOnly = s === 'staff';
  const tab = EXPIRY_STATES.includes(s) ? 1 : 0;
  const top = [
    readOnly ? invLocked('Chỉ chủ cửa hàng thay đổi được chính sách.', 'Bạn có thể xem các mức hiện tại.') : '',
    s === 'conflict' ? invStale('Chính sách vừa được cập nhật', 'Tải lại giá trị hiện hành trước khi lưu thay đổi.', 'Tải lại') : '',
    s === 'save-error' ? banner('error', 'Chưa lưu được chính sách', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', { footer: button('Thử lại', { variant: 'secondary' }) }) : '',
  ].filter(Boolean).map((h) => `${h}<i class="t7-gap" style="height:12px"></i>`).join('');
  const seg = wide ? segmented(['Ngưỡng tồn', 'Cận hạn'], tab) : `<div class="t7thm-seg" role="tablist">${['Ngưỡng tồn', 'Cận hạn'].map((t, i) => `<button type="button" role="tab" aria-selected="${i === tab}"${i === tab ? ' class="is-on"' : ''}>${t}</button>`).join('')}</div>`;
  const body = `${top}${seg}<i class="t7-gap" style="height:12px"></i>${tab === 0 ? thresholdTab(s, wide, readOnly) : expiryTab(s, wide, readOnly)}`;

  let bottom = '';
  if (!readOnly) {
    if (tab === 0 && wide) {
      const n = Object.keys(DRAFTS[s] || {}).length;
      const hasErr = s === 'thresholds-error';
      bottom = bottomBarBox(inventoryFooter([{ label: 'Huỷ thay đổi', disabled: !n }, { label: `Lưu thay đổi (${n})`, primary: true, disabled: !n || hasErr }], true), 1024);
    } else if (tab === 1) {
      const dirty = s === 'expiry-dirty' || s === 'expiry-unset';
      bottom = bottomBarBox(inventoryFooter([{ label: 'Lưu thay đổi', primary: true, disabled: !dirty || s === 'expiry-error' }], wide), wide ? 1024 : null);
    }
  }
  const toastHtml = state === 'toast-saved' ? toast('success', `Đã lưu chính sách · Lần ${POLICY.revision + 1}`, '', { bottom: wide || tab === 1 ? 84 : 14 }) : '';
  return page(body, bottom, toastHtml);
}

// ---------------------------------------------------------------- sheet / hộp
/**
 * iPhone sheet sửa ngưỡng (chốt Impeccable Live 2026-12-05, PA1 "Thước + hai ô cạnh nhau" — CSS .t7tem): nền canvas, đầu tên SP + "mã · Khả dụng n đvt" + × tròn (thay Huỷ);
 * thẻ thước (dưới ngưỡng vàng nhạt, chấm khả dụng có số, vạch đen mục tiêu) + chú thích; hai ô Ngưỡng cảnh báo | Mức tồn mục tiêu cạnh nhau (lỗi: ô đỏ + câu lỗi);
 * dòng "Sau khi lưu: chỉ báo hiện tại → chỉ báo mới"; một nút Lưu (mờ khi trống / lỗi).
 */
function mobileThresholdSheet(p, t, g, err, blocked, preview) {
  const tn = Number(t); const gn = Number(g);
  const max = Math.max(gn || 0, tn || 0, p.available, 1) * 1.25; const pc = (n) => Math.min(100, n / max * 100).toFixed(1);
  const rule = `<div class="t7tem-card"><div class="t7tem-rule" aria-hidden="true">${t.trim() ? `<span class="t7tem-low" style="width:${pc(tn)}%"></span>` : ''}<span class="t7tem-av" style="left:${pc(p.available)}%"><b class="t7-mono">${p.available}</b></span>${g.trim() && !err ? `<i class="t7tem-tg" style="left:${pc(gn)}%"></i>` : ''}</div>
    <div class="t7tem-leg"><span><i class="is-low"></i>Dưới ngưỡng</span><span><i class="is-av"></i>Khả dụng</span><span><i class="is-tg"></i>Mục tiêu</span></div></div>`;
  const field = (label, val, bad) => `<label><span>${label}</span><span class="t7tem-in${bad ? ' is-err' : ''}"><b class="t7-mono">${esc(val)}</b><small>${esc(p.uom)}</small></span></label>`;
  const two = `<div class="t7tem-two">${field('Ngưỡng cảnh báo', t, false)}${field('Mức tồn mục tiêu', g, !!err)}</div>${err ? `<p class="t7tem-err">${esc(err)}</p>` : ''}`;
  const after = preview ? `<div class="t7tem-after"><span>Sau khi lưu</span><span class="t7tem-chg">${indicatorBadge(p)}${icon('arrowRight')}<span class="${preview === 'Không có cảnh báo' ? 't7tem-ok' : 't7tem-warn'}">${esc(preview)}</span></span></div>` : '';
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7tem" role="dialog" aria-modal="true" aria-label="${esc(p.name)}"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7tem-head"><div><h2>${esc(p.name)}</h2><p>${esc(p.code)} · Khả dụng ${p.available} ${esc(p.uom)}</p></div><button type="button" class="t7tem-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7tem-body">${rule}${two}${after}</div><div class="t7tem-act">${button('Lưu', { full: true, disabled: blocked })}</div></section></div>`;
}

/** ThresholdEditSheet (iPhone: bấm thẻ ở tab Ngưỡng tồn). */
export function thresholdEditSheet(windowWidth, { id = 'amx', t = '20', g = '60' } = {}) {
  const p = byId(id);
  const err = thresholdRowError(t, g, p.threshold != null);
  const blocked = (!t.trim() && !g.trim()) || !!err;
  const inds = stockIndicators({ available: p.available, threshold: Number(t), hasExpired: hasExpired(p), hasNearExpiry: hasNear(p) });
  const order = [['out', 'Hết hàng'], ['expired', 'Có lô hết hạn'], ['low', 'Tồn thấp'], ['nearExpiry', 'Có lô cận hạn']];
  const preview = blocked ? '' : (order.find(([k]) => inds.includes(k)) || [null, 'Không có cảnh báo'])[1];
  if (windowWidth < 1024) return mobileThresholdSheet(p, t, g, err, blocked, preview);
  const body = `<div class="t7-pad16all">
    <p class="t7-body14">Khả dụng ${p.available} ${esc(p.uom)}</p><i class="t7-gap" style="height:12px"></i>
    <span class="t7-flabel13">Ngưỡng cảnh báo</span><i class="t7-gap" style="height:4px"></i>${editCell({ value: t, unit: p.uom, wide: windowWidth >= 1024 })}
    <i class="t7-gap" style="height:12px"></i><span class="t7-flabel13">Mức tồn mục tiêu</span><i class="t7-gap" style="height:4px"></i>${editCell({ value: g, unit: p.uom, error: err || '', wide: windowWidth >= 1024 })}
    ${preview ? `<i class="t7-gap" style="height:12px"></i><p class="t7-body14">Sau khi lưu: ${esc(preview)}</p>` : ''}
    <i class="t7-gap" style="height:16px"></i><div class="t7-acts">${button('Huỷ', { variant: 'secondary' })}${button('Lưu', { disabled: blocked })}</div></div>`;
  return adaptiveSheet(windowWidth, body, { title: p.name });
}

/** ThresholdImpactSheet (web: "Lưu thay đổi (n)"). */
export function impactSheet(windowWidth) {
  const drafts = DRAFTS.impact;
  const ids = Object.keys(drafts);
  const low = (list) => list.filter((p) => stockIndicators({ available: p.available, threshold: p.threshold, hasExpired: hasExpired(p), hasNearExpiry: hasNear(p) }).includes('low')).length;
  const before = low(PRODUCTS);
  const after = low(PRODUCTS.map((p) => applied(p, drafts[p.id])));
  const lines = PRODUCTS.filter((p) => ids.includes(p.id)).map((p) => {
    const d = drafts[p.id];
    const old = p.threshold != null ? `${p.threshold} / ${p.target}` : 'chưa có';
    return `<p class="t7-body14 t7-mb8"><b>${esc(p.name)}</b>: ${esc(old)} → ${d[0]} / ${d[1]} ${esc(p.uom)}</p>`;
  }).join('');
  const body = `<div class="t7-pad16all">${lines}<i class="t7-gap" style="height:8px"></i><p class="t7-body14">Tồn thấp: ${before} → ${after} sản phẩm</p><i class="t7-gap" style="height:4px"></i>
    <p class="t7-note12">Thay đổi chính sách không làm đổi số tồn.</p><i class="t7-gap" style="height:16px"></i>
    <div class="t7-acts">${button('Huỷ', { variant: 'secondary' })}${button('Lưu chính sách')}</div></div>`;
  return adaptiveSheet(windowWidth, body, { title: `Lưu ${ids.length} thay đổi?` });
}

/** NearExpiryAddSheet: sản phẩm theo lô chưa có chính sách riêng. */
/** Hạn lô "dd/MM/yyyy" hoặc "MM/yyyy" → số ngày từ hôm nay 01/12/2026 (MM/yyyy tính từ mùng 1). */
const expiryDays = (txt) => { const pp = txt.split('/').map(Number); const [d, m, y] = pp.length === 2 ? [1, pp[0], pp[1]] : pp; return Math.round((Date.UTC(y, m - 1, d) - Date.UTC(2026, 11, 1)) / 864e5); };
/**
 * iPhone sheet Thêm sản phẩm (chốt Impeccable Live 2026-12-05, PA1 "Tìm + nhóm iOS" — CSS .t7apm): nền canvas, "Thêm sản phẩm" + phụ đề + × tròn (bỏ Đóng);
 * ô tìm "Tìm sản phẩm theo tên hoặc mã"; nhóm iOS: tên, "mã · n lô · hạn gần nhất dd/MM/yyyy" ›; câu "Chỉ hiện sản phẩm quản lý theo lô và chưa có số ngày riêng."
 */
function mobileAddProductSheet(options) {
  const rows = options.map((p) => { const near = [...p.lots].sort((a, b) => expiryDays(a.expiry) - expiryDays(b.expiry))[0];
    return `<li role="button"><div class="t7apm-t"><b>${esc(p.name)}</b><span>${esc(p.code)} · ${p.lots.length} lô${near ? ` · hạn gần nhất <span class="t7-mono">${esc(near.expiry)}</span>` : ''}</span></div>${icon('chevronRight')}</li>`; }).join('');
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7apm" role="dialog" aria-modal="true" aria-label="Thêm sản phẩm"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7apm-head"><div><h2>Thêm sản phẩm</h2><p>Chọn sản phẩm để đặt số ngày cận hạn riêng</p></div><button type="button" class="t7apm-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7apm-body"><div class="t7apm-search">${icon('search')}<span>Tìm sản phẩm theo tên hoặc mã</span></div><ul class="t7apm-group">${rows}</ul>
    <p class="t7apm-cap">Chỉ hiện sản phẩm quản lý theo lô và chưa có số ngày riêng.</p></div></section></div>`;
}
export function addProductSheet(windowWidth) {
  const taken = POLICY.overrides.map((o) => o.id);
  const options = PRODUCTS.filter((p) => p.lotTracked && !taken.includes(p.id));
  if (windowWidth < 1024) return mobileAddProductSheet(options);
  const body = `<div class="t7-pad16all"><div class="t7-stack8">${options.map((p) => listRow({ title: p.name, subtitle: p.code })).join('')}</div>
    <i class="t7-gap" style="height:16px"></i><div class="t7-acts">${button('Đóng', { variant: 'secondary' })}</div></div>`;
  return adaptiveSheet(windowWidth, body, { title: 'Thêm sản phẩm' });
}

/**
 * iPhone sheet sửa số ngày cận hạn riêng (rà luồng 2026-12-06, người dùng chốt — cùng khung sheet sửa ngưỡng .t7tem, thước như hộp web webExpiryDialog .t7pwd-):
 * mở từ dòng "Sản phẩm có số ngày riêng" hoặc khi chọn sản phẩm ở sheet Thêm sản phẩm. Đầu tên + "mã · Số ngày cận hạn riêng" + × tròn;
 * thẻ thước Hôm nay → n ngày (vùng cận hạn vàng nhạt tới vạch số ngày, chấm từng lô còn hạn, lô trong vùng màu vàng); ô Số ngày cận hạn + "Mặc định: 30 ngày";
 * "Lô cận hạn sau khi lưu" (danh sách lô / "Không có lô nào…"); dòng "Nâng cao" gập (phụ đề "Dùng mặc định (30 ngày)" — mở ra mới có nút bỏ số ngày riêng, không hiện sẵn); Lưu (mờ khi chưa đổi hoặc số ngày sai).
 */
export function expiryProductSheet(windowWidth, { id = 'nob', days = '60' } = {}) {
  const p = byId(id);
  const cur = POLICY.overrides.find((o) => o.id === id)?.days;
  const lots = p.lots.filter((l) => !l.expired).map((l) => ({ ...l, left: expiryDays(l.expiry) })).sort((a, b) => a.left - b.left);
  const err = days !== '' && !(Number.isInteger(Number(days)) && Number(days) > 0) ? DAYS_ERR : '';
  const n = days === '' || err ? null : Number(days);
  const max = Math.max(n ?? 0, Number(cur ?? POLICY.defaultDays), lots[0]?.left ?? 0, 30) * 1.5;
  const pct = (d) => `${Math.min(100, (d / max) * 100).toFixed(1)}%`;
  const inScale = lots.filter((l) => l.left <= max);
  const far = lots.length - inScale.length;
  const ruler = `<div class="t7tem-card t7epm-card"><div class="t7pwd-ruler" aria-hidden="true"><div class="t7pwd-track">${n != null ? `<i class="t7pwd-low" style="width:${pct(n)}"></i><i class="t7pwd-tick t7pwd-tick--t" style="left:${pct(n)}"><em>${n} ngày</em></i>` : ''}${inScale.map((l) => `<b class="t7pwd-lot${n != null && l.left <= n ? ' is-near' : ''}" style="left:${pct(l.left)}"><em>${esc(l.code)}</em></b>`).join('')}</div><div class="t7pwd-scale"><span>Hôm nay</span><span>${Math.round(max)} ngày${far ? ` · ${far} lô xa hơn` : ''}</span></div></div></div>`;
  const field = `<div class="t7tem-two t7epm-one"><label><span>Số ngày cận hạn</span><span class="t7tem-in${err ? ' is-err' : ''}"><b class="t7-mono">${esc(days || '—')}</b><small>ngày</small></span></label><span class="t7epm-def">Mặc định: ${POLICY.defaultDays} ngày</span></div>${err ? `<p class="t7tem-err">${esc(err)}</p>` : ''}`;
  const near = n == null ? [] : lots.filter((l) => l.left <= n);
  const result = err ? '' : `<div class="t7tem-after t7epm-after"><span>Lô cận hạn sau khi lưu</span>${near.length ? `<ul>${near.map((l) => `<li><b class="t7-mono">${esc(l.code)}</b> · HSD <span class="t7-mono">${esc(l.expiry)}</span> · còn ${l.left} ngày</li>`).join('')}</ul>` : '<p>Không có lô nào trong khoảng này.</p>'}</div>`;
  const unchanged = cur != null && String(cur) === days;
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7tem t7epm" role="dialog" aria-modal="true" aria-label="Số ngày cận hạn riêng ${esc(p.name)}"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7tem-head"><div><h2>${esc(p.name)}</h2><p>${esc(p.code)} · Số ngày cận hạn riêng</p></div><button type="button" class="t7tem-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7tem-body">${ruler}${field}${result}${cur != null ? `<button type="button" class="t7epm-adv" aria-expanded="false"><span><b>Nâng cao</b><small>Dùng mặc định (${POLICY.defaultDays} ngày)</small></span>${icon('chevronDown')}</button>` : ''}</div><div class="t7tem-act">${button('Lưu', { full: true, disabled: unchanged || !!err })}</div></section></div>`;
}

/** showVConfirmDialog khi rời trang còn thay đổi chưa lưu. */
export const leaveDialog = (wide) => confirmDialog({ title: 'Bỏ thay đổi chưa lưu?', message: 'Các giá trị vừa sửa sẽ không được lưu.', cancel: 'Ở lại', action: 'Bỏ thay đổi', destructive: true, wide });

// ---------------------------------------------------------------- trang ngưỡng một sản phẩm (/warehouse/stock-policy/product/:id)
const SINGLE = { default: ['oxy', '', ''], filled: ['oxy', '5', '20'], error: ['amx', '50', '30'], staff: ['amx', '50', '80'] };

/**
 * iPhone trang ngưỡng một SP (chốt Impeccable Live 2026-12-05, PA1 "Giống sheet sửa ngưỡng" — CSS .t7tem + .t7sgm): thẻ "Khả dụng n đvt" số lớn + chỉ báo hiện tại;
 * thẻ thước (dưới ngưỡng vàng nhạt, chấm khả dụng, vạch mục tiêu) + chú thích; hai ô Ngưỡng cảnh báo | Mức tồn mục tiêu (trống "—" mờ; lỗi đỏ + câu lỗi; nhân viên xám);
 * trống → câu "Nhập ngưỡng để được cảnh báo khi khả dụng xuống thấp."; có số hợp lệ → "Sau khi lưu: hiện tại → mới". Thanh đáy Lưu (nhân viên: banner chỉ xem, không thanh đáy).
 */
function mobileSingleBody(p, t, g, err, preview, readOnly) {
  const tn = Number(t); const gn = Number(g);
  const max = Math.max(gn || 0, tn || 0, p.available, 1) * (t.trim() || g.trim() ? 1.25 : 2); const pc = (n) => Math.min(100, n / max * 100).toFixed(1);
  const top = `<div class="t7sgm-top"><div><small>Khả dụng</small><b class="t7-mono">${p.available} <span>${esc(p.uom)}</span></b></div>${indicatorBadge(p)}</div>`;
  const rule = `<div class="t7tem-card"><div class="t7tem-rule" aria-hidden="true">${t.trim() ? `<span class="t7tem-low" style="width:${pc(tn)}%"></span>` : ''}<span class="t7tem-av" style="left:${pc(p.available)}%"><b class="t7-mono">${p.available}</b></span>${g.trim() && !err ? `<i class="t7tem-tg" style="left:${pc(gn)}%"></i>` : ''}</div>
    <div class="t7tem-leg"><span><i class="is-low"></i>Dưới ngưỡng</span><span><i class="is-av"></i>Khả dụng</span><span><i class="is-tg"></i>Mục tiêu</span></div></div>`;
  const field = (label, val, bad) => `<label><span>${label}</span><span class="t7tem-in${bad ? ' is-err' : ''}${readOnly ? ' is-off' : ''}${val.trim() ? '' : ' is-empty'}"><b class="t7-mono">${val.trim() ? esc(val) : '—'}</b><small>${esc(p.uom)}</small></span></label>`;
  const two = `<div class="t7tem-two">${field('Ngưỡng cảnh báo', t, false)}${field('Mức tồn mục tiêu', g, !!err)}</div>${err ? `<p class="t7tem-err">${esc(err)}</p>` : ''}`;
  const after = preview && !readOnly ? `<div class="t7tem-after"><span>Sau khi lưu</span><span class="t7tem-chg">${indicatorBadge(p)}${icon('arrowRight')}<span class="${preview === 'Không có cảnh báo' ? 't7tem-ok' : 't7tem-warn'}">${esc(preview)}</span></span></div>` : '';
  const hint = !t.trim() && !g.trim() ? '<p class="t7sgm-cap">Nhập ngưỡng để được cảnh báo khi khả dụng xuống thấp.</p>' : '';
  const lock = readOnly ? `${invLocked('Chỉ chủ cửa hàng thay đổi được chính sách.', 'Bạn có thể xem các mức hiện tại.')}<i class="t7-gap" style="height:12px"></i>` : '';
  return `<div class="t7tem t7sgm">${lock}${top}${rule}${two}${hint}${after}<p class="t7sgm-note">Thay đổi chính sách không làm đổi số tồn.</p></div>`;
}

/** state: default | filled | error | staff | loading | denied | not-found (VAppBar showBackButton: nút ← mặc định chevronLeft). */
export function singlePage(state, v) {
  const wide = v.width >= 1024;
  const bare = (title, body, center = true) => invPage({ title, body, wide, maxW: 560, center, backIcon: 'chevronLeft' });
// Rà luồng 2026-12-06 (mục 17): mọi ca của một màn dùng cùng tiêu đề với ca thường.
  if (state === 'loading') return invPage({ title: byId(SINGLE.default[0]).name, body: invLoading(), wide, maxW: 560, backIcon: 'chevronLeft' });
  if (state === 'not-found') return bare('Ngưỡng tồn', '<p class="t7-body14 t7-center">Sản phẩm không tồn tại.</p>');
  const [id, t0, g0] = SINGLE[state];
  const p = byId(id);
  const t = state === 'staff' ? String(p.threshold) : t0;
  const g = state === 'staff' ? String(p.target) : g0;
  const readOnly = state === 'staff';
  const err = thresholdRowError(t, g, p.threshold != null);
  const blocked = (!t.trim() && !g.trim()) || !!err;
  const inds = stockIndicators({ available: p.available, threshold: Number(t), hasExpired: hasExpired(p), hasNearExpiry: hasNear(p) });
  const order = [['out', 'Hết hàng'], ['expired', 'Có lô hết hạn'], ['low', 'Tồn thấp'], ['nearExpiry', 'Có lô cận hạn']];
  const preview = blocked ? '' : (order.find(([k]) => inds.includes(k)) || [null, 'Không có cảnh báo'])[1];
  if (!wide) {
    const bottom = readOnly ? '' : bottomBarBox(inventoryFooter([{ label: 'Lưu', primary: true, disabled: blocked }], false), null);
    return invPage({ title: p.name, subtitle: 'Ngưỡng tồn', body: mobileSingleBody(p, t, g, err, preview, readOnly), wide, maxW: 560, bottom, backIcon: 'chevronLeft' });
  }
  const body = `${readOnly ? `${invLocked('Chỉ chủ cửa hàng thay đổi được chính sách.', 'Bạn có thể xem các mức hiện tại.')}<i class="t7-gap" style="height:12px"></i>` : ''}
    <p class="t7-body14">Khả dụng ${p.available} ${esc(p.uom)}</p><i class="t7-gap" style="height:12px"></i>
    <span class="t7-flabel13">Ngưỡng cảnh báo</span><i class="t7-gap" style="height:4px"></i>${editCell({ value: t, unit: p.uom, disabled: readOnly, wide })}
    <i class="t7-gap" style="height:12px"></i><span class="t7-flabel13">Mức tồn mục tiêu</span><i class="t7-gap" style="height:4px"></i>${editCell({ value: g, unit: p.uom, error: err || '', disabled: readOnly, wide })}
    ${preview ? `<i class="t7-gap" style="height:12px"></i><p class="t7-body14">Sau khi lưu: ${esc(preview)}</p>` : ''}
    <i class="t7-gap" style="height:12px"></i><p class="t7-note12">Thay đổi chính sách không làm đổi số tồn.</p>`;
  const bottom = readOnly ? '' : bottomBarBox(inventoryFooter([{ label: 'Lưu', primary: true, disabled: blocked }], wide), 560);
  return invPage({ title: p.name, subtitle: 'Ngưỡng tồn', body, wide, maxW: 560, bottom, backIcon: 'chevronLeft' });
}
