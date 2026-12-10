// PR-01 trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01 (phương án 1 "Bảng đủ ngang", mật độ Gọn),
// thay thân cột 720 + thẻ của Flutter. Cùng ngôn ngữ với bảng SP-01 web Theme 2 (theme-02/app/list-web.js).
// iPhone / cửa sổ hẹp giữ list.js. Route /pricing vẫn ngoài khung (không thanh bên).
// Lệch so với Flutter / đặc tả (ghi để plan Flutter quyết):
//   - Đầu trang: tiêu đề 28 "Giá riêng" + "n giá riêng" thay app bar; nút "Thêm giá riêng" ở đầu trang thay nút + nổi.
//   - 3 chip lọc nhanh thành tab có số (Tất cả / Đang áp dụng / Dưới giá sàn). Số từng tab cần RPC đếm theo tab (hiện chỉ có tổng
//     của bộ lọc đang chọn): tab đang chọn hiện tổng thật, tab khác lấy số mẫu.
//   - Nút lọc thành nút chữ "Bộ lọc" (+ số bộ lọc khi đang lọc); "Sắp xếp: …" thành nút có icon, cùng hàng với ô tìm.
//   - Bảng 6 cột: Khách hàng · Sản phẩm (+ "Đơn vị: …") · Giá riêng · Giá niêm yết · Hiệu lực · Trạng thái; giá riêng dưới sàn chữ đỏ; "Dưới giá sàn" nằm ở cột Trạng thái, dưới badge trạng thái, dạng icon cảnh báo + chữ đỏ (không nền,
//     chốt Live 2026-12-01 — thay badge đỏ dưới giá).
//   - Chân bảng "Hiển thị n / tổng giá riêng" (chuỗi mới).
//   - Lỗi tải / không quyền / rỗng vẽ trong thẻ bảng, giữ nguyên chữ của list.js.
import { badge, button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, icon, initials, searchBar, skeleton } from './ds.js';
import { STATUS, money } from './data.js';
import { SORTS, activeCount, bodyBranch, effectiveText, isNoResult, noResultParts, sortLabel } from './list.js';

/** Số mẫu cho tab không chọn (Tất cả 24 · Đang áp dụng 15 · Dưới giá sàn 1, cùng số với các ca chip). */
const TAB_SAMPLE = { all: 24, applying: 15, belowFloor: 1 };
const TABS = [['all', 'Tất cả'], ['applying', 'Đang áp dụng'], ['belowFloor', 'Dưới giá sàn']];

const avatar = (name) => `<span class="t4w-av" aria-hidden="true">${esc(initials(name))}</span>`;

function head(s) {
  const cta = s.canCreate ? `<button type="button" class="t4-btn t4-btn--primary t4w-cta">${icon('plus')}<span>Thêm giá riêng</span></button>` : '';
  return `<div class="t4w-head"><div><h1>Giá riêng</h1><p>${s.total} giá riêng</p></div>${cta}</div>`;
}

function tabs(s) {
  const loading = s.kind === 'loading-first';
  return `<div class="t4w-tabs" role="tablist" aria-label="Lọc nhanh">${TABS.map(([id, label]) => {
    const on = s.quick === id;
    const n = loading ? null : on ? s.total : TAB_SAMPLE[id];
    return `<button type="button" role="tab" aria-selected="${on}" class="t4w-tab${on ? ' is-on' : ''}${id === 'belowFloor' ? ' is-danger' : ''}"><span>${label}</span>${n != null ? `<b>${n}</b>` : ''}</button>`;
  }).join('')}</div>`;
}

function tools(s) {
  const n = activeCount(s.filter);
  return `<div class="t4w-tools">
    <div class="t4w-search">${searchBar({ value: s.query, hint: 'Tìm theo khách hàng, SĐT, sản phẩm...', clear: !!s.query })}</div>
    <button type="button" class="t4w-tool${n ? ' is-active' : ''}" aria-label="Lọc quy tắc giá">${icon('tune')}<span>Bộ lọc</span>${n ? `<b>${n}</b>` : ''}</button>
    <span class="t4w-grow"></span>
    <button type="button" class="t4w-tool">${icon('swapVert')}<span>Sắp xếp: ${esc(sortLabel(s.sort))}</span>${icon('chevronDown')}</button>
  </div>`;
}

const HEAD_ROW = '<div class="t4w-tr t4w-tr--head"><span>Khách hàng</span><span>Sản phẩm</span><span class="is-num">Giá riêng</span><span class="is-num">Giá niêm yết</span><span>Hiệu lực</span><span>Trạng thái</span><span></span></div>';

function row(r) {
  const [label, tone] = STATUS[r.status];
  return `<div class="t4w-tr" tabindex="0">
      <span class="t4w-cust">${avatar(r.customer)}<b>${esc(r.customer)}</b></span>
      <span class="t4w-prod"><b>${esc(r.product)}</b><small>Đơn vị: ${esc(r.unit)}</small></span>
      <span class="is-num t4w-price${r.below ? ' is-danger' : ''}"><b>${money(r.price)}</b></span>
      <span class="is-num t4w-list">${r.list != null ? money(r.list) : '—'}</span>
      <span class="t4w-eff">${esc(effectiveText(r.from, r.to))}</span>
      <span class="t4w-status">${badge(label, { tone, small: true })}${r.below ? `<span class="t4w-floor">${icon('alert')}Dưới giá sàn</span>` : ''}</span>
      <span class="t4w-go">${icon('chevronRight')}</span>
    </div>`;
}

/** Dòng khung: tròn 32 + vạch theo cột. */
const skelRow = () => `<div class="t4w-tr t4w-tr--skel"><span class="t4w-cust">${skeleton(32, { radius: 16, w: '32px' })}${skeleton(14, { w: '140px', radius: 4 })}</span><span class="t4w-prod">${skeleton(14, { w: '160px', radius: 4 })}${skeleton(12, { w: '72px', radius: 4 })}</span><span class="is-num">${skeleton(14, { w: '80px', radius: 4 })}</span><span class="is-num">${skeleton(14, { w: '72px', radius: 4 })}</span><span>${skeleton(12, { w: '150px', radius: 4 })}</span><span>${skeleton(20, { w: '90px', radius: 10 })}</span><span></span></div>`;

const center = (html) => `<div class="t4w-center">${html}</div>`;
const legacy = ({ ic, title, desc = '', action = '', tone = '' }) => {
  const h = [emptyMedia(ic), emptyTitle(title)];
  if (desc) h.push(emptyDesc(desc));
  return emptyState({ header: h, tone, fill: false, content: action ? `${gap(32)}${button(action)}` : '' });
};

function table(s) {
  const branch = bodyBranch({ kind: s.kind, items: s.items.length });
  if (branch === 'skeleton') return `<div class="t4w-table">${HEAD_ROW}<div class="t4w-rows">${skelRow().repeat(8)}</div></div>`;
  if (branch === 'no-permission') return center(legacy({ ic: 'lock', title: 'Không có quyền truy cập', desc: 'Bạn không có quyền xem danh sách giá riêng.' }));
  // Rà luồng 2026-12-06: tìm / lọc không ra có trạng thái riêng (L-04) như iPhone; lỗi tải thêm có "Thử lại".
  if (branch === 'empty' && isNoResult(s)) {
    const n = noResultParts(s);
    return center(emptyState({ header: [emptyMedia('searchOff'), emptyTitle(n.title), emptyDesc(n.desc)], fill: false, content: `${gap(24)}${button(n.action, { variant: 'secondary' })}` }));
  }
  if (branch === 'empty') return center(legacy({ ic: 'tag', title: 'Chưa có giá riêng nào', desc: 'Tạo giá riêng để bắt đầu.', action: s.canCreate ? 'Thêm giá riêng' : '' }));
  const loader = s.kind === 'error'
    ? '<div class="t4w-more-err"><span>Không tải thêm được.</span><button type="button" class="t4w-link">Thử lại</button></div>'
    : s.reachedMax ? '' : skelRow();
  return `<div class="t4w-table">${HEAD_ROW}<div class="t4w-rows"${s.scrollEnd ? ' data-scroll-end' : ''}>${s.items.map(row).join('')}${loader}</div></div>
    <div class="t4w-foot"><span>Hiển thị <b>${s.items.length}</b> / ${s.total} giá riêng</span></div>`;
}

/** Trang PR-01 web: đầu trang + một thẻ (tab · công cụ · bảng · chân). Lỗi tải đầu → thẻ chỉ còn hộp lỗi (như Flutter thay cả thân). */
export function webListPage(s) {
  const initialError = s.kind === 'error' && s.items.length === 0;
  const cardBody = initialError
    ? center(legacy({ ic: 'cloudOff', tone: 'danger', title: 'Không tải được danh sách', desc: 'Vui lòng kiểm tra kết nối internet\nhoặc thử lại sau.', action: 'Thử lại' }))
    : `${tabs(s)}${tools(s)}${table(s)}`;
  // Danh sách rỗng: chỉ nút "Thêm giá riêng" giữa thẻ, đầu trang không lặp lại (rà luồng 2026-12-06, như iPhone).
  const emptyCta = s.kind === 'loaded' && s.items.length === 0 && !isNoResult(s);
  return `<div class="t4-page"><div class="t4w">${head({ ...s, canCreate: s.canCreate && !initialError && !emptyCta })}<div class="t4w-card">${cardBody}</div></div></div>`;
}

// ---------------------------------------------------------------- PR-02 Bộ lọc trên web (chốt Impeccable Live 2026-12-01, phương án 3)
// Bảng nổi 680 neo dưới nút "Bộ lọc" (không phủ tối trang), mỗi nhóm một hàng: tên nhóm | nút phân đoạn chọn một.
// Sửa lỗi Flutter: lựa chọn đang chọn khác hẳn lựa chọn chưa chọn (sheet cũ để mọi chip tone primary).
// Rà luồng 2026-12-06 (người dùng chốt): cùng lựa chọn với sheet iPhone — thêm "Chưa hiệu lực" (RPC nhận not_yet_effective), bỏ "Nhập Excel",
// "Thời gian cập nhật" có "Mọi lúc".
const FILTER_GROUPS = [
  ['Trạng thái', 'status', [[null, 'Tất cả'], ['applying', 'Đang áp dụng'], ['notYetEffective', 'Chưa hiệu lực'], ['disabled', 'Đã tắt'], ['expired', 'Hết hiệu lực'], ['needsReview', 'Cần kiểm tra']]],
  ['Cảnh báo', 'warning', [[null, 'Tất cả'], ['belowFloor', 'Dưới giá sàn']]],
  ['Nguồn tạo', 'source', [[null, 'Tất cả'], ['manual', 'Tạo thủ công']]],
  ['Thời gian cập nhật', 'updatedWithin', [[null, 'Mọi lúc'], ['last7Days', '7 ngày gần đây'], ['last30Days', '30 ngày gần đây']]],
];

export function webFilterPanel(f) {
  const rows = FILTER_GROUPS.map(([title, key, opts]) => `<div class="t4wf-row"><span class="t4wf-row__t">${title}</span><div class="t4wf-seg" role="group" aria-label="${title}">${opts.map(([id, label]) => {
    const on = f[key] === id;
    return `<button type="button" class="t4wf-seg__o${on ? ' is-on' : ''}" aria-pressed="${on}">${label}</button>`;
  }).join('')}</div></div>`).join('');
  return `<div class="sh-scrim t4wf-scrim"><section class="t4wf" role="dialog" aria-label="Bộ lọc giá riêng">
    <div class="t4wf-body">${rows}</div>
    <footer class="t4wf-foot"><span>Đang chọn ${activeCount(f)} bộ lọc</span>${button('Đặt lại', { variant: 'tertiary' })}${button('Áp dụng')}</footer>
  </section></div>`;
}

// ---------------------------------------------------------------- PR-02 Sắp xếp trên web (chốt Impeccable Live 2026-12-01, phương án 1)
// Menu 300 thả xuống, canh phải dưới nút "Sắp xếp: …" (không phủ tối). 7 lựa chọn giữ chữ SORTS; lựa chọn đang dùng nền xanh nhạt + ✓.
// Đổi hành vi so với Flutter: bấm một lựa chọn là áp ngay, không còn nút "Áp dụng" (iPhone cũng là menu áp ngay — list.js sortMenu, chốt 2026-12-04).
export function webSortMenu(sel = 'updatedAtDesc') {
  const items = SORTS.map(([id, label]) => {
    const on = id === sel;
    return `<button type="button" role="menuitemradio" aria-checked="${on}" class="t4ws-item${on ? ' is-on' : ''}"><span>${esc(label)}</span>${on ? icon('check') : ''}</button>`;
  }).join('');
  return `<div class="sh-scrim t4wf-scrim"><div class="t4ws" role="menu" aria-label="Sắp xếp danh sách"><p class="t4ws-cap">Sắp xếp danh sách</p>${items}</div></div>`;
}
