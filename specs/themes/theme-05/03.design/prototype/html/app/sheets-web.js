// SG-04 Chọn khách hàng trên web (khung ≥ 1024) — hộp 560 giữa màn, chốt qua Impeccable Live 2026-12-01 (phương án 1 "Hộp danh sách"),
// thay sheet đáy cao 72% màn. iPhone / cửa sổ hẹp giữ sheets.js customerSheet.
// Đầu hộp: "Chọn khách hàng" H3 + ×; ô tìm "Tìm tên, SĐT hoặc mã KH"; danh sách cuộn: "Khách lẻ" (✓ khi chọn) · vạch · số đếm · khách
// (chữ viết tắt tròn, tên w600, phụ "SĐT · vai trò · MST" 1 dòng; ngừng hoạt động mờ, không bấm được; khách đang chọn nền xanh nhạt + ✓).
// Chân: "Bấm một khách để chọn" (chuỗi mới) | "Tạo nhanh khách hàng" (nút viền xanh + icon). Chạm dòng là chọn và đóng ngay (như Flutter).
import { button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, icon, initials, searchBar, skeleton } from './ds.js';
import { CUSTOMERS, customerSubtitle, money } from './data.js';
import { banner, checkbox, field, fieldDesc, fieldLabel, input, textArea } from './ds.js';
import { duplicateSheet, priceConfirmSheet, quickDiscardSheet } from './sheets.js';

const check = `<span class="t5ck-check">${icon('check')}</span>`;

function row({ title, sub, av, on = false, off = false }) {
  return `<button type="button" class="t5ck-row${on ? ' is-on' : ''}${off ? ' is-off' : ''}"${off ? ' disabled' : ''}>${av}<span><b>${esc(title)}</b><small>${esc(sub)}</small></span>${on ? check : '<span></span>'}</button>`;
}

function body(state) {
  if (state === 'loading') return `<div class="t5ck-skel">${skeleton(18, { w: '120px', radius: 4 })}${Array.from({ length: 5 }, () => skeleton(52, { radius: 8 })).join('')}</div>`;
  const box = (h, tone = '', content = '') => `<div class="t5ck-empty">${emptyState({ header: h, tone, content, fill: false })}</div>`;
  if (state === 'empty') return box([emptyMedia('users'), emptyTitle('Chưa có khách hàng'), emptyDesc('Tiếp tục với Khách lẻ hoặc tạo nhanh.')]);
  if (state === 'no-result') return box([emptyMedia('search'), emptyTitle('Không tìm thấy khách hàng'), emptyDesc('Không có kết quả cho “xyz”.')]);
  if (state === 'error') return box([emptyMedia('alert'), emptyTitle('Không thể tải khách hàng'), emptyDesc('Kiểm tra kết nối và thử lại.')], 'danger', `${gap(4)}${button('Thử lại', { variant: 'tertiary', tone: 'danger', cls: 't5-btn--fg-danger' })}`); // rà luồng 2026-12-06
  const items = state === 'search' ? CUSTOMERS.filter((c) => /an|hùng/i.test(c.name)).slice(0, 2) : CUSTOMERS;
  const count = state === 'search' ? `${items.length} kết quả · “an”` : `${items.length} khách hàng`;
  const sel = state === 'selected' ? 'c2' : null;
  return `<p class="t5ck-cap">${esc(count)}</p>${items.map((c) => row({ title: c.name, sub: customerSubtitle(c), av: `<span class="t5ck-av">${esc(initials(c.name))}</span>`, on: c.id === sel, off: !!c.inactive })).join('')}`;
}

export function webCustomerDialog(state = 'loaded') {
  const q = { search: 'an', 'no-result': 'xyz' }[state] || '';
  const walk = row({ title: 'Khách lẻ', sub: 'Không phát sinh công nợ', av: `<span class="t5ck-av is-walk">${icon('user')}</span>`, on: state !== 'selected' });
  return `<div class="sh-scrim t5ck-scrim"><section class="t5ck" role="dialog" aria-modal="true" aria-label="Chọn khách hàng">
    <div class="t5ck-head"><h2>Chọn khách hàng</h2><button type="button" class="t5ck-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t5ck-search">${searchBar({ value: q, hint: 'Tìm tên, SĐT hoặc mã KH', clear: !!q })}</div>
    <div class="t5ck-list">${walk}<div class="t5ck-sep"></div>${body(state)}</div>
    <div class="t5ck-foot"><span>Bấm một khách để chọn</span><button type="button" class="t5ck-new">${icon('userPlus')}<span>Tạo nhanh khách hàng</span></button></div>
  </section></div>`;
}

// ---------------------------------------------------------------- SG-04 Tạo nhanh khách hàng trên web
// Hộp 600 giữa màn, chốt qua Impeccable Live 2026-12-01 (phương án 1 "Hai cột"), thay sheet đáy. Giữ chữ của sheets.js quickCreateSheet.
// Đầu hộp: tiêu đề H3 + câu dẫn + ×. Thân: "Loại khách hàng *" thành nút gạt có icon (Cá nhân | Tổ chức); "Tên khách hàng *" đầy ngang;
// "Số điện thoại *" | "Mã số thuế" cùng hàng; "Địa chỉ" đầy ngang (2 dòng). Chân phải: "Hủy" (mới — Flutter chỉ có ×) | "Tạo & chọn khách hàng".
// Banner lỗi tạo nằm cuối thân. "Bỏ thay đổi?" và "Trùng SĐT" là hộp nhỏ 420 chồng lên hộp này (giữ chữ + nút như sheet cũ).

export function webQuickCreateDialog(state = 'empty') {
  const org = state === 'org';
  const filled = state === 'filled' || state === 'submitting' || state === 'error' || state === 'discard' || state === 'duplicate';
  const invalid = state === 'invalid';
  const name = org ? 'Công ty TNHH Thú y Hoà Bình' : filled ? 'Phạm Minh Tuấn' : '';
  const phone = state === 'duplicate' ? '0912345678' : filled ? '0978123456' : org ? '0283 999 1234' : '';
  const seg = `<div class="t5-field">${fieldLabel('Loại khách hàng', true)}<div><div class="t5qc-seg" role="radiogroup">${[['user', 'Cá nhân', !org], ['building', 'Tổ chức', org]].map(([ic, l, on]) => `<button type="button" role="radio" aria-checked="${on}" class="${on ? 'is-on' : ''}">${icon(ic)}${l}</button>`).join('')}</div></div></div>`;
  const nameCtl = field({ label: 'Tên khách hàng', required: true, control: input({ value: name, hint: org ? 'Ví dụ: Công ty Minh Phát' : 'Ví dụ: Nguyễn Văn Bình', invalid }), error: invalid ? 'Vui lòng nhập tên khách hàng' : null });
  const phoneCtl = field({ label: 'Số điện thoại', required: true, control: input({ value: phone, hint: 'Ví dụ: 0988123456', invalid }), error: invalid ? 'Vui lòng nhập số điện thoại' : null });
  const taxCtl = `<div class="t5-field">${fieldLabel('Mã số thuế')}${input({ value: org ? '0315678901' : '', hint: 'Ví dụ: 0101234567' })}${fieldDesc('Không bắt buộc')}</div>`;
  const addrCtl = `<div class="t5-field">${fieldLabel('Địa chỉ')}${textArea({ value: org ? '25 Nguyễn Thị Minh Khai, Quận 1, TP. HCM' : '', hint: 'Ví dụ: 123 Đường ABC, Quận XYZ, TP. HCM', minLines: 2 })}${fieldDesc('Không bắt buộc')}</div>`;
  const err = state === 'error' ? banner('error', 'Không thể tạo khách hàng', 'Không thể kết nối để tạo khách hàng. Vui lòng thử lại.') : '';
  const busy = state === 'submitting';
  const dialog = `<div class="sh-scrim t5qc-scrim"><section class="t5qc" role="dialog" aria-modal="true" aria-label="Tạo nhanh khách hàng">
    <div class="t5qc-head"><div><h2>Tạo nhanh khách hàng</h2><p>Chỉ nhập thông tin cần thiết để tiếp tục bán hàng.</p></div><button type="button" class="t5qc-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t5qc-body">${seg}${nameCtl}<div class="t5qc-g2">${phoneCtl}${taxCtl}</div>${addrCtl}${err}</div>
    <div class="t5qc-foot"><button type="button" class="t5-btn t5-btn--secondary"${busy ? ' disabled' : ''}><span>Hủy</span></button><button type="button" class="t5-btn t5-btn--primary${busy ? ' is-loading' : ''}"${busy ? ' disabled' : ''}>${busy ? '<span class="t5-spin t5-spin--18"></span>' : ''}<span>Tạo &amp; chọn khách hàng</span></button></div>
  </section></div>`;
  const mini = (body, label) => `<div class="sh-scrim t5qc-scrim t5qc-scrim--top"><section class="t5qc-mini" role="alertdialog" aria-modal="true" aria-label="${label}">${body}</section></div>`;
  if (state === 'discard') return dialog + mini(quickDiscardSheet(), 'Bỏ thay đổi chưa lưu');
  if (state === 'duplicate') return dialog + mini(duplicateSheet(), 'Có thể khách hàng đã tồn tại');
  return dialog;
}

// ---------------------------------------------------------------- SG-05 Điều chỉnh giá trên web
// Hộp 520 giữa màn, chốt qua Impeccable Live 2026-12-01 (phương án 1 "Một cột"), thay sheet đáy + bàn phím số (web gõ thẳng vào ô).
// Đầu hộp: "Điều chỉnh giá" + "<tên SP> · <đv>" + ×. Thân: 2 ô tham chiếu "Giá riêng áp dụng" | "Giá niêm yết" (thay thẻ SP có ảnh);
// "Cách điều chỉnh" nút gạt Đơn giá | Giảm tiền | Giảm %; "Nhập điều chỉnh" ô gõ được (đ / %) + "Áp dụng cho 1 Lon";
// khung xanh "Giá sau điều chỉnh" (chuỗi mới — Flutter không xem trước); [banner "Dưới giá sàn"]; ô tích "Lưu làm giá riêng" + mô tả.
// Chân phải: "Hủy" | "Áp dụng". Xác nhận dưới sàn / ghi đè: hộp nhỏ 420 chồng lên (giữ chữ của priceConfirmSheet).
const ADJ_WEB = {
  default: { mode: 0, value: '16.000', applied: 16000 },
  amount: { mode: 1, value: '3.000', applied: 15000 },
  percent: { mode: 2, value: '10', applied: 16200 },
  below: { mode: 0, value: '14.000', applied: 14000, below: true },
  'save-private': { mode: 0, value: '15.500', applied: 15500, save: true },
  'walk-in': { mode: 0, value: '16.000', applied: 16000, walkIn: true },
};

export function webPriceDialog(state = 'default') {
  const key = { keypad: 'default', 'keypad-percent': 'percent', 'confirm-below': 'below', 'confirm-overwrite': 'save-private' }[state] || state;
  const a = ADJ_WEB[key] || ADJ_WEB.default;
  const seg = ['Đơn giá', 'Giảm tiền', 'Giảm %'].map((l, i) => `<button type="button" role="radio" aria-checked="${i === a.mode}" class="${i === a.mode ? 'is-on' : ''}">${l}</button>`).join('');
  const focus = state === 'keypad' || state === 'keypad-percent';
  const dialog = `<div class="sh-scrim t5pa-scrim"><section class="t5pa" role="dialog" aria-modal="true" aria-label="Điều chỉnh giá">
    <div class="t5pa-head"><div><h2>Điều chỉnh giá</h2><p>Pate cho mèo vị cá ngừ 85g · Lon</p></div><button type="button" class="t5pa-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t5pa-body">
      <div class="t5pa-refs">${a.walkIn ? '' : '<div class="t5pa-ref"><small>Giá riêng áp dụng</small><b>16.000đ<i>/Lon</i></b></div>'}<div class="t5pa-ref"><small>Giá niêm yết</small><b>18.000đ<i>/Lon</i></b></div><div class="t5pa-ref"><small>Giá sàn hiện tại</small><b>15.000đ<i>/Lon</i></b></div></div>
      <div><p class="t5pa-lbl">Cách điều chỉnh</p><div class="t5pa-seg" role="radiogroup">${seg}</div></div>
      <div><p class="t5pa-lbl">Nhập điều chỉnh</p><label class="t5pa-in${focus ? ' is-focus' : ''}"><input type="text" inputmode="decimal" value="${a.value}"><span>${a.mode === 2 ? '%' : 'đ'}</span></label><p class="t5pa-hint">Áp dụng cho 1 Lon</p></div>
      <div class="t5pa-new${a.below ? ' is-warn' : ''}"><span>Giá sau điều chỉnh</span><b>${money(a.applied)}<i>/Lon</i></b></div>
      ${a.below ? banner('warning', 'Dưới giá sàn', 'Giá sàn hiện tại: 15.000đ/Lon') : ''}
      ${!a.walkIn && !a.save ? `<p class="t5pn-note">${icon('info')}<span>Dòng đang dùng giá riêng — bật <b>Lưu làm giá riêng</b> để đổi giá.</span></p>` : ''}
      <div class="t5pa-save${a.walkIn ? ' t5-dim' : ''}">${checkbox('Lưu làm giá riêng', !!a.save)}<p>Lưu ngay làm giá riêng cho khách hàng này.</p>${a.walkIn ? '<p>Chọn khách hàng để lưu giá riêng.</p>' : ''}</div>
    </div>
    <div class="t5pa-foot"><button type="button" class="t5-btn t5-btn--secondary"><span>Hủy</span></button><button type="button" class="t5-btn t5-btn--primary"><span>Áp dụng</span></button></div>
  </section></div>`;
  const mini = (body, label) => `<div class="sh-scrim t5qc-scrim t5qc-scrim--top"><section class="t5qc-mini" role="alertdialog" aria-modal="true" aria-label="${label}">${body}</section></div>`;
  if (state === 'confirm-below') return dialog + mini(priceConfirmSheet('below'), 'Xác nhận giá dưới sàn');
  if (state === 'confirm-overwrite') return dialog + mini(priceConfirmSheet('overwrite'), 'Xác nhận ghi đè giá riêng');
  return dialog;
}
