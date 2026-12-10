// PR-08 Chi tiết giá riêng trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01 (phương án 3 "Hộp thoại 760 trên bảng"),
// thay màn toàn trang + nút "Thao tác" mở sheet của Flutter. Trang nền: bảng Giá riêng (list-web.js), dòng đang xem tô xanh nhạt.
// Hộp: tiêu đề "Chi tiết giá riêng" + tên KH + × | thân: banner (nếu có), giá riêng số lớn + "SP · ĐV" + trạng thái,
// lưới 2 cột (Thông tin giá | Hiệu lực & nguồn; Thông tin áp dụng | Lịch sử gần đây), "Thông tin tắt" khi đã tắt |
// chân: thao tác hiện sẵn theo availableActions — "Lịch sử áp dụng & thay đổi" trái; "Tắt giá riêng" (chữ đỏ) / "Bật lại giá riêng", "Sửa giá riêng" phải.
// Không thao tác → không chân. Đang tải / không tìm thấy / không quyền / lỗi vẽ trong hộp. Chữ giữ detail.js; tên phần thành nhãn nhỏ.
// Sheet của chi tiết (Thao tác, Tắt, Bật lại) chưa đổi.
import { badge, banner, button, checkbox, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, field, gap, icon, skeleton, textAreaPlain, toast } from './ds.js';
import { ACTIVITIES, STATUS, money } from './data.js';
import { ACT_LABEL_DETAIL, BLOCKED_EXPIRED, ISSUE_TEXT, SOURCE_LABEL, actIcon, activitySummary, detailState } from './detail.js';
import { signedDiff } from './form.js';
import { webListPage } from './list-web.js';
import { listState } from './list.js';

const kv = (l, v, cls = '') => `<div class="t4dd-kv"><dt>${esc(l)}</dt><dd class="${cls}">${v}</dd></div>`;
const dl = (rows) => `<dl class="t4dd-dl">${rows.join('')}</dl>`;
const sec = (title, inner) => `<div><h3 class="t4dd-h">${esc(title)}</h3>${inner}</div>`;

function recentList(recent) {
  const items = recent.map((a) => {
    const s = activitySummary(a);
    return `<li class="t4dd-act">${actIcon(a, 28, 14)}<div><div class="t4dd-act__h"><b>${esc(ACT_LABEL_DETAIL[a.type])}</b><span>${esc(a.at)}</span></div><small>${esc(a.actor)} · ${esc(SOURCE_LABEL[a.source])}</small><p>${esc(s ?? `Giá áp dụng: ${a.newPrice != null ? money(a.newPrice) : '—'}`)}</p></div></li>`;
  }).join('');
  return `${items ? `<ul class="t4dd-acts">${items}</ul>` : ''}<button type="button" class="t4dd-link">Xem tất cả lịch sử ${icon('chevronRight')}</button>`;
}

function content(r) {
  const diff = r.list == null ? null : r.price - r.list;
  const floorShown = !r.floorHidden && r.floor != null;
  const banners = [];
  if (r.status === 'needsReview' || r.below) {
    const issues = [...(r.below ? ['Giá riêng đang thấp hơn giá sàn hiện tại'] : []), ...r.issues.map((c) => ISSUE_TEXT[c] ?? c)]; // không hiện mã thô (rà luồng 2026-12-06)
    banners.push(banner('warning', 'Cần kiểm tra', issues.map((i) => `• ${i}`).join('\n')));
  }
  if (r.persisted === 'disabled') banners.push(banner('info', 'Giá riêng đã tắt', 'Không áp dụng cho đơn hàng mới.'));
  const [stL, stT] = STATUS[r.status];
  const priceDl = dl([
    kv('Giá niêm yết', r.list != null ? money(r.list) : '—', r.list != null ? 'is-mono' : ''),
    // Ẩn theo quyền chỉ khi floorHidden; thiếu giá sàn → "—". Chênh lệch có dấu đủ, chữ thường (thấp hơn niêm yết là bình thường). Rà luồng 2026-12-06.
    kv('Giá sàn', r.floorHidden ? 'Ẩn theo quyền' : floorShown ? money(r.floor) : '—', floorShown ? 'is-mono' : 'is-plain'),
    kv('Chênh lệch', diff == null ? '—' : esc(signedDiff(diff, r.list)), diff == null ? '' : 'is-mono'),
  ]);
  const effDl = dl([kv('Từ ngày', esc(r.from), 'is-mono'), kv('Đến ngày', esc(r.to ?? 'Không giới hạn'), r.to ? 'is-mono' : 'is-plain'), kv('Nguồn tạo', esc(SOURCE_LABEL[r.source]))]);
  const infoDl = dl([kv('Khách hàng', esc(r.customer)), kv('Số điện thoại', esc(r.phone ?? '—'), r.phone ? 'is-mono' : ''), kv('Sản phẩm', esc(r.product)), kv('Đơn vị bán', esc(r.unit))]);
  const off = r.persisted === 'disabled'
    ? `<div class="t4dd-g2">${sec('Thông tin tắt', dl([kv('Người tắt', esc(r.disabledBy ?? '—')), kv('Thời gian', esc(r.disabledAt ?? '—'), r.disabledAt ? 'is-mono' : ''), kv('Lý do', esc(r.disabledReason || 'Không có'))]))}<div></div></div>`
    : '';
  return `${banners.length ? `<div class="t4dd-banners">${banners.join('')}</div>` : ''}
    <div class="t4dd-top"><div class="t4dd-hero"><small>Giá riêng</small><b class="${r.below ? 'is-danger' : ''}">${money(r.price)}</b><span>/ ${esc(r.unit)}</span></div><div class="t4dd-who"><b>${esc(r.product)} · ${esc(r.unit)}</b>${badge(stL, { tone: stT, small: true })}</div></div>
    <div class="t4dd-g2">${sec('Thông tin giá', priceDl)}${sec('Hiệu lực & nguồn', effDl)}</div>
    <div class="t4dd-g2">${sec('Thông tin áp dụng', infoDl)}${r.actions.includes('history') ? sec('Lịch sử gần đây', recentList(r.recent ?? ACTIVITIES.slice(0, 3))) : '<div></div>'}</div>
    ${off}`;
}

function footer(actions) {
  if (!actions.length) return '';
  const b = (ic, label, cls = '', variant = 'secondary') => `<button type="button" class="t4-btn t4-btn--${variant} t4dd-btn ${cls}">${icon(ic)}<span>${esc(label)}</span></button>`;
  const left = actions.includes('history') ? b('history', 'Lịch sử áp dụng & thay đổi') : '';
  const right = [
    actions.includes('disable') ? b('powerOff', 'Tắt giá riêng', 't4dd-btn--danger') : '',
    actions.includes('reenable') ? b('power', 'Bật lại giá riêng') : '',
    actions.includes('edit') ? b('edit', 'Sửa giá riêng', '', 'primary') : '',
  ].join('');
  return `<footer class="t4dd-foot">${left}<span class="t4dd-grow"></span>${right}</footer>`;
}

const center = (ic, title, desc, action = '') => `<div class="t4dd-center">${emptyState({ header: [emptyMedia(ic), emptyTitle(title), emptyDesc(desc)], fill: false, content: action ? `${gap(24)}${button(action)}` : '' })}</div>`;
const skel = () => `<div class="t4dd-skel">${skeleton(72, { radius: 8 })}<div class="t4dd-g2">${skeleton(140, { radius: 8 })}${skeleton(140, { radius: 8 })}</div>${skeleton(120, { radius: 8 })}</div>`;

/** state: các ca của PR-08 (detail.js detailPage). */
export function webDetailPage(state, { toastHtml = '' } = {}) {
  const loaded = !['loading', 'not-found', 'no-permission', 'error'].includes(state);
  const r = loaded ? detailState(state) : null;
  let body;
  if (state === 'loading') body = skel();
  else if (state === 'not-found') body = center('search', 'Không tìm thấy', 'Mức giá riêng này không tồn tại hoặc đã bị xóa.');
  else if (state === 'no-permission') body = center('lock', 'Không có quyền truy cập', 'Bạn không có quyền xem mức giá riêng này.');
  else if (state === 'error') body = center('error', 'Đã xảy ra lỗi', 'Không thể tải dữ liệu. Vui lòng thử lại.', 'Thử lại');
  else body = content(r);
  const list = webListPage(listState('loaded')).replace('<div class="t4w-tr" tabindex="0">', '<div class="t4w-tr is-selected" tabindex="0">');
  return `${list}<div class="sh-scrim sh-scrim--dialog t4fd-scrim"><section class="t4dd" role="dialog" aria-modal="true" aria-label="Chi tiết giá riêng">
    <header class="t4fd-head"><div><h2>Chi tiết giá riêng</h2>${r ? `<p>${esc(r.customer)}</p>` : ''}</div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4dd-body">${body}</div>
    ${r ? footer(r.actions) : ''}
  </section></div>${toastHtml}`;
}

/** Toast trên web: rộng 480 giữa cửa sổ, nổi trên chân hộp (không đè nút). */
export const webDetailToast = (type, message) => toast(type, '', message, { bottom: 124, left: 369, width: 542 });

// ---------------------------------------------------------------- "Tắt giá riêng?" trên web (chốt Impeccable Live 2026-12-01, phương án 1)
// Hộp 480 giữa màn thay sheet (bỏ tiêu đề lặp "Tắt giá riêng" của sheet): icon cảnh báo đỏ trái | tiêu đề, câu giải thích,
// thẻ tóm tắt (KH / SP · ĐV | giá / ĐV), ô lý do, "Giữ giá riêng | Tắt giá riêng" (nền đỏ) / "Đang tắt...". Chữ giữ disableSheet (detail.js).
export function webDisableDialog(r, { submitting = false, reason = '' } = {}) {
  return `<div class="sh-scrim sh-scrim--dialog t4ed-scrim"><section class="t4dsd" role="alertdialog" aria-modal="true" aria-label="Tắt giá riêng">
    <span class="t4dsd-ic" aria-hidden="true">${icon('alert')}</span>
    <div class="t4dsd-main">
      <h2>Tắt giá riêng?</h2>
      <p>Giá riêng sẽ không còn áp dụng cho đơn hàng mới. Lịch sử vẫn được giữ lại.</p>
      <div class="t4dsd-sum"><div><b>${esc(r.customer)}</b><span>${esc(r.product)} · ${esc(r.unit)}</span></div><b class="t4dsd-price">${money(r.price)} / ${esc(r.unit)}</b></div>
      ${field({ label: 'Lý do tắt (không bắt buộc)', control: textAreaPlain({ value: reason, lines: 2 }) })}
      <footer class="t4dsd-foot">${button('Giữ giá riêng', { variant: 'secondary', disabled: submitting })}${button(submitting ? 'Đang tắt...' : 'Tắt giá riêng', { tone: 'danger', disabled: submitting })}</footer>
    </div>
  </section></div>`;
}

// ---------------------------------------------------------------- "Bật lại giá riêng?" trên web (chốt Impeccable Live 2026-12-01, phương án 1)
// Hộp 480 giữa màn thay sheet (bỏ tiêu đề lặp): icon tròn trái (✓ xanh; bị chặn → cảnh báo đỏ) | tiêu đề, câu, thẻ tóm tắt
// (KH / SP · ĐV; Hiệu lực từ | Đến ngày), ghi chú, nút canh phải. Bình thường: ghi chú xám "Lưu ý." thay banner xanh.
// Dưới sàn: ghi chú vàng + ô xác nhận, "Bật lại giá riêng" mờ tới khi tích. Bị chặn (hết hiệu lực): "Giữ đã tắt | Sửa giá riêng".
// Đang kiểm tra / lỗi kiểm tra vẽ trong cùng hộp. Chữ giữ reenableSheet / reenableLoading / reenableError (detail.js).
const reShell = (inner, label = 'Bật lại giá riêng') => `<div class="sh-scrim sh-scrim--dialog t4ed-scrim"><section class="t4rsd" role="dialog" aria-modal="true" aria-label="${esc(label)}">${inner}</section></div>`;

export function webReenableDialog(r, { mode = 'ok', ack = false } = {}) {
  const blocked = mode === 'blocked';
  const sum = `<div class="t4rsd-sum"><div class="t4rsd-who"><b>${esc(r.customer)}</b><span>${esc(r.product)} · ${esc(r.unit)}</span></div><dl><div><dt>Hiệu lực từ</dt><dd>${esc(r.from)}</dd></div><div><dt>Đến ngày</dt><dd${r.to ? '' : ' class="is-plain"'}>${esc(r.to ?? 'Không giới hạn')}</dd></div></dl></div>`;
  let extra = '';
  if (mode === 'below') extra = `<p class="t4rsd-note is-warn"><b>Giá dưới giá sàn.</b> Giá riêng thấp hơn giá sàn hiện tại. Bạn cần xác nhận trước khi bật lại.</p>${checkbox('Tôi xác nhận bật lại giá dưới giá sàn', ack)}`;
  else if (!blocked) extra = '<p class="t4rsd-note"><b>Lưu ý.</b> Bật lại giá riêng này sẽ tự động ghi đè (xoá) giá riêng trùng (nếu có).</p>';
  const canConfirm = mode === 'ok' || (mode === 'below' && ack);
  // Bị chặn (hết hiệu lực): lối "Sửa giá riêng" để kéo Đến ngày rồi bật lại (rà luồng 2026-12-06).
  const foot = `${button('Giữ đã tắt', { variant: 'secondary' })}${blocked ? button('Sửa giá riêng') : button('Bật lại giá riêng', { disabled: !canConfirm })}`;
  return reShell(`<span class="t4rsd-ic${blocked ? ' is-danger' : ''}" aria-hidden="true">${icon(blocked ? 'alert' : 'checkCircle')}</span>
    <div class="t4rsd-main">
      <h2>${blocked ? 'Không thể bật lại' : 'Bật lại giá riêng?'}</h2>
      <p class="t4rsd-p">${blocked ? BLOCKED_EXPIRED : 'Giá riêng sẽ được áp dụng lại nếu còn trong thời gian hiệu lực.'}</p>
      ${sum}${extra}
      <footer class="t4rsd-foot">${foot}</footer>
    </div>`);
}

/** Đang kiểm tra điều kiện bật lại: khung xám trong cùng hộp. */
export const webReenableLoading = () => reShell(`<span class="t4rsd-ic" aria-hidden="true">${icon('checkCircle')}</span><div class="t4rsd-main">${skeleton(26, { w: '60%', radius: 6 })}${skeleton(18, { w: '90%', radius: 4 })}${skeleton(104, { radius: 12 })}${skeleton(40, { radius: 8 })}</div>`);

/** Lỗi kiểm tra: icon lỗi + "Không thể kiểm tra" + câu + "Giữ đã tắt | Thử lại". */
export const webReenableError = () => reShell(`<span class="t4rsd-ic is-danger" aria-hidden="true">${icon('error')}</span><div class="t4rsd-main"><h2>Không thể kiểm tra</h2><p class="t4rsd-p">Không thể kiểm tra điều kiện bật lại.</p><footer class="t4rsd-foot">${button('Giữ đã tắt', { variant: 'secondary' })}${button('Thử lại')}</footer></div>`);
