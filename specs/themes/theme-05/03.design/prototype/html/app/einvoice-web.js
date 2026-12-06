// HĐĐT trên đơn — bản WEB (≥ 1024). iPhone giữ einvoice.js (sheet đáy y Flutter).
// HD-07 "Hóa đơn điện tử" trước phát hành: chốt Impeccable Live 2026-12-03, phương án 1 "Ba bước", mật độ Gọn.
// Hộp 540 chồng lên hộp Chi tiết đơn: đầu = tiêu đề + "#số đơn · tổng tiền · khách" (mono cho số) + badge trạng thái phát hành + ×.
// Thân = danh sách 3 bước có thứ tự, nút nằm ngay trên dòng: 1 Kiểm tra & xem trước (nút viền "Xem trước"), 2 Phát hành (nút chính,
// chấm số nền xanh = bước hiện tại), 3 Gửi hóa đơn (chấm khoá viền đứt, "mở sau khi phát hành" + badge "Chưa gửi").
// 🔧 so với Flutter: bước bị tắt luôn có một dòng nói lý do (MISA chưa kết nối / không hỗ trợ xem trước / chưa phát hành), không còn thẻ mờ câm.
import { badge, banner, button, esc, field, icon, input } from './ds.js';
import { money } from './data.js';
import { DETAIL_ORDERS } from './detail.js';
import { DELIVERIES, PRE, SEND, previewState, deliveryBadge, deliveryStatusLabel, deliveryStatusTone, isValidEmail, issuanceBadge, safeFailureMessage, suggestionSource, templateDisplay } from './einvoice.js';

const ORDER = DETAIL_ORDERS.o1;

const close = `<button type="button" class="t5-icon-btn" aria-label="Đóng">${icon('close')}</button>`;

/** Đầu hộp HĐĐT web: tiêu đề + ngữ cảnh đơn + badge trạng thái phát hành. */
function head(title, issuance) {
  const [label, tone] = issuanceBadge(issuance);
  return `<div class="t5hdw-head"><div class="t5hdw-head__t"><h2>${esc(title)}</h2><p class="t5hdw-ctx"><span>#${esc(ORDER.number)}</span> · <span>${esc(money(ORDER.total))}</span> · ${esc(ORDER.customer)}</p></div>${badge(label, { tone })}${close}</div>`;
}

/** Nút trên dòng bước: icon 18 + chữ; loading → vòng xoay + tắt. */
function stepBtn(label, ic, { variant = 'secondary', disabled = false, loading = false } = {}) {
  if (loading) return button(label, { variant, loading: true, cls: 't5hdw-btn' });
  return `<button type="button" class="t5-btn t5-btn--${variant} t5hdw-btn"${disabled ? ' disabled' : ''}>${icon(ic)}<span>${esc(label)}</span></button>`;
}

/** Một bước: chấm (số | khoá), tiêu đề + phụ đề, phần bên phải (nút | badge). state: todo | current | locked. */
const step = (n, state, title, sub, trail, { subTone = '' } = {}) => `<li class="t5hdw-step is-${state}"><span class="t5hdw-step__dot" aria-hidden="true">${state === 'locked' ? icon('lock') : n}</span>
  <span class="t5hdw-step__text"><b>${esc(title)}</b><span${subTone ? ` class="is-${subTone}"` : ''}>${esc(sub)}</span></span>${trail}</li>`;

/** HD-07 web: mọi ca của PRE (einvoice.js). Trả về cả lớp phủ (chồng lên hộp chi tiết). */
export function webPreIssueDialog(kind) {
  const s = { previewLoading: false, buyerNotReady: false, showCorrection: true, previewEnabled: true, providerConnected: true, failed: false, ...PRE[kind] };
  const issueEnabled = s.providerConnected && !s.buyerNotReady && !s.previewLoading;

  const notes = [];
  if (s.failed) notes.push(banner('error', 'Phát hành hóa đơn điện tử không thành công', safeFailureMessage(s.failureCode, s.lastFailureMessage)));
  if (s.buyerNotReady) {
    // Banner một dòng (chốt Live 2026-12-03): icon + tiêu đề + link "Cập nhật khách hàng" sát phải; bỏ câu mô tả. Khách lẻ → không link.
    const fix = s.showCorrection ? `<button type="button" class="t5hdw-warn__link"${s.previewLoading ? ' disabled' : ''}>Cập nhật khách hàng</button>` : '';
    notes.push(`<div class="t5-banner t5-banner--warning t5hdw-warn" role="status">${icon('alert')}<b>Chưa đủ thông tin để phát hành</b>${fix}</div>`);
  }

  let issueSub = 'Gửi phát hành qua MISA';
  let issueTone = '';
  if (s.buyerNotReady) { issueSub = 'Cần bổ sung đủ thông tin'; issueTone = 'warning'; }
  else if (!s.providerConnected) { issueSub = 'Chưa kết nối MISA meInvoice'; issueTone = 'warning'; }
  const pv = previewState(s, 'Mở bản xem trước từ MISA để rà lại trước khi phát hành'); // rà luồng 2026-12-06: tắt khi người mua chưa đủ / chưa kết nối

  const steps = [
    step(1, 'todo', 'Kiểm tra & xem trước', pv.sub,
      stepBtn(s.previewLoading ? 'Đang tạo' : 'Xem trước', 'eye', { disabled: !pv.enabled, loading: s.previewLoading }), { subTone: pv.warn ? 'warning' : '' }),
    step(2, 'current', 'Phát hành hóa đơn điện tử', issueSub,
      stepBtn('Phát hành', 'receipt', { variant: 'primary', disabled: !issueEnabled }), { subTone: issueTone }),
    step(3, 'locked', 'Gửi hóa đơn', 'Gửi qua email · mở sau khi phát hành', badge('Chưa gửi', { tone: 'neutral', small: true })),
  ];

  return `<div class="sh-scrim sh-scrim--dialog t5qc-scrim--top"><section class="t5hdw t5hdw--steps" role="dialog" aria-modal="true" aria-label="Hóa đơn điện tử">
    ${head('Hóa đơn điện tử', s.failed ? 'failed' : 'notIssued')}
    ${notes.length ? `<div class="t5hdw-notes">${notes.join('')}</div>` : ''}
    <ol class="t5hdw-steps">${steps.join('')}</ol></section></div>`;
}

// ---------------------------------------------------------------- HD-08 web
// "Phát hành hóa đơn điện tử?" chốt Impeccable Live 2026-12-03, phương án 1 "Lưới 2×2": hộp 520 alertdialog; đầu tiêu đề + câu
// "Hóa đơn sẽ được gửi sang MISA để phát hành." + ×; thân lưới 4 ô (Đơn hàng · Tổng tiền · Mẫu · Ký hiệu · Hình thức, số mono);
// chân phải "Hủy" | "Phát hành hóa đơn điện tử" (nút chính có icon). Giữ "Mẫu" = serial như Flutter (🔧 ghi ở cases.js).
const cell = (k, v, mono = false) => `<div><dt>${esc(k)}</dt><dd${mono ? ' class="is-mono"' : ''}>${esc(v)}</dd></div>`;

export function webConfirmDialog(signingMethod = 'hsm') {
  const d = templateDisplay({ serial: 'C26TAA', symbol: '1C26TAA' }, signingMethod);
  return `<div class="sh-scrim sh-scrim--dialog t5qc-scrim--top"><section class="t5hdw t5hdw--confirm" role="alertdialog" aria-modal="true" aria-label="Phát hành hóa đơn điện tử?">
    <div class="t5hdw-head"><div class="t5hdw-head__t"><h2>Phát hành hóa đơn điện tử?</h2><p class="t5hdw-sub">Hóa đơn sẽ được gửi sang MISA để phát hành.</p></div>${close}</div>
    <div class="t5hdw-body"><dl class="t5hdw-kv">${cell('Đơn hàng', `#${ORDER.number}`, true)}${cell('Tổng tiền', money(ORDER.total), true)}${cell('Mẫu · Ký hiệu', `${d.number} · ${d.symbol}`, true)}${cell('Hình thức', d.authority)}</dl></div>
    <div class="t5hdw-foot"><button type="button" class="t5-btn t5-btn--secondary t5hdw-btn"><span>Hủy</span></button><button type="button" class="t5-btn t5-btn--primary t5hdw-btn">${icon('receipt')}<span>Phát hành hóa đơn điện tử</span></button></div>
  </section></div>`;
}

// ---------------------------------------------------------------- HD-09 / HD-10 web
// Sau phát hành, chốt Impeccable Live 2026-12-03 (phương án 1 "tiếp nối Ba bước"): hộp 600 cùng đầu với HD-07 (badge "Đã phát hành").
// Bước ✓ "Đã phát hành": "Số … · Ký hiệu … · ngày" (số / ngày là MẪU — Flutter chưa hiện) + "Xem hóa đơn" + nút icon Lưu PDF / Lưu XML
// → web KHÔNG còn hộp "Tài liệu hóa đơn điện tử" (HD-10 gộp vào đây, ca đang lưu = vòng xoay trên nút icon).
// Bước 2 "Gửi hóa đơn": badge trạng thái gửi + nút; đã gửi / lỗi / không xác định → "Gửi lại" (mở HD-12). Bước tắt luôn có lý do.
const POST_WEB = {
  'not-sent': { delivery: 'notSent' },
  sent: { delivery: 'sent' },
  sending: { delivery: 'sending' },
  failed: { delivery: 'failed' },
  unknown: { delivery: 'unknown' },
  pending: { delivery: 'sent', pending: true },
  'official-loading': { delivery: 'notSent', officialLoading: true },
};
const SEND_SUB = {
  notSent: 'Gửi qua email cho khách',
  sending: 'Đang gửi hóa đơn cho khách',
  sent: 'Đã gửi hóa đơn cho khách',
  failed: 'Lần gửi gần nhất không thành công',
  unknown: 'Lần gửi gần nhất cần được kiểm tra trong lịch sử gửi.',
};

/** Nút icon vuông 40 (Lưu PDF / XML); loading → vòng xoay. */
const iconBtn = (label, ic, { disabled = false, loading = false } = {}) => `<button type="button" class="t5-btn t5-btn--secondary t5hdw-btn t5hdw-ib" aria-label="${esc(label)}" title="${esc(label)}"${disabled || loading ? ' disabled' : ''}>${loading ? '<span class="t5hd-spin" aria-hidden="true"></span>' : icon(ic)}</button>`;

/** kind: ca HD-09 (POST_WEB) hoặc { docs: 'loading-pdf' | 'loading-xml' } cho HD-10 gộp. */
export function webPostIssueDialog(kind, { docs = '' } = {}) {
  const s = { officialLoading: false, pending: false, ...(POST_WEB[kind] || POST_WEB['not-sent']) };
  const busy = s.officialLoading || !!docs;
  const [dl, dt] = s.pending ? ['Đang chờ gửi tự động', 'primary'] : deliveryBadge(s.delivery);
  const resend = ['sent', 'failed', 'unknown'].includes(s.delivery) && !s.pending;
  // Dòng gửi (chốt Live 2026-12-03): badge trạng thái đứng cạnh tiêu đề; nút nhỏ cao 32 (t5hdw-sm) ở bên phải.
  let sendBtn;
  if (s.delivery === 'sending') sendBtn = button('Đang gửi', { variant: 'primary', loading: true, cls: 't5hdw-sm' });
  else {
    const variant = resend && s.delivery === 'sent' ? 'secondary' : 'primary';
    sendBtn = `<button type="button" class="t5-btn t5-btn--${variant} t5hdw-sm"${busy || s.pending ? ' disabled' : ''}>${icon('send')}<span>${resend ? 'Gửi lại' : 'Gửi hóa đơn'}</span></button>`;
  }
  const sub = s.pending ? 'Hệ thống đang tự gửi hóa đơn cho khách' : SEND_SUB[s.delivery];
  const issuedMeta = `Số <i>00000057</i> · Ký hiệu <i>1C26TAA</i> · 22/11/2026`;
  const acts = `<span class="t5hdw-acts">${s.officialLoading ? button('Đang mở', { variant: 'secondary', loading: true, cls: 't5hdw-btn' }) : stepBtn('Xem hóa đơn', 'eye', { disabled: busy })}${iconBtn('Lưu bản PDF', 'download', { disabled: busy && docs !== 'loading-pdf', loading: docs === 'loading-pdf' })}${iconBtn('Lưu tệp XML', 'fileText', { disabled: busy && docs !== 'loading-xml', loading: docs === 'loading-xml' })}</span>`;
  const sendDone = s.delivery === 'sent' && !s.pending;
  return `<div class="sh-scrim sh-scrim--dialog t5qc-scrim--top"><section class="t5hdw t5hdw--steps t5hdw--post" role="dialog" aria-modal="true" aria-label="Hóa đơn điện tử">
    ${head('Hóa đơn điện tử', 'issued')}
    <ol class="t5hdw-steps">
      <li class="t5hdw-step is-done"><span class="t5hdw-step__dot" aria-hidden="true">${icon('check')}</span><span class="t5hdw-step__text"><b>Đã phát hành</b><span class="t5hdw-meta">${issuedMeta}</span></span>${acts}</li>
      <li class="t5hdw-step ${sendDone ? 'is-done' : 'is-current'}"><span class="t5hdw-step__dot" aria-hidden="true">${sendDone ? icon('check') : 2}</span><span class="t5hdw-step__text"><b class="t5hdw-title">Gửi hóa đơn ${badge(dl, { tone: dt, small: true })}</b><span${s.delivery === 'failed' ? ' class="is-danger"' : s.delivery === 'unknown' ? ' class="is-warning"' : ''}>${esc(sub)}</span></span>${sendBtn}</li>
    </ol></section></div>`;
}

// ---------------------------------------------------------------- HD-11 web
// "Gửi hóa đơn điện tử" chốt Impeccable Live 2026-12-03: hộp 520 "Form chuẩn" (đầu "Hóa đơn <số> · #đơn · khách", chân phải "Hủy" | "Gửi hóa đơn"),
// thân = nhóm radio "Gửi đến" (chốt cùng ngày): ◉ email gợi ý của khách (điền sẵn, phụ đề "Email của khách · <nguồn>") | ○ "Gửi đến email khác"
// → chọn thì mở ô nhập + "Chỉ áp dụng cho lần gửi này." ngay dưới. Không có email gợi ý → chỉ còn ô nhập. Dòng chọn nền surfaceBrand.
// 🔧 khoá → câu "Yêu cầu gửi trước đang được xử lý. Vui lòng chờ kết quả." (copy có sẵn); lỗi gửi → banner đỏ trong hộp thay SnackBar.
const WEB_SEND = {
  suggested: { pick: 'customer' },
  'last-used': { pick: 'customer' },
  empty: { pick: 'other', typed: '' },
  invalid: { pick: 'other', typed: 'hung.nguyen@gmail', showError: true },
  submitting: { pick: 'customer', submitting: true },
  locked: { pick: 'customer', locked: true },
  'snack-error': { pick: 'customer', snack: true },
};

const radio = (on) => `<span class="t5hdw-radio${on ? ' is-on' : ''}" aria-hidden="true"></span>`;

export function webSendDialog(kind) {
  const base = SEND[kind] || SEND.suggested;
  const w = { ...WEB_SEND[kind] || WEB_SEND.suggested };
  const locked = !!(w.submitting || w.locked);
  const src = suggestionSource(base.source);
  const hasSuggestion = !!(src && base.email);
  const pickOther = w.pick === 'other' || !hasSuggestion;
  const email = pickOther ? (w.typed ?? '') : base.email;
  const canSubmit = !locked && !w.showError && isValidEmail(email);
  const dis = locked ? ' aria-disabled="true"' : '';

  const otherInput = `<div class="t5hdw-rc-other">${field({ label: '', control: `${input({ value: w.typed ?? '', hint: 'Nhập email', invalid: !!w.showError, disabled: locked })}${w.showError ? '' : '<span class="t5hdw-help">Chỉ áp dụng cho lần gửi này.</span>'}`, error: w.showError ? 'Email không đúng định dạng.' : null })}</div>`;
  const opts = hasSuggestion
    ? `<label class="t5hdw-rc${pickOther ? '' : ' is-on'}"${dis}>${radio(!pickOther)}<span class="t5hdw-rc__t"><b>${esc(base.email)}</b><span>Email của khách · ${esc(src)}</span></span></label>
       <label class="t5hdw-rc${pickOther ? ' is-on' : ''}"${dis}>${radio(pickOther)}<span class="t5hdw-rc__t"><b>Gửi đến email khác</b><span>Nhập email nhận cho lần gửi này</span></span></label>${pickOther ? otherInput : ''}`
    : `<div class="t5hdw-rc is-on t5hdw-rc--solo"><span class="t5hdw-rc__t"><b>Email người nhận *</b><span>Khách chưa có email trong hồ sơ</span></span></div>${otherInput}`;
  const lockLine = w.locked ? '<p class="t5hdw-help t5hdw-help--warn">Yêu cầu gửi trước đang được xử lý. Vui lòng chờ kết quả.</p>' : '';
  const err = w.snack ? banner('error', 'Không gửi được hóa đơn', base.snack) : '';
  const send = w.submitting ? button('Đang gửi', { variant: 'primary', loading: true, cls: 't5hdw-btn' })
    : `<button type="button" class="t5-btn t5-btn--primary t5hdw-btn"${canSubmit ? '' : ' disabled'}>${icon('send')}<span>Gửi hóa đơn</span></button>`;
  return `<div class="sh-scrim sh-scrim--dialog t5qc-scrim--top"><section class="t5hdw t5hdw--send" role="dialog" aria-modal="true" aria-label="Gửi hóa đơn điện tử">
    <div class="t5hdw-head"><div class="t5hdw-head__t"><h2>Gửi hóa đơn điện tử</h2><p class="t5hdw-ctx">Hóa đơn <span>00000057</span> · <span>#${esc(ORDER.number)}</span> · ${esc(ORDER.customer)}</p></div>${close}</div>
    <div class="t5hdw-body">${err}<p class="t5hdw-cap">Gửi đến</p><div class="t5hdw-rcs${locked ? ' is-locked' : ''}" role="radiogroup" aria-label="Gửi đến">${opts}</div>${lockLine}</div>
    <div class="t5hdw-foot"><button type="button" class="t5-btn t5-btn--secondary t5hdw-btn"${w.submitting ? ' disabled' : ''}><span>Hủy</span></button>${send}</div>
  </section></div>`;
}

// ---------------------------------------------------------------- HD-12 web
// "Gửi lại hóa đơn điện tử" chốt Impeccable Live 2026-12-03, phương án 2: hộp 600 cùng khung HD-11 — radio "Gửi đến" (◉ email hồ sơ khách |
// ○ "Gửi đến email khác"; người dùng chốt 2026-12-03: mặc định LUÔN là email hồ sơ khách, không dùng email lần gửi gần nhất) + bảng "Các lần gửi" ngay trong hộp (badge trạng thái · email · "dd/MM/yyyy · HH:mm" mono, mới nhất trên) → web không cần
// link "Xem lịch sử gửi" / trang HD-13. Nút chính "Gửi lại". Hết dòng "Đã gửi gần nhất đến …" (bảng đã cho thấy lần thành công).
const RESEND_WEB = {
  default: { email: 'hung.nguyen@gmail.com', pick: 'last' },
  'no-success': { email: 'hung.nguyen@gmail.com', pick: 'last', history: 'failedOnly' },
  invalid: { email: 'hung.nguyen@gmail.com', pick: 'other', typed: 'nvhung.shop@', showError: true },
  submitting: { email: 'hung.nguyen@gmail.com', pick: 'last', submitting: true },
};
const two2 = (n) => String(n).padStart(2, '0');
const stamp = (t) => `${two2(t.getDate())}/${two2(t.getMonth() + 1)}/${t.getFullYear()} · ${two2(t.getHours())}:${two2(t.getMinutes())}`;

export function webResendDialog(kind) {
  const w = RESEND_WEB[kind] || RESEND_WEB.default;
  const locked = !!w.submitting;
  const pickOther = w.pick === 'other';
  const email = pickOther ? (w.typed ?? '') : w.email;
  const canSubmit = !locked && !w.showError && isValidEmail(email);
  const dis = locked ? ' aria-disabled="true"' : '';
  const otherInput = `<div class="t5hdw-rc-other">${field({ label: '', control: `${input({ value: w.typed ?? '', hint: 'Nhập email', invalid: !!w.showError, disabled: locked })}${w.showError ? '' : '<span class="t5hdw-help">Chỉ áp dụng cho lần gửi này.</span>'}`, error: w.showError ? 'Email không đúng định dạng.' : null })}</div>`;
  const opts = `<label class="t5hdw-rc${pickOther ? '' : ' is-on'}"${dis}>${radio(!pickOther)}<span class="t5hdw-rc__t"><b>${esc(w.email)}</b><span>Email của khách · Hồ sơ khách hàng</span></span></label>
    <label class="t5hdw-rc${pickOther ? ' is-on' : ''}"${dis}>${radio(pickOther)}<span class="t5hdw-rc__t"><b>Gửi đến email khác</b><span>Nhập email nhận cho lần gửi này</span></span></label>${pickOther ? otherInput : ''}`;
  const list = (w.history === 'failedOnly' ? DELIVERIES.filter((d) => d.status !== 'succeeded') : DELIVERIES).slice().sort((a, b) => b.no - a.no);
  const rows = list.map((d) => `<div class="t5hdw-hr">${badge(d.status === 'unknown' ? 'Không xác định' : deliveryStatusLabel(d.status), { tone: deliveryStatusTone(d.status), small: true })}<span class="t5hdw-hr__em">${esc(d.email)}</span><span class="t5hdw-hr__at">${stamp(d.completedAt ?? d.startedAt)}</span></div>`).join('');
  const send = w.submitting ? button('Đang gửi', { variant: 'primary', loading: true, cls: 't5hdw-btn' })
    : `<button type="button" class="t5-btn t5-btn--primary t5hdw-btn"${canSubmit ? '' : ' disabled'}>${icon('send')}<span>Gửi lại</span></button>`;
  return `<div class="sh-scrim sh-scrim--dialog t5qc-scrim--top"><section class="t5hdw t5hdw--send t5hdw--resend" role="dialog" aria-modal="true" aria-label="Gửi lại hóa đơn điện tử">
    <div class="t5hdw-head"><div class="t5hdw-head__t"><h2>Gửi lại hóa đơn điện tử</h2><p class="t5hdw-ctx">Hóa đơn <span>00000057</span> · <span>#${esc(ORDER.number)}</span> · ${esc(ORDER.customer)}</p></div>${close}</div>
    <div class="t5hdw-body"><p class="t5hdw-cap">Gửi đến</p><div class="t5hdw-rcs${locked ? ' is-locked' : ''}" role="radiogroup" aria-label="Gửi đến">${opts}</div>
      <p class="t5hdw-cap t5hdw-cap--gap">Các lần gửi</p><div class="t5hdw-hist">${rows}</div></div>
    <div class="t5hdw-foot"><button type="button" class="t5-btn t5-btn--secondary t5hdw-btn"${locked ? ' disabled' : ''}><span>Hủy</span></button>${send}</div>
  </section></div>`;
}
