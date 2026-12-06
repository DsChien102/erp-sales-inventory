// SG-14 Kết quả đổi/trả trên web (khung ≥ 1024) — chốt Impeccable Live 2026-12-01 (phương án 1 "Phiếu giữa trang", cùng khuôn Kết quả bán hàng web
// result-web.js). iPhone / cửa sổ hẹp giữ returnview.js. Một thẻ 600: đầu xanh nhạt (✓ / ⟲ vàng khi đang xử lý, tiêu đề, "Phiếu #…", thời gian,
// "Xem phiếu đổi/trả") · khách · dòng hàng có nhãn Trả / Đổi (mới) + Giá trị hàng trả / đổi / Chênh lệch · "Quyết toán phiếu" (dòng cấn trừ, thu/hoàn
// vàng đậm, công nợ) · chân: [Xem công nợ của khách] "Về trang chủ" | "Xem chi tiết đơn". Lỗi / không tìm thấy / đồng bộ: thẻ cùng khuôn + "Thử lại".
import { badge, button, esc, icon, initials } from './ds.js';
import { money } from './data.js';
import { SLIPS, STATUS, detailBanner, resultSettlementLines, returnSlipPaper } from './returnview.js';

// Rà luồng 2026-12-06 (người dùng chốt): bỏ ← như Kết quả bán hàng — chỉ đi tiếp bằng "Về trang chủ" / "Xem chi tiết đơn".
const head = '<div class="t5c-head"><h1>Kết quả đổi/trả</h1></div>';
const foot = (receivable) => `<div class="t5r2-foot">${receivable ? '<button type="button" class="t5-btn t5-btn--secondary t5r-btn t5rr-recv">Xem công nợ của khách</button><span class="t5c-grow"></span>' : ''}<button type="button" class="t5-btn t5-btn--secondary t5-btn--sec-success t5r-btn">Về trang chủ</button><button type="button" class="t5-btn t5-btn--primary t5r-btn">Xem chi tiết đơn</button></div>`;
const MSG = {
  failure: ['Không tải được kết quả đổi/trả', 'Không tải được chi tiết phiếu.'],
  'not-found': ['Không tìm thấy phiếu đổi/trả', 'Phiếu không tồn tại.'],
  pending: ['Đang đồng bộ dữ liệu', 'Phiếu đang được cập nhật.'],
};

export function webReturnResultPage(state) {
  const wrap = (inner) => `<div class="t5-page t5c">${head}<div class="t5r2"><article class="t5c-panel t5r2-slip">${inner}</article></div></div>`;
  // Đang tải: thẻ phiếu cùng khuôn, vòng xoay giữa thẻ; chân vẫn có "Về trang chủ" / "Xem chi tiết đơn" (không còn ← để thoát).
  if (state === 'loading') return wrap(`<div class="t5r2-state" role="status" aria-label="Đang tải kết quả đổi/trả"><span class="t5-spin t5-spin--material"></span></div>${foot(false)}`);
  if (MSG[state]) {
    const [t, m] = MSG[state];
    return wrap(`<div class="t5r2-state"><b class="t5rr-msg">${esc(t)}</b><p>${esc(m)}</p>${button('Thử lại', { variant: 'secondary' })}</div>${foot(false)}`);
  }
  const s = SLIPS[state] || SLIPS.collect;
  const st = STATUS[s.status];
  const L = resultSettlementLines(s.plan);
  const ret = s.returns.reduce((a, l) => a + l.total, 0);
  const exc = s.exchanges.reduce((a, l) => a + l.total, 0);
  const items = [...s.returns.map((l) => ['Trả', l]), ...s.exchanges.map((l) => ['Đổi', l])];
  const rows = items.map(([k, l]) => `<div class="t5k-line"><span><b><i class="t5s-tag ${k === 'Trả' ? 'is-ret' : 'is-exc'}">${k}</i> ${esc(l.name)}</b><small>${l.qty} ${esc(l.unit)} × ${money(l.price)}</small></span><em>${k === 'Trả' ? '-' : '+'}${money(l.total)}</em></div>`).join('');
  const kv = (a, b, cls = '') => `<div class="t5c-kv${cls}"><span>${esc(a)}</span><b>${esc(b)}</b></div>`;
  const tone = s.plan.net > 0 ? ' is-warn' : s.plan.net < 0 ? ' is-ok' : '';
  return wrap(`<div class="t5r2-top${st.ok ? '' : ' is-warn'}"><span class="t5r-ok__ic is-big">${icon(st.icon)}</span><h2>${esc(st.title)}</h2><p class="t5r2-no">Phiếu #${esc(s.number)}</p><p class="t5r2-meta">${esc(s.atDot)}</p><button type="button" class="t5r-link"${s.status === 'processing' ? ' disabled' : ''}>${icon('receiptText')}Xem phiếu đổi/trả</button></div>
    <div class="t5r2-sec t5r2-row"><div class="t5c-cust"><span class="t5c-av" aria-hidden="true">${initials('Nguyễn Văn Hùng')}</span><div><b>Nguyễn Văn Hùng</b><span>0912345678</span></div></div></div>
    <div class="t5r2-sec t5r2-lines">${rows}<div class="t5k-div"></div>${kv('Giá trị hàng trả', money(ret))}${kv('Giá trị hàng đổi', money(exc))}${kv('Chênh lệch', money(s.plan.net), tone)}</div>
    <div class="t5r2-sec"><p class="t5r2-cap">Quyết toán phiếu</p><div class="t5rr-settle"><i>${icon('wallet')}</i><div>${L.offsets.map((t) => `<p>${esc(t)}</p>`).join('')}<p class="is-strong">${esc(L.pay)}</p><p>${esc(L.debt)}</p></div></div></div>${foot(s.plan.offset > 0)}`);
}

// ---------------------------------------------------------------- SG-15 Chi tiết phiếu đổi/trả trên web
// Hộp 640 chồng lên hộp Chi tiết đơn hàng (← về), chốt Impeccable Live 2026-12-01 (phương án 1). Đầu: số phiếu mono + ngày giờ + badge + ×.
// Thân: khách | khung "Khách trả thêm" (vàng) / "Hoàn trả khách" (xanh); thẻ "Đơn hàng nguồn DH-000130 · Đã trả một phần" (bấm được);
// bảng hàng có nhãn Trả / Đổi (SL · Đơn giá · Thành tiền ±); Giá trị hàng trả / đổi. Chân phải: "Chia sẻ phiếu" · "In phiếu" · "Xem trước phiếu"
// hiện sẵn (bỏ sheet "Thao tác" / "Phiếu đổi/trả"). Lỗi in / chia sẻ: toast giữa đáy (giữ chuỗi lỗi của Flutter).
const btn = (ic, l) => `<button type="button" class="t5pa-x" aria-label="${l}">${icon(ic)}</button>`;

export function webReturnDetailDialog(state = 'collect') {
  const shellOf = (head, body, foot = '') => `<div class="sh-scrim t5qc-scrim t5qc-scrim--top"><section class="t5pd t5rd" role="dialog" aria-modal="true" aria-label="Chi tiết phiếu đổi/trả"><div class="t5pd-head">${btn('arrowLeft', 'Quay lại')}${head}${btn('close', 'Đóng')}</div>${body}${foot}</section></div>`;
  const plainHead = '<div class="t5d-hd"><div><p class="t5d-no">Chi tiết phiếu đổi/trả</p></div></div>';
  if (state === 'loading') return shellOf(plainHead, '<div class="t5d-statebody"><span class="t5-spin t5-spin--material"></span></div>');
  if (state === 'error') return shellOf(plainHead, `<div class="t5d-statebody t5rd-err"><p>Không tải được chi tiết phiếu.</p>${button('Thử lại')}</div>`);
  const s = SLIPS[state === 'refund' ? 'refund' : 'collect'];
  const st = STATUS[s.status];
  const [bl, ba] = detailBanner(s.plan);
  const ret = s.returns.reduce((a, l) => a + l.total, 0);
  const exc = s.exchanges.reduce((a, l) => a + l.total, 0);
  const items = [...s.returns.map((l) => ['Trả', l]), ...s.exchanges.map((l) => ['Đổi', l])];
  const tbl = `<div class="t5x-tbl"><div class="t5x-tr t5rd-tr is-head"><span></span><span>Sản phẩm</span><span class="is-num">SL</span><span class="is-num">Đơn giá</span><span class="is-num">Thành tiền</span></div>${items.map(([k, l]) => `<div class="t5x-tr t5rd-tr"><span><i class="t5s-tag ${k === 'Trả' ? 'is-ret' : 'is-exc'}">${k}</i></span><span><b>${esc(l.name)}</b><small>${esc(l.unit)}</small></span><span class="is-num">${l.qty}</span><span class="is-num t5x-m">${money(l.price)}</span><span class="is-num t5x-m t5x-b">${k === 'Trả' ? '-' : '+'}${money(l.total)}</span></div>`).join('')}</div>`;
  const kv = (a, b) => `<div class="t5c-kv"><span>${esc(a)}</span><b>${esc(b)}</b></div>`;
  const head = `<div class="t5d-hd"><div><p class="t5d-no">${esc(s.number)}</p><p class="t5d-at">${esc(s.at)}</p></div>${badge(st.label, { tone: st.tone })}</div>`;
  const body = `<div class="t5pd-body"><div class="t5rd-top"><div class="t5c-cust"><span class="t5c-av" aria-hidden="true">${initials('Nguyễn Văn Hùng')}</span><div><b>Nguyễn Văn Hùng</b><span>0912345678</span></div></div><div class="t5rd-hl${s.plan.net < 0 ? ' is-ok' : ''}"><span>${esc(bl)}</span><b>${money(ba)}</b></div></div>
    <button type="button" class="t5r-doc is-link t5rd-src"><i class="t5r-doc__ic">${icon('receipt')}</i><span class="t5r-doc__t"><b>Đơn hàng nguồn DH-000130</b><small>Đã trả một phần</small></span><i class="t5r-chev">${icon('chevronRight')}</i></button>
    ${tbl}${kv('Giá trị hàng trả', money(ret))}${kv('Giá trị hàng đổi', money(exc))}</div>`;
  const foot = `<div class="t5d-foot"><span class="t5c-grow"></span><div class="t5d-acts"><button type="button" class="t5-btn t5-btn--secondary t5d-btn">${icon('share')}<span>Chia sẻ phiếu</span></button><button type="button" class="t5-btn t5-btn--secondary t5d-btn">${icon('printer')}<span>In phiếu</span></button><button type="button" class="t5-btn t5-btn--primary t5d-btn">${icon('eye')}<span>Xem trước phiếu</span></button></div></div>`;
  return shellOf(head, body, foot);
}

// ---------------------------------------------------------------- SG-16b Xem phiếu đổi/trả trên web
// Web không có trang xem trước riêng (chỉ điện thoại). Chốt Impeccable Live 2026-12-01 (phương án 1): hộp 900 chồng lên hộp Chi tiết phiếu đổi/trả,
// cùng khuôn hộp xem phiếu bán hàng (result-web.js webReceiptDialog): trái phiếu A5 ×1,15 trên nền xám; phải 280 = "Phiếu đổi/trả" + ×,
// Số phiếu · Đơn hàng · Ngày xác nhận · Khách hàng, "In phiếu" (mới — Flutter chỉ có ⋮ chia sẻ) / "Chia sẻ phiếu".
// Đang tải / đang tạo PDF / thiếu dữ liệu: vùng trái vòng xoay hoặc câu + "Thử lại", hai nút mờ.
export function webSlipDialog(state = 'collect') {
  const s = SLIPS[['collect', 'refund', 'offset'].includes(state) ? state : 'collect'];
  const scale = 1.15;
  let left;
  if (state === 'loading') left = '<div class="t5pv-state"><span class="t5-spin t5-spin--material"></span></div>';
  else if (state === 'pdf-loading') left = '<div class="t5pv-state"><span class="t5-spin t5-spin--40"></span><p>Đang tạo bản xem trước PDF...</p></div>';
  else if (state === 'error') left = `<div class="t5pv-state"><p>Không tải được phiếu đổi/trả để xem trước.</p>${button('Thử lại')}</div>`;
  else left = `<div class="t5pv-slot" style="width:${Math.round(419.53 * scale)}px;height:${Math.round(595.28 * scale)}px"><div class="t5-pdf" style="transform:scale(${scale})">${returnSlipPaper(s)}</div></div>`;
  const off = ['loading', 'pdf-loading', 'error'].includes(state) ? ' disabled' : '';
  const meta = [['Số phiếu', s.number], ['Đơn hàng', 'DH-000130'], ['Ngày xác nhận', s.atDot], ['Khách hàng', 'Nguyễn Văn Hùng']];
  return `<div class="sh-scrim t5pv-scrim t5pv-top"><section class="t5pv" role="dialog" aria-modal="true" aria-label="Phiếu đổi/trả">
    <div class="t5pv-body">${left}</div>
    <div class="t5pv-rail"><div class="t5pv-rail__head"><h2>Phiếu đổi/trả</h2><button type="button" class="t5pa-x" aria-label="Đóng">${icon('close')}</button></div>
      <dl class="t5pv-meta">${meta.map(([k, v]) => `<div><dt>${k}</dt><dd>${esc(v)}</dd></div>`).join('')}</dl>
      <div class="t5pv-rail__acts"><button type="button" class="t5-btn t5-btn--primary t5pv-btn"${off}>${icon('printer')}<span>In phiếu</span></button><button type="button" class="t5-btn t5-btn--secondary t5pv-btn"${off}>${icon('share')}<span>Chia sẻ phiếu</span></button></div></div>
  </section></div>`;
}
