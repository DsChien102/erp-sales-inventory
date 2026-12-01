// SG-07 Kết quả bán hàng trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01 (phương án 2 "Phiếu giữa trang", rộng 600),
// thay cột 720 + thanh dưới của Flutter. iPhone / cửa sổ hẹp giữ result.js. Route /sales/result/:id vẫn ngoài khung, không nút ←.
// Một thẻ giữa trang: đầu xanh nhạt (✓ 56, "Đã hoàn tất đơn", số đơn mono, "<ngày giờ> · <phương thức>") · khách + "Xem chi tiết đơn"
//   · [banner đồng bộ / lỗi phiếu] · dòng hàng (mới: Flutter không hiện hàng ở màn này) + Tổng đơn / Đã thanh toán / Còn phải thu / Tiền thừa / Hẹn
//   · "Chứng từ & hóa đơn": Phiếu bán hàng với 3 nút hiện sẵn "Xem phiếu" · "In phiếu" · "Chia sẻ phiếu" (thay sheet "Phiếu bán hàng"), dòng HĐĐT
//   · chân phải "Về trang chủ" | "Tạo đơn mới" (lỗi tải → "Thử tải lại" đỏ).
// Sửa lỗi chính tả banner lỗi phiếu "Đơn văn" → "Đơn hàng" (🔧 ghi ở cases.js).
import { badge, banner, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, icon, initials, toast } from './ds.js';
import { LINES, money, totals } from './data.js';
import { methodText, receiptDoc, receiptPaper, resultState } from './result.js';

const head = '<div class="t5c-head"><h1>Kết quả bán hàng</h1></div>';

function foot(failure = false) {
  return `<div class="t5r2-foot"><button type="button" class="t5-btn t5-btn--secondary t5-btn--sec-success t5r-btn">Về trang chủ</button>${failure
    ? '<button type="button" class="t5-btn t5-btn--primary t5-btn--danger t5r-btn">Thử tải lại</button>'
    : `<button type="button" class="t5-btn t5-btn--primary t5r-btn">${icon('plus')}<span>Tạo đơn mới</span></button>`}</div>`;
}

const kv = (a, b, cls = '') => `<div class="t5c-kv${cls}"><span>${esc(a)}</span><b>${esc(b)}</b></div>`;

function receiptRow(r) {
  const sub = { idle: 'Xem, in hoặc gửi phiếu cho khách', generating: 'Đang tạo phiếu bán hàng', error: 'Không thể tạo phiếu, hãy thử lại' }[r.receipt];
  let acts;
  if (r.receipt === 'generating') acts = '<span class="t5r-busy"><span class="t5-spin t5-spin--18"></span></span>';
  else if (r.receipt === 'error') acts = `<div class="t5r-docbtns"><button type="button" class="t5r-mini">${icon('refresh')}<span>Thử lại</span></button></div>`;
  else acts = `<div class="t5r-docbtns"><button type="button" class="t5r-mini">${icon('eye')}<span>Xem phiếu</span></button><button type="button" class="t5r-mini">${icon('printer')}<span>In phiếu</span></button><button type="button" class="t5r-mini">${icon('share')}<span>Chia sẻ phiếu</span></button></div>`;
  return `<div class="t5r-doc"><i class="t5r-doc__ic">${icon('receiptText')}</i><span class="t5r-doc__t"><b>${r.receipt === 'error' ? 'Tạo lại phiếu bán hàng' : 'Phiếu bán hàng'}</b><small>${esc(sub)}</small></span>${acts}</div>`;
}

function hdRow(r) {
  const fallback = r.hd === 'fallback';
  const sub = fallback ? 'Quản lý hóa đơn' : r.buyerNotReady ? 'Chưa đủ thông tin' : 'Quản lý HĐĐT';
  const b = fallback ? badge('Chưa tải được', { tone: 'warning', small: true }) : badge('Chưa phát hành', { small: true });
  return `<div class="t5r-doc is-link"><i class="t5r-doc__ic">${icon('fileCheck')}</i><span class="t5r-doc__t"><b>Hóa đơn điện tử</b><small${r.buyerNotReady ? ' class="t5-text-warning"' : ''}>${esc(sub)}</small></span>${b}<i class="t5r-chev">${icon('chevronRight')}</i></div>`;
}

function slip(r) {
  const c = r.customer;
  const cust = `<div class="t5c-cust">${c ? `<span class="t5c-av" aria-hidden="true">${esc(initials(c.name))}</span>` : `<span class="t5c-av is-walkin" aria-hidden="true">${icon('user')}</span>`}<div><b>${esc(c ? c.name : 'Khách lẻ')}</b><span>${esc(c && c.phone ? c.phone : 'Không có số điện thoại')}</span></div></div>`;
  const paid = r.cash + r.bank;
  const out = r.total > paid ? r.total - paid : 0;
  const change = paid > r.total ? paid - r.total : 0;
  const t = totals(LINES);
  // Ca "Kết hợp" dùng tổng mẫu 4.850.000 không khớp dòng hàng mẫu → chỉ hiện tổng.
  const lines = r.total === t.net ? `${LINES.map((l) => `<div class="t5k-line"><span><b>${esc(l.name)}</b><small>${l.qty} × ${money(l.price)}</small></span><em>${money(l.price * l.qty)}</em></div>`).join('')}<div class="t5k-div"></div>` : '';
  const sums = `${kv('Tổng đơn', money(r.total), ' is-total')}${kv('Đã thanh toán', money(paid))}${out > 0 ? kv('Còn phải thu', money(out), ' is-warn') : ''}${change > 0 ? kv('Tiền thừa', money(change)) : ''}${r.due ? kv('Hẹn thanh toán', r.due) : ''}`;
  const banners = `${r.partial ? banner('warning', 'Một số dữ liệu liên quan đang chờ đồng bộ. Đơn hàng vẫn đã hoàn tất.') : ''}${r.receipt === 'error' ? banner('warning', 'Đơn hàng đã hoàn tất. Chưa thể tạo phiếu bán hàng. Không thanh toán hoặc tạo lại đơn.') : ''}`;
  return `<div class="t5r2-top"><span class="t5r-ok__ic is-big">${icon('checkCircle')}</span><h2>Đã hoàn tất đơn</h2><p class="t5r2-no">Đơn ${esc(r.number || '5b1f0c2e-8a4d-4c71-9f3e-2d6a7b8c9e01')}</p><p class="t5r2-meta">${esc(`${r.at || 'Đang đồng bộ'} · ${methodText(r)}`)}</p></div>
    <div class="t5r2-sec t5r2-row">${cust}<button type="button" class="t5r-link">Xem chi tiết đơn${icon('chevronRight')}</button></div>
    ${banners ? `<div class="t5r2-sec t5r2-banners">${banners}</div>` : ''}
    <div class="t5r2-sec t5r2-lines">${lines}${sums}</div>
    <div class="t5r2-sec"><p class="t5r2-cap">Chứng từ &amp; hóa đơn</p>${receiptRow(r)}${hdRow(r)}</div>${foot()}`;
}

/** Trang SG-07 web. */
export function webResultPage(state, { toastHtml = '' } = {}) {
  let inner;
  if (state === 'loading') inner = `<div class="t5r2-state"><span class="t5-spin t5-spin--40"></span><p>Đang tải kết quả bán hàng...</p></div>${foot()}`;
  else if (state === 'failure') {
    inner = `<div class="t5r2-state">${emptyState({ header: [emptyMedia('close'), emptyTitle('Không tải được chi tiết kết quả'), emptyDesc('Đơn đã được tạo. Thử tải lại và không thanh toán lại.')], tone: 'danger', fill: false, cls: 't5-empty--media56' })}</div>${foot(true)}`;
  } else inner = slip(resultState(state));
  return `<div class="t5-page t5c">${head}<div class="t5r2"><article class="t5c-panel t5r2-slip">${inner}</article></div>${toastHtml}</div>`;
}

export const webResultToast = (type, title, message) => toast(type, title, message, { bottom: 24 });

// ---------------------------------------------------------------- SG-16 Xem phiếu bán hàng trên web
// Web không có trang xem trước riêng (trang PdfPreview chỉ dành cho điện thoại — người dùng chốt qua Live 2026-12-01).
// "Xem phiếu" mở hộp 900 trên trang Kết quả (phương án 3): trái = trang A5 cỡ 1,15 trên nền xám (cuộn); phải 280 = "Phiếu bán hàng" + ×,
// Số phiếu · Đơn hàng · Ngày bán · Khách hàng, "In phiếu" (xanh) / "Chia sẻ phiếu", dòng "Phiếu bán hàng nội bộ — không phải hóa đơn điện tử".
// Đang tạo PDF / thiếu dữ liệu: vùng trái hiện vòng xoay hoặc câu báo, hai nút mờ.
export function webReceiptDialog(state = 'paid') {
  const doc = receiptDoc(state === 'debt' || state === 'walk-in' ? state : 'paid');
  const scale = 1.15;
  let left;
  if (state === 'loading') left = '<div class="t5pv-state"><span class="t5-spin t5-spin--40"></span><p>Đang tạo bản xem trước PDF...</p></div>';
  else if (state === 'invalid') left = '<div class="t5pv-state"><p>Thiếu dữ liệu phiếu bán hàng hợp lệ để xem trước.</p></div>';
  else left = `<div class="t5pv-slot" style="width:${Math.round(419.53 * scale)}px;height:${Math.round(595.28 * scale)}px"><div class="t5-pdf" style="transform:scale(${scale})">${receiptPaper(doc)}</div></div>`;
  const off = state === 'loading' || state === 'invalid' ? ' disabled' : '';
  const meta = [['Số phiếu', doc.no], ['Đơn hàng', doc.order], ['Ngày bán', doc.soldAt], ['Khách hàng', doc.customer ? doc.customer.name : 'Khách lẻ']];
  return `<div class="sh-scrim t5pv-scrim"><section class="t5pv" role="dialog" aria-modal="true" aria-label="Phiếu bán hàng">
    <div class="t5pv-body">${left}</div>
    <div class="t5pv-rail"><div class="t5pv-rail__head"><h2>Phiếu bán hàng</h2><button type="button" class="t5pa-x" aria-label="Đóng">${icon('close')}</button></div>
      <dl class="t5pv-meta">${meta.map(([k, v]) => `<div><dt>${k}</dt><dd>${esc(v)}</dd></div>`).join('')}</dl>
      <div class="t5pv-rail__acts"><button type="button" class="t5-btn t5-btn--primary t5pv-btn"${off}>${icon('printer')}<span>In phiếu</span></button><button type="button" class="t5-btn t5-btn--secondary t5pv-btn"${off}>${icon('share')}<span>Chia sẻ phiếu</span></button></div>
      <p class="t5pv-note">Phiếu bán hàng nội bộ — không phải hóa đơn điện tử</p></div>
  </section></div>`;
}
