// PR-08 Chi tiết giá riêng (+ sheet Thao tác, Tắt giá riêng, Bật lại giá riêng; toast).
// Nguồn Flutter (apps/erp/lib/features/pricing/):
//   presentation/pages/pricing_detail_page.dart (VPageScaffold, _PriceRuleDetailBody, _BottomBar "Thao tác")
//   presentation/widgets/{price_rule_detail_content, price_rule_detail_rows, price_rule_status_badge, price_rule_warning_banner,
//     price_rule_history_shared, price_rule_action_sheet, price_rule_disable_sheet, price_rule_reenable_sheet}.dart
//   logic/price_rule_detail_cubit.dart (messageForPrecheckBlocked, recentActivities = trang đầu lịch sử)
import {
  banner, button, card, checkbox, esc, field, icon, iconBox, skeleton, textAreaPlain, toast,
} from './ds.js';
import { legacyEmpty } from './list.js';
import { ACTIVITIES, DETAIL, STATUS, money } from './data.js';

// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/**
 * PriceRuleDetailContent._formatDiff: cùng lỗi với form — số tiền lấy trị tuyệt đối, dấu "+" chỉ khi dương;
 * phần % dùng lại `sign` ('' khi âm) + toStringAsFixed (đã có "-"). Không có giá niêm yết → "—".
 */
export function detailDiff(diff, list) {
  const sign = diff > 0 ? '+' : '';
  const amount = `${sign}${money(Math.abs(diff))}`;
  if (list == null || list === 0) return amount;
  return `${amount} (${sign}${((diff / list) * 100).toFixed(1).replace('.', ',')}%)`;
}

/** PriceRuleHistoryShared.activityLabel (danh sách lịch sử, sheet lọc) và activityLabelDetail (chi tiết, sheet hoạt động). */
export const ACT_LABEL = { created: 'Tạo giá riêng', updated: 'Sửa giá', disabled: 'Tắt', reenabled: 'Bật lại', deleted: 'Xóa' };
export const ACT_LABEL_DETAIL = { created: 'Tạo giá riêng', updated: 'Sửa giá riêng', disabled: 'Tắt giá riêng', reenabled: 'Bật lại giá riêng', deleted: 'Xóa giá riêng' };
/** activityIcon / activityTone (VIconBox tone: primary → nền trắng icon xanh; info → nền xanh dương nhạt; danger; success). */
export const ACT_ICON = { created: 'plusCircle', updated: 'edit', disabled: 'powerOff', reenabled: 'power', deleted: 'trash' };
export const ACT_TONE = { created: 'info', updated: 'primary', disabled: 'danger', reenabled: 'success', deleted: 'danger' };
export const SOURCE_LABEL = { manual: 'Tạo thủ công', excelImport: 'Nhập Excel', salesOrder: 'Từ đơn hàng', migration: 'Hệ thống' };

/** activitySummary: sửa có giá cũ + mới → "Giá đổi từ A → B"; có lý do → "Lý do: …"; có giá mới → "Giá áp dụng: …"; còn lại null. */
export function activitySummary(a) {
  if (a.type === 'updated' && a.oldPrice != null && a.newPrice != null) return `Giá đổi từ ${money(a.oldPrice)} → ${money(a.newPrice)}`;
  if (a.reason) return `Lý do: ${a.reason}`;
  if (a.newPrice != null) return `Giá áp dụng: ${money(a.newPrice)}`;
  return null;
}

/** Hàng "Giá đổi từ A → B" (Wrap: chữ xám, A đậm, mũi tên + B xanh đậm) hoặc câu tóm tắt xám. */
export function summaryLine(a) {
  if (a.type === 'updated' && a.oldPrice != null && a.newPrice != null) {
    return `<p class="t4-hsum">Giá đổi từ <b>${money(a.oldPrice)}</b><em> → ${money(a.newPrice)}</em></p>`;
  }
  const s = activitySummary(a);
  return s ? `<p class="t4-hsum">${esc(s)}</p>` : '';
}

/** VIconBox tròn theo tone hoạt động. */
export const actIcon = (a, size, iconSize) => iconBox({ ic: ACT_ICON[a.type], size, iconSize, circle: true, cls: `t4-ibox--tone-${ACT_TONE[a.type]}` });

// ---------------------------------------------------------------- trạng thái

export function detailState(state) {
  const d = DETAIL;
  switch (state) {
    case 'below-floor': return { ...d, price: 92000, below: true };
    case 'needs-review': return { ...d, customer: 'Công ty CP Dược Thú y Sài Gòn', phone: null, product: 'Vắc-xin 5 bệnh cho chó', unit: 'Lọ', price: 82000, list: null, floor: null, status: 'needsReview', issues: ['product_unit_reference_inactive'], from: '10/10/2026' };
    // available_actions theo RPC get_customer_price_rule_detail (20260805001): edit khi status active / needs_review / disabled;
    // disable khi active / needs_review (kể cả hết hiệu lực — status vẫn active); reenable khi disabled. Rà luồng 2026-12-06.
    case 'disabled': case 'toast-disabled': return { ...d, status: 'disabled', persisted: 'disabled', actions: ['edit', 'reenable', 'history'], disabledBy: 'Trần Minh Đức', disabledAt: '02/09/2026 16:40', disabledReason: 'Khách tạm ngưng nhập hàng' };
    case 'disabled-no-reason': return { ...d, status: 'disabled', persisted: 'disabled', actions: ['edit', 'reenable', 'history'], disabledBy: null, disabledAt: '02/09/2026 16:40', disabledReason: null };
    case 'disabled-expired': return { ...d, status: 'disabled', persisted: 'disabled', from: '01/03/2026', to: '30/09/2026', actions: ['edit', 'reenable', 'history'], disabledBy: 'Trần Minh Đức', disabledAt: '02/09/2026 16:40', disabledReason: 'Khách tạm ngưng nhập hàng' };
    case 'not-yet': return { ...d, status: 'notYetEffective', from: '01/12/2026', to: '31/03/2027' };
    case 'expired': return { ...d, status: 'expired', from: '01/03/2026', to: '30/09/2026', actions: ['edit', 'disable', 'history'] };
    case 'floor-hidden': return { ...d, floorHidden: true };
    case 'no-actions': return { ...d, actions: [] };
    case 'no-history': return { ...d, recent: [] };
    default: return d;
  }
}

// ---------------------------------------------------------------- PR-08

// ---------------------------------------------------------------- PR-08 iPhone (thiết kế lại, chốt qua Impeccable Live 2026-12-04)
// Phương án "ô giá + dòng thời gian" (CSS .t4md-*): ← "Giá riêng" + "Sửa" (chữ, khi được sửa) trên thanh; khối đầu: trạng thái + nguồn,
// tên khách, SP · ĐV, SĐT; ba ô Giá riêng | Niêm yết (+ %) | Giá sàn; nhóm "Hiệu lực" là thanh Từ → Đến có mốc "Hôm nay";
// "Lịch sử gần đây" (3 dòng + "Xem tất cả lịch sử"); "Tắt giá riêng" để trong "Nâng cao" gập ở cuối (không bày sẵn).
// Không còn nút "Thao tác" + sheet Thao tác. Đã tắt: chân "Bật lại giá riêng" (nút chính) + nhóm "Thông tin tắt". Web (detail-web.js) không đổi.
// Lệch Flutter cũ: mã lỗi thô (product_unit_reference_inactive) đổi ra câu; thiếu giá sàn → "—" (không ghi "Ẩn theo quyền"); chênh lệch có dấu đủ.

export const ISSUE_TEXT = { product_unit_reference_inactive: 'Đơn vị bán của sản phẩm đã ngừng sử dụng' };
const TODAY = '04/12/2026';
const toDay = (dmy) => { const [d, m, y] = dmy.split('/').map(Number); return Date.UTC(y, m - 1, d) / 86400000; };

/** Vị trí 0–100 của "Hôm nay" trên thanh hiệu lực; không có ngày đến → coi đầu mút là hôm nay + 1/3 quãng đã qua (thanh mở). */
export function todayPosition(from, to, today = TODAY) {
  const f = toDay(from); const t0 = toDay(today);
  const end = to ? toDay(to) : Math.max(t0, f) + Math.max(30, (t0 - f) / 2);
  if (t0 <= f) return 0;
  if (t0 >= end) return 100;
  return Math.round(((t0 - f) / (end - f)) * 100);
}

function recentRow(a) {
  const sum = a.type === 'updated' && a.oldPrice != null ? `${money(a.oldPrice)} → ${money(a.newPrice)}` : a.reason ? a.reason : a.newPrice != null ? `Giá ${money(a.newPrice)}` : '';
  return `<li class="t4md-hrow"><span class="t4md-hdot is-${ACT_TONE[a.type]}">${icon(ACT_ICON[a.type])}</span><span class="t4md-hmain"><b>${esc(ACT_LABEL_DETAIL[a.type])}</b>${sum ? `<span>${esc(sum)}</span>` : ''}</span><span class="t4md-hwhen">${esc(a.at.slice(0, 10))}<small>${esc(a.actor)}</small></span></li>`;
}

export function detailContent(r, { advOpen = false } = {}) {
  const [stLabel, stTone] = STATUS[r.status];
  const below = r.below;
  const off = r.persisted === 'disabled';
  const pct = r.list ? (((r.price - r.list) / r.list) * 100) : null;
  const pctText = pct == null ? '' : `${pct > 0 ? '+' : pct < 0 ? '−' : ''}${Math.abs(pct).toFixed(1).replace('.', ',')}%`;
  const floorVal = r.floorHidden ? 'Ẩn' : r.floor != null ? money(r.floor) : '—';
  const issues = [...(below ? ['Giá riêng đang thấp hơn giá sàn hiện tại'] : []), ...r.issues.map((c) => ISSUE_TEXT[c] ?? c)];
  const warn = (r.status === 'needsReview' || below) && issues.length
    ? `<div class="t4md-warn">${icon('alert')}<div><b>Cần kiểm tra</b>${issues.map((i) => `<span>${esc(i)}</span>`).join('')}</div></div>` : '';
  const hero = `<section class="t4md-hero">
    ${warn}
    <div class="t4md-row"><span class="t4md-stat is-${stTone}"><i></i>${esc(stLabel)}</span><span class="t4md-src">${esc(SOURCE_LABEL[r.source])}</span></div>
    <b class="t4md-name">${esc(r.customer)}</b><span class="t4md-sub">${esc(r.product)} · ${esc(r.unit)}</span>
    ${r.phone ? `<span class="t4md-phone">${icon('phone')}${esc(r.phone)}</span>` : ''}
    <div class="t4md-tiles">
      <div class="t4md-tile is-main${below ? ' is-danger' : ''}${off ? ' is-off' : ''}"><small>Giá riêng</small><b>${money(r.price)}</b></div>
      <div class="t4md-tile"><small>Niêm yết</small><b>${r.list != null ? money(r.list) : '—'}</b>${pctText ? `<em>${pctText}</em>` : ''}</div>
      <div class="t4md-tile${below ? ' is-floor-danger' : ''}"><small>Giá sàn</small><b>${floorVal}</b></div>
    </div>
  </section>`;
  const offInfo = off ? `<p class="t4md-cap">Thông tin tắt</p><div class="t4md-group">
    <div class="t4md-kv"><span>Người tắt</span><b>${esc(r.disabledBy ?? '—')}</b></div>
    <div class="t4md-kv"><span>Thời gian</span><b class="is-num">${esc(r.disabledAt ?? '—')}</b></div>
    <div class="t4md-kv"><span>Lý do</span><b>${esc(r.disabledReason || 'Không có')}</b></div></div>` : '';
  const pos = todayPosition(r.from, r.to);
  const timeline = `<p class="t4md-cap">Hiệu lực</p><div class="t4md-group t4md-pad"><div class="t4md-tl${off ? ' is-off' : ''}">
    <div class="t4md-tlbar${r.to ? '' : ' is-open'}"><i class="t4md-tlfill" style="width:${pos}%"></i><span class="t4md-tlnow" style="left:${pos}%"><em>Hôm nay</em></span></div>
    <div class="t4md-tllab"><span><small>Từ</small>${esc(r.from)}</span><span class="is-r"><small>Đến</small>${esc(r.to ?? 'Không giới hạn')}</span></div></div></div>`;
  // Không có quyền xem lịch sử (không có 'history' trong available_actions) → bỏ cả nhóm, không gọi lịch sử (T4-F5 Q9).
  const recent = r.recent ?? ACTIVITIES.slice(0, 3);
  const hist = r.actions.includes('history') ? `<p class="t4md-cap">Lịch sử gần đây</p><div class="t4md-group">${recent.length ? `<ul class="t4md-hist">${recent.map(recentRow).join('')}</ul>` : '<p class="t4md-none">Chưa có hoạt động nào.</p>'}
    <button type="button" class="t4md-link">Xem tất cả lịch sử${icon('chevronRight')}</button></div>` : '';
  const adv = r.actions.includes('disable')
    ? `<details class="t4md-adv"${advOpen ? ' open' : ''}><summary>Nâng cao${icon('chevronDown')}</summary><button type="button" class="t4md-danger">${icon('powerOff')}<span><b>Tắt giá riêng</b><small>Không áp dụng cho đơn hàng mới. Lịch sử vẫn được giữ.</small></span></button></details>` : '';
  return `<div class="t4md-scroll">${hero}${offInfo}${timeline}${hist}${adv}</div>`;
}

const detailSkeleton = () => `<div class="t4md-scroll t4md-skel">${skeleton(220, { radius: 12 })}${skeleton(96, { radius: 12 })}${skeleton(180, { radius: 12 })}</div>`;

export function detailPage(state, v, { toastHtml = '', advOpen = false } = {}) { // eslint-disable-line no-unused-vars
  const loaded = !['loading', 'not-found', 'no-permission', 'error'].includes(state);
  const r = loaded ? detailState(state) : null;
  let body;
  if (state === 'loading') body = detailSkeleton();
  else if (state === 'not-found') body = legacyEmpty({ ic: 'search', title: 'Không tìm thấy', desc: 'Mức giá riêng này không tồn tại hoặc đã bị xóa.', action: 'Về danh sách' });
  else if (state === 'no-permission') body = legacyEmpty({ ic: 'lock', title: 'Không có quyền truy cập', desc: 'Bạn không có quyền xem mức giá riêng này.' });
  else if (state === 'error') body = legacyEmpty({ ic: 'error', title: 'Đã xảy ra lỗi', desc: 'Không thể tải dữ liệu. Vui lòng thử lại.', action: 'Thử lại' });
  else body = detailContent(r, { advOpen });
  const edit = r && r.actions.includes('edit') ? '<button type="button" class="t4md-text">Sửa</button>' : '';
  const foot = r && r.actions.includes('reenable') ? `<footer class="t4md-foot">${button('Bật lại giá riêng', { full: true })}</footer>` : '';
  return `<div class="t4-page t4md">
    <header class="t4md-bar"><button type="button" class="t4md-back" aria-label="Quay lại">${icon('arrowLeft')}</button><h1>Giá riêng</h1>${edit}</header>
    ${body}${foot}${toastHtml}
  </div>`;
}

/** Toast iPhone: nổi trên chân "Bật lại" (69) nếu có, không thì sát vùng Home (34). */
export const detailToast = (v, type, message, { bar = false } = {}) => toast(type, '', message, { bottom: 14 + (bar ? 69 : 0) + (v.device === 'iphone' ? 34 : 0) });

// ---------------------------------------------------------------- sheet

/** PriceRuleActionSheet: tiêu đề "Thao tác" + gạch; mỗi hàng đệm 16 / 12: VIconBox 40 bo 12 (nền màu 10%, icon 18) | khe 16 | nhãn w600 | › 20 muted. Hàng tắt chữ đỏ, bật lại chữ xanh. Khe 16 cuối. */
export function actionSheet(actions) {
  const item = (ic, label, tone = '') => `<button type="button" class="t4-action${tone ? ` t4-action--${tone}` : ''}"><span class="t4-action__box">${icon(ic)}</span><span class="t4-action__label">${esc(label)}</span>${icon('chevronRight')}</button>`;
  const rows = [];
  if (actions.includes('edit')) rows.push(item('edit', 'Sửa giá riêng'));
  if (actions.includes('disable')) rows.push(item('powerOff', 'Tắt giá riêng', 'danger'));
  if (actions.includes('reenable')) rows.push(item('power', 'Bật lại giá riêng', 'success'));
  if (actions.includes('history')) rows.push(item('history', 'Lịch sử áp dụng & thay đổi'));
  return `<div class="t4-actions">${rows.join('')}</div><i class="t4-gap" style="height:16px"></i>`;
}

/** Thẻ tóm tắt trong sheet tắt / bật lại: VCard (đệm 16): tên KH w600 / "SP · ĐV" bodySmall xám / … */
const ruleSummary = (r, extra) => card(`<b class="t4-rsum__name">${esc(r.customer)}</b><span class="t4-rsum__sub">${esc(r.product)} · ${esc(r.unit)}</span>${extra}`, { cls: 't4-rsum' });

/**
 * PriceRuleDisableSheet: sheet có tiêu đề "Tắt giá riêng" + gạch, rồi bên trong lại có icon cảnh báo tròn 56 đỏ + "Tắt giá riêng?" H3 (hai tiêu đề gần trùng).
 * Thẻ tóm tắt có "105.000đ / Hộp"; ô lý do (VTextArea 2 dòng, không bộ đếm); "Giữ giá riêng" | "Tắt giá riêng" (đỏ) / "Đang tắt...".
 */
export function disableSheet(r, { submitting = false, reason = '' } = {}) {
  return `<div class="t4-sheetpad t4-sheetpad--top8">
    <div class="t4-center-box">${iconBox({ ic: 'alert', size: 56, iconSize: 28, circle: true, cls: 't4-ibox--danger' })}</div>
    <i class="t4-gap" style="height:16px"></i><p class="t4-h3 t4-center">Tắt giá riêng?</p><i class="t4-gap" style="height:4px"></i>
    <p class="t4-small2 t4-center">Giá riêng sẽ không còn áp dụng cho đơn hàng mới. Lịch sử vẫn được giữ lại.</p>
    <i class="t4-gap" style="height:16px"></i>
    ${ruleSummary(r, `<b class="t4-rsum__price t4-mono">${money(r.price)} / ${esc(r.unit)}</b>`)}
    <i class="t4-gap" style="height:16px"></i>
    ${field({ label: 'Lý do tắt (không bắt buộc)', control: textAreaPlain({ value: reason, lines: 2 }) })}
    <i class="t4-gap" style="height:16px"></i>
    <div class="t4-row2">${button('Giữ giá riêng', { variant: 'secondary', full: true, disabled: submitting })}${button(submitting ? 'Đang tắt...' : 'Tắt giá riêng', { tone: 'danger', full: true, disabled: submitting })}</div>
  </div>`;
}

/**
 * Lý do chặn bật lại (messageForPrecheckBlocked, TH-04 US-03.3 FR-04). Ca mẫu dùng "hết hiệu lực" — lý do hay gặp nhất và có lối ra:
 * sửa "Đến ngày" rồi bật lại (AC-01). Precheck không bao giờ chặn vì trùng giá riêng khác (trùng thì ghi đè, BR-18). Rà luồng 2026-12-06.
 */
export const BLOCKED_EXPIRED = 'Giá riêng đã hết hiệu lực, không thể bật lại.';

/** Khung tải kiểm tra trước khi bật lại: đệm 16, VSkeleton ∞ × 56 + khe 16 + ∞ × 120. */
export const reenableLoading = () => `<div class="t4-pickskel t4-pickskel--16">${skeleton(56, { radius: 4 })}${skeleton(120, { radius: 4 })}</div>`;
/** Lỗi kiểm tra: VEmptyState (đệm 16) "Không thể kiểm tra" + câu + "Thử lại". */
export const reenableError = () => `<div class="t4-sheetpad">${legacyEmpty({ ic: 'error', title: 'Không thể kiểm tra', desc: 'Không thể kiểm tra điều kiện bật lại.', action: 'Thử lại' }).replace('t4-empty--fill', '')}</div>`;

/**
 * PriceRuleReenableSheet (kiểm tra xong): icon tròn 56 (checkCircle xanh / alert đỏ khi bị chặn) + "Bật lại giá riêng?" / "Không thể bật lại";
 * thẻ tóm tắt + "Hiệu lực từ" / "Đến ngày" (caption muted | monoNumeric). Dưới sàn → banner vàng + ô xác nhận (nút Bật lại mờ tới khi tích);
 * bình thường → banner "Lưu ý" ghi đè (xoá). Bị chặn (hết hiệu lực) → "Giữ đã tắt" | "Sửa giá riêng" (lối sửa Đến ngày, rà luồng 2026-12-06). Đệm đáy 20.
 */
export function reenableSheet(r, { mode = 'ok', ack = false } = {}) {
  const blocked = mode === 'blocked';
  const meta = `<i class="t4-gap" style="height:8px"></i><div class="t4-meta"><span>Hiệu lực từ</span><b class="t4-mono">${esc(r.from)}</b></div><div class="t4-meta"><span>Đến ngày</span><b class="t4-mono">${esc(r.to ?? 'Không giới hạn')}</b></div>`;
  let extra = '';
  if (mode === 'below') {
    extra = `<i class="t4-gap" style="height:16px"></i>${banner('warning', 'Giá dưới giá sàn', 'Giá riêng thấp hơn giá sàn hiện tại. Bạn cần xác nhận trước khi bật lại.')}<i class="t4-gap" style="height:8px"></i>${checkbox('Tôi xác nhận bật lại giá dưới giá sàn', ack)}`;
  } else if (!blocked) {
    extra = `<i class="t4-gap" style="height:16px"></i>${banner('info', 'Lưu ý', 'Bật lại giá riêng này sẽ tự động ghi đè (xoá) giá riêng trùng (nếu có).')}`;
  }
  const canConfirm = mode === 'ok' || (mode === 'below' && ack);
  const buttons = blocked
    ? `<div class="t4-row2">${button('Giữ đã tắt', { variant: 'secondary', full: true })}${button('Sửa giá riêng', { full: true })}</div>`
    : `<div class="t4-row2">${button('Giữ đã tắt', { variant: 'secondary', full: true })}${button('Bật lại giá riêng', { full: true, disabled: !canConfirm })}</div>`;
  return `<div class="t4-sheetpad t4-sheetpad--top8 t4-sheetpad--bottom20">
    <div class="t4-center-box">${iconBox({ ic: blocked ? 'alert' : 'checkCircle', size: 56, iconSize: 28, circle: true, cls: blocked ? 't4-ibox--danger' : 't4-ibox--success' })}</div>
    <i class="t4-gap" style="height:16px"></i><p class="t4-h3 t4-center">${blocked ? 'Không thể bật lại' : 'Bật lại giá riêng?'}</p><i class="t4-gap" style="height:4px"></i>
    <p class="t4-small2 t4-center">${blocked ? BLOCKED_EXPIRED : 'Giá riêng sẽ được áp dụng lại nếu còn trong thời gian hiệu lực.'}</p>
    <i class="t4-gap" style="height:16px"></i>
    ${ruleSummary(r, meta)}${extra}
    <i class="t4-gap" style="height:16px"></i>${buttons}
  </div>`;
}
