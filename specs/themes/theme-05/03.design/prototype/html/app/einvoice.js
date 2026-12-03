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
  appBar, badge, banner, button, centerLoading, emptyDesc, emptyState, emptyTitle, esc, field, fieldDesc, fieldError, gap, icon, iconBox, input, scaffold,
} from './ds.js';
import { money } from './data.js';
import { DETAIL_ORDERS } from './detail.js';

// ---------------------------------------------------------------- dữ liệu

/** Lịch sử gửi (InvoiceDeliveryItemDto): no, status processing|succeeded|failed|unknown, email, actor system|user, startedAt, completedAt. */
export const DELIVERIES = [
  { no: 1, status: 'succeeded', email: 'ketoan@thuyanphat.vn', actor: 'system', startedAt: new Date(2026, 9, 7, 14, 35), completedAt: new Date(2026, 9, 7, 14, 36) },
  { no: 2, status: 'failed', email: 'mua.hang@thuyanphat.vn', actor: 'user', startedAt: new Date(2026, 9, 8, 9, 2), completedAt: new Date(2026, 9, 8, 9, 3) },
  { no: 3, status: 'unknown', email: 'mua.hang@thuyanphat.vn', actor: 'user', startedAt: new Date(2026, 9, 8, 9, 10), completedAt: null },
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

/** PreIssueEInvoiceActionSheet: [banner lỗi] [cảnh báo người mua + link] + 3 mục: Phát hành / Kiểm tra & xem trước / Gửi hóa đơn (luôn tắt) + khe 8. */
export function preIssueSheet(kind) {
  const s = { previewLoading: false, buyerNotReady: false, showCorrection: true, previewEnabled: true, providerConnected: true, failed: false, ...PRE[kind] };
  const issueEnabled = s.providerConnected && !s.buyerNotReady && !s.previewLoading;
  const failBanner = s.failed ? `<div class="t5hd-block">${banner('error', 'Phát hành hóa đơn điện tử không thành công', safeFailureMessage(s.failureCode, s.lastFailureMessage))}</div>` : '';
  const buyer = s.buyerNotReady ? `<div class="t5hd-block">${banner('warning', 'Chưa đủ thông tin để phát hành', 'Khách hàng còn thiếu thông tin bắt buộc để phát hành hóa đơn.')}
    ${s.showCorrection ? `${gap(8)}<div>${button('Cập nhật thông tin khách hàng', { variant: 'link', cls: 't5hd-brand', disabled: s.previewLoading })}</div>` : ''}</div>` : '';
  return `${failBanner}${buyer}
    ${actionItem('receipt', 'Phát hành hóa đơn điện tử', s.buyerNotReady ? 'Cần bổ sung đủ thông tin' : 'Gửi phát hành qua MISA', { enabled: issueEnabled })}
    ${actionItem('eye', 'Kiểm tra & xem trước', 'Kiểm tra và mở bản xem trước từ MISA', { enabled: s.previewEnabled, loading: s.previewLoading })}
    ${actionItem('send', 'Gửi hóa đơn', 'Gửi qua email', { enabled: false, badgeHtml: hdBadge('Chưa gửi', 'neutral', { small: true }) })}
    ${gap(8)}`;
}

// ---------------------------------------------------------------- HD-08

/** IssueInvoiceConfirmationSheet: đệm 16 / 12 / 16 / 16; 2 dòng bodyDefault textSecondary (khe 4); khe 24; nút chính đầy ngang; khe 8; "Hủy" viền. */
export function confirmSheet(signingMethod = 'hsm') {
  const d = templateDisplay({ serial: 'C26TAA', symbol: '1C26TAA' }, signingMethod);
  return `<div class="t5hd-form"><p class="t5hd-body2">${esc(confirmLine1(ORDER_REF, money(ORDER.total)))}</p>${gap(4)}<p class="t5hd-body2">${esc(confirmLine2(d))}</p>
    ${gap(24)}${button('Phát hành hóa đơn điện tử', { full: true })}${gap(8)}${button('Hủy', { variant: 'secondary', full: true })}</div>`;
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
  const [dl, dt] = deliveryBadge(s.delivery);
  return `${actionItem('eye', 'Xem hóa đơn điện tử', 'Mở hóa đơn chính thức từ MISA', { loading: s.officialLoading })}
    ${actionItem('fileCheck', 'Tài liệu XML & PDF', 'Lưu bản PDF hoặc tệp XML', { enabled: actionsEnabled })}
    ${actionItem('send', 'Gửi hóa đơn', s.attention ? 'Lần gửi gần nhất cần được kiểm tra trong lịch sử gửi.' : 'Gửi qua email', { enabled: sendInteractive, badgeHtml: hdBadge(dl, dt) })}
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
  suggested: { email: 'ketoan@thuyanphat.vn', source: 'currentPartnerProfile' },
  'last-used': { email: 'mua.hang@thuyanphat.vn', source: 'lastSuccessfulPartnerDelivery' },
  empty: { email: '', source: null },
  invalid: { email: 'ketoan@thuyanphat', source: null, showError: true },
  submitting: { email: 'ketoan@thuyanphat.vn', source: 'currentPartnerProfile', submitting: true },
  locked: { email: 'ketoan@thuyanphat.vn', source: 'currentPartnerProfile', locked: true },
  'snack-error': { email: 'ketoan@thuyanphat.vn', source: 'currentPartnerProfile', snack: 'Không thể gửi hóa đơn lúc này. Vui lòng thử lại.' },
};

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
  default: { email: 'mua.hang@thuyanphat.vn', source: 'lastInvoiceDelivery' },
  'no-success': { email: 'mua.hang@thuyanphat.vn', source: 'lastInvoiceDelivery', history: 'failedOnly' },
  invalid: { email: 'mua.hang@', source: null, showError: true },
  submitting: { email: 'mua.hang@thuyanphat.vn', source: 'lastInvoiceDelivery', submitting: true },
};

export function resendSheet(kind) {
  const s = RESEND[kind];
  const history = s.history === 'failedOnly' ? DELIVERIES.filter((d) => d.status !== 'succeeded') : DELIVERIES;
  const summary = latestSummary(history);
  const footer = `${summary ? `<p class="t5hd-body2">${esc(summary)}</p>${gap(8)}` : ''}<div class="t5hd-centerrow">${button('Xem lịch sử gửi', { variant: 'link', disabled: !!s.submitting })}</div>`;
  return recipientForm(s, { footer });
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
  else if (kind === 'empty') {
    body = `<div class="t5hd-center">${emptyState({ fill: false, bg: 'surface', cls: 't5hd-empty', header: [iconBox({ ic: 'inbox', size: 64, iconSize: 28.16, radius: 16, cls: 't5-empty__media' }), emptyTitle('Chưa có lịch sử gửi hóa đơn.')] })}</div>`;
  } else if (kind === 'error') {
    body = `<div class="t5hd-center">${emptyState({
      fill: false, bg: 'surface', tone: 'danger', cls: 't5hd-empty',
      header: [iconBox({ ic: 'circleX', size: 64, iconSize: 28.16, radius: 16, cls: 't5-empty__media' }), emptyTitle('Không thể tải lịch sử gửi hóa đơn.'), emptyDesc('Không thể tải lịch sử gửi hóa đơn.')],
      content: `${gap(8)}${button('Thử lại', { variant: 'tertiary' })}`,
    })}</div>`;
  } else {
    const rows = historyRows(DELIVERIES).map((r) => `<div class="t5hd-hrow"><span class="t5hd-hrow__text"><b>${esc(r.title)}</b><span>${esc(r.meta)}</span></span>${hdBadge(r.label, r.tone)}</div>`).join('<hr class="t5-divider">');
    body = `<div class="t5hd-list"><h2 class="t5hd-h4b">Các lần gửi</h2>${gap(16)}<div class="t5-card t5hd-card8">${rows}</div></div>`;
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
    case 'hd-confirm': body = confirmSheet(kind === 'mtt' ? 'mtt' : kind === 'no-signing' ? null : 'hsm'); break;
    case 'hd-post-issue': body = postIssueSheet(kind); break;
    case 'hd-documents': body = documentsSheet(kind); break;
    case 'hd-send': body = sendSheet(kind); snack = SEND[kind].snack || ''; break;
    case 'hd-resend': body = resendSheet(kind); break;
    default: break;
  }
  return { body, hd, buyerNotReady, snack };
}
