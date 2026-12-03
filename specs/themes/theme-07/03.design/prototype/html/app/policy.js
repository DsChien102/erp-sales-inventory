// SCR-062 / 063 Chính sách tồn & cận hạn (CAP-01 rút gọn) + trang ngưỡng một sản phẩm — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/stock_policy/{stock_policy_page, stock_threshold_tab, near_expiry_tab,
//   threshold_edit_sheet, threshold_impact_sheet, near_expiry_add_sheet, stock_threshold_single_page}.dart
// Thân bó 1024 (web), thanh đáy bó 1024. Tab "Ngưỡng tồn": web sửa tại ô (K7EditCell) + thanh đáy "Huỷ thay đổi | Lưu thay đổi (n)";
// iPhone không có thanh đáy — bấm thẻ mở sheet sửa một sản phẩm (lưu ngay). Tab "Cận hạn": thanh đáy "Lưu thay đổi" ở cả hai khổ.
import { adaptiveSheet, banner, bottomBarBox, button, confirmDialog, esc, filterChips, inventoryFooter, invDenied, invEmpty, invLoading, invLocked, invStale,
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

function thresholdTab(state, wide, readOnly) {
  const drafts = DRAFTS[state] || {};
  const allConfigured = state === 'unset-empty';
  const list = PRODUCTS.map((p) => (allConfigured && p.threshold == null ? { ...p, threshold: 3, target: 12 } : p));
  const unsetCount = list.filter((p) => p.threshold == null).length;
  const filter = state === 'unset' || state === 'unset-empty' ? 'unset' : 'all';
  const visible = filter === 'all' ? list : list.filter((p) => p.threshold == null);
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

function expiryTab(state, wide, readOnly) {
  const days = { 'expiry-dirty': '45', 'expiry-error': '0', 'expiry-unset': '' }[state] ?? POLICY.defaultDays;
  const overrides = state === 'expiry-empty' ? [] : POLICY.overrides;
  const daysErr = days.trim() && !(Number.isInteger(Number(days)) && Number(days) > 0) ? DAYS_ERR : '';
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
  const page = (body, bottom = '', toastHtml = '', center = false) => invPage({ title: 'Chính sách tồn & cận hạn', body, wide, maxW: 1024, bottom, toastHtml, center });
  if (state === 'loading') return page(invLoading(['card', 'row', 'row', 'row']));
  if (state === 'denied') return page(invDenied('xem hoặc thay đổi chính sách tồn', 'Liên hệ chủ cửa hàng nếu cần.'), '', '', true);
  if (state === 'error') return page(invEmpty({ title: 'Không thể tải chính sách', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false }), '', '', true);
  const s = base || state;
  const readOnly = s === 'staff';
  const tab = EXPIRY_STATES.includes(s) ? 1 : 0;
  const top = [
    readOnly ? invLocked('Chỉ chủ cửa hàng thay đổi được chính sách.', 'Bạn có thể xem các mức hiện tại.') : '',
    s === 'conflict' ? invStale('Chính sách vừa được cập nhật', 'Tải lại giá trị hiện hành trước khi lưu thay đổi.', 'Tải lại') : '',
    s === 'save-error' ? banner('error', 'Chưa lưu được chính sách', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', { footer: button('Thử lại', { variant: 'secondary' }) }) : '',
  ].filter(Boolean).map((h) => `${h}<i class="t7-gap" style="height:12px"></i>`).join('');
  const body = `${top}${segmented(['Ngưỡng tồn', 'Cận hạn'], tab)}<i class="t7-gap" style="height:12px"></i>${tab === 0 ? thresholdTab(s, wide, readOnly) : expiryTab(s, wide, readOnly)}`;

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
/** ThresholdEditSheet (iPhone: bấm thẻ ở tab Ngưỡng tồn). */
export function thresholdEditSheet(windowWidth, { id = 'amx', t = '20', g = '60' } = {}) {
  const p = byId(id);
  const err = thresholdRowError(t, g, p.threshold != null);
  const blocked = (!t.trim() && !g.trim()) || !!err;
  const inds = stockIndicators({ available: p.available, threshold: Number(t), hasExpired: hasExpired(p), hasNearExpiry: hasNear(p) });
  const order = [['out', 'Hết hàng'], ['expired', 'Có lô hết hạn'], ['low', 'Tồn thấp'], ['nearExpiry', 'Có lô cận hạn']];
  const preview = blocked ? '' : (order.find(([k]) => inds.includes(k)) || [null, 'Không có cảnh báo'])[1];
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
export function addProductSheet(windowWidth) {
  const taken = POLICY.overrides.map((o) => o.id);
  const options = PRODUCTS.filter((p) => p.lotTracked && !taken.includes(p.id));
  const body = `<div class="t7-pad16all"><div class="t7-stack8">${options.map((p) => listRow({ title: p.name, subtitle: p.code })).join('')}</div>
    <i class="t7-gap" style="height:16px"></i><div class="t7-acts">${button('Đóng', { variant: 'secondary' })}</div></div>`;
  return adaptiveSheet(windowWidth, body, { title: 'Thêm sản phẩm' });
}

/** showVConfirmDialog khi rời trang còn thay đổi chưa lưu. */
export const leaveDialog = (wide) => confirmDialog({ title: 'Bỏ thay đổi chưa lưu?', message: 'Các giá trị vừa sửa sẽ không được lưu.', cancel: 'Ở lại', action: 'Bỏ thay đổi', destructive: true, wide });

// ---------------------------------------------------------------- trang ngưỡng một sản phẩm (/warehouse/stock-policy/product/:id)
const SINGLE = { default: ['oxy', '', ''], filled: ['oxy', '5', '20'], error: ['amx', '50', '30'], staff: ['amx', '50', '80'] };

/** state: default | filled | error | staff | loading | denied | not-found (VAppBar showBackButton: nút ← mặc định chevronLeft). */
export function singlePage(state, v) {
  const wide = v.width >= 1024;
  const bare = (title, body, center = true) => invPage({ title, body, wide, maxW: 560, center, backIcon: 'chevronLeft' });
  if (state === 'loading') return invPage({ title: 'Đang tải...', body: invLoading(), wide, maxW: 560, backIcon: 'chevronLeft' });
  if (state === 'denied') return bare('Ngưỡng tồn', invDenied('xem hoặc thay đổi chính sách tồn', 'Liên hệ chủ cửa hàng nếu cần.'));
  if (state === 'not-found') return bare('Không tìm thấy', '<p class="t7-body14 t7-center">Sản phẩm không tồn tại.</p>');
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
  const body = `${readOnly ? `${invLocked('Chỉ chủ cửa hàng thay đổi được chính sách.', 'Bạn có thể xem các mức hiện tại.')}<i class="t7-gap" style="height:12px"></i>` : ''}
    <p class="t7-body14">Khả dụng ${p.available} ${esc(p.uom)}</p><i class="t7-gap" style="height:12px"></i>
    <span class="t7-flabel13">Ngưỡng cảnh báo</span><i class="t7-gap" style="height:4px"></i>${editCell({ value: t, unit: p.uom, disabled: readOnly, wide })}
    <i class="t7-gap" style="height:12px"></i><span class="t7-flabel13">Mức tồn mục tiêu</span><i class="t7-gap" style="height:4px"></i>${editCell({ value: g, unit: p.uom, error: err || '', disabled: readOnly, wide })}
    ${preview ? `<i class="t7-gap" style="height:12px"></i><p class="t7-body14">Sau khi lưu: ${esc(preview)}</p>` : ''}
    <i class="t7-gap" style="height:12px"></i><p class="t7-note12">Thay đổi chính sách không làm đổi số tồn.</p>`;
  const bottom = readOnly ? '' : bottomBarBox(inventoryFooter([{ label: 'Lưu', primary: true, disabled: blocked }], wide), 560);
  return invPage({ title: p.name, subtitle: 'Ngưỡng tồn', body, wide, maxW: 560, bottom, backIcon: 'chevronLeft' });
}
