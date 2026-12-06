// SG-09 Chi tiết đơn hàng (/sales/orders/:orderId — GoRoute cấp gốc, NGOÀI khung) + sheet "Thao tác" + SG-10 Hủy đơn (sheet).
// Nguồn Dart (apps/erp/lib/features/sales/presentation/):
//   pages/sales_order_detail_page.dart, widgets/{sales_order_detail_body, sales_detail_header_card, sales_detail_action_bar,
//   sales_order_detail_cancel_reason_card, sales_order_detail_payment_summary_card, sales_order_detail_products_section,
//   sales_order_detail_grouped_surface, sales_order_detail_documents_section, sales_order_detail_returns_section,
//   sales_order_detail_history_entry, sales_order_detail_error_state, sales_receipt_entry_card, sales_entry_row,
//   sales_amount_highlight_row, sales_order_actions_sheet, sales_order_cancel_sheet}.dart,
//   support/sales_order_detail_mapper.dart (ngày giờ, nhãn), models/sales_order_settlement/sales_order_payment_vm.dart (DisplayData),
//   logic/{sales_order_detail_post_sale_actions, sales_post_sale_error_messages}.dart (câu lỗi).
//   HD-06: OrderEInvoiceSection → features/einvoice/presentation/widgets/order_einvoice_row.dart — trạng thái + sheet HĐĐT vẽ ở prototype Theme 8 đợt 2.
// Key Dart dùng "sg08" cho màn này (đánh số cũ); TH-05 / CHECKLIST gọi là SG-09.
import {
  appBar, badge, button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, icon, scaffold, toast,
} from './ds.js';
import { money } from './data.js';

const LINES = [
  { name: 'Amoxicillin 500mg', unit: 'Hộp', qty: 2, price: 125000, total: 250000 },
  { name: 'Pate cho mèo vị cá ngừ 85g', unit: 'Lon', qty: 6, price: 16000, original: 18000, total: 96000 },
  { name: 'Dầu tắm trị ve rận cho chó mèo 250ml', unit: 'Chai', qty: 1, price: 95000, total: 95000 },
];

/** Đơn mẫu: o1 = đơn SG-07 / SG-16 (DH-000130, trả đủ tiền mặt); o2 = bán nợ toàn bộ (huỷ được); o5 = đơn đã huỷ. */
export const DETAIL_ORDERS = {
  o1: { number: 'DH-000130', at: '22/11/2026 10:32', customer: 'Nguyễn Văn Hùng', phone: '0912345678', customerId: 'c2', total: 441000, paid: 441000, outstanding: 0, lines: LINES },
  o2: { number: 'DH-000129', at: '22/11/2026 09:48', customer: 'Trần Thị Mai', phone: '0987654321', customerId: 'c4', total: 441000, paid: 0, outstanding: 441000, lines: LINES },
  // Rà luồng 2026-12-06: nền của hộp SG-09b web "Trả một phần" / "Có cấn trừ" phải là đúng đơn trong hộp.
  o3: {
    number: 'DH-000128', at: '21/11/2026 17:40', customer: 'Công ty TNHH Thú y An Phát', phone: '0283 822 4567', customerId: 'c1', total: 2350000, paid: 1500000, outstanding: 850000,
    lines: [
      { name: 'Amoxicillin 500mg', unit: 'Hộp', qty: 10, price: 125000, total: 1250000 },
      { name: 'Dầu tắm trị ve rận cho chó mèo 250ml', unit: 'Chai', qty: 10, price: 95000, total: 950000 },
      { name: 'Pate cho mèo vị cá ngừ 85g', unit: 'Lon', qty: 10, price: 15000, original: 18000, total: 150000 },
    ],
  },
  o2offset: { number: 'DH-000129', at: '22/11/2026 09:48', customer: 'Trần Thị Mai', phone: '0987654321', customerId: 'c4', total: 441000, paid: 120000, outstanding: 321000, lines: LINES },
  walkIn: { number: 'DH-000127', at: '21/11/2026 16:05', customer: 'Khách lẻ', phone: '', customerId: null, total: 125000, paid: 125000, outstanding: 0, lines: [{ name: 'Amoxicillin 500mg', unit: 'Hộp', qty: 1, price: 125000, total: 125000 }] },
  o5: {
    // Rà luồng 2026-12-06: khớp dòng DH-000126 ở danh sách (6.840.000đ, Đại lý Minh Tâm); đơn đã huỷ → Còn phải thu 0đ (BR-36 đảo công nợ).
    number: 'DH-000126', at: '21/11/2026 11:20', customer: 'Đại lý Thuốc thú y Minh Tâm', phone: '0905112233', customerId: 'c3', total: 6840000, paid: 0, outstanding: 0,
    lines: [
      { name: 'Amoxicillin 500mg', unit: 'Hộp', qty: 24, price: 125000, total: 3000000 },
      { name: 'Dầu tắm trị ve rận cho chó mèo 250ml', unit: 'Chai', qty: 24, price: 95000, total: 2280000 },
      { name: 'Pate cho mèo vị cá ngừ 85g', unit: 'Lon', qty: 104, price: 15000, original: 18000, total: 1560000 },
    ],
    cancelled: true, cancel: { reason: 'Khách đặt nhầm, sẽ lên đơn mới', by: 'Phạm Thu Hà', at: '21/11/2026 15:40' },
  },
};

/** Sau đổi/trả (o1 trả 1 chai dầu tắm 95.000): dòng hiện giữ = đơn giá áp × số còn giữ; phiếu DT-000012. */
export const RETURN_SLIPS = [{ id: 'r1', number: 'DT-000012', type: 'Đổi/trả', at: '24/11/2026 09:15', status: 'Hoàn tất', diff: -95000 }];
/**
 * Rà luồng 2026-12-06 (người dùng chốt): DH-000130 có HAI phiếu (khớp SG-09d) — DT-000012 trả 1 chai dầu tắm (−95.000),
 * DT-000014 trả 1 hộp Amoxicillin đổi 1 tuýp Frontline (+23.000). Dòng "Phiếu đổi/trả": "2 phiếu · Mới nhất 26/11".
 * Sau đổi/trả: Amoxicillin 1 + Pate 6 + Frontline 1 = 369.000đ; đã thu 441.000 − 95.000 + 23.000 = 369.000đ.
 */
export const ORDER_RETURN_SLIPS = [{ id: 'r2', number: 'DT-000014', type: 'Đổi/trả', at: '26/11/2026 14:02', status: 'Hoàn tất', diff: 23000 }, ...RETURN_SLIPS];
export const RETURN_NET = ORDER_RETURN_SLIPS.reduce((t, r) => t + r.diff, 0);
export const CURRENT_LINES = [
  { ...LINES[0], qty: 1, total: 125000 },
  { ...LINES[1] },
  { name: 'Frontline Plus cho chó 10–20kg', unit: 'Tuýp', qty: 1, price: 148000, total: 148000 },
];
export const returnsSummary = (returns) => `${returns.length} phiếu · Mới nhất ${returns[0].at.slice(0, 5)}`;

/** _resolveProductIcon: đơn vị chứa "chai" / "lọ" / "lo" / "ống" / "ong" / "tuýp" / "tuyp" → tag; còn lại → inventory (Lucide box). "Lon" chứa "lo" → tag. */
export function productIcon(unitName) {
  const u = unitName.trim().toLowerCase();
  return ['chai', 'lọ', 'lo', 'ống', 'ong', 'tuýp', 'tuyp'].some((k) => u.includes(k)) ? 'tag' : 'box';
}

/** _diffText: > 0 "Khách trả thêm …"; < 0 "Hoàn lại …"; 0 "Không chênh lệch". */
export function diffText(amount) {
  if (amount > 0) return `Khách trả thêm ${money(amount)}`;
  if (amount < 0) return `Hoàn lại ${money(-amount)}`;
  return 'Không chênh lệch';
}

/**
 * Ảnh hưởng huỷ: "Hoàn lại <tổng số lượng> đơn vị · <số dòng> mặt hàng" (rà luồng 2026-12-06 — Flutter ghi "9 mặt hàng" cho 3 mặt hàng);
 * "Giảm <tổng đơn>" (không phải còn phải thu).
 */
export function cancelImpact(order) {
  const qty = order.lines.reduce((s, l) => s + l.qty, 0);
  return { stock: `Hoàn lại ${qty} đơn vị · ${order.lines.length} mặt hàng`, debt: `Giảm ${money(order.total)}`, qty, items: order.lines.length };
}

/** Lý do huỷ chọn nhanh (rà luồng 2026-12-06): ô chữ chỉ hiện khi chọn "Lý do khác". */
export const CANCEL_REASONS = ['Khách yêu cầu hủy', 'Tạo trùng đơn', 'Lý do khác'];
const reasonChips = (sel, dis) => `<div class="t5hz-chips" role="radiogroup" aria-label="Lý do hủy">${CANCEL_REASONS.map((r, i) => `<button type="button" role="radio" aria-checked="${i === sel}" class="t5hz-chip${i === sel ? ' is-on' : ''}"${dis}>${r}</button>`).join('')}</div>`;
/** reason: '' = chưa chọn; một trong CANCEL_REASONS (trừ "Lý do khác") = chọn chip; chuỗi khác = "Lý do khác" + ô chữ. */
export function cancelReasonUi(reason) {
  if (!reason) return { sel: -1, other: false, text: '' };
  const i = CANCEL_REASONS.indexOf(reason);
  if (i >= 0 && i < 2) return { sel: i, other: false, text: '' };
  return { sel: 2, other: true, text: reason === 'Lý do khác' ? '' : reason };
}

/** Thẻ "Lý do hủy": "<người> · <thời gian>" bỏ phần rỗng. */
export const cancelSubtitle = (c) => [c.by.trim(), c.at].filter(Boolean).join(' · ');

// ---------------------------------------------------------------- khối (iPhone — chốt Impeccable Live 2026-12-04, "giống Kết quả bán hàng", bản gọn)

const chev = () => `<i class="t5dt-chev">${icon('chevronRight')}</i>`;
const initials = (name) => { const w = name.trim().split(/\s+/); return (w.length > 1 ? w[0][0] + w[w.length - 1][0] : w[0][0]).toUpperCase(); }; // tên đầu + tên cuối (rà luồng 2026-12-06)

/** Dòng đầu: số đơn 20 w700 + nhãn "Hoàn tất" (xanh) | "Đã hủy" (đỏ) + ngày giờ "dd/MM/yyyy · HH:mm" bên phải. */
const band = (o) => `<div class="t5dt-band"><span class="t5dt-no">${esc(o.number)}</span><span class="t5dt-tag ${o.cancelled ? 'is-danger' : 'is-ok'}">${o.cancelled ? 'Đã hủy' : 'Hoàn tất'}</span><span class="t5dt-at">${esc(o.at.replace(' ', ' · '))}</span></div>`;

/** Khối nội dung phụ: vòng 18 + chữ / tiêu đề + câu + [Thử lại]. */
const loadingLine = (text) => `<div class="t5dt-msg"><span class="t5-spin t5-spin--18"></span><span>${esc(text)}</span></div>`;
const messageLine = (text, retry) => `<div class="t5dt-msg"><span>${esc(text)}</span>${retry ? button('Thử lại', { variant: 'tertiary', size: 'small' }) : ''}</div>`;

/**
 * Khung phiếu: hàng khách (ô tròn chữ cái đầu 36 / Khách lẻ icon người; có hồ sơ → nút viên "Công nợ ›" thay dòng "Xem công nợ của khách");
 * ┄ Tổng đơn (16 w700), Đã thanh toán, Còn phải thu (> 0 → vàng); link "Chi tiết thanh toán & công nợ ›" (SG-09b).
 * Khối thanh toán đang tải / lỗi / đồng bộ / không quyền → một dòng thông báo thay 3 dòng tiền. Đơn huỷ → số tiền xám, không link.
 */
function summaryCard(o, kind, d) {
  const walk = !o.customerId;
  const av = walk ? `<span class="t5dt-av is-walk">${icon('user')}</span>` : `<span class="t5dt-av">${esc(initials(o.customer))}</span>`;
  const cust = `<div class="t5dt-cust">${av}<span class="t5dt-t"><b>${esc(o.customer)}</b><span>${esc(o.phone || 'Không có số điện thoại')}</span></span>${walk ? '' : '<button type="button" class="t5dt-mini">Công nợ ›</button>'}</div>`;
  let money3;
  if (kind === 'loading') money3 = loadingLine('Đang tải thanh toán & công nợ…');
  else if (kind === 'blocked') money3 = `<div class="t5dt-l is-total"><span>Tổng đơn</span><b>${esc(money(d.total))}</b></div>${messageLine('Bạn không có quyền xem thanh toán của đơn này.', false)}`;
  else if (kind === 'pending') money3 = `<div class="t5dt-l is-total"><span>Tổng đơn</span><b>${esc(money(d.total))}</b></div>${messageLine('Thanh toán đang đồng bộ. Thử lại sau.', true)}`;
  else if (kind === 'error') money3 = `<div class="t5dt-l is-total"><span>Tổng đơn</span><b>${esc(money(d.total))}</b></div>${messageLine('Không tải được thanh toán & công nợ.', true)}`;
  else {
    money3 = `<div class="t5dt-l is-total"><span>Tổng đơn</span><b>${esc(money(d.total))}</b></div><div class="t5dt-l"><span>Đã thanh toán</span><b>${esc(money(d.paid))}</b></div>
      <div class="t5dt-l${d.outstanding > 0 && !o.cancelled ? ' is-warn' : ''}"><span>Còn phải thu</span><b>${esc(money(d.outstanding))}</b></div>
      ${o.cancelled ? '' : `<button type="button" class="t5dt-link">Chi tiết thanh toán &amp; công nợ ${icon('chevronRight')}</button>`}`;
  }
  return `<div class="t5dt-card${o.cancelled ? ' is-off' : ''}">${cust}<hr>${money3}</div>`;
}

/** "Lý do hủy" (khối viền đỏ nhạt): lý do w600 / "<người> · <thời gian>"; đang đồng bộ / lỗi / đang tải. Lý do rỗng → không hiện (y Flutter). */
function cancelReasonCard(kind, c) {
  let content;
  if (kind === 'loading') content = loadingLine('Đang tải kết quả hủy đơn…');
  else if (kind === 'pending') content = '<p class="t5dt-sub">Đang cập nhật kết quả hủy đơn...</p>';
  else if (kind === 'error') content = messageLine('Không tải được kết quả hủy đơn.', true);
  else content = `<p class="t5dt-reason">${esc(c.reason)}</p><p class="t5dt-sub">${esc(cancelSubtitle(c))}</p>`;
  return `<div class="t5dt-cancel"><p class="t5dt-ctitle">Lý do hủy</p>${content}</div>`;
}

/** Sản phẩm: hàng phẳng 2 dòng trong khối — tên 13 w600 / "2 Hộp × giá" (có giảm: giá gốc gạch) | thành tiền w700. */
function productRow(l) {
  const price = l.original ? `<s>${esc(money(l.original))}</s> ${esc(money(l.price))}` : esc(money(l.price));
  return `<div class="t5dt-prod"><span class="t5dt-pt"><b>${esc(l.name)}</b><span>${esc(`${l.qty} ${l.unit} ×`)} ${price}</span></span><em>${esc(money(l.total))}</em></div>`;
}

/** Hàng chứng từ: icon 30 nền xanh nhạt + tên 13 w600 / phụ 12 + [badge] + ›. */
const docRow = (ic, title, sub, extra = '', subCls = '') => `<button type="button" class="t5dt-row"><i class="t5dt-ic">${icon(ic)}</i><span class="t5dt-t"><b>${esc(title)}</b><span${subCls ? ` class="${subCls}"` : ''}>${esc(sub)}</span></span>${extra}${chev()}</button>`;
/** hd = { label, tone, buyerNotReady } (ca HĐĐT trên đơn — einvoice.js); mặc định "Chưa phát hành". */
export const HD_DEFAULT = { label: 'Chưa phát hành', tone: 'neutral', buyerNotReady: false };
const wrapMsg = (html) => `<div class="t5dt-rowmsg">${html}</div>`;

/** "Chứng từ & hóa đơn" (một khối): [Phiếu bán hàng, HĐĐT — khi chưa huỷ], [Phiếu đổi/trả — khi có], Lịch sử; khối con đang tải / lỗi → dòng thông báo. */
function documentsSection(o, { history = 'loaded', returns = [], hd = HD_DEFAULT } = {}) {
  const rows = [];
  if (!o.cancelled) {
    rows.push(docRow('receiptText', 'Phiếu bán hàng', 'Xem, in hoặc gửi phiếu cho khách'));
    rows.push(docRow('fileCheck', 'Hóa đơn điện tử', hd.buyerNotReady ? 'Chưa đủ thông tin' : 'Quản lý HĐĐT', badge(hd.label, { tone: hd.tone }), hd.buyerNotReady ? 't5-text-warning' : ''));
  }
  const showReturns = (returns.length > 0 || o.cancelled) && (history !== 'loaded' || returns.length > 0);
  if (showReturns) {
    if (history === 'loading') rows.push(wrapMsg(loadingLine('Đang tải phiếu đổi/trả…')));
    else if (history === 'error') rows.push(wrapMsg(messageLine('Không tải được phiếu đổi/trả.', true)));
    else rows.push(docRow('receiptText', 'Phiếu đổi/trả', returnsSummary(returns)));
  }
  if (history === 'loading') rows.push(wrapMsg(loadingLine('Đang tải lịch sử…')));
  else if (history === 'error') rows.push(wrapMsg(messageLine('Không tải được lịch sử.', true)));
  else rows.push(docRow('history', 'Lịch sử', 'Thanh toán, chứng từ và nghiệp vụ sau bán'));
  return `<p class="t5dt-cap">Chứng từ &amp; hóa đơn</p><div class="t5dt-grp">${rows.join('')}</div>`;
}

// ---------------------------------------------------------------- ca

export const CASES = {
  paid: {},
  'paid-end': { scrollEnd: true },
  unpaid: { order: 'o2' },
  'bg-partial': { order: 'o3' },
  'bg-offset': { order: 'o2offset' },
  'walk-in': { order: 'walkIn' },
  'returned-after': { tab: 1, returned: true },
  'returned-original': { tab: 0, returned: true },
  'returned-end': { tab: 1, returned: true, scrollEnd: true },
  cancelled: { order: 'o5', scrollEnd: false },
  'cancelled-end': { order: 'o5', scrollEnd: true },
  'cancelled-no-reason': { order: 'o5', noReason: true },
  'cancel-reason-pending': { order: 'o5', cancelKind: 'pending' },
  'sections-loading': { payment: 'loading', history: 'loading', actions: false, scrollEnd: true },
  'sections-error': { payment: 'error', history: 'error', scrollEnd: true },
  'payment-pending': { payment: 'pending' },
  'payment-blocked': { payment: 'blocked' },
};
export const DETAIL_STATES = Object.keys(CASES);

/** Thanh đáy: "Thao tác" xanh 44 đầy ngang + chevronUp; mờ khi thao tác chưa tải. Đơn đã huỷ: không có thanh. */
const actionBar = (ready) => `<footer class="t5dt-foot"><button type="button" class="t5-btn t5-btn--primary t5-btn--full"${ready ? '' : ' disabled'}><span>Thao tác</span><i class="t5-btn__trail">${icon('chevronUp')}</i></button></footer>`;

/**
 * SG-09 iPhone (chốt Impeccable Live 2026-12-04, "giống Kết quả bán hàng", bản gọn): app bar ← "Chi tiết đơn hàng"; [tab "Đơn gốc | Sau đổi/trả" ghim — thanh phân đoạn];
 * thân cuộn: dòng số đơn + nhãn + ngày; [Lý do hủy]; khung phiếu (khách ┄ tiền + link); "Sản phẩm · N mặt hàng" khối hàng phẳng; "Chứng từ & hóa đơn" một khối.
 */
export function detailPage(state, v, { toastHtml = '', hd } = {}) {
  const c = CASES[state] || {};
  const o = DETAIL_ORDERS[c.order || 'o1'];
  const returns = c.returned ? ORDER_RETURN_SLIPS : [];
  const showAfter = c.returned && c.tab === 1;
  const lines = showAfter ? CURRENT_LINES : o.lines;
  const total = showAfter ? lines.reduce((s, l) => s + l.total, 0) : o.total;
  const paid = c.returned ? o.paid + RETURN_NET : o.paid;
  const outstanding = showAfter ? Math.max(0, total - paid) : o.outstanding;
  const cancel = o.cancelled && !c.noReason ? cancelReasonCard(c.cancelKind || 'loaded', o.cancel) : '';
  const seg = c.returned ? `<div class="t5dt-tabs"><div class="t5dt-seg" role="tablist">${['Đơn gốc', 'Sau đổi/trả'].map((t, i) => `<button type="button" role="tab" class="${i === c.tab ? 'is-on' : ''}" aria-selected="${i === c.tab}">${t}</button>`).join('')}</div></div>` : '';
  const scroll = `<div class="t5dt-scroll"${c.scrollEnd ? ' data-scroll-end' : ''}>${band(o)}${cancel}
    ${summaryCard(o, c.payment || 'loaded', { total, paid: c.returned && !showAfter ? o.paid : paid, outstanding })}
    <p class="t5dt-cap">Sản phẩm · ${lines.length} mặt hàng</p><div class="t5dt-grp">${lines.map(productRow).join('')}</div>
    ${documentsSection(o, { history: c.history || 'loaded', returns, hd })}</div>`;
  return `<div class="t5-page t5dt">${appBar('Chi tiết đơn hàng', { back: true })}${seg}${scroll}${o.cancelled ? '' : actionBar(c.actions !== false)}${toastHtml}</div>`;
}

/** Trạng thái cả trang: đang tải (CircularProgressIndicator 36 giữa màn) / 4 kiểu lỗi (VEmptyState giữa màn, nút primary theo tone). Không có thanh dưới. */
const ERRORS = {
  blocked: ['lock', 'warning', 'Không có quyền xem đơn hàng', 'Tài khoản của bạn không có quyền xem đơn hàng này.', 'Quay lại'],
  'not-found': ['info', '', 'Không tìm thấy đơn hàng', 'Đơn hàng không tồn tại hoặc đã bị xóa.', 'Quay lại'],
  pending: ['info', 'warning', 'Đơn hàng đang cập nhật', 'Dữ liệu đơn hàng chưa sẵn sàng. Vui lòng thử lại.', 'Thử lại'],
  error: ['alert', 'danger', 'Không thể tải chi tiết đơn hàng', 'Kiểm tra kết nối và thử lại.', 'Thử lại'],
};
export function detailStatusPage(kind, v) {
  let body;
  if (kind === 'loading') body = '<div class="t5-center"><span class="t5-spin t5-spin--material"></span></div>';
  else {
    const [media, tone, title, desc, action] = ERRORS[kind];
    body = emptyState({ header: [emptyMedia(media), emptyTitle(title), emptyDesc(desc)], tone, content: `${gap(8)}${button(action, { tone: tone === 'warning' ? 'warning' : tone })}`, cls: tone === 'warning' ? 't5-empty--twarning' : '' });
  }
  return scaffold({ appbar: appBar('Chi tiết đơn hàng', { back: true }), body, placeWidth: v.width, windowWidth: v.width });
}

/** VToast trên thanh "Thao tác": 14 + (1 + 10 + 44 + 10) + vùng an toàn iPhone 34. */
export const detailToast = (v, type, title, message) => toast(type, title, message, { bottom: 14 + 65 + (v.device === 'iphone' ? 34 : 0) });

// ---------------------------------------------------------------- sheet "Thao tác"

/**
 * showSalesOrderActionsSheet: showVBottomSheet CÓ tiêu đề "Thao tác" (+ gạch); đệm 16 / 12; 2 thẻ VCard đệm 12 cách 8 (+ khe 8 cuối):
 * icon 22 + khe 8 + (tiêu đề w600 / khe 4 / phụ bodySmall xám) + khe 8 + › 20. "Hủy đơn" tone đỏ: nền dangerBg, viền đỏ 30%.
 * Tắt: nền surfaceAlt, viền borderDefault, tiêu đề + icon textMuted, › borderDefault (không mờ 0.4). Không có "Thu tiền".
 */
function actionTile(ic, title, sub, { danger = false, enabled = true } = {}) {
  const c = ['t5-card', 't5-card--p12', 't5-entry', 't5-acttile', danger && enabled ? 'is-danger' : '', enabled ? '' : 'is-off'].filter(Boolean).join(' ');
  return `<div class="${c}" role="button"${enabled ? '' : ' aria-disabled="true"'}><i class="t5-entry__ic t5-acttile__ic">${icon(ic)}</i><span class="t5-entry__t"><b>${esc(title)}</b>${gap(4)}<span>${esc(sub)}</span></span><i class="t5-gap-h8"></i><i class="t5-entry__chev">${icon('chevronRight')}</i></div>`;
}
export function actionsSheet({ canReturn = true, canCancel = false, cancelReason = 'Đơn đã có thanh toán, vui lòng đổi/trả' } = {}) {
  return `<div class="t5-docsheet">${actionTile('history', 'Đổi/trả hàng', 'Chọn hàng khách trả hoặc đổi', { enabled: canReturn })}${gap(8)}
    ${actionTile('fileXCorner', 'Hủy đơn', !canCancel && cancelReason ? cancelReason : 'Kiểm tra điều kiện và tác động trước khi hủy', { danger: true, enabled: canCancel })}${gap(8)}</div>`;
}

// ---------------------------------------------------------------- SG-10 Hủy đơn

/**
 * SG-10 iPhone (chốt Impeccable Live 2026-12-04, "hộp cảnh báo", bản gọn): sheet không tiêu đề; icon huỷ trong vòng tròn đỏ nhạt 44 giữa;
 * "Hủy đơn <mã>?" 17 w700 đỏ canh giữa; "Đơn sẽ chuyển sang Đã hủy và không thể mở lại." 13 xám giữa;
 * 2 ô xám "Tồn kho +N mặt hàng" | "Công nợ −<tổng đơn>"; ô "Lý do hủy · Không bắt buộc" (textarea 2 dòng, "Nhập lý do nếu cần");
 * hai nút 44 cạnh nhau 1 : 1.6 "Quay lại" (viền) | "Hủy đơn hàng" (NỀN ĐỎ đặc). Đang huỷ → "Đang hủy..." + cả hai mờ.
 */
export function cancelSheet({ reason = '', submitting = false, error = '' } = {}) {
  const o = DETAIL_ORDERS.o2;
  const imp = cancelImpact(o);
  const dis = submitting ? ' disabled' : '';
  const r = cancelReasonUi(reason);
  return `<div class="t5hz"><span class="t5hz-ic">${icon('fileXCorner')}</span><h2>Hủy đơn ${esc(o.number)}?</h2><p class="t5hz-p">Đơn sẽ chuyển sang Đã hủy và không thể mở lại.</p>
    <div class="t5hz-tiles"><div><span>Tồn kho</span><b>+${imp.qty} đơn vị · ${imp.items} mặt hàng</b></div><div><span>Công nợ</span><b>−${esc(money(o.total))}</b></div></div>
    <div class="t5hz-f"><span class="t5hz-l">Lý do hủy <small>· Không bắt buộc</small></span>${reasonChips(r.sel, dis)}${r.other ? `<textarea rows="2" placeholder="Nhập lý do khác"${dis}>${esc(r.text)}</textarea>` : ''}</div>
    ${error ? `<div class="t5-banner t5-banner--warning t5ra-err t5hz-err" role="alert">${icon('alert')}<p>${esc(error)}</p></div>` : ''}
    <div class="t5hz-btns"><button type="button" class="t5-btn t5-btn--secondary"${dis}><span>Quay lại</span></button><button type="button" class="t5-btn t5hz-danger"${dis}><span>${submitting ? 'Đang hủy...' : 'Hủy đơn hàng'}</span></button></div></div>`;
}
