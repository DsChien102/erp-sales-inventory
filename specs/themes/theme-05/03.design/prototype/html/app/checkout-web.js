// SG-06 Thanh toán trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01 (phương án 1 "Hai cột", cùng khung với Soạn đơn web),
// thay cột 720 + thanh dưới của Flutter. iPhone / cửa sổ hẹp giữ checkout.js. Route /sales/checkout vẫn ngoài khung.
// Trái (thẻ chia mục): khách · "Phương thức" nút gạt có icon · ô tiền gõ thẳng (không bàn phím số) + gợi ý + 0/50/100% + mã giao dịch + "Tiền thừa"
//   · "Công nợ phát sinh" (+ ngày hẹn khi > 0). Rà luồng 2026-12-06: bỏ "Tiền thừa" — nhập vượt tổng là lỗi đỏ dưới ô tiền. Phải (380): "Đơn hàng" — các dòng hàng thu gọn (mới: Flutter không hiện hàng ở màn này),
//   Tổng tiền hàng · Giảm giá · "Khách phải trả" + "Tiếp tục" lớn.
// Giữ chữ của checkout.js. Hoàn tất đơn? → hộp nhỏ chồng lên (giữ chữ finalizeSheet). Toast giữa đáy.
import { banner, button, datePicker, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, icon, initials, toast } from './ds.js';
import { LINES, money, totals } from './data.js';
import { CHECKOUT_STATUS, OVER_TOTAL_MESSAGE, PRECHECK_ERROR, checkoutState, digitsDot, finalizeSheet, percentIndex, qrSvg } from './checkout.js';


// ---------------------------------------------------------------- QR chuyển khoản (chốt Impeccable Live 2026-12-01, phương án 1)
// Khi có tiền chuyển khoản > 0: mục nhập tiền chia 2 cột — trái các ô (320), phải khung xanh nhạt: QR 136 + "Khách quét mã để chuyển khoản",
// Số tiền (= phần chuyển khoản), Ngân hàng, Số tài khoản (sao chép), Chủ tài khoản, Nội dung (sao chép) — nhãn trên giá trị.
// MỚI, ngoài đặc tả TH-05: cần cài đặt tài khoản nhận tiền của cửa hàng + sinh VietQR theo số tiền. QR dưới đây là hình mẫu (không quét được),
// ngân hàng / số TK / nội dung là số mẫu.
/** Khung QR dùng chung (Thanh toán + Quyết toán đổi/trả web): amount = số tiền chuyển khoản, note = nội dung CK. */
export function qrPanel({ amount, note }) {
  const copy = '<button type="button" class="t5qr-copy" aria-label="Sao chép">' + icon('copy') + '</button>';
  const rows = [['Số tiền', money(amount), ' is-amt'], ['Ngân hàng', 'Vietcombank'], ['Số tài khoản', '0071 0012 34567', '', true], ['Chủ tài khoản', 'MOSAIC RETAIL DEMO'], ['Nội dung', note, '', true]];
  return `<div class="t5qr-box">${qrSvg(136)}<div class="t5qr-side"><p class="t5qr-cap">Khách quét mã để chuyển khoản</p><dl class="t5qr-info">${rows.map(([k, v, cls = '', c = false]) => `<div><dt>${k}</dt><dd class="${cls.trim()}">${esc(v)}${c ? copy : ''}</dd></div>`).join('')}</dl></div></div>`;
}

const qrBox = (vm) => qrPanel({ amount: vm.bank, note: vm.customer ? `MRD ${vm.customer.phone}` : 'MRD KHACH LE' });

const head = `<div class="t5c-head"><button type="button" class="t5c-back" aria-label="Quay lại">${icon('arrowLeft')}</button><h1>Thanh toán</h1></div>`;

function customer(c) {
  const av = c ? `<span class="t5c-av" aria-hidden="true">${esc(initials(c.name))}</span>` : `<span class="t5c-av is-walkin" aria-hidden="true">${icon('user')}</span>`;
  return `<div class="t5c-cust">${av}<div><b>${esc(c ? c.name : 'Khách lẻ')}</b><span>${esc(c ? c.phone : 'Không bắt buộc thông tin')}</span></div></div>`;
}

const seg = (opts, on, { cls = '', disabled = [] } = {}) => `<div class="t5k-seg ${cls}" role="radiogroup">${opts.map(([ic, l], i) => `<button type="button" role="radio" aria-checked="${i === on}" class="${i === on ? 'is-on' : ''}"${disabled.includes(i) ? ' disabled' : ''}>${ic ? icon(ic) : ''}<span>${l}</span></button>`).join('')}</div>`;
const METHODS = [['coins', 'Tiền mặt'], ['send', 'Chuyển khoản'], ['layers', 'Kết hợp']];
const moneyIn = (v, { focus = false, readonly = false, invalid = false } = {}) => `<label class="t5k-in is-big${focus ? ' is-focus' : ''}${readonly ? ' is-ro' : ''}${invalid ? ' is-invalid' : ''}"><input type="text" inputmode="numeric" value="${esc(v)}"${readonly ? ' readonly' : ''}><span>đ</span></label>`;
const field = (label, ctl, hint) => `<div class="t5k-field"><p class="t5k-lbl">${esc(label)}</p>${ctl}${hint ? `<p class="t5k-hint">${esc(hint)}</p>` : ''}</div>`;

function percent(vm) {
  const pay = vm.mode === 'cash' ? vm.cash : vm.bank;
  const p = vm.total === 0 ? 100 : Math.round(pay * 100 / vm.total);
  // Khách lẻ chỉ được trả đủ: 0% / 50% tắt (Flutter vẽ 3 nút riêng, web gộp về cùng nút gạt).
  return seg([[null, '0%'], [null, '50%'], [null, '100%']], vm.walkIn ? 2 : percentIndex(p), { cls: 't5k-seg--pct', disabled: vm.walkIn ? [0, 1] : [] });
}

function paySection(vm, { focusCash = false } = {}) {
  const mixed = vm.mode === 'mixed';
  let html = '';
  if (vm.mode === 'cash' || mixed) {
    const hint = mixed ? 'Nhập phần khách trả bằng tiền mặt.' : (vm.canEditCash ? 'Có thể nhập số tiền khác.' : 'Tự động bằng tổng đơn.');
    html += field(mixed ? 'Tiền mặt' : 'Số tiền mặt', moneyIn(digitsDot(vm.cash), { focus: focusCash, readonly: !vm.canEditCash, invalid: vm.over }), hint);
  }
  if (vm.mode === 'bank' || mixed) {
    const hint = mixed ? 'Nhập phần khách trả bằng chuyển khoản.' : (vm.canEditBank ? 'Có thể nhập số tiền khác.' : 'Tự động bằng tổng đơn.');
    html += field(mixed ? 'Chuyển khoản' : 'Số tiền chuyển khoản', moneyIn(digitsDot(vm.bank), { readonly: !vm.canEditBank, invalid: vm.over }), hint);
  }
  if (!mixed) html += percent(vm);
  if (vm.mode !== 'cash') {
    html += field('Mã giao dịch', `<label class="t5k-in t5k-in--text"><input type="text" value="${esc(vm.code || '')}" placeholder="Nhập mã giao dịch"></label>`, 'Không bắt buộc.');
  }
  if (vm.over) html += `<p class="t5co-err" role="alert">${icon('alert')}<span>${OVER_TOTAL_MESSAGE}</span></p>`;
  const qr = vm.mode !== 'cash' && vm.bank > 0;
  return `<div class="t5k-sec t5k-pay${mixed ? ' is-mixed' : ''}${qr ? ' has-qr' : ''}">${html}${qr ? qrBox(vm) : ''}</div>`;
}

function receivable(vm) {
  const tail = vm.receivable > 0
    ? `<div class="t5k-due">${datePicker({ label: 'Ngày hẹn thanh toán', required: true, hint: 'Chọn ngày hẹn', value: vm.due || '' })}<p class="t5k-hint">Bắt buộc khi phát sinh công nợ.</p></div>`
    : '<p>Không phát sinh công nợ.</p>';
  return `<div class="t5k-sec"><div class="t5k-recv"><div class="t5k-recv__row"><span>Công nợ phát sinh</span><b>${esc(money(vm.receivable))}</b></div>${tail}</div></div>`;
}

function orderPanel(vm) {
  const t = totals(LINES);
  // Ca "Kết hợp ≥ 2 triệu" dùng tổng mẫu 4.850.000 không khớp dòng hàng mẫu → chỉ hiện tổng.
  const detail = vm.total === t.net
    ? `<div class="t5k-lines">${LINES.map((l) => `<div class="t5k-line"><span><b>${esc(l.name)}</b><small>${l.qty} × ${money(l.price)}</small></span><em>${money(l.price * l.qty)}</em></div>`).join('')}</div><div class="t5k-div"></div>
      <div class="t5c-kv"><span>Tổng tiền hàng (${t.count} sản phẩm)</span><b>${money(t.merchandise)}</b></div><div class="t5c-kv is-danger"><span>Giảm giá</span><b>-${money(t.discount)}</b></div>`
    : '';
  return `<aside class="t5c-side"><section class="t5c-panel t5c-pad t5c-sum"><h3>Đơn hàng</h3>${detail}
    <div class="t5c-due"><span>Khách phải trả</span><b>${esc(money(vm.total))}</b></div>
    <div class="t5c-btns">${vm.finalizing ? button('Đang hoàn tất...', { full: true, loading: true, cls: 't5c-pay' }) : button('Tiếp tục', { full: true, loading: vm.busy, disabled: !vm.canFinalize || vm.precheckError, cls: 't5c-pay' })}</div></section></aside>`;
}

/** Trang SG-06 web. focusCash: ca "bàn phím tiền" trên web = ô tiền mặt đang gõ. */
export function webCheckoutPage(state, { toastHtml = '', focusCash = false } = {}) {
  if (CHECKOUT_STATUS[state]) return webCheckoutStatusPage(state);
  const vm = checkoutState(state);
  // Rà luồng 2026-12-06: D-04 lỗi kiểm tra = banner đỏ đầu thẻ + "Thử lại"; D-06 đang hoàn tất = khoá cả thẻ trái.
  const err = vm.precheckError ? `<div class="t5k-sec">${banner('error', PRECHECK_ERROR[0], PRECHECK_ERROR[1], { footer: button('Thử lại', { variant: 'secondary', size: 'small' }) })}</div>` : '';
  return `<div class="t5-page t5c">${head}<div class="t5c-grid">
    <section class="t5c-panel t5k-form${vm.finalizing ? ' t5co-lock' : ''}"${vm.finalizing ? ' aria-busy="true"' : ''}>${err}<div class="t5k-sec">${customer(vm.customer)}</div>
      <div class="t5k-sec"><h3>Phương thức</h3>${seg(METHODS, { cash: 0, bank: 1, mixed: 2 }[vm.mode])}</div>
      ${paySection(vm, { focusCash })}${receivable(vm)}</section>
    ${orderPanel(vm)}</div>${toastHtml}</div>`;
}

/** SG-06 D-07…D-09 web: thẻ giữa trang (cùng khung "Mở thẳng liên kết"), chữ dùng chung CHECKOUT_STATUS. */
export function webCheckoutStatusPage(state) {
  const c = CHECKOUT_STATUS[state];
  const media = c.spin ? '<span class="t5-spin t5-spin--material t5co-statspin"></span>' : emptyMedia(c.media);
  return `<div class="t5-page t5c">${head}<div class="t5k-invalid"><section class="t5c-panel t5k-invalid__card t5k-status">
    ${emptyState({ header: [media, emptyTitle(c.title), emptyDesc(c.desc)], tone: c.tone, fill: false, content: c.action ? `${gap(8)}${button(c.action)}` : '' })}</section></div></div>`;
}

/** Mở thẳng liên kết: thẻ giữa trang, giữ câu + nút của checkoutInvalidPage. */
export function webCheckoutInvalidPage() {
  return `<div class="t5-page t5c">${head}<div class="t5k-invalid"><section class="t5c-panel t5k-invalid__card">
    <p>Không thể mở thanh toán từ liên kết này. Hãy quay lại tạo đơn và chọn Thanh toán từ đơn đang soạn.</p>${button('Quay lại tạo đơn')}</section></div></div>`;
}

export const webCheckoutToast = (type, title, message) => toast(type, title, message, { bottom: 24 });

/** "Hoàn tất đơn?" trên web: hộp nhỏ 420 giữa màn (giữ chữ + nút của finalizeSheet). */
export const webFinalizeDialog = () => `<div class="sh-scrim t5qc-scrim"><section class="t5qc-mini" role="alertdialog" aria-modal="true" aria-label="Hoàn tất đơn">${finalizeSheet()}</section></div>`;
