// PR-01 Danh sách giá riêng, PR-02 Bộ lọc / Sắp xếp (sheet).
// Nguồn Flutter (apps/erp/lib/features/pricing/):
//   presentation/pages/pricing_list_page.dart (VPageScaffold, _PricingListErrorState, _PriceRuleListBody, _PriceRuleListSkeleton)
//   presentation/widgets/{price_rule_list_search_and_filter, price_rule_list_view, price_rule_card, price_rule_status_badge,
//     price_rule_filter_bottom_sheet, price_rule_sort_bottom_sheet}.dart
//   logic/{price_rule_list_cubit, price_rule_list_state, price_rule_list_filters}.dart
// Route /pricing nằm ngoài ShellRoute(StoreShell) → không thanh bên / thanh dưới; web: app bar hết ngang, thân cột 720 canh giữa.
import { icon, avatar, button, emptyMedia, emptyState, emptyTitle, emptyDesc, esc, gap, searchBar, skeleton } from './ds.js';
import { RULES, STATUS, money } from './data.js';

// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/** PriceRuleSortOptionLabel. */
export const SORTS = [
  ['updatedAtDesc', 'Cập nhật gần nhất'], ['updatedAtAsc', 'Cập nhật cũ nhất'], ['customerNameAsc', 'Tên khách hàng A-Z'],
  ['customerNameDesc', 'Tên khách hàng Z-A'], ['priceDesc', 'Giá riêng cao → thấp'], ['priceAsc', 'Giá riêng thấp → cao'],
  ['warningsFirst', 'Cảnh báo cần xử lý trước'],
];
export const sortLabel = (id) => SORTS.find(([k]) => k === id)[1];

/** PriceRuleAdvancedFilter.activeCount: đếm số nhóm khác null. */
export const activeCount = (f) => ['status', 'warning', 'source', 'updatedWithin'].filter((k) => f[k] != null).length;

/** PriceRuleCard._formatEffective: "từ – đến", không có ngày đến → "Không giới hạn". */
export const effectiveText = (from, to) => `${from} – ${to ?? 'Không giới hạn'}`;

/**
 * _PriceRuleListBody: thứ tự nhánh. Trả mã nhánh để test.
 * Nhánh "Không thể tải dữ liệu" không bao giờ tới: page đã thay cả thân bằng _PricingListErrorState khi Error + items rỗng.
 * Rỗng sau tìm / lọc vẫn rơi vào "Chưa có giá riêng nào" (không có L-04).
 */
export function bodyBranch({ kind, items }) {
  if (kind === 'error' && items === 0) return 'page-error';
  if (kind === 'loading-first') return 'skeleton';
  if (kind === 'no-permission') return 'no-permission';
  if (items === 0 && kind === 'loaded') return 'empty';
  return 'list';
}

// ---------------------------------------------------------------- phần màn

const DEFAULT_FILTER = { status: null, warning: null, source: null, updatedWithin: null };

/** Trạng thái từng ca của PR-01. */
export function listState(state) {
  const base = { kind: 'loaded', items: RULES, total: 24, query: '', quick: 'all', filter: DEFAULT_FILTER, sort: 'updatedAtDesc', reachedMax: false, canCreate: true, scrollEnd: false };
  switch (state) {
    case 'loading': return { ...base, kind: 'loading-first', items: [], total: 0, canCreate: false };
    case 'search': return { ...base, query: 'an phát', items: RULES.filter((r) => r.customer.includes('An Phát')), total: 2, reachedMax: true };
    case 'search-loading': return { ...base, kind: 'loading-first', query: 'an ph', items: [] };
    case 'chip-applying': return { ...base, quick: 'applying', items: RULES.filter((r) => r.status === 'applying'), total: 15, reachedMax: true };
    case 'chip-below': return { ...base, quick: 'belowFloor', items: RULES.filter((r) => r.below), total: 1, reachedMax: true };
    case 'filtered': return { ...base, filter: { status: 'disabled', warning: null, source: 'manual', updatedWithin: null }, items: RULES.filter((r) => r.status === 'disabled'), total: 1, reachedMax: true };
    case 'sorted': return { ...base, sort: 'warningsFirst', items: [RULES[1], RULES[5], ...RULES.filter((_, i) => i !== 1 && i !== 5)] };
    case 'more': return { ...base, scrollEnd: true };
    case 'end': return { ...base, reachedMax: true, scrollEnd: true };
    case 'empty': return { ...base, items: [], total: 0, reachedMax: true };
    case 'no-result': return { ...base, query: 'xyz', items: [], total: 0, reachedMax: true };
    case 'error': return { ...base, kind: 'error', items: [], total: 0, canCreate: false };
    case 'error-more': return { ...base, kind: 'error', scrollEnd: true };
    case 'no-permission': return { ...base, kind: 'no-permission', items: [], total: 0, canCreate: false };
    case 'no-create': return { ...base, canCreate: false };
    default: return base;
  }
}

/** Legacy VEmptyState (icon, title, description, actionLabel): canh giữa; nút VButton medium cách 32. tone primary / warning / danger đổi hộp icon. */
export function legacyEmpty({ ic, title, desc = '', action = '', tone = '' }) {
  const head = [emptyMedia(ic), emptyTitle(title)];
  if (desc) head.push(emptyDesc(desc));
  return emptyState({ header: head, tone, content: action ? `${gap(32)}${button(action)}` : '' });
}

// ---------------------------------------------------------------- PR-01 iPhone (thiết kế lại, chốt qua Impeccable Live 2026-12-04)
// Phương án "hàng phẳng" cùng kiểu SP-01 iPhone TH-02 (.t2l-*): tiêu đề lớn + số, ô tìm + nút "Lọc" có chữ, chip có số,
// dòng "Hiển thị n / tổng" + nút sắp xếp, danh sách hàng phẳng (avatar | khách, SP · ĐV, chấm trạng thái + hiệu lực | giá riêng,
// giá niêm yết gạch + % hoặc "Dưới giá sàn" đỏ), nút + vuông bo 16. Web (list-web.js) không đổi.
// Lệch Flutter cũ (sửa khi làm Flutter): chip có số; đang lọc nâng cao hiện dòng "Đang lọc: …" + "Xóa lọc"; tìm không ra có trạng thái
// riêng + "Xóa từ khóa"; cuối danh sách có "Đã ở cuối danh sách"; lỗi tải thêm có dòng "Thử lại"; danh sách rỗng chỉ một lối "Thêm giá riêng".

/** Số trên chip (RPC đếm theo nhóm nhanh). Chưa tải xong → không số. */
const QUICK_COUNTS = { all: 24, applying: 15, belowFloor: 1 };
const QUICK = [['all', 'Tất cả'], ['applying', 'Đang áp dụng'], ['belowFloor', 'Dưới giá sàn']];
const FILTER_LABELS = {
  status: { applying: 'Đang áp dụng', notYetEffective: 'Chưa hiệu lực', disabled: 'Đã tắt', expired: 'Hết hiệu lực', needsReview: 'Cần kiểm tra' },
  warning: { belowFloor: 'Dưới giá sàn' },
  source: { manual: 'Tạo thủ công' },
  updatedWithin: { last7Days: '7 ngày gần đây', last30Days: '30 ngày gần đây' },
};
/** Nhãn các bộ lọc nâng cao đang bật, theo thứ tự nhóm. */
export const activeFilterLabels = (f) => Object.keys(FILTER_LABELS).filter((k) => f[k] != null).map((k) => FILTER_LABELS[k][f[k]]);

/** % so với giá niêm yết, làm tròn; không có giá niêm yết → null. */
export const percentVsList = (price, list) => (list ? Math.round(((price - list) / list) * 100) : null);
/** Hiệu lực gọn trên dòng (đủ "từ – đến" ở màn chi tiết): có ngày đến → "Đến dd/mm/yyyy"; không → "Từ dd/mm/yyyy". */
export const effectiveShort = (from, to) => (to ? `Đến ${to}` : `Từ ${from}`);
/** Tìm / lọc không ra (L-04): cùng chữ cho iPhone và web. Rà luồng 2026-12-06. */
export const isNoResult = (s) => !!(s.query || s.quick !== 'all' || activeCount(s.filter));
export const noResultParts = (s) => ({ title: 'Không tìm thấy giá riêng', desc: 'Thử từ khóa khác hoặc bỏ bộ lọc.', action: s.query ? 'Xóa từ khóa' : 'Xóa lọc' });

/** "Hiển thị n / tổng" (đã tải hết → "Hiển thị n"). */
export const shownText = (n, total, reachedMax) => `Hiển thị <b>${n}</b>${reachedMax ? '' : ` / ${total}`}`;

function toolsRow(s) {
  const n = activeCount(s.filter);
  return `<div class="t4m-tools">${searchBar({ value: s.query, hint: 'Tìm khách hàng, sản phẩm...', clear: !!s.query })}<button type="button" class="t4m-filter${n ? ' is-on' : ''}" aria-label="Lọc giá riêng${n ? `, đang lọc ${n}` : ''}">${icon('tune')}<span>${n ? `Lọc · ${n}` : 'Lọc'}</span></button></div>`;
}

function quickChips(s, showCounts) {
  return `<div class="t4m-chips">${QUICK.map(([id, label]) => {
    const on = s.quick === id;
    return `<button type="button" class="t4m-chip${on ? ' is-on' : ''}${id === 'belowFloor' ? ' is-danger' : ''}" aria-pressed="${on}">${label}${showCounts ? `<span>${QUICK_COUNTS[id]}</span>` : ''}</button>`;
  }).join('')}</div>`;
}

const activeFilterRow = (s) => {
  const labels = activeFilterLabels(s.filter);
  return labels.length ? `<div class="t4m-active"><span>Đang lọc: <b>${labels.map(esc).join(' · ')}</b></span><button type="button" class="t4m-link">Xóa lọc</button></div>` : '';
};

const metaRow = (s) => `<div class="t4m-meta"><span>${shownText(s.items.length, s.total, s.reachedMax)}</span><button type="button" class="t4m-sort">${icon('swapVert')}<span>${esc(sortLabel(s.sort))}</span></button></div>`;

const statusDot = (r) => {
  const [label, tone] = STATUS[r.status];
  return `<span class="t4m-stat is-${tone}"><i></i>${esc(label)}</span>`;
};

/** Một dòng giá riêng (iPhone). Đã tắt / hết hiệu lực → avatar, tên khách, giá mờ 60%. */
export function ruleRow(r) {
  const off = r.status === 'disabled' || r.status === 'expired';
  const p = percentVsList(r.price, r.list);
  const below = `<span class="t4m-below">${icon('alert')}Dưới giá sàn</span>`;
  const was = p != null ? `<span class="t4m-was"><s>${money(r.list)}</s> ${p > 0 ? '+' : ''}${p}%</span>` : '<span class="t4m-was">Chưa có giá niêm yết</span>';
  return `<li class="t4m-row${off ? ' is-off' : ''}">
    ${avatar(r.customer)}
    <span class="t4m-main"><b class="t4m-cus">${esc(r.customer)}</b><span class="t4m-prod">${esc(r.product)} · ${esc(r.unit)}</span><span class="t4m-foot">${statusDot(r)}<span class="t4m-eff">${esc(effectiveShort(r.from, r.to))}</span></span></span>
    <span class="t4m-side"><b class="t4m-money${r.below ? ' is-danger' : ''}">${money(r.price)}</b>${r.below ? below : was}</span>
  </li>`;
}

const skelRow = () => `<li class="t4m-row" aria-hidden="true">${skeleton(40, { w: '40px', radius: 20 })}
  <span class="t4m-main">${skeleton(14, { w: '170px', radius: 4 })}${gap(6)}${skeleton(12, { w: '130px', radius: 4 })}${gap(8)}${skeleton(12, { w: '96px', radius: 4 })}</span>
  <span class="t4m-side">${skeleton(14, { w: '76px', radius: 4 })}${gap(6)}${skeleton(12, { w: '56px', radius: 4 })}</span></li>`;

function listBody(s) {
  const branch = bodyBranch({ kind: s.kind, items: s.items.length });
  if (branch === 'skeleton') return `<div class="t4m-scroll"><ul class="t4m-list">${Array.from({ length: 7 }, skelRow).join('')}</ul></div>`;
  if (branch === 'no-permission') return legacyEmpty({ ic: 'lock', title: 'Không có quyền truy cập', desc: 'Bạn không có quyền xem danh sách giá riêng.' });
  if (branch === 'empty' && isNoResult(s)) {
    const n = noResultParts(s);
    return emptyState({ header: [emptyMedia('searchOff'), emptyTitle(n.title), emptyDesc(n.desc)], content: `${gap(24)}${button(n.action, { variant: 'secondary' })}` });
  }
  if (branch === 'empty') return legacyEmpty({ ic: 'tag', title: 'Chưa có giá riêng nào', desc: 'Tạo giá riêng để bắt đầu.', action: s.canCreate ? 'Thêm giá riêng' : '' });
  const errMore = s.kind === 'error';
  const tail = errMore
    ? `<div class="t4m-tail is-error"><span>Không tải thêm được.</span><button type="button" class="t4m-link">Thử lại</button></div>`
    : s.reachedMax ? '<p class="t4m-tail">Đã ở cuối danh sách</p>' : '';
  const more = !errMore && !s.reachedMax ? Array.from({ length: 2 }, skelRow).join('') : '';
  return `<div class="t4m-scroll"${s.scrollEnd ? ' data-scroll-end' : ''}>${metaRow(s)}<ul class="t4m-list">${s.items.map(ruleRow).join('')}${more}</ul>${tail}</div>`;
}

export function listPage(s, v) { // eslint-disable-line no-unused-vars
  const isInitialError = s.kind === 'error' && s.items.length === 0;
  const loading = s.kind === 'loading-first';
  const body = isInitialError
    ? legacyEmpty({ ic: 'cloudOff', tone: 'danger', title: 'Không tải được danh sách', desc: 'Vui lòng kiểm tra kết nối internet\nhoặc thử lại sau.', action: 'Thử lại' })
    : `${toolsRow(s)}${quickChips(s, !loading && s.kind !== 'no-permission')}${activeFilterRow(s)}${listBody(s)}`;
  const emptyWithAction = !isInitialError && s.kind === 'loaded' && s.items.length === 0 && !isNoResult(s);
  const showFab = !isInitialError && s.canCreate && !emptyWithAction;
  return `<div class="t4-page t4m">
    <header class="t4m-bar"><button type="button" class="t4m-back" aria-label="Quay lại Khác">${icon('chevronLeft')}<span>Khác</span></button><h1>Giá riêng</h1><p>${s.total} giá riêng</p></header>
    ${body}
    ${showFab ? `<button type="button" class="t4m-fab" aria-label="Thêm giá riêng">${icon('plus')}</button>` : ''}
  </div>`;
}

// ---------------------------------------------------------------- PR-02 sheet

/**
 * PR-02 Bộ lọc giá riêng — iPhone (thiết kế lại, chốt qua Impeccable Live 2026-12-04; web dùng webFilterPanel, không đổi).
 * Sheet: tay nắm, đầu "Đặt lại" (mờ khi chưa lọc) | "Bộ lọc" | ×; mỗi nhóm một thanh phân đoạn chọn một (đang chọn nền trắng chữ xanh);
 * Trạng thái 6 lựa chọn chia 2 hàng; chân "Xem n giá riêng" (n = số khớp bộ lọc đang chọn, cần RPC đếm trước khi áp).
 * Lệch Flutter cũ: bỏ "Nhập Excel" (6-A); mọi nhóm có "Tất cả" / "Mọi lúc"; thêm trạng thái "Chưa hiệu lực"; bỏ dòng "Đang chọn n bộ lọc"
 * (số hiện trên nút "Lọc · n" ở danh sách); "Đặt lại" chỉ xoá lựa chọn trong sheet, chưa áp.
 */
export function filterSheet(f = DEFAULT_FILTER, { matches = 24 } = {}) {
  const seg = (items, cur) => `<div class="t4mf-seg">${items.map(([val, label]) => {
    const on = cur === val;
    return `<button type="button" class="${on ? 'is-on' : ''}" aria-pressed="${on}">${esc(label)}</button>`;
  }).join('')}</div>`;
  const grp = (title, rows) => `<div class="t4mf-grp" role="group" aria-label="${esc(title)}"><p>${esc(title)}</p>${rows}</div>`;
  const any = activeCount(f) > 0;
  return `<div class="sh-scrim sh-scrim--sheet t4-m3scrim"><section class="t4-sheet t4-m3sheet t4mf" role="dialog" aria-modal="true" aria-label="Bộ lọc giá riêng"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <header class="t4mf-head"><button type="button" class="t4mf-text"${any ? '' : ' disabled'}>Đặt lại</button><h2>Bộ lọc</h2><button type="button" class="t4mf-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4mf-body">
      ${grp('Trạng thái', seg([[null, 'Tất cả'], ['applying', 'Đang áp dụng'], ['notYetEffective', 'Chưa hiệu lực']], f.status) + seg([['disabled', 'Đã tắt'], ['expired', 'Hết hiệu lực'], ['needsReview', 'Cần kiểm tra']], f.status))}
      ${grp('Cảnh báo', seg([[null, 'Tất cả'], ['belowFloor', 'Dưới giá sàn']], f.warning))}
      ${grp('Nguồn tạo', seg([[null, 'Tất cả'], ['manual', 'Tạo thủ công']], f.source))}
      ${grp('Thời gian cập nhật', seg([[null, 'Mọi lúc'], ['last7Days', '7 ngày'], ['last30Days', '30 ngày']], f.updatedWithin))}
    </div>
    <div class="t4mf-foot">${button(`Xem ${matches} giá riêng`, { full: true })}</div>
  </section></div>`;
}

/**
 * PR-02 Sắp xếp — iPhone (thiết kế lại, chốt qua Impeccable Live 2026-12-04; web dùng webSortMenu, không đổi).
 * Menu thả xuống 268 ngay dưới nút sắp xếp của danh sách (canh phải), không phủ tối; nhãn "Sắp xếp theo"; 7 lựa chọn chia 4 nhóm bằng
 * đường kẻ; đang dùng có ✓ trái; "Cảnh báo cần xử lý trước" có icon cảnh báo. Chạm là áp ngay — không có "Áp dụng" (Flutter cũ là sheet radio + Áp dụng).
 */
export function sortMenu(sel = 'updatedAtDesc') {
  const groups = [['updatedAtDesc', 'updatedAtAsc'], ['customerNameAsc', 'customerNameDesc'], ['priceDesc', 'priceAsc'], ['warningsFirst']];
  const item = (id) => {
    const on = id === sel;
    return `<button type="button" class="t4ms-item" role="menuitemradio" aria-checked="${on}"><span class="t4ms-ck">${on ? icon('check') : ''}</span><span>${esc(sortLabel(id))}</span>${id === 'warningsFirst' ? icon('alert') : ''}</button>`;
  };
  return `<div class="sh-scrim t4ms-scrim"><section class="t4ms" role="menu" aria-label="Sắp xếp danh sách"><p class="t4ms-cap">Sắp xếp theo</p>${groups.map((g) => g.map(item).join('')).join('<hr>')}</section></div>`;
}

export const filterSheetState = (state) => (state === 'selected' ? { status: 'disabled', warning: null, source: 'manual', updatedWithin: 'last30Days' } : DEFAULT_FILTER);
/** Số giá riêng khớp bộ lọc trong sheet (ca "selected" khớp 1, như ca danh sách "Đang lọc nâng cao"). */
export const filterSheetMatches = (state) => (state === 'selected' ? 1 : 24);
