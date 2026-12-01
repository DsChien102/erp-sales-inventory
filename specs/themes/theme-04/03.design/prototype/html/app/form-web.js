// PR-04 Tạo / sửa giá riêng trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01 (phương án 3 "Hộp thoại"),
// thay màn toàn trang cột 720 của Flutter. Cùng cách Theme 2 web mở màn con (formDialog trên khu danh sách).
// Trang nền là bảng Giá riêng (list-web.js) dưới lớp phủ; hộp 640: tiêu đề + × | thân cuộn | chân "Hủy | Lưu" canh phải.
// Thân giữ nguyên các phần, nhãn, chữ của form.js; ô Sản phẩm | Đơn vị bán và Từ ngày | Đến ngày xếp 2 cột; tên phần thành nhãn nhỏ.
// Chặn (không quyền / dữ liệu đã đổi) vẽ trong cùng hộp. iPhone / cửa sổ hẹp giữ form.js.
// Chưa đổi: màn chọn khách / sản phẩm / đơn vị (PR-05…07) và các sheet của form vẫn như Flutter.
import { badge, button, datePicker, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, field, gap, icon, moneyField, pickerField, textAreaCounter, textAreaPlain, toast } from './ds.js';
import { identityCard, isValid, lastUpdatedCard, showSummary, summaryCard, warnings } from './form.js';
import { webListPage } from './list-web.js';
import { listState } from './list.js';

const sec = (t) => `<p class="t4fd-sec">${esc(t)}</p>`;

function body(f) {
  const edit = f.mode === 'edit';
  const unitEnabled = !!f.product && !edit;
  const kh = pickerField({ label: 'Khách hàng', required: true, value: f.customer, hint: 'Tìm và chọn khách hàng...' });
  const sp = pickerField({ label: 'Sản phẩm', required: true, value: f.product, hint: 'Tìm và chọn sản phẩm...' });
  const dv = pickerField({ label: 'Đơn vị bán', required: true, value: f.unit, hint: f.product ? 'Chọn đơn vị bán...' : 'Chọn sản phẩm trước', disabled: !unitEnabled });
  const priceText = f.price != null ? String(f.price).replace(/\B(?=(\d{3})+(?!\d))/g, ',') : '';
  return `${warnings(f)}
    ${sec('Thông tin áp dụng')}${edit ? identityCard(f) : `${kh}<div class="t4fd-g2">${sp}${dv}</div>`}
    ${sec('Mức giá áp dụng')}<div class="t4fd-g2">${moneyField({ label: 'Giá riêng cho khách', required: true, value: priceText })}<span></span></div>
    ${showSummary(f) ? summaryCard(f) : ''}
    ${sec('Thời gian hiệu lực')}<div class="t4fd-g2">${datePicker({ label: 'Từ ngày', required: true, value: f.from, hint: 'Chọn ngày' })}${datePicker({ label: 'Đến ngày', value: f.to, hint: 'Không giới hạn' })}</div>
    ${field({ label: 'Ghi chú', control: textAreaCounter({ value: f.note, lines: 2, max: 500 }) })}
    ${edit ? lastUpdatedCard(f) : ''}`;
}

function dialog({ title, sub = '', inner, foot = '', cls = '' }) {
  return `<div class="sh-scrim sh-scrim--dialog t4fd-scrim"><section class="t4fd ${cls}" role="dialog" aria-modal="true" aria-label="${esc(title)}">
    <header class="t4fd-head"><div><h2>${esc(title)}</h2>${sub ? `<p>${esc(sub)}</p>` : ''}</div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4fd-body">${inner}</div>
    ${foot ? `<footer class="t4fd-foot">${foot}</footer>` : ''}
  </section></div>`;
}

const backdrop = () => webListPage(listState('loaded'));

export function webFormPage(f, { toastHtml = '' } = {}) {
  const edit = f.mode === 'edit';
  const foot = `${button('Hủy', { variant: 'secondary', disabled: f.submitting })}${button(f.submitting ? 'Đang lưu...' : 'Lưu', { disabled: f.submitting || !isValid(f) })}`;
  return `${backdrop()}${dialog({ title: edit ? 'Sửa giá riêng' : 'Tạo giá riêng', sub: edit ? f.customer : '', inner: body(f), foot })}${toastHtml}`;
}

/** Toast lỗi lưu trên web: rộng 480 giữa cửa sổ, nổi ngay trên chân "Hủy | Lưu" của hộp (không đè nút). */
export const webSaveErrorToast = () => toast('danger', 'Lỗi', 'Không thể lưu giá riêng. Vui lòng thử lại.', { bottom: 124, left: 369, width: 542 });

const blocked = ({ ic, tone, title, desc, action }) => {
  const h = [emptyMedia(ic), emptyTitle(title), emptyDesc(desc)];
  return emptyState({ header: h, tone, fill: false, content: `${gap(24)}${button(action)}` });
};

export function webFormNoPermission(edit) {
  return `${backdrop()}${dialog({ title: edit ? 'Sửa giá riêng' : 'Tạo giá riêng', cls: 't4fd--blocked', inner: blocked({ ic: 'lock', tone: 'primary', title: edit ? 'Bạn không có quyền sửa giá riêng' : 'Bạn không có quyền tạo giá riêng', desc: edit ? 'Liên hệ quản trị viên nếu bạn cần quyền chỉnh sửa giá riêng.' : 'Liên hệ quản trị viên nếu bạn cần quyền tạo giá riêng.', action: 'Đóng' }) })}`;
}

export function webFormStateChanged() {
  return `${backdrop()}${dialog({ title: 'Sửa giá riêng', cls: 't4fd--blocked', inner: blocked({ ic: 'refresh', tone: 'warning', title: 'Giá riêng đã được cập nhật', desc: 'Giá riêng này vừa được cập nhật bởi người khác. Vui lòng tải lại trước khi sửa.', action: 'Tải lại' }) })}`;
}

// ---------------------------------------------------------------- "Đến ngày" trên web (chốt Impeccable Live 2026-12-01, phương án 2)
// Hộp 360 giữa màn thay sheet 2 bước (sheet → lịch): nút "Không giới hạn" (đang chọn: nền xanh nhạt + ✓) ở đầu,
// dưới là lịch tháng mở sẵn; ngày trước "Từ ngày" mờ, không chọn được. Chân "Hủy | Xong".
// Chữ mới: "hoặc chọn ngày cụ thể", tiêu đề tháng, "Xong". Tuần bắt đầu thứ Hai (T2 … CN).
/** Lịch một tháng: year, month (1–12), minDay = ngày nhỏ nhất chọn được trong tháng, sel = ngày đang chọn (null nếu không). */
function monthGrid({ year, month, minDay = 1, sel = null }) {
  const first = new Date(Date.UTC(year, month - 1, 1)).getUTCDay(); // 0 = CN
  const offset = (first + 6) % 7;
  const days = new Date(Date.UTC(year, month, 0)).getUTCDate();
  let cells = '<span></span>'.repeat(offset);
  for (let d = 1; d <= days; d++) {
    const dis = d < minDay;
    cells += `<button type="button" class="t4ed-day${dis ? ' is-dis' : ''}${d === sel ? ' is-on' : ''}"${dis ? ' disabled' : ''}>${d}</button>`;
  }
  return `<div class="t4ed-cal"><div class="t4ed-calhead"><button type="button" class="t4ed-nav" aria-label="Tháng trước">${icon('chevronLeft')}</button><b>Tháng ${month}, ${year}</b><button type="button" class="t4ed-nav" aria-label="Tháng sau">${icon('chevronRight')}</button></div>
    <div class="t4ed-grid">${['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'].map((w) => `<i>${w}</i>`).join('')}${cells}</div></div>`;
}

/** Ca "Đến ngày" của form (filled: Từ ngày 22/11/2026, Đến ngày trống = Không giới hạn). */
export function webEffectiveToDialog() {
  return `<div class="sh-scrim sh-scrim--dialog t4ed-scrim"><section class="t4ed" role="dialog" aria-modal="true" aria-label="Đến ngày">
    <header class="t4fd-head"><div><h2>Đến ngày</h2></div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4ed-body">
      <button type="button" class="t4ed-unl is-on" aria-pressed="true">${icon('check')}<span>Không giới hạn</span></button>
      <p class="t4ed-or">hoặc chọn ngày cụ thể</p>
      ${monthGrid({ year: 2026, month: 11, minDay: 22 })}
    </div>
    <footer class="t4fd-foot">${button('Hủy', { variant: 'secondary' })}${button('Xong')}</footer>
  </section></div>`;
}

// ---------------------------------------------------------------- "Tự động ghi đè giá trùng?" trên web (chốt Impeccable Live 2026-12-01, phương án 2)
// Hộp 480 giữa màn thay sheet đáy: câu hỏi, khách + "sản phẩm · đơn vị", ô so sánh giá riêng "Đang áp dụng" (gạch) ↓ "Giá mới",
// ghi chú xám thay banner xanh; "Hủy | Ghi đè & Lưu". Chữ mới: nhãn "Giá mới".
// Cần dữ liệu giá riêng đang trùng (giá + hiệu lực) lúc mở hộp — Flutter hiện chỉ có conflictId sau khi máy chủ báo trùng.
const ruleRow = (tag, tone, price, eff, old) => `<div class="t4ow-rule${old ? ' is-old' : ''}"><span class="t4ow-rule__tag">${badge(tag, { tone, small: true })}</span><b>${esc(price)}</b><small>Hiệu lực: ${esc(eff)}</small></div>`;

/** Ca ghi đè của form filled: giá riêng r1 đang áp dụng (01/07/2026 – Không giới hạn) bị thay bởi giá mới từ 22/11/2026. */
export function webOverwriteDialog() {
  return `<div class="sh-scrim sh-scrim--dialog t4ed-scrim"><section class="t4ow" role="dialog" aria-modal="true" aria-label="Tự động ghi đè giá trùng?">
    <header class="t4fd-head"><div><h2>Tự động ghi đè giá trùng?</h2></div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4ow-body">
      <p class="t4ow-q">Bạn có chắc muốn tự động ghi đè giá riêng này?</p>
      <div class="t4ow-who"><b>Công ty TNHH Thú y An Phát</b><span>Amoxicillin 500mg · Hộp</span></div>
      <div class="t4ow-cmp">${ruleRow('Đang áp dụng', 'neutral', '105.000đ', '01/07/2026 – Không giới hạn', true)}<span class="t4ow-arrow" aria-hidden="true">${icon('arrowDown')}</span>${ruleRow('Giá mới', 'success', '105.000đ', '22/11/2026 – Không giới hạn', false)}</div>
      <p class="t4ow-note">Tạo giá riêng này sẽ tự động ghi đè giá riêng đang áp dụng trùng khoảng thời gian (nếu có).</p>
    </div>
    <footer class="t4fd-foot">${button('Hủy', { variant: 'secondary' })}${button('Ghi đè & Lưu')}</footer>
  </section></div>`;
}

// ---------------------------------------------------------------- "Rời khỏi màn hình?" trên web (chốt Impeccable Live 2026-12-01, phương án 2)
// Hộp 340 chữ canh giữa thay sheet đáy; hai nút xếp dọc đầy ngang: "Ở lại chỉnh sửa" (nút chính) rồi "Rời khỏi" (chữ đỏ) —
// kéo người dùng về lựa chọn an toàn. Chữ giữ nguyên leaveSheet (form.js).
export function webLeaveDialog() {
  return `<div class="sh-scrim sh-scrim--dialog t4ed-scrim"><section class="t4lvd" role="alertdialog" aria-modal="true" aria-label="Rời khỏi màn hình?">
    <h2>Rời khỏi màn hình?</h2><p>Những thay đổi chưa lưu sẽ bị mất.</p>
    <div class="t4lvd-stack">${button('Ở lại chỉnh sửa', { full: true })}${button('Rời khỏi', { variant: 'tertiary', tone: 'danger', full: true })}</div>
  </section></div>`;
}

// ---------------------------------------------------------------- "Lưu thay đổi?" trên web (chốt Impeccable Live 2026-12-01, phương án 2)
// Hộp 520 giữa màn: đầu hộp tiêu đề + câu hỏi + ×; hai thẻ "Hiện tại" → "Sau khi lưu" (giá lớn mono + "Đến ngày: …"; thẻ sau nền xanh nhạt);
// đổi ngày → ghi chú xám "Lưu ý tự động ghi đè…" (thay banner xanh); ô lý do + "n/200"; "Hủy | Lưu thay đổi". Chữ mới: "Hiện tại", "Sau khi lưu".
export function webSaveConfirmDialog({ oldPrice, newPrice, oldTo, newTo, reason = '' }) {
  const dateChanged = oldTo !== newTo;
  const cardHtml = (label, price, to, isNew) => `<div class="t4sv2-card${isNew ? ' is-new' : ''}"><small>${label}</small><b>${esc(price)}</b><span>Đến ngày: ${esc(to)}</span></div>`;
  return `<div class="sh-scrim sh-scrim--dialog t4ed-scrim"><section class="t4sv2" role="dialog" aria-modal="true" aria-label="Xác nhận lưu thay đổi giá riêng">
    <header class="t4fd-head"><div><h2>Lưu thay đổi?</h2><p>Bạn có chắc muốn cập nhật giá riêng này?</p></div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4sv2-body">
      <div class="t4sv2-pair">${cardHtml('Hiện tại', oldPrice, oldTo, false)}<span class="t4sv2-arr" aria-hidden="true">${icon('arrowRight')}</span>${cardHtml('Sau khi lưu', newPrice, newTo, true)}</div>
      ${dateChanged ? '<p class="t4ow-note"><b>Lưu ý tự động ghi đè.</b> Cập nhật thời gian hiệu lực này sẽ tự động ghi đè giá riêng đang áp dụng trùng khoảng thời gian (nếu có).</p>' : ''}
      <div>${field({ label: 'Lý do thay đổi (không bắt buộc)', control: textAreaPlain({ value: reason, hint: 'Nhập lý do thay đổi...', lines: 2 }) })}<p class="t4sv2-count">${reason.length}/200</p></div>
    </div>
    <footer class="t4fd-foot">${button('Hủy', { variant: 'secondary' })}${button('Lưu thay đổi')}</footer>
  </section></div>`;
}
