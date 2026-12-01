// SG-12 Lập phiếu đổi/trả trên web (khung ≥ 1024) — chốt Impeccable Live 2026-12-01 (phương án 1 "Hai cột", cùng khung Soạn đơn / Thanh toán web),
// thay cột 720 + thanh dưới của Flutter. iPhone / cửa sổ hẹp giữ returns.js. Route vẫn ngoài khung.
// Trái (thẻ chia mục): "Hàng trả" + "Chọn hàng trả và số lượng." + bảng Sản phẩm · Đã mua (mới: số tối đa trả được) · Đơn giá · SL trả (− ô gõ + ;
//   chạm tối đa → + mờ) · Giá trị; dòng đang trả nền xanh nhạt. "Hàng đổi": ô tìm có menu kết quả (thay sheet "Chọn hàng đổi") + bảng
//   Sản phẩm · Đơn giá · SL · Giá trị · xoá. Phải 380: "Tóm tắt dự kiến" (trả / đổi / Chênh lệch in to: vàng > 0, xanh < 0) + "Tiếp tục".
// Bị chặn / lỗi tải: thẻ giữa trang (giữ chữ). "Bỏ thay đổi?": hộp nhỏ chồng lên (giữ chữ discardSheet).
import { banner, button, datePicker, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, icon, searchBar, skeleton } from './ds.js';
import { money } from './data.js';
import { qrPanel } from './checkout-web.js';
import { EXCHANGE_PRODUCT, PICKER_ITEMS, RETURNABLE, SETTLE, confirmationMessage, discardSheet, entitledBody, entitledLines, expectedSummary, pickerStockLabel, settlePlan, signedMoney } from './returns.js';

const CREATE = {
  empty: { qty: {} },
  'return-only': { qty: { l3: 1 } },
  max: { qty: { l3: 1, l2: 6 } },
  exchange: { qty: { l1: 1 }, exchange: 1 },
  saving: { qty: { l1: 1 }, exchange: 1, saving: true },
  'stale-price': { qty: { l1: 1 }, exchange: 1, banner: 'Giá món đổi đã thay đổi. Đã cập nhật giá mới, vui lòng kiểm tra lại.' },
};

const head = '<div class="t5c-head"><button type="button" class="t5c-back" aria-label="Quay lại">' + icon('arrowLeft') + '</button><div class="t5x-ht"><h1>Đổi/trả hàng</h1><p>DH-000130 · Nguyễn Văn Hùng</p></div></div>';
const step = (q, { max = null, off = false } = {}) => `<span class="t5c-qty${off ? ' is-off' : ''}"><button type="button" aria-label="Giảm"${off || q <= 0 ? ' disabled' : ''}>−</button><input type="text" inputmode="numeric" value="${q}" aria-label="Số lượng"${off ? ' disabled' : ''}><button type="button" aria-label="Tăng"${off || (max != null && q >= max) ? ' disabled' : ''}>${icon('plus')}</button></span>`;

function pickerMenu(kind) {
  let inner;
  if (kind === 'loading') inner = Array.from({ length: 3 }, () => `<div class="t5x-pk">${skeleton(40, { radius: 8, w: '40px' })}<span>${skeleton(14, { radius: 4, w: '200px' })}${skeleton(12, { radius: 4, w: '120px' })}</span></div>`).join('');
  else if (kind === 'empty') inner = `<div class="t5x-pkstate">${emptyState({ header: [emptyMedia('mSearchOff'), emptyTitle('Không tìm thấy sản phẩm'), emptyDesc('Thử tìm kiếm với từ khóa khác')], fill: false })}</div>`;
  else if (kind === 'error') inner = `<div class="t5x-pkstate">${emptyState({ header: [emptyMedia('mError'), emptyTitle('Không thể tải sản phẩm'), emptyDesc('Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.')], content: button('Thử lại', { variant: 'secondary', size: 'small' }), fill: false })}</div>`;
  else {
    inner = PICKER_ITEMS.map((it) => {
      const st = pickerStockLabel(it.stock);
      return `<button type="button" class="t5x-pk"><span class="t5x-pk__img">${icon('image')}</span><span><b>${esc(it.name)}</b><small>${esc(it.unit)}</small></span><em>${money(it.price)}</em><i class="${st.low ? 'is-low' : ''}">${esc(st.text)}</i></button>`;
    }).join('');
  }
  return `<div class="t5-menu t5x-menu"><p class="t5x-menu__cap">Chạm sản phẩm để thêm vào phiếu.</p>${inner}</div>`;
}

/** Trang SG-12 web. picker: 'ready' | 'loading' | 'empty' | 'error' → menu kết quả mở dưới ô tìm hàng đổi. */
export function webCreatePage(state, { picker = '', over = '' } = {}) {
  const wrap = (inner) => `<div class="t5-page t5c">${head}${inner}${over}</div>`;
  if (state === 'loading') return wrap('<div class="t5-center"><span class="t5-spin t5-spin--material"></span></div>');
  if (state === 'blocked' || state === 'error') {
    const [title, msg] = state === 'blocked' ? ['Không thể đổi/trả đơn DH-000130', 'Đơn đang có phiếu đổi/trả chưa hoàn tất.'] : ['Không thể tải phiên đổi/trả', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.'];
    return wrap(`<div class="t5k-invalid"><section class="t5c-panel t5k-invalid__card"><p class="t5x-err"><i>${icon('alert')}</i><b>${esc(title)}</b></p><p>${esc(msg)}</p>${button('Tải lại', { variant: 'secondary' })}</section></div>`);
  }
  const c = CREATE[state] || CREATE.empty;
  const off = !!c.saving;
  const returns = RETURNABLE.map((l) => ({ ...l, qty: c.qty[l.id] || 0 }));
  const exchanges = c.exchange ? [{ ...EXCHANGE_PRODUCT, qty: c.exchange }] : [];
  const sum = expectedSummary(returns, exchanges);
  const hasReturn = returns.some((r) => r.qty > 0);
  const retRows = returns.map((r) => `<div class="t5x-tr t5x-tr--r${r.qty ? ' is-on' : ''}"><span><b>${esc(r.name)}</b><small>${esc(r.unit)}</small></span><span class="is-num">${r.max}</span><span class="is-num t5x-m">${money(r.price)}</span><span class="is-c">${step(r.qty, { max: r.max, off })}</span><span class="is-num t5x-m t5x-b">${r.qty ? money(r.price * r.qty) : '—'}</span></div>`).join('');
  const excRows = exchanges.map((e) => `<div class="t5x-tr t5x-tr--e"><span><b>${esc(e.name)}</b><small>${esc(e.unit)}</small></span><span class="is-num t5x-m">${money(e.price)}</span><span class="is-c">${step(e.qty, { off })}</span><span class="is-num t5x-m t5x-b">${money(e.price * e.qty)}</span><button type="button" class="t5x-del" aria-label="Xóa"${off ? ' disabled' : ''}>${icon('trash')}</button></div>`).join('');
  const tone = sum.diff > 0 ? 'is-warn' : sum.diff < 0 ? 'is-ok' : '';
  const searchDisabled = !hasReturn || off;
  return wrap(`<div class="t5c-grid">
    <section class="t5c-panel t5x-main">
      ${c.banner ? `<div class="t5x-sec">${banner('error', c.banner, '', { trailing: button('Thử lại', { variant: 'secondary', size: 'small' }) })}</div>` : ''}
      <div class="t5x-sec"><h3>Hàng trả</h3><p class="t5x-hint">Chọn hàng trả và số lượng.</p><div class="t5x-tbl"><div class="t5x-tr t5x-tr--r is-head"><span>Sản phẩm</span><span class="is-num">Đã mua</span><span class="is-num">Đơn giá</span><span class="is-c">SL trả</span><span class="is-num">Giá trị</span></div>${retRows}</div></div>
      <div class="t5x-sec"><h3>Hàng đổi</h3><div class="t5x-search t5-searchwrap${searchDisabled ? ' is-off' : ''}">${searchBar({ hint: 'Tìm hàng đổi: tên, SKU hoặc barcode', focused: !!picker })}${picker ? pickerMenu(picker) : ''}</div>${excRows ? `<div class="t5x-tbl">${excRows}</div>` : ''}</div>
    </section>
    <aside class="t5c-side"><section class="t5c-panel t5c-pad t5c-sum"><h3>Tóm tắt dự kiến</h3>
      <div class="t5c-kv"><span>Giá trị hàng trả</span><b>${money(sum.ret)}</b></div><div class="t5c-kv"><span>Giá trị hàng đổi</span><b>${money(sum.exc)}</b></div>
      <div class="t5x-diff ${tone}"><span>Chênh lệch</span><b>${money(sum.diff)}</b></div>
      <div class="t5c-btns"><button type="button" class="t5-btn t5-btn--primary t5x-go"${hasReturn && !off ? '' : ' disabled'}>${off ? 'Đang lưu...' : 'Tiếp tục'}</button></div></section></aside></div>`);
}

/** "Bỏ thay đổi?" trên web: hộp nhỏ 420 giữa màn (giữ chữ + nút của discardSheet). */
export const webReturnDiscardDialog = () => `<div class="sh-scrim t5qc-scrim"><section class="t5qc-mini" role="alertdialog" aria-modal="true" aria-label="Bỏ thay đổi?">${discardSheet()}</section></div>`;

// ---------------------------------------------------------------- SG-13 Quyết toán đổi/trả trên web
// Chốt Impeccable Live 2026-12-01 (phương án 1 "Hai cột", như Thanh toán web). Trái (thẻ chia mục): khung "Phải thu thêm" (vàng — cùng quy ước
// chênh lệch dương ở SG-12) · "Khách thanh toán ngay" ô gõ · "Phương thức thu" nút gạt có icon · "Công nợ phát sinh" (+ "Ngày hẹn thanh toán *").
// Không chênh lệch: khung xám + câu. Nhánh "Khách được hưởng" (TH-06): trái = khối entitledBody (hưởng, chia giảm nợ / cấn trừ / hoàn, đơn cấn trừ).
// Phải 380: "Tóm tắt đổi/trả" luôn mở (Giá trị hàng trả / đổi / Chênh lệch) + ô tổng + "Xác nhận đổi/trả" (đang xử lý → "Đang xử lý..." mờ).
// Xác nhận / công nợ thay đổi: hộp nhỏ chồng lên (giữ chữ confirmSheet / receivableChangedDialog).
function settleHead(order, backOff = false) {
  return `<div class="t5c-head"><button type="button" class="t5c-back" aria-label="Quay lại"${backOff ? ' disabled' : ''}>${icon('arrowLeft')}</button><div class="t5x-ht"><h1>Quyết toán đổi/trả</h1><p>${esc(order)}</p></div></div>`;
}

export function webSettlePage(state, { over = '' } = {}) {
  const wrapMsg = (title, msg, retry) => `<div class="t5-page t5c">${settleHead('DH-000130 · Nguyễn Văn Hùng')}<div class="t5k-invalid"><section class="t5c-panel t5k-invalid__card"><p class="t5x-err"><b>${esc(title)}</b></p><p>${esc(msg)}</p>${retry ? button(retry, { variant: 'secondary' }) : ''}</section></div>${over}</div>`;
  if (state === 'loading') return `<div class="t5-page t5c">${settleHead('DH-000130 · Nguyễn Văn Hùng')}<div class="t5-center"><span class="t5-spin t5-spin--material"></span></div></div>`;
  if (state === 'blocked') return wrapMsg('Không thể quyết toán', 'Đơn đang có phiếu đổi/trả chưa hoàn tất.', '');
  if (state === 'error') return wrapMsg('Không tải được quyết toán', 'Không quyết toán được phiếu đổi/trả. Vui lòng thử lại.', 'Thử lại');
  const c = SETTLE[state] || SETTLE.collect;
  const plan = settlePlan(c);
  const diff = c.exc - c.ret;
  const order = c.order || (c.walkIn ? 'DH-000127 · Khách lẻ' : 'DH-000130 · Nguyễn Văn Hùng');
  const kv = (a, b, cls = '') => `<div class="t5c-kv${cls}"><span>${esc(a)}</span><b>${esc(b)}</b></div>`;
  let left;
  let total;
  if (plan) {
    left = `<div class="t5s-ent">${entitledBody(c, plan).replace(/<p class="t5-entsub">[^<]*<\/p>/, '')}</div>`;
    total = `<div class="t5c-due t5s-due is-ok"><span>Khách được hưởng</span><b>${esc(money(c.entitled))}</b></div>`;
  } else if (c.kind === 'zero') {
    left = `<div class="t5k-sec"><div class="t5s-hl is-zero"><span>Không phát sinh chênh lệch</span><b>${money(0)}</b></div><p class="t5s-note">Không cần thu thêm, hoàn tiền hoặc ghi nhận công nợ.</p></div>`;
    total = `<div class="t5c-due t5s-due is-zero"><span>Không chênh lệch</span><b>${money(0)}</b></div>`;
  } else {
    const outstanding = Math.max(0, c.collect - c.settled);
    const bank = c.method === 'bank';
    const qr = bank && c.settled > 0; // Chuyển khoản → khung QR bên phải các ô (như Thanh toán web, chốt 2026-12-01)
    const due = outstanding > 0 ? `<div class="t5k-due">${datePicker({ label: 'Ngày hẹn thanh toán', required: true, hint: 'Chọn ngày hẹn', value: c.due || '' })}</div>` : '';
    left = `<div class="t5k-sec"><div class="t5s-hl"><span>Phải thu thêm</span><b>${money(c.collect)}</b></div></div>
      <div class="t5k-sec t5k-pay${qr ? ' has-qr' : ''}"><div class="t5k-field"><p class="t5k-lbl">Khách thanh toán ngay</p><label class="t5k-in is-big${c.walkIn ? ' is-ro' : ''}"><input type="text" inputmode="numeric" value="${money(c.settled).replace('đ', '')}"${c.walkIn ? ' readonly' : ''}><span>đ</span></label>${c.walkIn ? '<p class="t5k-hint">Thu đủ, không phát sinh công nợ.</p>' : ''}</div>
      <div><p class="t5k-lbl">Phương thức thu</p><div class="t5k-seg t5k-seg--pct" role="radiogroup"><button type="button" role="radio" aria-checked="${!bank}" class="${bank ? '' : 'is-on'}">${icon('coins')}<span>Tiền mặt</span></button><button type="button" role="radio" aria-checked="${bank}" class="${bank ? 'is-on' : ''}">${icon('send')}<span>Chuyển khoản</span></button></div></div>
      <div class="t5k-change"><span>Công nợ phát sinh</span><b>${money(outstanding)}</b></div>${due}${qr ? qrPanel({ amount: c.settled, note: c.walkIn ? 'MRD KHACH LE' : 'MRD 0912345678' }) : ''}</div>`;
    total = `<div class="t5c-due t5s-due"><span>Phải thu thêm</span><b>${money(c.collect)}</b></div>`;
  }
  const outstanding = c.kind === 'collect' ? Math.max(0, c.collect - c.settled) : 0;
  const canConfirm = !(outstanding > 0 && !c.due) && !c.confirming;
  const bannerHtml = c.banner ? `<div class="t5k-sec">${banner('warning', c.banner, '', { trailing: button('Tải lại', { variant: 'secondary', size: 'small' }) })}</div>` : '';
  return `<div class="t5-page t5c">${settleHead(order, !!c.confirming)}<div class="t5c-grid">
    <section class="t5c-panel t5k-form">${bannerHtml}${left}</section>
    <aside class="t5c-side"><section class="t5c-panel t5c-pad t5c-sum"><h3>Tóm tắt đổi/trả</h3>${kv('Giá trị hàng trả', money(c.ret))}${kv('Giá trị hàng đổi', money(c.exc))}${kv('Chênh lệch', signedMoney(diff), diff > 0 ? ' is-warn' : diff < 0 ? ' is-ok' : '')}
      ${total}<div class="t5c-btns"><button type="button" class="t5-btn t5-btn--primary t5x-go"${canConfirm ? '' : ' disabled'}>${c.confirming ? 'Đang xử lý...' : 'Xác nhận đổi/trả'}</button></div></section></aside></div>${over}</div>`;
}

/**
 * "Xác nhận đổi/trả?" trên web — hộp 460, chốt Impeccable Live 2026-12-01 (phương án 1): tiêu đề + ×; câu / gạch đầu dòng của Flutter;
 * 3 ô tóm tắt để kiểm lần cuối (mới — Flutter không nhắc lại): thu thêm = Thu ngay · Phương thức thu · Công nợ phát sinh (+ hạn);
 * cấn trừ = Khách được hưởng · Cấn trừ · Hoàn cho khách. Chân phải "Quay lại" | "Xác nhận đổi/trả".
 */
export function webSettleConfirmDialog(kind = 'collect') {
  let msg;
  let cells;
  if (kind === 'offset') {
    const c = SETTLE['refund-offset'];
    const plan = settlePlan(c);
    msg = `<ul class="t5cf-list">${entitledLines(plan).map((l) => `<li>${esc(l)}</li>`).join('')}</ul>`;
    cells = [['Khách được hưởng', money(c.entitled)], ['Cấn trừ', money(plan.offsetTotal)], ['Hoàn cho khách', money(plan.refund)]];
  } else {
    const c = SETTLE['collect-dated'];
    const outstanding = Math.max(0, c.collect - c.settled);
    msg = `<p class="t5cf-msg">${esc(confirmationMessage({ collect: c.collect }))}</p>`;
    cells = [['Thu ngay', money(c.settled)], ['Phương thức thu', c.method === 'bank' ? 'Chuyển khoản' : 'Tiền mặt'], ['Công nợ phát sinh', `${money(outstanding)}${c.due ? ` · hẹn ${c.due.slice(0, 5)}` : ''}`]];
  }
  return `<div class="sh-scrim t5qc-scrim"><section class="t5cf" role="alertdialog" aria-modal="true" aria-label="Xác nhận đổi/trả">
    <div class="t5cf-head"><h2>Xác nhận đổi/trả?</h2><button type="button" class="t5pa-x" aria-label="Đóng">${icon('close')}</button></div>${msg}
    <dl class="t5cf-recap">${cells.map(([k, v]) => `<div><dt>${esc(k)}</dt><dd>${esc(v)}</dd></div>`).join('')}</dl>
    <div class="t5cf-foot"><button type="button" class="t5-btn t5-btn--secondary"><span>Quay lại</span></button><button type="button" class="t5-btn t5-btn--primary"><span>Xác nhận đổi/trả</span></button></div></section></div>`;
}
