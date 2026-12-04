// SG-06 Thanh toán (/sales/checkout) + sheet "Hoàn tất đơn?", bàn phím tiền, trang "không hợp lệ", toast.
// Nguồn Dart (apps/erp/lib/features/sales/presentation/):
//   pages/{sales_checkout_page, sales_checkout_invalid_entry_page}.dart, widgets/{sales_checkout_summary_card,
//   sales_checkout_payment_method_selector, sales_checkout_percent_row, sales_checkout_receivable_card, sales_checkout_finalize_sheets,
//   sales_amount_highlight_row}.dart, models/sales_order/sales_checkout_vm.dart, logic/sales_checkout_cubit.dart (selectPaymentMode / selectPercent).
// Key trong Dart dùng tiền tố "sg05" (đánh số cũ); TH-05 / CHECKLIST gọi màn này là SG-06.
import {
  appBar, button, datePicker, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, icon, keypadSheet, scaffold,
} from './ds.js';
import { money } from './data.js';

/** _toDigitsText: nhóm nghìn bằng dấu CHẤM, không "đ" (ô tiền của màn này; ô SG-05 dùng dấu phẩy). */
export const digitsDot = (n) => String(n).replace(/\B(?=(\d{3})+(?!\d))/g, '.');

/**
 * SalesCheckoutVm: đã trả = mặt + chuyển; tiền thừa = đã trả − tổng (≥ 0); công nợ = tổng − đã trả (≥ 0);
 * Khách lẻ chỉ hoàn tất khi trả đúng bằng tổng; có công nợ thì phải có ngày hẹn.
 */
export function checkoutVm({ total, cash = 0, bank = 0, walkIn = false, mode = 'cash', due = null }) {
  const paid = cash + bank;
  return {
    total, cash, bank, walkIn, mode, due, paid,
    change: paid > total ? paid - total : 0,
    receivable: total > paid ? total - paid : 0,
    canEditCash: !(walkIn && mode === 'cash'),
    canEditBank: !(walkIn && mode === 'bank'),
    canFinalize: (!walkIn || paid === total) && (total <= paid || due != null),
  };
}

/** selectPaymentMode('mixed') khi cả hai ô đang 0: tiền mặt = min(tổng, 2.000.000), chuyển khoản = phần còn lại. Đổi từ tiền mặt / CK sang kết hợp giữ số cũ. */
export function mixedDefault(total) {
  const cash = total >= 2000000 ? 2000000 : total;
  return { cash, bank: total - cash };
}

/** SalesCheckoutPercentRow: chọn ô theo % đã trả: ≥ 75 → 100%, ≥ 25 → 50%, còn lại 0%. */
export const percentIndex = (p) => (p >= 75 ? 2 : p >= 25 ? 1 : 0);

const TOTAL = 441000;
const STATES = {
  cash: { mode: 'cash', cash: TOTAL },
  'walk-in': { mode: 'cash', cash: TOTAL, walkIn: true },
  bank: { mode: 'bank', bank: TOTAL, code: '' },
  'bank-code': { mode: 'bank', bank: TOTAL, code: 'FT26326123456' },
  mixed: { mode: 'mixed', cash: TOTAL, bank: 0 },
  'mixed-big': { mode: 'mixed', total: 4850000, ...mixedDefault(4850000) },
  'walk-in-bank': { mode: 'bank', bank: TOTAL, walkIn: true },
  debt: { mode: 'cash', cash: 220500 },
  'debt-dated': { mode: 'cash', cash: 220500, due: '30/11/2026' },
  'debt-zero': { mode: 'cash', cash: 0, due: '05/12/2026' },
  change: { mode: 'cash', cash: 500000 },
  prechecking: { mode: 'cash', cash: TOTAL, busy: true },
};

export function checkoutState(state) {
  const s = STATES[state] || STATES.cash;
  const vm = checkoutVm({ total: s.total || TOTAL, cash: s.cash || 0, bank: s.bank || 0, walkIn: !!s.walkIn, mode: s.mode, due: s.due || null });
  return { ...vm, code: s.code || '', busy: !!s.busy, customer: s.walkIn ? null : { name: 'Nguyễn Văn Hùng', phone: '0912345678' } };
}

/** Hình QR mẫu (không quét được) — dùng chung iPhone + web. Thật: VietQR theo tài khoản nhận tiền của cửa hàng + số tiền. */
export function qrSvg(size) {
  const n = 29; let seed = 7; const rnd = () => (seed = (seed * 9301 + 49297) % 233280) / 233280;
  const corner = (x, y) => x < 7 && y < 7;
  const inF = (x, y) => corner(x, y) || corner(n - 1 - x, y) || corner(x, n - 1 - y);
  let r = '';
  for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) { if (!inF(x, y) && rnd() > 0.52) r += `<rect x="${x}" y="${y}" width="1" height="1"/>`; }
  const f = (x, y) => `<rect x="${x}" y="${y}" width="7" height="7"/><rect x="${x + 1}" y="${y + 1}" width="5" height="5" fill="#fff"/><rect x="${x + 2}" y="${y + 2}" width="3" height="3"/>`;
  return `<svg class="t5qr" width="${size}" height="${size}" viewBox="-2 -2 33 33" role="img" aria-label="Mã QR chuyển khoản"><rect x="-2" y="-2" width="33" height="33" fill="#fff"/><g fill="#0E1116">${r}${f(0, 0)}${f(n - 7, 0)}${f(0, n - 7)}</g></svg>`;
}

/**
 * Khung QR chuyển khoản iPhone (chốt Impeccable Live 2026-12-04, "QR gọn + nút phóng to") — MỚI, ngoài đặc tả TH-05 (như web 2026-12-01):
 * hiện ở Chuyển khoản (tiền CK > 0) và luôn ở Kết hợp (CK = 0 → QR mờ + "Nhập số tiền chuyển khoản để tạo mã cho khách quét."), nằm trên ô "Mã giao dịch". Khung xanh nhạt viền xanh: QR 104 | "Khách quét mã để chuyển khoản",
 * số tiền 20 w700 xanh (= phần chuyển khoản), "Vietcombank · MOSAIC RETAIL DEMO"; hai dòng Số tài khoản / Nội dung có nút sao chép;
 * nút viền xanh "Phóng to mã cho khách quét". Ngân hàng / số TK / nội dung là số mẫu.
 */
export function qrCard(vm) {
  const copy = `<button type="button" class="t5coq-copy" aria-label="Sao chép">${icon('copy')}</button>`;
  const note = vm.customer ? `MRD ${vm.customer.phone}` : 'MRD KHACH LE';
  // Kết hợp: khung luôn hiện; phần CK = 0 → QR mờ + nhắc nhập, không có nút phóng to (2026-12-04, người dùng: "màn kết hợp chưa có mã qr").
  if (vm.bank <= 0) {
    return `<div class="t5coq is-empty"><div class="t5coq-top">${qrSvg(104)}<div class="t5coq-side"><p>Mã QR chuyển khoản</p><span>Nhập số tiền chuyển khoản để tạo mã cho khách quét.</span></div></div></div>`;
  }
  return `<div class="t5coq"><div class="t5coq-top">${qrSvg(104)}<div class="t5coq-side"><p>Khách quét mã để chuyển khoản</p><b>${esc(money(vm.bank))}</b><span>Vietcombank · MOSAIC RETAIL DEMO</span></div></div>
    <dl class="t5coq-info"><div><dt>Số tài khoản</dt><dd>0071 0012 34567${copy}</dd></div><div><dt>Nội dung</dt><dd>${esc(note)}${copy}</dd></div></dl>
    <button type="button" class="t5coq-zoom">${icon('qrCode')}<span>Phóng to mã cho khách quét</span></button></div>`;
}

/** Ô tiền iPhone (chốt 2026-12-04): ô 48, số 18 w600 dấu chấm + "đ" xám; chạm mở bàn phím số. */
const amountField = (value) => `<span class="t5-input t5co-in"><input type="text" readonly value="${esc(value)}"><span>đ</span></span>`;
const field = (label, ctl, hint) => `<label class="t5co-f"><span class="t5co-l">${esc(label)}</span>${ctl}${hint ? `<small>${esc(hint)}</small>` : ''}</label>`;

/** Hàng %: thanh phân đoạn iOS "0% | 50% | 100%"; Khách lẻ → 0% / 50% mờ (không bấm được), chỉ 100%. */
function percentRow(vm) {
  const pay = vm.mode === 'cash' ? vm.cash : vm.bank;
  const p = vm.total === 0 ? 100 : Math.round(pay * 100 / vm.total);
  const on = vm.walkIn ? 2 : percentIndex(p);
  return `<div class="t5co-seg t5co-seg--sm" role="radiogroup" aria-label="Tỷ lệ thanh toán">${['0%', '50%', '100%'].map((t, i) => `<button type="button" role="radio" class="${i === on ? 'is-on' : ''}" aria-checked="${i === on}"${vm.walkIn && i < 2 ? ' disabled' : ''}>${t}</button>`).join('')}</div>`;
}

/** Ô nhập theo phương thức: [Tiền mặt] [Chuyển khoản] (Kết hợp: cả hai, không hàng %), hàng %, [Mã giao dịch + "Không bắt buộc."]. */
function payInputs(vm) {
  const mixed = vm.mode === 'mixed';
  let html = '';
  if (vm.mode === 'cash' || mixed) {
    const hint = mixed ? 'Nhập phần khách trả bằng tiền mặt.' : (vm.canEditCash ? 'Có thể nhập số tiền khác.' : 'Tự động bằng tổng đơn.');
    html += field(mixed ? 'Tiền mặt' : 'Số tiền mặt', amountField(digitsDot(vm.cash)), hint);
  }
  if (vm.mode === 'bank' || mixed) {
    const hint = mixed ? 'Nhập phần khách trả bằng chuyển khoản.' : (vm.canEditBank ? 'Có thể nhập số tiền khác.' : 'Tự động bằng tổng đơn.');
    html += field(mixed ? 'Chuyển khoản' : 'Số tiền chuyển khoản', amountField(digitsDot(vm.bank)), hint);
  }
  if (!mixed) html += percentRow(vm);
  if (vm.mode === 'mixed' || (vm.mode === 'bank' && vm.bank > 0)) html += qrCard(vm);
  if (vm.mode !== 'cash') html += field('Mã giao dịch', `<span class="t5-input t5co-in t5co-in--text"><input type="text" value="${esc(vm.code || '')}" placeholder="Nhập mã giao dịch"></span>`, 'Không bắt buộc.');
  return html;
}

/**
 * Khung phiếu thu: "Khách phải trả" (17 w700) / "Khách trả" (= mặt + chuyển); vạch đứt; "Tiền thừa" / "Công nợ phát sinh" (> 0 → chữ vàng);
 * nợ > 0 → VDatePicker "Ngày hẹn thanh toán *" + "Bắt buộc khi phát sinh công nợ."; = 0 → "Không phát sinh công nợ.".
 */
function receipt(vm) {
  const row = (l, v, cls = '') => `<div class="t5co-rrow${cls}"><span>${esc(l)}</span><b>${esc(v)}</b></div>`;
  const tail = vm.receivable > 0
    ? `<div class="t5co-due">${datePicker({ label: 'Ngày hẹn thanh toán', required: true, hint: 'Chọn ngày hẹn', value: vm.due || '' })}<p>Bắt buộc khi phát sinh công nợ.</p></div>`
    : '<p>Không phát sinh công nợ.</p>';
  return `<div class="t5co-rcpt">${row('Khách phải trả', money(vm.total), ' is-total')}${row('Khách trả', money(vm.paid))}<hr>
    ${row('Tiền thừa', money(vm.change))}${row('Công nợ phát sinh', money(vm.receivable), vm.receivable > 0 ? ' is-warn' : '')}${tail}</div>`;
}

/** Hàng khách: ô tròn 40 chữ cái đầu nền xanh nhạt (Khách lẻ: icon người) + tên 15 w600 / SĐT (Khách lẻ: "Không bắt buộc thông tin"). */
function customerRow(c) {
  const av = c ? esc(c.name.trim().split(/\s+/).slice(-2).map((w) => w[0]).join('').toUpperCase()) : icon('user');
  return `<div class="t5co-cust"><span class="t5co-av${c ? '' : ' is-walk'}">${av}</span><span class="t5co-ct"><b>${esc(c ? c.name : 'Khách lẻ')}</b><span>${esc(c ? c.phone : 'Không bắt buộc thông tin')}</span></span></div>`;
}

/**
 * SG-06 iPhone (chốt Impeccable Live 2026-12-04, "ô phương thức + phiếu thu"): app bar "Thanh toán" + ←.
 * Thân cuộn (khe 12): hàng khách; ba ô phương thức có icon 72 cao (Tiền mặt: đồng xu | Chuyển khoản: QR | Kết hợp: ví) — chọn → viền + nền xanh nhạt;
 * ô nhập tiền 48 + gợi ý; hàng %; [mã giao dịch]; khung phiếu thu (phải trả / khách trả / tiền thừa / công nợ + ngày hẹn).
 * Thanh đáy: chỉ "Tiếp tục" xanh cao 48 (đang kiểm → vòng xoay; chưa đủ điều kiện → mờ). Tổng nằm trong phiếu thu.
 */
export function checkoutPage(state, v, { toastHtml = '' } = {}) {
  const vm = checkoutState(state);
  const tile = (ic, t, key) => `<button type="button" class="t5co-tile${vm.mode === key ? ' is-on' : ''}" role="radio" aria-checked="${vm.mode === key}">${icon(ic)}<span>${t}</span></button>`;
  const body = `<div class="t5co-scroll">${customerRow(vm.customer)}
    <div class="t5co-tiles" role="radiogroup" aria-label="Phương thức">${tile('coins', 'Tiền mặt', 'cash')}${tile('qrCode', 'Chuyển khoản', 'bank')}${tile('wallet', 'Kết hợp', 'mixed')}</div>
    ${payInputs(vm)}${receipt(vm)}</div>`;
  return `<div class="t5-page t5co">${appBar('Thanh toán', { back: true })}${body}
    <footer class="t5co-foot">${button('Tiếp tục', { full: true, loading: vm.busy, disabled: !vm.canFinalize })}</footer>${toastHtml}</div>`;
}

/** Mở thẳng /sales/checkout không kèm đơn: câu bodyDefault trong lề 16 (không icon, không hộp) + khe 16 + "Quay lại tạo đơn" xanh đầy ngang. */
export function checkoutInvalidPage(v) {
  // 2026-12-04 soát iPhone: VEmptyState giữa màn (icon liên kết, tiêu đề, mô tả, nút) thay câu trơn sát đầu trang.
  const body = emptyState({ header: [emptyMedia('link'), emptyTitle('Không mở được thanh toán'), emptyDesc('Hãy quay lại tạo đơn và chọn Thanh toán từ đơn đang soạn.')], content: `${gap(8)}${button('Quay lại tạo đơn')}` });
  return scaffold({ appbar: appBar('Thanh toán', { back: true }), body, placeWidth: v.width, windowWidth: v.width });
}

/** showSalesCheckoutFinalizeSheet: showVBottomSheet không tiêu đề; "Hoàn tất đơn?" H4 w700; khe 8; câu bodySmall; khe 16; "Hoàn tất đơn" xanh; khe 8; "Quay lại"; khe 8. Không nhắc lại số tiền / công nợ. */
export function finalizeSheet() {
  return `<div class="t5-sheetbody16"><h2 class="t5-h4b">Hoàn tất đơn?</h2>${gap(8)}
    <p class="t5-small">Hệ thống sẽ ghi nhận các khoản đã thu, công nợ phát sinh nếu có và hoàn tất đơn. Vui lòng kiểm tra lại trước khi xác nhận.</p>${gap(16)}
    ${button('Hoàn tất đơn', { full: true })}${gap(8)}${button('Quay lại', { variant: 'secondary', full: true })}${gap(8)}</div>`;
}

/** Chạm ô tiền → showVNumericKeypadSheet(money, "Nhập số tiền mặt" / "Nhập số tiền chuyển khoản", "Đơn vị: VND", tone success). */
export const cashKeypad = () => keypadSheet({ title: 'Nhập số tiền mặt', unit: 'Đơn vị: VND', value: '441,000', money: true });

/**
 * "Hoàn tất đơn?" iPhone (chốt Impeccable Live 2026-12-04, phương án "gọn"): tiêu đề 20 w700; câu giải thích giữ nguyên (13/20 xám);
 * khe 20; hai nút 48 cạnh nhau tỉ lệ 1 : 1.6 — "Quay lại" (viền) | "Hoàn tất đơn" (xanh). Đệm đáy 34 (home indicator). Web vẫn dùng finalizeSheet().
 */
export function finalizeSheetMobile() {
  return `<div class="t5fn"><h2>Hoàn tất đơn?</h2><p>Hệ thống sẽ ghi nhận các khoản đã thu, công nợ phát sinh nếu có và hoàn tất đơn. Vui lòng kiểm tra lại trước khi xác nhận.</p>
    <div class="t5fn-btns">${button('Quay lại', { variant: 'secondary' })}${button('Hoàn tất đơn')}</div></div>`;
}
