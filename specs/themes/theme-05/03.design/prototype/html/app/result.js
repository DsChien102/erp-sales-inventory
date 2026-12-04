// SG-07 Kết quả bán hàng (/sales/result/:orderId) + sheet "Phiếu bán hàng"; SG-16 Xem trước phiếu bán hàng (/sales/orders/:id/preview).
// Nguồn Dart (apps/erp/lib/features/sales/presentation/):
//   pages/{sales_transaction_result_page, sales_result_invalid_entry_page}.dart, widgets/{sales_transaction_result_body, sales_result_header_card,
//   sales_result_customer_card, sales_result_partial_banner, sales_result_payment_summary_card, sales_result_documents_section,
//   sales_receipt_entry_card, sales_einvoice_entry_card, sales_entry_row, sales_result_loading_view, sales_result_failure_view,
//   sales_transaction_result_action_bar, sales_result_receipt_sheet, sales_document_action_sheet}.dart;
//   pages/{sales_order_slip_preview_page, sales_receipt_preview_page}.dart, support/sales_receipt_pdf_generator.dart.
//   HD-06: features/einvoice/presentation/widgets/order_einvoice_row.dart — các trạng thái + sheet HĐĐT vẽ ở prototype Theme 8 (đợt 2).
// Key Dart dùng "sg06" cho màn này (đánh số cũ); TH-05 / CHECKLIST gọi là SG-07.
import {
  appBar, badge, banner, button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, icon, scaffold, toast,
} from './ds.js';
import { money } from './data.js';

/** SalesResultHeaderCard._metaText: phương thức theo đơn gốc: cả hai → "Tiền mặt + chuyển khoản"; chỉ CK / chỉ mặt; không gì → "Chưa thanh toán". */
export function methodText({ cash = 0, bank = 0 }) {
  if (cash > 0 && bank > 0) return 'Tiền mặt + chuyển khoản';
  if (bank > 0) return 'Chuyển khoản';
  if (cash > 0) return 'Tiền mặt';
  return 'Chưa thanh toán';
}

const BASE = { number: 'DH-000130', at: '22/11/2026 · 10:32', customer: { name: 'Nguyễn Văn Hùng', phone: '0912345678' }, total: 441000, cash: 441000, bank: 0, due: null, hd: 'notIssued', receipt: 'idle' };
const RESULT = {
  paid: {},
  debt: { cash: 220500, due: '30/11/2026' },
  change: { cash: 500000 },
  unpaid: { cash: 0, due: '05/12/2026' },
  mixed: { total: 4850000, cash: 2000000, bank: 2850000 },
  'walk-in': { customer: null },
  syncing: { number: null, at: null },
  partial: { partial: true },
  'receipt-generating': { receipt: 'generating' },
  'receipt-error': { receipt: 'error' },
  'hd-fallback': { hd: 'fallback' },
  'hd-buyer': { hd: 'notIssued', buyerNotReady: true, customer: { name: 'Công ty CP Dược Thú y Sài Gòn', phone: null } },
};
export const resultState = (state) => ({ ...BASE, ...(RESULT[state] || {}) });

const HD_BADGE = { notIssued: ['Chưa phát hành', 'neutral'] };
/** Chữ cái đầu (2 từ cuối) cho ô tròn khách. */
const initials = (name) => name.trim().split(/\s+/).slice(-2).map((w) => w[0]).join('').toUpperCase();

/**
 * SG-07 iPhone (chốt Impeccable Live 2026-12-04, "dải xác nhận + phiếu thu"). Thân cuộn lề 16, khe trên 12:
 * dải xanh nhạt viền xanh: ✓ tròn 36 nền xanh đậm + "Đã hoàn tất đơn" 17 w700 xanh / "<số đơn> · <ngày giờ>" + nút viên "Chi tiết";
 * [banner đồng bộ một phần / lỗi phiếu]; khung phiếu: hàng khách (ô tròn chữ cái đầu / Khách lẻ icon người) ┄ Tổng đơn (17 w700),
 * từng phương thức đã trả (Tiền mặt / Chuyển khoản — chỉ dòng > 0), Đã thanh toán, [Tiền thừa], [Còn phải thu vàng], [Hẹn thanh toán];
 * "Chứng từ & hóa đơn" + "Xem phiếu" chữ xanh bên phải; 2 ô "In phiếu" | "Gửi phiếu" (đang tạo → mờ + "Đang tạo phiếu…"; lỗi → 1 hàng "Tạo lại phiếu bán hàng");
 * hàng HĐĐT (icon nền xanh nhạt, badge, ›).
 */
function resultBody(r) {
  const cust = r.customer;
  const paid = r.cash + r.bank;
  const out = r.total > paid ? r.total - paid : 0;
  const change = paid > r.total ? paid - r.total : 0;
  const line = (l, v, cls = '') => `<div class="t5rs-l${cls}"><span>${esc(l)}</span><b>${esc(v)}</b></div>`;
  const chev = `<i class="t5rs-chev">${icon('chevronRight')}</i>`;
  const av = cust ? `<span class="t5rs-av">${esc(initials(cust.name))}</span>` : `<span class="t5rs-av is-walk">${icon('user')}</span>`;
  const meta = `${r.number || 'Đang đồng bộ'}${r.at ? ` · ${r.at}` : ''}`;
  const hdSub = r.hd === 'fallback' ? 'Quản lý hóa đơn' : (r.buyerNotReady ? 'Chưa đủ thông tin' : 'Quản lý HĐĐT');
  const hdBadge = r.hd === 'fallback' ? badge('Chưa tải được', { tone: 'warning' }) : badge(HD_BADGE[r.hd][0], { tone: HD_BADGE[r.hd][1] });
  let receipt;
  if (r.receipt === 'error') {
    receipt = `<div class="t5rs-grp"><button type="button" class="t5rs-row"><i class="t5rs-ic">${icon('receiptText')}</i><span class="t5rs-t"><b>Tạo lại phiếu bán hàng</b><span>Không thể tạo phiếu, hãy thử lại</span></span>${chev}</button></div>`;
  } else {
    const busy = r.receipt === 'generating';
    const tile = (ic, t, sub) => `<button type="button" class="t5rs-tile"${busy ? ' disabled' : ''}>${busy ? '<span class="t5-spin t5-spin--18"></span>' : icon(ic)}<b>${t}</b><span>${busy ? 'Đang tạo phiếu…' : sub}</span></button>`;
    receipt = `<div class="t5rs-tiles">${tile('printer', 'In phiếu', 'Phiếu bán hàng')}${tile('share', 'Gửi phiếu', 'Qua ứng dụng khác')}</div>`;
  }
  return `<div class="t5rs-scroll">
    <div class="t5rs-ok"><span class="t5rs-okic">${icon('check')}</span><span class="t5rs-t"><b>Đã hoàn tất đơn</b><span>${esc(meta)}</span></span><button type="button" class="t5rs-det">Chi tiết</button></div>
    ${r.partial ? banner('warning', 'Một số dữ liệu liên quan đang chờ đồng bộ. Đơn hàng vẫn đã hoàn tất.') : ''}
    ${r.receipt === 'error' ? banner('warning', 'Đơn hàng đã hoàn tất. Chưa thể tạo phiếu bán hàng. Không thanh toán hoặc tạo lại đơn.') : ''}
    <div class="t5rs-rcpt"><div class="t5rs-cust">${av}<span class="t5rs-t"><b>${esc(cust ? cust.name : 'Khách lẻ')}</b><span>${esc(cust && cust.phone ? cust.phone : 'Không có số điện thoại')}</span></span></div><hr>
      ${line('Tổng đơn', money(r.total), ' is-total')}${r.cash > 0 ? line('Tiền mặt', money(r.cash)) : ''}${r.bank > 0 ? line('Chuyển khoản', money(r.bank)) : ''}
      ${line('Đã thanh toán', money(paid))}${change > 0 ? line('Tiền thừa', money(change)) : ''}${out > 0 ? line('Còn phải thu', money(out), ' is-warn') : ''}${r.due ? line('Hẹn thanh toán', r.due) : ''}</div>
    <div class="t5rs-cap"><span>Chứng từ &amp; hóa đơn</span>${r.receipt === 'idle' ? '<button type="button">Xem phiếu</button>' : ''}</div>
    ${receipt}
    <div class="t5rs-grp"><button type="button" class="t5rs-row"><i class="t5rs-ic">${icon('fileCheck')}</i><span class="t5rs-t"><b>Hóa đơn điện tử</b><span${r.buyerNotReady ? ' class="t5-text-warning"' : ''}>${hdSub}</span></span>${hdBadge}${chev}</button></div>
  </div>`;
}

/** Thanh đáy: "Về trang chủ" (viền xanh) | "Tạo đơn mới" (xanh), 48, tỉ lệ 1 : 1.6; lỗi tải → nút 2 "Thử tải lại" nền đỏ. */
const actionBar = (failure) => `<footer class="t5rs-foot">${button('Về trang chủ', { variant: 'secondary', full: true, cls: 't5-btn--sec-success' })}${button(failure ? 'Thử tải lại' : 'Tạo đơn mới', { full: true, tone: failure ? 'danger' : '' })}</footer>`;

/** "Kết quả bán hàng" iPhone — app bar không ←; thân resultBody; đang tải / lỗi giữ khối giữa màn. */
export function resultPage(state, v, { toastHtml = '' } = {}) {
  let body;
  const failure = state === 'failure';
  if (state === 'loading') body = `<div class="t5-center t5-center--col"><span class="t5-spin t5-spin--40"></span>${gap(16)}<p class="t5-bodyp">Đang tải kết quả bán hàng...</p></div>`;
  else if (failure) {
    body = emptyState({ header: [emptyMedia('close'), emptyTitle('Không tải được chi tiết kết quả'), emptyDesc('Đơn đã được tạo. Thử tải lại và không thanh toán lại.')], tone: 'danger', content: `${gap(8)}${button('Thử tải lại', { variant: 'tertiary' })}`, cls: 't5-empty--media56' });
  } else body = resultBody(resultState(state));
  return `<div class="t5-page t5rs">${appBar('Kết quả bán hàng')}<div class="t5rs-body">${body}</div>${actionBar(failure)}${toastHtml}</div>`;
}

/** Thanh đáy = 1 + 12 + 48 + 12 = 73 (+ 34 iPhone). */
export const resultToast = (v, type, title, message) => toast(type, title, message, { bottom: 14 + 73 + (v.device === 'iphone' ? 34 : 0) });

/**
 * showSalesDocumentActionSheet: showVBottomSheet CÓ tiêu đề ("Phiếu bán hàng" H3 w700 + VDivider); đệm 16 / 12; 3 thẻ VCard đệm 16:
 * icon 22 + khe 12 + (tiêu đề w600 / khe 4 / phụ bodySmall) + khe 8 + › 20; khe 8 giữa + 8 cuối.
 */
const RECEIPT_COPY = [['Xem phiếu', 'Kiểm tra phiếu trước khi in hoặc gửi'], ['In phiếu', 'Chọn máy in và số bản cần in'], ['Chia sẻ phiếu', 'Gửi qua ứng dụng khác']];
/** SalesDocumentActionSheetCopy của phiếu đổi/trả (showSalesReturnExchangeSlipSheet). */
export const RETURN_SLIP_COPY = [['Xem trước phiếu', 'Kiểm tra nội dung trước khi in hoặc chia sẻ'], ['In phiếu', 'In phiếu đổi/trả cho khách'], ['Chia sẻ phiếu', 'Gửi qua ứng dụng khác']];
/**
 * iPhone (chốt Impeccable Live 2026-12-04, "danh sách nhóm"): tiêu đề 20 w700 + dòng phụ số phiếu; khối r12 ba hàng 60
 * (icon 32 nền xanh nhạt, tên 15 w600 / câu phụ xám, ›; vạch ngăn thụt sau icon); không nút Đóng (vuốt / chạm nền để đóng). Dùng chung phiếu bán hàng + phiếu đổi/trả.
 */
export function receiptActionSheet(copy = RECEIPT_COPY, { title = 'Phiếu bán hàng', sub = 'PBH-000130 · Đơn DH-000130' } = {}) {
  const row = (ic, [t, s]) => `<button type="button" class="t5ra-row"><i>${icon(ic)}</i><span><b>${esc(t)}</b><small>${esc(s)}</small></span>${icon('chevronRight')}</button>`;
  return `<div class="t5ra"><h2>${esc(title)}</h2>${sub ? `<p class="t5ra-sub">${esc(sub)}</p>` : ''}<div class="t5ra-grp">${row('eye', copy[0])}${row('printer', copy[1])}${row('share', copy[2])}</div></div>`;
}

// ---------------------------------------------------------------- SG-16 phiếu bán hàng (PDF A5)

const RECEIPT_LINES = [
  { name: 'Amoxicillin 500mg', qty: 2, unit: 'Hộp', price: 125000, total: 250000 },
  { name: 'Pate cho mèo vị cá ngừ 85g', qty: 6, unit: 'Lon', price: 18000, total: 96000, discounted: 16000 },
  { name: 'Dầu tắm trị ve rận cho chó mèo 250ml', qty: 1, unit: 'Chai', price: 95000, total: 95000 },
];

/** Các dòng tổng của phiếu (SalesReceiptPdfGenerator): Tiền hàng, Giảm giá, [Tổng đơn nền xanh], dòng thanh toán theo phương thức, Còn phải thu (đậm), [Hạn thu], [Công nợ phát sinh từ đơn]. */
export function receiptDoc(kind = 'paid') {
  const debt = kind === 'debt';
  const walkIn = kind === 'walk-in';
  return {
    store: 'MOSAIC RETAIL DEMO', storeCode: 'CH-01', no: 'PBH-000130', order: 'DH-000130', soldAt: '22/11/2026 · 10:32',
    customer: walkIn ? null : { name: 'Nguyễn Văn Hùng', phone: '0912345678' },
    lines: RECEIPT_LINES, subtotal: 453000, discount: 12000, total: 441000,
    payments: debt ? [['Tiền mặt', 220500]] : [['Tiền mặt', 441000]],
    outstanding: debt ? 220500 : 0, due: debt ? '30/11/2026' : null,
  };
}

/**
 * Trang A5 (419,5 × 595,3 pt), lề 10, khung trắng đệm 14 bo 16 (trắng trên trắng, không thấy). Đầu: ô "V45" 44 nền #1F7A36 (logo cố định, không phải tên app),
 * tên cửa hàng IN HOA 12 đậm + mã 10 xám canh phải; gạch. "PHIẾU BÁN HÀNG" 16 đậm giữa; "PBH-…  ·  Đơn DH-…" mono 10 xám.
 * Hàng nhãn 10,5 xám | giá trị (có chữ số → mono). Dòng hàng: tên 10,5 đậm; "2 Hộp × 125.000đ" mono 9,5 (có giảm: giá gốc gạch + giá sau giảm đậm); thành tiền mono đậm.
 * "Tổng đơn" nền #E8F6EC bo 6. "Còn phải thu" đậm; có khách → thêm "Công nợ phát sinh từ đơn" (lặp số còn phải thu). Cuối: "Cám ơn quý khách!" + "Phiếu bán hàng nội bộ — không phải hóa đơn điện tử".
 */
export function receiptPaper(d) {
  const row = (l, val, bold = false) => `<div class="t5-pdf__row${bold ? ' is-bold' : ''}"><span>${esc(l)}</span><b class="${/[0-9]/.test(val) ? 'is-mono' : ''}">${esc(val)}</b></div>`;
  const lines = d.lines.map((l) => `<div class="t5-pdf__line"><div><b>${esc(l.name)}</b><span>${l.discounted
    ? `${l.qty} ${esc(l.unit)} × <s>${esc(money(l.price))}</s> <strong>${esc(money(l.discounted))}</strong>`
    : `${l.qty} ${esc(l.unit)} × ${esc(money(l.price))}`}</span></div><em>${esc(money(l.total))}</em></div>`).join('<i class="t5-pdf__g6"></i>');
  return `<div class="t5-pdf__page"><div class="t5-pdf__box">
    <div class="t5-pdf__head"><span class="t5-pdf__logo">V45</span><div><b>${esc(d.store)}</b><span>${esc(d.storeCode)}</span></div></div><i class="t5-pdf__g6"></i><hr class="t5-pdf__hr">
    <i class="t5-pdf__g6"></i><p class="t5-pdf__title">PHIẾU BÁN HÀNG</p><p class="t5-pdf__no">${esc(d.no)}  ·  Đơn ${esc(d.order)}</p><i class="t5-pdf__g8"></i>
    ${row('Ngày bán', d.soldAt)}${d.customer ? `${row('Khách hàng', d.customer.name)}${d.customer.phone ? row('Số điện thoại', d.customer.phone) : ''}` : ''}
    <i class="t5-pdf__g6"></i><hr class="t5-pdf__hr"><i class="t5-pdf__g6"></i>${lines}<i class="t5-pdf__g6"></i><hr class="t5-pdf__hr"><i class="t5-pdf__g6"></i>
    ${row('Tiền hàng', money(d.subtotal))}${row('Giảm giá', money(d.discount))}<i class="t5-pdf__g2"></i>
    <div class="t5-pdf__total"><span>Tổng đơn</span><b>${esc(money(d.total))}</b></div><i class="t5-pdf__g6"></i>
    ${d.payments.map(([l, a]) => row(l, money(a))).join('')}${row('Còn phải thu', money(d.outstanding), true)}${d.due ? row('Hạn thu', d.due) : ''}
    ${d.customer ? `<i class="t5-pdf__g6"></i><hr class="t5-pdf__hr"><i class="t5-pdf__g6"></i>${row('Công nợ phát sinh từ đơn', money(d.outstanding))}` : ''}
    <i class="t5-pdf__g8"></i><hr class="t5-pdf__hr"><i class="t5-pdf__g6"></i><p class="t5-pdf__thanks">Cám ơn quý khách!</p><p class="t5-pdf__note">Phiếu bán hàng nội bộ — không phải hóa đơn điện tử</p>
  </div></div>`;
}

/**
 * SG-16 iPhone (chốt Impeccable Live 2026-12-04, "thanh đáy"): app bar ← + "Phiếu bán hàng" 17 w700 / "PBH-000130 · Đơn DH-000130" (bỏ 2 icon trơn);
 * thân: trang A5 350 có bóng trên nền xám neutral-100; thanh đáy 48 tỉ lệ 1 : 1.6 "Chia sẻ" (viền) | "In phiếu" (xanh), icon + chữ.
 * Đang tạo PDF → vòng 40 + câu, hai nút mờ. Thiếu dữ liệu → câu giữa màn, không dòng phụ, không thanh đáy.
 */
export function receiptPreviewPage(state, v) {
  const d = receiptDoc(state);
  const bar = (sub) => `<header class="t5rp-bar"><button type="button" class="t5-appbar__back" aria-label="Quay lại">${icon('chevronLeft')}</button><span class="t5rp-t"><b>Phiếu bán hàng</b>${sub ? `<span>${esc(sub)}</span>` : ''}</span></header>`;
  if (state === 'invalid') {
    // 2026-12-04 soát iPhone: VEmptyState giữa màn thay câu trơn.
    return `<div class="t5-page t5rp">${bar('')}${emptyState({ header: [emptyMedia('fileText'), emptyTitle('Không xem trước được phiếu'), emptyDesc('Thiếu dữ liệu phiếu bán hàng hợp lệ.')], content: `${gap(8)}${button('Quay lại', { variant: 'secondary' })}` })}</div>`;
  }
  const busy = state === 'loading';
  let body;
  if (busy) body = `<div class="t5-center t5-center--col"><span class="t5-spin t5-spin--40"></span>${gap(8)}<p class="t5-small">Đang tạo bản xem trước PDF...</p></div>`;
  else {
    const pageW = Math.min(700, v.width - 40);
    const scale = pageW / 419.53;
    body = `<div class="t5rp-view"><div class="t5-pdfview__slot" style="width:${pageW}px;height:${Math.round(595.28 * scale)}px"><div class="t5-pdf" style="transform:scale(${scale.toFixed(4)})">${receiptPaper(d)}</div></div></div>`;
  }
  const dis = busy ? ' disabled' : '';
  return `<div class="t5-page t5rp">${bar(`${d.no} · Đơn ${d.order}`)}${body}
    <footer class="t5rp-foot"><button type="button" class="t5-btn t5-btn--secondary"${dis}><span>${icon('share')} Chia sẻ</span></button><button type="button" class="t5-btn t5-btn--primary"${dis}><span>${icon('printer')} In phiếu</span></button></footer></div>`;
}
