// SG-01 Đơn nháp trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01 (phương án 1 "Bảng đủ ngang", mật độ Gọn),
// thay cột 720 + thẻ vuốt của Flutter. Cùng ngôn ngữ với bảng PR-01 web Theme 4 (theme-04/app/list-web.js).
// iPhone / cửa sổ hẹp giữ drafts.js. Route /sales/drafts vẫn ngoài khung (không thanh bên).
// Lệch so với Flutter / đặc tả (ghi để plan Flutter quyết):
//   - Đầu trang: nút ← + tiêu đề 28 "Đơn nháp" + "n đơn nháp" thay app bar; nút "Tạo đơn mới" ở đầu trang thay nút + nổi
//     (chuỗi "Tạo đơn mới" là nhãn aria của FAB cũ). Số đếm cần RPC trả tổng (hiện danh sách chỉ phân trang).
//   - Tab có số (Đơn của tôi / Tất cả đơn nháp); tab không chọn lấy số mẫu.
//   - Bảng 5 cột: Khách hàng (+ SĐT / "Tạo bởi") · Ghi chú (badge "Cần kiểm tra" đứng trước) · Mặt hàng · Tổng tiền · Cập nhật.
//   - Xoá: nút thùng rác hiện khi rê chuột / focus vào dòng (web không có vuốt) → mở xác nhận "Xóa đơn nháp?" như cũ.
//   - Chân bảng "Hiển thị n / tổng đơn nháp" (chuỗi mới). Toast nằm giữa đáy (không còn FAB để né).
//   - Rỗng / tìm không ra / lỗi / không quyền vẽ trong thẻ bảng, giữ nguyên chữ của drafts.js.
import { badge, button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, icon, initials, searchBar, skeleton, toast } from './ds.js';
import { DRAFTS, draftTimestamp, money } from './data.js';
import { DELETED_DRAFT, draftListState, phoneLine } from './drafts.js';

const TAB_COUNT = [DRAFTS.filter((d) => d.mine).length, DRAFTS.length];
/** Ca "Vừa xoá": đếm sau khi bỏ nháp đã xoá (rà luồng 2026-12-06). */
// T5-F1 (2026-12-11): ca "Chưa có nháp" tab ghi 0 / 0 (trước vẫn 4 / 6 dù danh sách trống).
const tabCount = (state) => (state === 'toast-deleted' ? TAB_COUNT.map((n) => n - 1) : state === 'empty' ? [0, 0] : TAB_COUNT);

function head(n) {
  return `<div class="t5w-head">
    <button type="button" class="t5w-back" aria-label="Quay lại">${icon('arrowLeft')}</button>
    <div class="t5w-head__t"><h1>Đơn nháp</h1>${n != null ? `<p>${n} đơn nháp</p>` : ''}</div>
    <button type="button" class="t5-btn t5-btn--primary t5w-cta">${icon('plus')}<span>Tạo đơn mới</span></button>
  </div>`;
}

function tabs(sel, loading, counts = TAB_COUNT) {
  return `<div class="t5w-tabs" role="tablist">${['Đơn của tôi', 'Tất cả đơn nháp'].map((label, i) => {
    const on = i === sel;
    return `<button type="button" role="tab" aria-selected="${on}" class="t5w-tab${on ? ' is-on' : ''}"><span>${label}</span>${loading ? '' : `<b>${counts[i]}</b>`}</button>`;
  }).join('')}</div>`;
}

const HEAD_ROW = '<div class="t5w-tr t5w-tr--head"><span>Khách hàng</span><span>Ghi chú</span><span class="is-num">Mặt hàng</span><span class="is-num">Tổng tiền</span><span>Cập nhật</span><span></span></div>';

function row(d, { all, hot }) {
  const noPhone = !(d.phone && d.phone.trim());
  const note = (d.note || '').trim();
  return `<div class="t5w-tr${hot ? ' is-hot' : ''}" tabindex="0" role="button" aria-label="${esc(d.customer)}">
      <span class="t5w-cust"><span class="t5w-av" aria-hidden="true">${esc(initials(d.customer))}</span><span><b>${esc(d.customer)}</b><small${noPhone && !all ? ' class="is-muted"' : ''}>${esc(phoneLine(d, all))}</small></span></span>
      <span class="t5w-note">${d.needsCheck ? badge('Cần kiểm tra', { tone: 'warning', small: true }) : ''}${note ? `<em>${esc(note)}</em>` : '<em class="is-empty">—</em>'}</span>
      <span class="is-num">${d.lines}</span>
      <span class="is-num t5w-total">${money(d.total)}</span>
      <span class="t5w-at">${esc(draftTimestamp(d.at))}</span>
      <span class="t5w-act"><button type="button" class="t5w-del" aria-label="Xóa đơn nháp của ${esc(d.customer)}">${icon('trash')}</button><i class="t5w-go">${icon('chevronRight')}</i></span>
    </div>`;
}

const skelRow = () => `<div class="t5w-tr t5w-tr--skel"><span class="t5w-cust">${skeleton(32, { radius: 16, w: '32px' })}<span>${skeleton(14, { w: '160px', radius: 4 })}${skeleton(12, { w: '90px', radius: 4 })}</span></span><span>${skeleton(12, { w: '200px', radius: 4 })}</span><span class="is-num">${skeleton(14, { w: '24px', radius: 4 })}</span><span class="is-num">${skeleton(14, { w: '88px', radius: 4 })}</span><span>${skeleton(12, { w: '48px', radius: 4 })}</span><span></span></div>`;

const center = (html) => `<div class="t5w-center">${html}</div>`;
const box = ({ media, title, titleHtml = '', desc, action = '', tone = '' }) => center(emptyState({
  header: [emptyMedia(media), titleHtml || emptyTitle(title), emptyDesc(desc)], content: action ? `${gap(4)}${action}` : '', tone, fill: false,
}));

function body(state, st) {
  if (state === 'loading') return `${HEAD_ROW}<div class="t5w-rows">${skelRow().repeat(8)}</div>`;
  if (state === 'error') {
    return box({ media: 'close', tone: 'danger', titleHtml: '<h2 class="t5-empty__title t5-danger-title">Không thể tải đơn nháp</h2>', desc: 'Không thể tải danh sách đơn nháp', action: button('Thử lại', { variant: 'tertiary', tone: 'danger', cls: 't5-btn--fg-danger' }) });
  }
  if (state === 'blocked') return box({ media: 'lock', title: 'Không thể mở đơn nháp', desc: 'Anh/chị không có quyền truy cập khu vực bán hàng.' });
  // T5-F1 (2026-12-11): bỏ nút "Tải lại" luôn mờ như bản iPhone (soát 2026-12-04) — nút chết, lối tạo đơn là "Tạo đơn mới" ở đầu trang.
  if (state === 'empty') return box({ media: 'info', title: 'Chưa có đơn nháp', desc: 'Các đơn được lưu nháp sẽ xuất hiện tại đây.' });
  if (state === 'no-result') return box({ media: 'search', title: 'Không tìm thấy đơn nháp', desc: `Không có đơn nháp phù hợp với '${st.query}'.`, action: button('Xóa tìm kiếm', { variant: 'tertiary' }) });
  let items = st.items;
  if (state === 'search') items = items.filter((d) => d.customer.toLowerCase().includes('hùng'));
  const all = st.tab === 1;
  const rows = items.map((d, i) => row(d, { all, hot: (state === 'swipe' || state === 'all-swipe') && i === 0 })).join('');
  let tail = '';
  if (state === 'more') tail = skelRow();
  if (state === 'more-error') tail = `<div class="t5w-more"><button type="button" class="t5-tbicon">${icon('refresh')}<span>Không thể tải thêm đơn nháp · Thử lại</span></button></div>`;
  return `${HEAD_ROW}<div class="t5w-rows"${state.startsWith('more') ? ' data-scroll-end' : ''}>${rows}${tail}</div>
    <div class="t5w-foot">Hiển thị <b>${items.length}</b> / ${state === 'search' ? items.length : tabCount(state)[st.tab]} đơn nháp</div>`;
}

/** Trang SG-01 web: đầu trang + một thẻ (tab · ô tìm · bảng · chân). */
export function webDraftListPage(state, { toastHtml = '' } = {}) {
  const st = draftListState(state);
  const loading = state === 'loading';
  const count = ['loaded', 'swipe', 'more', 'more-error'].includes(state) || state.startsWith('toast') ? tabCount(state)[0] : state.startsWith('all') ? TAB_COUNT[1] : null;
  return `<div class="t5-page t5w">${head(count)}<div class="t5w-card">${tabs(st.tab, loading, tabCount(state))}
    <div class="t5w-tools"><div class="t5w-search">${searchBar({ value: st.query, hint: 'Tìm theo khách hàng, SĐT, ghi chú', clear: !!st.query })}</div></div>
    ${body(state, st)}</div>${toastHtml}</div>`;
}

/** Toast web: giữa đáy trang (không có FAB). */
export const webDraftToast = (type, title, message) => toast(type, title, message, { bottom: 24 });

/**
 * Xác nhận xoá nháp trên web — hộp 480 giữa màn trên bảng (chốt Impeccable Live 2026-12-01, phương án 2), thay sheet đáy của Flutter.
 * Tiêu đề "Xóa đơn nháp?" chữ đen; câu "Đơn nháp này sẽ bị xóa và không thể khôi phục." (tên khách chuyển vào khung tóm tắt — chuỗi mới);
 * khung tóm tắt: tên khách | tổng tiền, SĐT | "n mặt hàng · mốc giờ"; chân phải: "Quay lại" viền xám, "Xóa" nền đỏ + icon thùng rác.
 */
export function webDiscardDialog(d) {
  return `<div class="sh-scrim t5xd-scrim"><section class="t5xd" role="alertdialog" aria-modal="true" aria-label="Xóa đơn nháp">
    <div class="t5xd-head"><h2>Xóa đơn nháp?</h2></div>
    <div class="t5xd-body"><p>Đơn nháp này sẽ bị xóa và không thể khôi phục.</p>
      <div class="t5xd-sum"><b>${esc(d.customer)}</b><b class="is-money">${money(d.total)}</b><small>${esc(phoneLine(d, false))}</small><small>${d.lines} mặt hàng · ${esc(draftTimestamp(d.at))}</small></div></div>
    <div class="t5xd-foot"><button type="button" class="t5-btn t5-btn--secondary"><span>Quay lại</span></button><button type="button" class="t5xd-danger">${icon('trash')}<span>Xóa</span></button></div>
  </section></div>`;
}
