// HĐĐT trên đơn (HD-07…HD-13) — chuyển từ prototype Theme 8 sang Theme 5 ngày 2026-12-03 (người dùng chốt: cần thiết kế cả màn Chi tiết đơn,
// không riêng sheet). Vẽ y nguyên Flutter: sheet là showVAdaptiveSheet (iPhone sheet đáy, web hộp thoại 480) mở trên SG-09 Chi tiết đơn của Theme 5
// (iPhone detail.js; web hộp chi tiết detail-web.js trên bảng Đơn hàng). HD-13 là trang MaterialPageRoute (ngoài khung).
// Nguồn Dart (apps/erp/lib/features/einvoice/presentation/):
//   HD-06 widgets/{order_einvoice_section, order_einvoice_row}.dart, support/{order_einvoice_copy, einvoice_status_interaction}.dart
//   HD-07 widgets/{pre_issue_einvoice_action_sheet, einvoice_action_item, issuance_failure_banner}.dart
//   HD-08 widgets/issue_invoice_confirmation_sheet.dart (+ logic/order_einvoice_cubit.dart _loadTemplateDisplay / _authorityModeLabel)
//   HD-09 widgets/post_issue_einvoice_action_sheet.dart, support/order_einvoice_post_issue_copy.dart
//   HD-10 widgets/invoice_documents_action_sheet.dart
//   HD-11 / HD-12 widgets/{send_invoice_sheet, resend_invoice_sheet, invoice_delivery_recipient_form}.dart, support/order_invoice_delivery_copy.dart
//   HD-13 pages/invoice_delivery_history_page.dart, widgets/invoice_delivery_history_view.dart, logic/invoice_delivery_history_vm.dart
// Lớp CSS riêng: styles/einvoice.css (tiền tố t5hd-).
import {
  appBar, badge, banner, button, centerLoading, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, field, fieldDesc, fieldError, gap, icon, iconBox, input, scaffold,
} from './ds.js';
import { money } from './data.js';
import { DETAIL_ORDERS } from './detail.js';

// ---------------------------------------------------------------- dữ liệu

/** Lịch sử gửi (InvoiceDeliveryItemDto): no, status processing|succeeded|failed|unknown, email, actor system|user, startedAt, completedAt. */
export const DELIVERIES = [
  { no: 1, status: 'succeeded', email: 'hung.nguyen@gmail.com', actor: 'system', startedAt: new Date(2026, 10, 22, 10, 40), completedAt: new Date(2026, 10, 22, 10, 41) },
  { no: 2, status: 'failed', email: 'nvhung.shop@gmail.com', actor: 'user', startedAt: new Date(2026, 10, 23, 9, 2), completedAt: new Date(2026, 10, 23, 9, 3) },
  { no: 3, status: 'unknown', email: 'nvhung.shop@gmail.com', actor: 'user', startedAt: new Date(2026, 10, 23, 9, 10), completedAt: null },
];

/** Đơn nền của mọi ca = đơn o1 của SG-09 (số đơn + tổng tiền khớp với trang phía sau). */
const ORDER = DETAIL_ORDERS.o1;
const ORDER_REF = `#${ORDER.number}`;

// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/** OrderEInvoiceRow._badgeForState: nhãn + tone. */
export const issuanceBadge = (s) => ({
  notIssued: ['Chưa phát hành', 'neutral'],
  processing: ['Đang xử lý', 'primary'],
  issued: ['Đã phát hành', 'success'],
  failed: ['Phát hành lỗi', 'danger'],
}[s]);

/** EInvoiceStatusInteraction.allowsTapForIssuance: chỉ "Đang xử lý" không bấm được. */
export const allowsTapForIssuance = (s) => s !== 'processing';

/** PostIssueEInvoiceActionSheet._deliveryBadge. */
export const deliveryBadge = (s) => ({
  notSent: ['Chưa gửi', 'neutral'],
  sending: ['Đang gửi', 'primary'],
  sent: ['Đã gửi', 'success'],
  failed: ['Gửi lỗi', 'danger'],
  unknown: ['Không xác định kết quả', 'warning'],
}[s]);

/** OrderEInvoiceCopy.safeFailureMessage. */
export function safeFailureMessage(failureCode, lastFailureMessage) {
  if (failureCode === 'COMMAND_INTEGRITY') return 'Dữ liệu đơn hàng hoặc cấu hình không khớp. Vui lòng kiểm tra lại.';
  const provider = (lastFailureMessage ?? '').trim();
  if (provider) return provider;
  if (failureCode === 'PROVIDER_REJECTED') return 'Nhà cung cấp từ chối phát hành hóa đơn điện tử.';
  return 'Đã xảy ra lỗi khi phát hành hóa đơn điện tử. Vui lòng kiểm tra và thử lại.';
}

/** OrderEInvoiceCubit: "Mẫu" = serial (không phải số mẫu), "Ký hiệu" = symbol ?? serial ?? "—"; cấp mã theo hình thức ký. */
export function templateDisplay(t, signingMethod) {
  const serial = (t?.serial ?? '').trim();
  const symbol = (t?.symbol ?? '').trim();
  return {
    number: serial || '—',
    symbol: symbol || serial || '—',
    authority: { hsm: 'Có mã CQT', mtt: 'Máy tính tiền', noSign: 'Không ký' }[signingMethod] ?? '—',
  };
}
export const confirmLine1 = (ref, total) => `Đơn hàng ${ref} · Tổng tiền ${total}`;
export const confirmLine2 = (d) => `Mẫu ${d.number} · Ký hiệu ${d.symbol} · ${d.authority}`;

/** OrderInvoiceDeliveryCopy.isValidEmail. */
export const isValidEmail = (v) => /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(String(v).trim());

/** OrderInvoiceDeliveryCopy.suggestionSource. */
export const suggestionSource = (src) => ({
  currentPartnerProfile: 'Hồ sơ khách hàng',
  lastSuccessfulPartnerDelivery: 'Email đã dùng gần nhất cho khách hàng này',
  buyerInvoiceSnapshot: 'Thông tin người mua trên hóa đơn',
  lastInvoiceDelivery: 'Lần gửi gần nhất của hóa đơn này',
}[src] ?? null);

const two = (n) => String(n).padStart(2, '0');
/** resend_invoice_sheet _latestSummary: lần gửi THÀNH CÔNG gần nhất (duyệt từ cuối danh sách), "dd/MM/yyyy, HH:mm". */
export function latestSummary(history) {
  for (let i = history.length - 1; i >= 0; i--) {
    const d = history[i];
    if (d.status === 'succeeded') {
      const t = d.completedAt ?? d.startedAt;
      return `Đã gửi gần nhất đến ${d.email} · ${two(t.getDate())}/${two(t.getMonth() + 1)}/${t.getFullYear()}, ${two(t.getHours())}:${two(t.getMinutes())}`;
    }
  }
  return null;
}

/** invoice_delivery_history_vm: nhãn / tone trạng thái, người thực hiện; cubit sắp deliveryNo giảm dần. */
export const deliveryStatusLabel = (s) => ({ processing: 'Đang gửi', succeeded: 'Đã gửi', failed: 'Gửi lỗi', unknown: 'Không xác định kết quả' }[s]);
export const deliveryStatusTone = (s) => ({ processing: 'primary', succeeded: 'success', failed: 'danger', unknown: 'warning' }[s]);
export function historyRows(deliveries) {
  return [...deliveries].sort((a, b) => b.no - a.no).map((d) => {
    const t = d.completedAt ?? d.startedAt;
    return {
      title: `${deliveryStatusLabel(d.status)} · ${d.email}`,
      meta: `${two(t.getDate())}/${two(t.getMonth() + 1)}/${t.getFullYear()} · ${two(t.getHours())}:${two(t.getMinutes())} · ${d.actor === 'system' ? 'Tự động' : 'Người dùng'}`,
      label: deliveryStatusLabel(d.status),
      tone: deliveryStatusTone(d.status),
    };
  });
}

// ---------------------------------------------------------------- widget

/**
 * EInvoiceActionItem: Padding 16 ngang / 8 dọc quanh VCard (đệm 16); Row[VIcon 22 textPrimary, khe 16, Expanded(tiêu đề bodyDefault ép w700, khe 4,
 * phụ bodySmall textSecondary), (khe 8 + badge), khe 8, vòng tải 20 (nét 2) | chevronRight 24 textMuted]. Tắt / đang tải → VCard mờ 0.4, viền borderDefault.
 */
function actionItem(ic, title, supporting, { badgeHtml = '', enabled = true, loading = false } = {}) {
  const on = enabled && !loading;
  return `<div class="t5hd-act"><div class="t5hd-act__card${on ? '' : ' is-disabled'}">${icon(ic, 't5hd-act__ic')}
    <span class="t5hd-act__text"><b>${esc(title)}</b><span>${esc(supporting)}</span></span>${badgeHtml ? `<i class="t5hd-gap-h8"></i>${badgeHtml}` : ''}<i class="t5hd-gap-h8"></i>
    ${loading ? '<span class="t5hd-spin" aria-hidden="true"></span>' : icon('chevronRight', 't5hd-act__chev')}</div></div>`;
}

/** Badge có thêm tone primary (nền surfaceBrand, chữ textBrand) như VBadge. */
const hdBadge = (label, tone, opts = {}) => badge(label, { tone, ...opts });

/**
 * SnackBar Material mặc định (không phải VToast): lỗi gửi dùng ScaffoldMessenger.showSnackBar(SnackBar(Text)).
 * M3 fixed: dải tối hết bề ngang đáy Scaffold của màn chủ, chữ 14 sáng; nằm DƯỚI lớp phủ sheet.
 */
export const materialSnack = (bottom, text) => `<div class="t5hd-msnack" style="bottom:${bottom}px">${esc(text)}</div>`;

// ---------------------------------------------------------------- HD-07

export const PRE = {
  default: {},
  'preview-loading': { previewLoading: true },
  'buyer-not-ready': { buyerNotReady: true, showCorrection: true },
  'buyer-no-partner': { buyerNotReady: true, showCorrection: false },
  'not-connected': { providerConnected: false },
  'preview-unsupported': { previewEnabled: false },
  'failed-provider': { failed: true, failureCode: 'PROVIDER_REJECTED', lastFailureMessage: 'Ký hiệu hóa đơn 1C26TAA chưa được đăng ký sử dụng với cơ quan thuế.' },
  'failed-integrity': { failed: true, failureCode: 'COMMAND_INTEGRITY' },
  'failed-generic': { failed: true, failureCode: null },
};

/**
 * "Kiểm tra & xem trước" (rà luồng 2026-12-06, người dùng chốt; TH-08 FR-04): xem trước cũng gọi MISA bằng dữ liệu người mua →
 * tắt khi người mua chưa đủ thông tin hoặc chưa kết nối MISA, phụ đề ghi lý do. Dùng chung iPhone + web.
 */
export function previewState(s, defaultSub = 'Kiểm tra và mở bản xem trước từ MISA') {
  if (!s.previewEnabled) return { enabled: false, sub: 'Hồ sơ hóa đơn này không hỗ trợ xem trước', warn: false };
  if (s.buyerNotReady) return { enabled: false, sub: 'Cần bổ sung thông tin khách trước khi xem trước', warn: true };
  if (!s.providerConnected) return { enabled: false, sub: 'Chưa kết nối MISA meInvoice', warn: true };
  return { enabled: true, sub: defaultSub, warn: false };
}

/** PreIssueEInvoiceActionSheet: [banner lỗi] [cảnh báo người mua + link] + 3 mục: Phát hành / Kiểm tra & xem trước / Gửi hóa đơn (luôn tắt) + khe 8. */
export function preIssueSheet(kind) {
  const s = { previewLoading: false, buyerNotReady: false, showCorrection: true, previewEnabled: true, providerConnected: true, failed: false, ...PRE[kind] };
  const issueEnabled = s.providerConnected && !s.buyerNotReady && !s.previewLoading;
  const failBanner = s.failed ? `<div class="t5hd-block">${banner('error', 'Phát hành hóa đơn điện tử không thành công', safeFailureMessage(s.failureCode, s.lastFailureMessage))}</div>` : '';
  const buyer = s.buyerNotReady ? `<div class="t5hd-block">${banner('warning', 'Chưa đủ thông tin để phát hành', 'Khách hàng còn thiếu thông tin bắt buộc để phát hành hóa đơn.')}
    ${s.showCorrection ? `${gap(8)}<div>${button('Cập nhật thông tin khách hàng', { variant: 'link', cls: 't5hd-brand', disabled: s.previewLoading })}</div>` : ''}</div>` : '';
  return `${failBanner}${buyer}
    ${actionItem('receipt', 'Phát hành hóa đơn điện tử', s.buyerNotReady ? 'Cần bổ sung đủ thông tin' : 'Gửi phát hành qua MISA', { enabled: issueEnabled })}
    ${actionItem('eye', 'Kiểm tra & xem trước', previewState(s).sub, { enabled: previewState(s).enabled, loading: s.previewLoading })}
    ${actionItem('send', 'Gửi hóa đơn', 'Gửi qua email', { enabled: false, badgeHtml: hdBadge('Chưa gửi', 'neutral', { small: true }) })}
    ${gap(8)}`;
}

/**
 * HD-07 iPhone (chốt Impeccable Live 2026-12-04, "danh sách nhóm" như sheet Phiếu bán hàng `.t5ra-*`): sheet không tiêu đề chung, tự vẽ "Hóa đơn điện tử" 20 w700
 * + "Đơn DH-… · Chưa phát hành" (lỗi: "Phát hành không thành công"); [banner lỗi đỏ gọn: icon + câu lỗi 13, không tiêu đề] [banner người mua một dòng: icon + "Chưa đủ thông tin để phát hành" + nút viên "Cập nhật" (khách lẻ: không nút)];
 * nhóm 3 hàng icon: Phát hành (phụ: Gửi phát hành qua MISA / Cần bổ sung đủ thông tin / Chưa kết nối MISA meInvoice — vàng), Kiểm tra & xem trước
 * (đang tạo: vòng quay thay ›; không hỗ trợ: "Hồ sơ hóa đơn này không hỗ trợ xem trước"), Gửi hóa đơn mờ + nhãn "Chưa gửi". Hàng tắt: icon xám, chữ mờ.
 */
export function preIssueSheetMobile(kind) {
  const s = { previewLoading: false, buyerNotReady: false, showCorrection: true, previewEnabled: true, providerConnected: true, failed: false, ...PRE[kind] };
  const issueEnabled = s.providerConnected && !s.buyerNotReady && !s.previewLoading;
  const row = (ic, t, sub, { on = true, warn = false, trail = icon('chevronRight') } = {}) => `<button type="button" class="t5ra-row${on ? '' : ' is-off'}"${on ? '' : ' disabled'}><i>${icon(ic)}</i><span><b>${esc(t)}</b><small${warn ? ' class="is-warn"' : ''}>${esc(sub)}</small></span>${trail}</button>`;
  const issueSub = s.buyerNotReady ? 'Cần bổ sung đủ thông tin' : !s.providerConnected ? 'Chưa kết nối MISA meInvoice' : 'Gửi phát hành qua MISA';
  const pv = previewState(s);
  const notes = [
    s.failed ? `<div class="t5-banner t5-banner--error t5ra-err" role="alert">${icon('error')}<p>${esc(safeFailureMessage(s.failureCode, s.lastFailureMessage))}</p></div>` : '',
    s.buyerNotReady ? `<div class="t5-banner t5-banner--warning t5ra-warn" role="status">${icon('alert')}<b>Chưa đủ thông tin để phát hành</b>${s.showCorrection ? `<button type="button"${s.previewLoading ? ' disabled' : ''}>Cập nhật</button>` : ''}</div>` : '',
  ].filter(Boolean).join('');
  return `<div class="t5ra"><h2>Hóa đơn điện tử</h2><p class="t5ra-sub">Đơn ${esc(ORDER.number)} · ${s.failed ? 'Phát hành không thành công' : 'Chưa phát hành'}</p>
    ${notes ? `<div class="t5ra-notes">${notes}</div>` : ''}<div class="t5ra-grp">
    ${row('receipt', 'Phát hành hóa đơn điện tử', issueSub, { on: issueEnabled, warn: s.buyerNotReady || !s.providerConnected })}
    ${row('eye', 'Kiểm tra & xem trước', pv.sub, { on: pv.enabled && !s.previewLoading, warn: pv.warn, trail: s.previewLoading ? '<span class="t5hd-spin" aria-hidden="true"></span>' : icon('chevronRight') })}
    ${row('send', 'Gửi hóa đơn', 'Gửi qua email', { on: false, trail: `<em class="t5ra-badge">Chưa gửi</em>${icon('chevronRight')}` })}</div></div>`;
}

// ---------------------------------------------------------------- HD-08

/** IssueInvoiceConfirmationSheet: đệm 16 / 12 / 16 / 16; 2 dòng bodyDefault textSecondary (khe 4); khe 24; nút chính đầy ngang; khe 8; "Hủy" viền. */
export function confirmSheet(signingMethod = 'hsm') {
  const d = templateDisplay({ serial: 'C26TAA', symbol: '1C26TAA' }, signingMethod);
  return `<div class="t5hd-form"><p class="t5hd-body2">${esc(confirmLine1(ORDER_REF, money(ORDER.total)))}</p>${gap(4)}<p class="t5hd-body2">${esc(confirmLine2(d))}</p>
    ${gap(24)}${button('Phát hành hóa đơn điện tử', { full: true })}${gap(8)}${button('Hủy', { variant: 'secondary', full: true })}</div>`;
}

/**
 * HD-08 iPhone (chốt Impeccable Live 2026-12-04, "lưới 2×2" như hộp web): sheet không tiêu đề chung; "Phát hành hóa đơn điện tử?" 20 w700;
 * "Hóa đơn sẽ được gửi sang MISA để phát hành."; lưới 4 ô (Đơn hàng · Tổng tiền · Mẫu · Ký hiệu · Hình thức); nút chính 48 TRÊN "Hủy" 48.
 */
export function confirmSheetMobile(signingMethod = 'hsm') {
  const d = templateDisplay({ serial: 'C26TAA', symbol: '1C26TAA' }, signingMethod);
  const kv = (k, val) => `<div><dt>${esc(k)}</dt><dd>${esc(val)}</dd></div>`;
  return `<div class="t5fn t5ic"><h2>Phát hành hóa đơn điện tử?</h2><p>Hóa đơn sẽ được gửi sang MISA để phát hành.</p>
    <dl class="t5ic-kv">${kv('Đơn hàng', ORDER_REF)}${kv('Tổng tiền', money(ORDER.total))}${kv('Mẫu · Ký hiệu', `${d.number} · ${d.symbol}`)}${kv('Hình thức', d.authority)}</dl>
    <div class="t5ic-btns">${button('Phát hành hóa đơn điện tử', { full: true })}${button('Hủy', { variant: 'secondary', full: true })}</div></div>`;
}

// ---------------------------------------------------------------- HD-09 / HD-10

const POST = {
  'not-sent': { delivery: 'notSent' },
  sent: { delivery: 'sent' },
  sending: { delivery: 'sending' },
  failed: { delivery: 'failed' },
  unknown: { delivery: 'unknown', attention: true },
  pending: { delivery: 'sent', pending: true },
  'official-loading': { delivery: 'notSent', officialLoading: true },
};

export function postIssueSheet(kind) {
  const s = { delivery: 'notSent', officialLoading: false, pending: false, attention: false, ...POST[kind] };
  const actionsEnabled = !s.officialLoading;
  const sendInteractive = actionsEnabled && !s.pending && s.delivery !== 'sending';
  // Rà luồng 2026-12-06 (người dùng chốt): đang chờ gửi tự động → như web: badge "Đang chờ gửi" (bản ngắn của "Đang chờ gửi tự động", như "Chưa rõ") + "Hệ thống đang tự gửi hóa đơn cho khách", hàng không chạm được
  // (trước: badge "Đã gửi" do pending mang delivery 'sent').
  const [dl0, dt] = s.pending ? ['Đang chờ gửi', 'primary'] : deliveryBadge(s.delivery);
  // 2026-12-04 soát iPhone: nhãn "Không xác định kết quả" quá dài đẩy chữ thành cột hẹp → nhãn ngắn "Chưa rõ", mô tả gọn.
  const dl = s.delivery === 'unknown' ? 'Chưa rõ' : dl0;
  const sendSub = s.pending ? 'Hệ thống đang tự gửi hóa đơn cho khách' : s.attention ? 'Kiểm tra lần gửi gần nhất trong lịch sử' : 'Gửi qua email';
  return `${actionItem('eye', 'Xem hóa đơn điện tử', 'Mở hóa đơn chính thức từ MISA', { loading: s.officialLoading })}
    ${actionItem('fileCheck', 'Tài liệu XML & PDF', 'Lưu bản PDF hoặc tệp XML', { enabled: actionsEnabled })}
    ${actionItem('send', 'Gửi hóa đơn', sendSub, { enabled: sendInteractive, badgeHtml: hdBadge(dl, dt) })}
    ${gap(8)}`;
}

export function documentsSheet(kind) {
  const pdfLoading = kind === 'loading-pdf';
  const xmlLoading = kind === 'loading-xml';
  return `${actionItem('file', 'Lưu bản PDF', 'Lưu hóa đơn dạng PDF vào thiết bị', { loading: pdfLoading, enabled: !xmlLoading })}
    ${actionItem('fileText', 'Lưu tệp XML', 'Lưu dữ liệu hóa đơn điện tử dạng XML', { loading: xmlLoading, enabled: !pdfLoading })}
    ${gap(8)}`;
}

// ---------------------------------------------------------------- HD-11 / HD-12

export const SEND = {
  suggested: { email: 'hung.nguyen@gmail.com', source: 'currentPartnerProfile' },
  'last-used': { email: 'nvhung.shop@gmail.com', source: 'lastSuccessfulPartnerDelivery' },
  empty: { email: '', source: null },
  invalid: { email: 'hung.nguyen@gmail', source: null, showError: true },
  submitting: { email: 'hung.nguyen@gmail.com', source: 'currentPartnerProfile', submitting: true },
  locked: { email: 'hung.nguyen@gmail.com', source: 'currentPartnerProfile', locked: true },
  'snack-error': { email: 'hung.nguyen@gmail.com', source: 'currentPartnerProfile', snack: 'Không thể gửi hóa đơn lúc này. Vui lòng thử lại.' },
};

/**
 * HD-11 iPhone (chốt Impeccable Live 2026-12-04, "chọn người nhận" như hộp web): sheet không tiêu đề chung; "Gửi hóa đơn điện tử" 20 + "Hóa đơn 00000057 · #DH-…";
 * [lỗi gửi: banner đỏ gọn trong sheet, thay SnackBar]; "Gửi đến" nhóm radio: ◉ email gợi ý ("Email của khách · <nguồn>", nền xanh nhạt) | ○ "Gửi đến email khác"
 * (chọn → ô nhập 48 + "Chỉ áp dụng cho lần gửi này." / lỗi "Email không đúng định dạng."); không có gợi ý → chỉ ô "Email người nhận *".
 * Khoá: câu vàng "Yêu cầu gửi trước đang được xử lý. Vui lòng chờ kết quả."; chân "Hủy" | "Gửi hóa đơn" (icon) 48 cạnh nhau, đang gửi: "Đang gửi" quay.
 */
const SEND_PICK = { empty: { typed: '' }, invalid: { typed: 'hung.nguyen@gmail', showError: true } };
export function sendSheetMobile(kind) {
  const base = SEND[kind] || SEND.suggested;
  const w = SEND_PICK[kind] || {};
  const locked = !!(base.submitting || base.locked);
  const src = suggestionSource(base.source);
  const hasSuggestion = !!(src && base.email);
  const email = hasSuggestion ? base.email : (w.typed ?? '');
  const canSubmit = !locked && !w.showError && isValidEmail(email);
  const other = `<div class="t5sd-other"><span class="t5sd-in${w.showError ? ' is-err' : ''}">${icon('mail')}<input type="text" value="${esc(w.typed ?? '')}" placeholder="Nhập email"${locked ? ' disabled' : ''}></span>
    <small class="${w.showError ? 'is-err' : ''}">${w.showError ? 'Email không đúng định dạng.' : 'Chỉ áp dụng cho lần gửi này.'}</small></div>`;
  const rc = (on, t, sub) => `<label class="t5sd-rc${on ? ' is-on' : ''}"><span class="t5sd-radio${on ? ' is-on' : ''}" aria-hidden="true"></span><span class="t5sd-t"><b>${esc(t)}</b><small>${esc(sub)}</small></span></label>`;
  const body = hasSuggestion
    ? `<p class="t5sd-cap">Gửi đến</p><div class="t5sd-grp${locked ? ' is-locked' : ''}" role="radiogroup" aria-label="Gửi đến">${rc(true, base.email, `Email của khách · ${src}`)}${rc(false, 'Gửi đến email khác', 'Nhập email nhận cho lần gửi này')}</div>`
    : `<p class="t5sd-cap">Email người nhận <i>*</i></p>${other}`;
  const err = base.snack ? `<div class="t5-banner t5-banner--error t5ra-err t5sd-err" role="alert">${icon('error')}<p>${esc(base.snack)}</p></div>` : '';
  const lock = base.locked ? '<p class="t5sd-lock">Yêu cầu gửi trước đang được xử lý. Vui lòng chờ kết quả.</p>' : '';
  const send = base.submitting ? button('Đang gửi', { loading: true })
    : `<button type="button" class="t5-btn t5-btn--primary"${canSubmit ? '' : ' disabled'}>${icon('send')}<span>Gửi hóa đơn</span></button>`;
  return `<div class="t5fn t5sd"><h2>Gửi hóa đơn điện tử</h2><p class="t5sd-ctx">Hóa đơn 00000057 · #${esc(ORDER.number)}</p>${err}${body}${lock}
    <div class="t5fn-btns">${button('Hủy', { variant: 'secondary', disabled: !!base.submitting })}${send}</div></div>`;
}

/**
 * InvoiceDeliveryRecipientForm trong SingleChildScrollView đệm 16 / 12 / 16 / 16: VTextField "Email người nhận *" + mô tả "Email chỉ áp dụng cho lần gửi này."
 * (lỗi "Email không đúng định dạng." thay mô tả); [khe 4 + nguồn gợi ý bodySmall]; [khe 16 + chân (gửi lại)]; khe 24; "Gửi hóa đơn" đầy ngang; khe 8; "Hủy".
 * Nút chính tắt khi email rỗng / sai / đang khoá; khoá (operationLocked) không có dòng giải thích.
 */
function recipientForm(s, { footer = '' } = {}) {
  const locked = s.submitting || s.locked;
  const canSubmit = !s.submitting && !s.locked && !s.showError && isValidEmail(s.email);
  const src = suggestionSource(s.source);
  const control = `${input({ value: s.email, hint: 'Nhập email', invalid: !!s.showError, disabled: locked })}${s.showError ? '' : fieldDesc('Email chỉ áp dụng cho lần gửi này.')}`;
  return `<div class="t5hd-form">${field({ label: 'Email người nhận', required: true, control, error: s.showError ? 'Email không đúng định dạng.' : null })}${src ? `${gap(4)}<p class="t5hd-small">${esc(src)}</p>` : ''}${footer ? `${gap(16)}${footer}` : ''}
    ${gap(24)}${button('Gửi hóa đơn', { full: true, loading: s.submitting, disabled: !canSubmit })}${gap(8)}${button('Hủy', { variant: 'secondary', full: true, disabled: s.submitting })}</div>`;
}

export const sendSheet = (kind) => recipientForm({ ...SEND[kind] });

const RESEND = {
  default: { email: 'nvhung.shop@gmail.com', source: 'lastInvoiceDelivery' },
  'no-success': { email: 'nvhung.shop@gmail.com', source: 'lastInvoiceDelivery', history: 'failedOnly' },
  invalid: { email: 'mua.hang@', source: null, showError: true },
  submitting: { email: 'nvhung.shop@gmail.com', source: 'lastInvoiceDelivery', submitting: true },
};

export function resendSheet(kind) {
  const s = RESEND[kind];
  const history = s.history === 'failedOnly' ? DELIVERIES.filter((d) => d.status !== 'succeeded') : DELIVERIES;
  const summary = latestSummary(history);
  const footer = `${summary ? `<p class="t5hd-body2">${esc(summary)}</p>${gap(8)}` : ''}<div class="t5hd-centerrow">${button('Xem lịch sử gửi', { variant: 'link', disabled: !!s.submitting })}</div>`;
  return recipientForm(s, { footer });
}

/**
 * HD-12 iPhone (chốt Impeccable Live 2026-12-04, "lần gửi gần nhất"): cùng khung HD-11 (`.t5sd-*`) — "Gửi lại hóa đơn điện tử" + "Hóa đơn 00000057 · #DH-…";
 * "Gửi đến" radio: mặc định LUÔN email hồ sơ khách (như web) | "Gửi đến email khác" (chọn → ô nhập + lỗi); hàng "Gửi thành công gần nhất" (Đã gửi · email · giờ;
 * chưa lần nào thành công: "Chưa có lần gửi thành công" + lần gần nhất) + "Lịch sử ›" (mở HD-13); chân "Hủy" | "Gửi lại" 48.
 */
const RESEND_PICK = { invalid: { other: true, typed: 'nvhung.shop@', showError: true } };
const stampFull = (t) => `${two(t.getDate())}/${two(t.getMonth() + 1)}/${t.getFullYear()} · ${two(t.getHours())}:${two(t.getMinutes())}`;
export function resendSheetMobile(kind) {
  const s = RESEND[kind] || RESEND.default;
  const w = RESEND_PICK[kind] || {};
  const locked = !!s.submitting;
  const profile = 'hung.nguyen@gmail.com';
  const email = w.other ? (w.typed ?? '') : profile;
  const canSubmit = !locked && !w.showError && isValidEmail(email);
  const rc = (on, t, sub) => `<label class="t5sd-rc${on ? ' is-on' : ''}"><span class="t5sd-radio${on ? ' is-on' : ''}" aria-hidden="true"></span><span class="t5sd-t"><b>${esc(t)}</b><small>${esc(sub)}</small></span></label>`;
  const other = w.other ? `<div class="t5sd-other t5sd-other--in"><span class="t5sd-in${w.showError ? ' is-err' : ''}">${icon('mail')}<input type="text" value="${esc(w.typed ?? '')}" placeholder="Nhập email"></span>
    <small class="${w.showError ? 'is-err' : ''}">${w.showError ? 'Email không đúng định dạng.' : 'Chỉ áp dụng cho lần gửi này.'}</small></div>` : '';
  const list = (s.history === 'failedOnly' ? DELIVERIES.filter((d) => d.status !== 'succeeded') : DELIVERIES).slice().sort((a, b) => b.no - a.no);
  const ok = list.find((d) => d.status === 'succeeded');
  const last = ok || list[0];
  const lastTitle = ok ? `Đã gửi · ${ok.email}` : 'Chưa có lần gửi thành công';
  const lastSub = ok ? stampFull(ok.completedAt ?? ok.startedAt) : `Lần gần nhất: ${deliveryStatusLabel(last.status)} · ${stampFull(last.completedAt ?? last.startedAt)}`;
  const send = locked ? button('Đang gửi', { loading: true })
    : `<button type="button" class="t5-btn t5-btn--primary"${canSubmit ? '' : ' disabled'}>${icon('send')}<span>Gửi lại</span></button>`;
  return `<div class="t5fn t5sd"><h2>Gửi lại hóa đơn điện tử</h2><p class="t5sd-ctx">Hóa đơn 00000057 · #${esc(ORDER.number)}</p>
    <p class="t5sd-cap">Gửi đến</p><div class="t5sd-grp${locked ? ' is-locked' : ''}" role="radiogroup" aria-label="Gửi đến">${rc(!w.other, profile, 'Email của khách · Hồ sơ khách hàng')}${rc(!!w.other, 'Gửi đến email khác', 'Nhập email nhận cho lần gửi này')}</div>${other}
    <button type="button" class="t5sd-last"${locked ? ' disabled' : ''}><span class="t5sd-t"><small>${ok ? 'Gửi thành công gần nhất' : 'Lần gửi gần nhất'}</small><b>${esc(lastTitle)}</b><small>${esc(lastSub)}</small></span><span class="t5sd-more">Lịch sử${icon('chevronRight')}</span></button>
    <div class="t5fn-btns">${button('Hủy', { variant: 'secondary', disabled: locked })}${send}</div></div>`;
}

// ---------------------------------------------------------------- HD-13

/**
 * InvoiceDeliveryHistoryPage: VPageScaffold "Lịch sử gửi hóa đơn" + ←; đẩy bằng MaterialPageRoute từ sheet (ngoài GoRouter).
 * Có dữ liệu: ListView đệm 16: "Các lần gửi" 14 w700, khe 16, VCard (đệm dọc 8) các hàng [Column(tiêu đề bodyDefault w600 "<trạng thái> · <email>", khe 4,
 * "dd/MM/yyyy · HH:mm · <người>" bodySmall), badge] ngăn bởi Divider 1. Rỗng / lỗi: VEmptyState có viền giữa màn.
 */
export function einvoiceHistoryPage(v, kind) {
  let body = '';
  if (kind === 'loading') body = centerLoading();
  else if (kind === 'empty' || kind === 'error') {
    // 2026-12-04 soát iPhone: rỗng / lỗi cùng khung trang dòng thời gian (dòng ngữ cảnh hóa đơn) + VEmptyState như các màn khác;
    // lỗi không lặp tiêu đề ở mô tả.
    const es = kind === 'empty'
      ? emptyState({ header: [emptyMedia('inbox'), emptyTitle('Chưa gửi hóa đơn lần nào'), emptyDesc('Các lần gửi hóa đơn qua email sẽ hiện ở đây.')] })
      : emptyState({ tone: 'danger', header: [emptyMedia('circleX'), emptyTitle('Không tải được lịch sử gửi'), emptyDesc('Kiểm tra kết nối rồi thử lại.')], content: `${gap(8)}${button('Thử lại', { variant: 'tertiary' })}` });
    return `<div class="t5-page t5hy">${appBar('Lịch sử gửi hóa đơn', { back: true })}<div class="t5hy-scroll t5hy-scroll--empty"><div class="t5hy-ctx">Hóa đơn <b>00000057</b> · #${esc(ORDER.number)}</div>${es}</div></div>`;
  } else {
    // iPhone (chốt Impeccable Live 2026-12-04, "dòng thời gian" như Lịch sử đơn SG-09c `.t5hy-*`): "Hóa đơn 00000057 · #DH-…"; mỗi lần gửi một mốc —
    // chấm icon theo trạng thái (✓ xanh Đã gửi / ✕ đỏ Gửi lỗi / ! vàng Không xác định kết quả / ⟲ Đang gửi), dòng email, dòng "dd/MM/yyyy · HH:mm · người"; "Mới nhất ở trên.".
    const list = [...DELIVERIES].sort((a, b) => b.no - a.no);
    const rows = historyRows(DELIVERIES).map((r, k) => {
      const d = list[k];
      const last = k === list.length - 1;
      const cls = { succeeded: '', failed: ' is-danger', unknown: ' is-warn', processing: ' is-info' }[d.status];
      const ic = { succeeded: 'check', failed: 'close', unknown: 'alert', processing: 'history' }[d.status];
      return `<div class="t5hy-ev${cls}${last ? ' is-last' : ''}"><div class="t5hy-rail"><i class="t5hy-dot">${icon(ic)}</i>${last ? '' : '<i class="t5hy-line"></i>'}</div>
        <div class="t5hy-t"><div class="t5hy-top"><b>${esc(r.label)}</b></div><span class="t5hy-em">${esc(d.email)}</span><span class="t5hy-desc">${esc(r.meta)}</span></div></div>`;
    }).join('');
    return `<div class="t5-page t5hy">${appBar('Lịch sử gửi hóa đơn', { back: true })}<div class="t5hy-scroll"><div class="t5hy-ctx">Hóa đơn <b>00000057</b> · #${esc(ORDER.number)}</div><div class="t5hy-card">${rows}</div><p class="t5hy-note">Mới nhất ở trên.</p></div></div>`;
  }
  return scaffold({ appbar: appBar('Lịch sử gửi hóa đơn', { back: true }), body, placeWidth: v.width, windowWidth: v.width });
}

// ---------------------------------------------------------------- ghép ca

/** Tiêu đề sheet theo màn (cases.js id). */
export const SHEET_TITLES = {
  'hd-pre-issue': 'Hóa đơn điện tử', 'hd-confirm': 'Phát hành hóa đơn điện tử?', 'hd-post-issue': 'Hóa đơn điện tử',
  'hd-documents': 'Tài liệu hóa đơn điện tử', 'hd-send': 'Gửi hóa đơn điện tử', 'hd-resend': 'Gửi lại hóa đơn điện tử',
};

/**
 * Nội dung một ca sheet: { body, hd: trạng thái dòng HĐĐT trên trang nền, buyerNotReady, snack: chữ SnackBar | '' }.
 * HD-07 mở khi chưa phát hành (hoặc lỗi), HD-08 trước phát hành; HD-09…12 sau khi đã phát hành.
 */
export function sheetContent(screen, kind) {
  const hd = { 'hd-pre-issue': PRE[kind]?.failed ? 'failed' : 'notIssued', 'hd-confirm': 'notIssued' }[screen] ?? 'issued';
  const buyerNotReady = screen === 'hd-pre-issue' && !!PRE[kind]?.buyerNotReady;
  let body = '';
  let snack = '';
  switch (screen) {
    case 'hd-pre-issue': body = preIssueSheet(kind); break;
    case 'hd-confirm': body = confirmSheet(kind === 'mtt' ? 'mtt' : 'hsm'); break;
    case 'hd-post-issue': body = postIssueSheet(kind); break;
    case 'hd-documents': body = documentsSheet(kind); break;
    case 'hd-send': body = sendSheet(kind); snack = SEND[kind].snack || ''; break;
    case 'hd-resend': body = resendSheet(kind); break;
    default: break;
  }
  return { body, hd, buyerNotReady, snack };
}
