// SG-09 Chi tiết đơn hàng trên web (khung ≥ 1024) — chốt qua Impeccable Live 2026-12-01 (phương án 1): hộp 900 trên bảng Đơn hàng web
// (orders-web.js, trong thanh bên), thay trang 1 cột 720 ngoài khung của Flutter. Cùng cách TH-04: mọi màn con là hộp trên bảng.
// Đầu hộp: "#số đơn" mono + ngày giờ + badge + ×; [tab Đơn gốc | Sau đổi/trả]. Trái: bảng sản phẩm (Sản phẩm · SL · Đơn giá · Thành tiền + Tổng đơn),
// "Chứng từ & hóa đơn" (Phiếu bán hàng · HĐĐT · Phiếu đổi/trả · Lịch sử). Phải 300 (nền nhạt): khách, [Lý do hủy], Thanh toán & công nợ + "Xem công nợ của khách".
// Chân: "Đổi/trả hàng" | "Hủy đơn" hiện sẵn (bỏ sheet "Thao tác"); không hủy được → nút mờ + lý do bên trái. Đơn đã hủy: không có chân.
// Hủy đơn (SG-10) / Phiếu bán hàng: hộp chồng lên. Toast giữa đáy.
import { badge, banner, button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, field, fieldDesc, icon, initials, input, toast } from './ds.js';
import { money } from './data.js';
import { CANCEL_REASONS, CASES, CURRENT_LINES, DETAIL_ORDERS, HD_DEFAULT, ORDER_RETURN_SLIPS, RETURN_NET, cancelImpact, returnsSummary, cancelReasonUi, cancelSubtitle, diffText } from './detail.js';
import { webOrderListPage } from './orders-web.js';

const x = `<button type="button" class="t5pa-x" aria-label="Đóng">${icon('close')}</button>`;
const spin = (t) => `<div class="t5d-msg"><span class="t5-spin t5-spin--m20"></span><span>${esc(t)}</span></div>`;
const msg = (title, text, retry) => `<div class="t5d-msg is-col"><b>${esc(title)}</b><span>${esc(text)}</span>${retry ? button('Thử lại', { variant: 'secondary', size: 'small' }) : ''}</div>`;

function products(lines, total) {
  return `<div class="t5d-tbl"><div class="t5d-tr t5d-tr--head"><span>Sản phẩm</span><span class="is-num">SL</span><span class="is-num">Đơn giá</span><span class="is-num">Thành tiền</span></div>${lines.map((l) => `<div class="t5d-tr"><span><b>${esc(l.name)}</b><small>${esc(l.unit)}</small></span><span class="is-num">${l.qty}</span><span class="is-num t5d-price">${l.original ? `<s>${money(l.original)}</s>` : ''}${money(l.price)}</span><span class="is-num t5d-amt">${money(l.total)}</span></div>`).join('')}<div class="t5d-total"><span>Tổng đơn</span><b>${money(total)}</b></div></div>`;
}

const docRow = (ic, t, s, extra = '') => `<div class="t5r-doc is-link"><i class="t5r-doc__ic">${icon(ic)}</i><span class="t5r-doc__t"><b>${esc(t)}</b><small>${esc(s)}</small></span>${extra}<i class="t5r-chev">${icon('chevronRight')}</i></div>`;

function docs(o, { history = 'loaded', returns = [], hd = HD_DEFAULT }) {
  const rows = [];
  if (!o.cancelled) rows.push(docRow('receiptText', 'Phiếu bán hàng', 'Xem, in hoặc gửi phiếu cho khách'), docRow('fileCheck', 'Hóa đơn điện tử', hd.buyerNotReady ? 'Chưa đủ thông tin' : 'Quản lý HĐĐT', badge(hd.label, { tone: hd.tone, small: true })));
  if (returns.length) rows.push(docRow('history', 'Phiếu đổi/trả', returnsSummary(returns), `<span class="t5d-diff">${esc(diffText(returns[0].diff))}</span>`));
  if (history === 'loading') rows.push(spin('Đang tải lịch sử…'));
  else if (history === 'error') rows.push(msg('Lịch sử', 'Không tải được lịch sử.', true));
  else rows.push(docRow('history', 'Lịch sử', 'Thanh toán, chứng từ và nghiệp vụ sau bán'));
  return `<div class="t5d-docs"><p class="t5d-cap">Chứng từ &amp; hóa đơn</p>${rows.join('')}</div>`;
}

function payment(kind, d, hasCustomer) {
  let inner;
  if (kind === 'loading') inner = spin('Đang tải thanh toán & công nợ…');
  else if (kind === 'blocked') inner = msg('Thanh toán & công nợ', 'Bạn không có quyền xem thanh toán của đơn này.');
  else if (kind === 'pending') inner = msg('Thanh toán & công nợ', 'Thanh toán đang đồng bộ. Thử lại sau.', true);
  else if (kind === 'error') inner = msg('Thanh toán & công nợ', 'Không tải được thanh toán & công nợ.', true);
  else {
    inner = `<div class="t5d-pay__h"><b>Thanh toán &amp; công nợ</b><button type="button" class="t5r-link">Xem${icon('chevronRight')}</button></div>
      <div class="t5c-kv"><span>Đã thanh toán</span><b>${money(d.paid)}</b></div><div class="t5c-kv${d.outstanding > 0 ? ' is-warn' : ''}"><span>Còn phải thu</span><b>${money(d.outstanding)}</b></div>`;
  }
  return `<div class="t5d-pay${d.disabled ? ' is-off' : ''}">${inner}${hasCustomer ? `<button type="button" class="t5d-sublink">Xem công nợ của khách${icon('chevronRight')}</button>` : ''}</div>`;
}

function cancelBlock(kind, c) {
  let inner;
  if (kind === 'pending') inner = '<span class="t5d-muted">Đang cập nhật kết quả hủy đơn...</span>';
  else inner = `<b>${esc(c.reason)}</b><span class="t5d-muted">${esc(cancelSubtitle(c))}</span>`;
  return `<div class="t5d-cancel"><p class="t5d-cap">Lý do hủy</p>${inner}</div>`;
}

const STATUS = {
  blocked: ['alert', 'warning', 'Không có quyền xem đơn hàng', 'Tài khoản của bạn không có quyền xem đơn hàng này.', 'Quay lại'],
  'not-found': ['info', '', 'Không tìm thấy đơn hàng', 'Đơn hàng không tồn tại hoặc đã bị xóa.', 'Quay lại'],
  pending: ['info', 'warning', 'Đơn hàng đang cập nhật', 'Dữ liệu đơn hàng chưa sẵn sàng. Vui lòng thử lại.', 'Thử lại'],
  error: ['alert', 'danger', 'Không thể tải chi tiết đơn hàng', 'Kiểm tra kết nối và thử lại.', 'Thử lại'],
};

/** Hộp chi tiết (HTML lớp phủ). */
export function webDetailDialog(state, hd) {
  if (state === 'loading' || STATUS[state]) {
    let inner = '<span class="t5-spin t5-spin--material"></span>';
    if (STATUS[state]) {
      const [media, tone, title, desc, action] = STATUS[state];
      inner = emptyState({ header: [emptyMedia(media), emptyTitle(title), emptyDesc(desc)], tone, fill: false, content: `<i class="t5-gap" style="height:8px"></i>${button(action, { tone: tone === 'warning' ? 'warning' : tone })}`, cls: tone === 'warning' ? 't5-empty--twarning' : '' });
    }
    return `<div class="sh-scrim t5d-scrim"><section class="t5d t5d--state" role="dialog" aria-label="Chi tiết đơn hàng"><div class="t5d-head"><div class="t5d-hd"><div><p class="t5d-no">Chi tiết đơn hàng</p></div></div>${x}</div><div class="t5d-statebody">${inner}</div></section></div>`;
  }
  const c = CASES[state] || {};
  const o = DETAIL_ORDERS[c.order || 'o1'];
  const returns = c.returned ? ORDER_RETURN_SLIPS : [];
  const after = c.returned && c.tab === 1;
  const lines = after ? CURRENT_LINES : o.lines;
  const total = after ? lines.reduce((s, l) => s + l.total, 0) : o.total;
  const paid = c.returned ? o.paid + RETURN_NET : o.paid;
  const outstanding = after ? Math.max(0, total - paid) : o.outstanding;
  const canCancel = !o.cancelled && o.paid === 0;
  const ready = c.actions !== false;
  const tabsHtml = c.returned ? `<div class="t5d-tabs" role="tablist">${['Đơn gốc', 'Sau đổi/trả'].map((l, i) => `<button type="button" role="tab" aria-selected="${i === c.tab}" class="${i === c.tab ? 'is-on' : ''}">${l}</button>`).join('')}</div>` : '';
  const cust = `<div class="t5c-cust">${o.customerId ? `<span class="t5c-av" aria-hidden="true">${esc(initials(o.customer))}</span>` : `<span class="t5c-av is-walkin" aria-hidden="true">${icon('user')}</span>`}<div><b>${esc(o.customer)}</b><span>${esc(o.phone || 'Không có số điện thoại')}</span></div></div>`;
  const side = `${cust}${o.cancelled && !c.noReason ? cancelBlock(c.cancelKind, o.cancel) : ''}${payment(c.payment || 'loaded', { paid: c.returned && !after ? o.paid : paid, outstanding, disabled: o.cancelled }, !!o.customerId)}`;
  const foot = o.cancelled ? '' : `<div class="t5d-foot"><span class="t5d-hint">${canCancel ? '' : 'Hủy đơn: Đơn đã có thanh toán, vui lòng đổi/trả'}</span><div class="t5d-acts">
      <button type="button" class="t5-btn t5-btn--secondary t5d-btn"${ready ? '' : ' disabled'}>${icon('history')}<span>Đổi/trả hàng</span></button>
      <button type="button" class="t5-btn t5-btn--secondary t5d-btn${canCancel ? ' is-danger' : ' is-off'}"${canCancel && ready ? '' : ' disabled'}>${icon('fileXCorner')}<span>Hủy đơn</span></button></div></div>`;
  return `<div class="sh-scrim t5d-scrim"><section class="t5d" role="dialog" aria-label="Chi tiết đơn hàng">
    <div class="t5d-head"><div class="t5d-hd"><div><p class="t5d-no">#${esc(o.number)}</p><p class="t5d-at">${esc(o.at)}</p></div>${o.cancelled ? badge('Đã hủy', { tone: 'danger' }) : badge('Hoàn tất', { tone: 'success' })}</div>${tabsHtml}${x}</div>
    <div class="t5d-cols"><div class="t5d-main"${c.scrollEnd ? ' data-scroll-end' : ''}>${products(lines, total)}${docs(o, { history: c.history || 'loaded', returns, hd })}</div><aside class="t5d-side">${side}</aside></div>${foot}</section></div>`;
}

/** Trang SG-09 web = bảng Đơn hàng + hộp chi tiết (+ lớp chồng: hủy đơn / phiếu / toast). */
export function webDetailPage(state, { over = '', toastHtml = '', hd } = {}) {
  return webOrderListPage('loaded', { panel: webDetailDialog(state, hd) + over + toastHtml });
}

export const webDetailToast = (type, title, message) => toast(type, title, message, { bottom: 24 }).replace('class="t5-toast ', 'class="t5-toast t5d-toast ');

/**
 * SG-10 Hủy đơn trên web — hộp 480 chồng lên hộp chi tiết, chốt Impeccable Live 2026-12-01 (phương án 1 "Hộp gọn").
 * Đầu: "Hủy đơn hàng?" (chữ đen) + "Đơn <mã> sẽ chuyển sang Đã hủy và không thể mở lại." + ×; "Lý do hủy" + ô + "Không bắt buộc";
 * "Điều chỉnh dự kiến": 2 ô có icon (Tồn kho / Công nợ). Chân phải: "Quay lại" (viền) | "Hủy đơn hàng" (nền đỏ + icon); đang hủy → "Đang hủy..." + cả hai mờ.
 */
export function webCancelDialog({ reason = '', submitting = false, error = '' } = {}) {
  const o = DETAIL_ORDERS.o2;
  const impact = cancelImpact(o);
  const off = submitting ? ' disabled' : '';
  // Rà luồng 2026-12-06: lý do chọn nhanh (ô chữ chỉ khi "Lý do khác"); lỗi bị chặn là banner trong hộp, trên chân.
  const r = cancelReasonUi(reason);
  const chips = `<div class="t5hz-chips" role="radiogroup" aria-label="Lý do hủy">${CANCEL_REASONS.map((t, i) => `<button type="button" role="radio" aria-checked="${i === r.sel}" class="t5hz-chip${i === r.sel ? ' is-on' : ''}"${off}>${t}</button>`).join('')}</div>`;
  const reasonCtl = `${chips}${r.other ? input({ value: r.text, hint: 'Nhập lý do khác' }) : ''}${fieldDesc('Không bắt buộc')}`;
  const err = error ? banner('warning', 'Không thể hủy đơn', error) : '';
  return `<div class="sh-scrim t5qc-scrim t5qc-scrim--top"><section class="t5cx" role="alertdialog" aria-modal="true" aria-label="Hủy đơn hàng">
    <div class="t5cx-head"><div><h2>Hủy đơn hàng?</h2><p>Đơn ${esc(o.number)} sẽ chuyển sang Đã hủy và không thể mở lại.</p></div>${x}</div>
    <div class="t5cx-body">${field({ label: 'Lý do hủy', control: reasonCtl })}
      <div class="t5cx-impact"><p>Điều chỉnh dự kiến</p><div class="t5cx-chips"><span>${icon('package')}<b>Tồn kho</b>${esc(impact.stock)}</span><span>${icon('wallet')}<b>Công nợ</b>${esc(impact.debt)}</span></div></div>${err}</div>
    <div class="t5cx-foot"><button type="button" class="t5-btn t5-btn--secondary"${off}><span>Quay lại</span></button><button type="button" class="t5cx-danger"${off}>${icon('fileXCorner')}<span>${submitting ? 'Đang hủy...' : 'Hủy đơn hàng'}</span></button></div>
  </section></div>`;
}
