// SG-01 Đơn nháp (/sales/drafts) + sheet xoá nháp. Nguồn Dart (apps/erp/lib/features/sales/presentation/):
//   pages/sales_draft_list_page.dart, widgets/{sales_draft_list_body, sales_draft_list_card, sales_draft_list_card_skeleton,
//   sales_draft_list_empty_state, sales_draft_list_error_state, sales_draft_list_no_result_state, sales_draft_list_search_bar,
//   sales_draft_discard_dialog}.dart, models/sales_order_draft/sales_draft_list_item_vm.dart.
// Route nằm trong TypedShellRoute riêng của Sales (SalesDraftListScope), KHÔNG thuộc StoreShell → không thanh bên / thanh dưới.
import {
  button, buttonLg, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, fab, icon, gap, searchBar, skeleton, toast,
} from './ds.js';
import { DRAFTS, draftTimestamp, money, phoneLabel } from './data.js';

const UUID = /^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/;
/**
 * SalesDraftListItemVm.creatorLabel: bỏ tên rỗng hoặc dạng UUID.
 * Rà luồng 2026-12-06 (người dùng chốt): người tạo chỉ có SĐT thì VẪN hiện SĐT (Flutter cũ ẩn → nháp không biết ai tạo).
 */
export function creatorLabel(name) {
  const n = (name || '').trim();
  if (!n || UUID.test(n)) return null;
  return n;
}

/** Dòng mô tả dưới tên khách: SĐT (hoặc "Không có số điện thoại") + " · Tạo bởi: …" chỉ ở tab "Tất cả đơn nháp". */
export function phoneLine(d, showCreatedBy) {
  const creator = creatorLabel(d.creator);
  return showCreatedBy && creator ? `${phoneLabel(d.phone)} · Tạo bởi: ${creator}` : phoneLabel(d.phone);
}

/** "3 mặt hàng · 437.000đ" (caption textSecondary w600); mốc giờ bên phải caption w400. */
export const draftSummary = (d) => `${d.lines} mặt hàng · ${money(d.total)}`;

/**
 * iPhone (chốt Impeccable Live 2026-12-04, "danh sách gọn"): hàng phẳng trên nền trắng, kẻ mảnh lề trái 16, không khung thẻ.
 * Dòng 1: tên khách 15 w600 | tổng tiền 15 w700 số đều. Dòng 2: SĐT (+ "Tạo bởi" ở tab Tất cả) · "N mặt hàng" | mốc giờ.
 * Dòng 3 (khi có): chấm vàng "Cần kiểm tra" + ghi chú 1 dòng. Vẫn vuốt trái lộ nút đỏ "Xóa" 88 cao cả hàng (không nút xoá hiện sẵn).
 */
export function draftCard(d, { showCreatedBy = false, open = false } = {}) {
  const note = (d.note || '').trim();
  const l3 = note || d.needsCheck
    ? `<div class="t5dm-l3">${d.needsCheck ? '<span class="t5dm-warn"><i></i>Cần kiểm tra</span>' : ''}${note ? `<span class="t5dm-note">${esc(note)}</span>` : ''}</div>`
    : '';
  const row = `<div class="t5dm-row" role="button" aria-label="${esc(d.customer)}">
    <div class="t5dm-l1"><b>${esc(d.customer)}</b><span class="t5dm-amt">${esc(money(d.total))}</span></div>
    <div class="t5dm-l2"><span>${esc(phoneLine(d, showCreatedBy))} · ${d.lines} mặt hàng</span><time>${esc(draftTimestamp(d.at))}</time></div>${l3}</div>`;
  return `<li class="t5-swipe t5dm-swipe${open ? ' is-open' : ''}" style="--reveal:88px"><div class="t5-swipe__actions t5dm-del">${button('Xóa', { tone: 'danger', full: true })}</div><div class="t5-swipe__child">${row}</div></li>`;
}

/** Khung chờ theo hàng phẳng: 150×16 | 72×16; 180×12 | 36×12; 120×12. */
const draftSkeleton = () => `<li class="t5dm-skel">
  <div class="t5dm-l1">${skeleton(16, { w: '150px', radius: 4 })}${skeleton(16, { w: '72px', radius: 4 })}</div>
  <div class="t5dm-l1">${skeleton(12, { w: '180px', radius: 4 })}${skeleton(12, { w: '36px', radius: 4 })}</div>
  ${skeleton(12, { w: '120px', radius: 4 })}</li>`;

/** VEmptyState(filled, nền surface, viền borderDefault, đệm 24) trong VPagePadding(vertical 16) — cao theo nội dung, không kéo hết thân. */
function boxedEmpty({ media, title, desc, action, tone = '', titleHtml = '' }) {
  const head = [emptyMedia(media), titleHtml || emptyTitle(title), emptyDesc(desc)];
  return `<div class="t5-boxpad">${emptyState({ header: head, content: action ? `${gap(4)}${action}` : '', tone, fill: false, cls: 't5-empty--boxed' })}</div>`;
}

/** Nháp bị xoá ở ca "Vừa xoá" (toast nói tên khách này) — rà luồng 2026-12-06: dòng phải biến mất khỏi danh sách. */
export const DELETED_DRAFT = DRAFTS[3];

export function draftListState(state) {
  const all = state === 'all' || state === 'all-swipe';
  const pool = state === 'toast-deleted' ? DRAFTS.filter((d) => d !== DELETED_DRAFT) : DRAFTS;
  return {
    tab: all ? 1 : 0,
    query: { 'no-result': 'xyz', search: 'hùng' }[state] || '',
    items: all ? pool : pool.filter((d) => d.mine),
  };
}

function listBody(state, st) {
  if (state === 'loading') return `<div class="t5dm-scroll"><ul class="t5dm-list">${Array.from({ length: 8 }, draftSkeleton).join('')}</ul></div>`;
  if (state === 'error') {
    return boxedEmpty({
      media: 'close', tone: 'danger', titleHtml: '<h2 class="t5-empty__title t5-danger-title">Không thể tải đơn nháp</h2>', desc: 'Không thể tải danh sách đơn nháp',
      action: button('Thử lại', { variant: 'tertiary', tone: 'danger', cls: 't5-btn--fg-danger' }),
    });
  }
  if (state === 'blocked') {
    return emptyState({ tone: 'warning', cls: 't5-empty--twarning', header: [emptyMedia('lock'), emptyTitle('Không thể mở đơn nháp'), emptyDesc('Anh/chị không có quyền truy cập khu vực bán hàng.')] }); // 2026-12-04: tông cảnh báo như các ca không có quyền khác
  }
  if (state === 'empty') {
    // 2026-12-04 soát iPhone: bỏ nút "Tải lại" luôn mờ (trông như hỏng) — danh sách trống không cần tải lại.
    return boxedEmpty({ media: 'info', title: 'Chưa có đơn nháp', desc: 'Các đơn được lưu nháp sẽ xuất hiện tại đây.' });
  }
  if (state === 'no-result') {
    return boxedEmpty({ media: 'search', title: 'Không tìm thấy đơn nháp', desc: `Không có đơn nháp phù hợp với '${st.query}'.`, action: button('Xóa tìm kiếm', { variant: 'tertiary' }) });
  }
  let items = st.items;
  if (state === 'search') items = items.filter((d) => d.customer.toLowerCase().includes('hùng'));
  const cards = items.map((d, i) => draftCard(d, { showCreatedBy: st.tab === 1, open: (state === 'swipe' || state === 'all-swipe') && i === 0 })).join('');
  let footer = '';
  if (state === 'more') footer = '<div class="t5-loadmore"><span class="t5-spin t5-spin--material"></span></div>';
  if (state === 'more-error') footer = `<div class="t5-loadmore t5-loadmore--8"><button type="button" class="t5-tbicon">${icon('refresh')}<span>Không thể tải thêm đơn nháp · Thử lại</span></button></div>`;
  return `<div class="t5dm-scroll"${state.startsWith('more') ? ' data-scroll-end' : ''}><ul class="t5dm-list">${cards}</ul>${footer}</div>`;
}

/**
 * iPhone (chốt Impeccable Live 2026-12-04): hàng ← 44; tiêu đề lớn "Đơn nháp" 28 w700 + dòng đếm "n đơn nháp" (ẩn khi đang tải / lỗi / không quyền);
 * ô tìm nền xám không viền cao 40; thanh phân đoạn kiểu iOS "Đơn của tôi" | "Tất cả đơn nháp" (rãnh xám, ô chọn trắng);
 * danh sách hàng phẳng trên nền canvas; FAB xanh "+" giữ nguyên.
 */
export function draftListPage(state, v, { toastHtml = '' } = {}) {
  const st = draftListState(state);
  const counted = !['loading', 'error', 'blocked'].includes(state);
  const n = state === 'search' ? st.items.filter((d) => d.customer.toLowerCase().includes('hùng')).length : ['empty', 'no-result'].includes(state) ? 0 : st.items.length;
  const seg = ['Đơn của tôi', 'Tất cả đơn nháp'].map((t, i) => `<button type="button" role="tab" class="${i === st.tab ? 'is-on' : ''}" aria-selected="${i === st.tab}">${t}</button>`).join('');
  return `<div class="t5-page t5dm">
    <div class="t5dm-nav"><button type="button" class="t5-appbar__back" aria-label="Quay lại">${icon('chevronLeft')}</button></div>
    <div class="t5dm-bar"><h1>Đơn nháp</h1>${counted && n ? `<p>${n} đơn nháp</p>` : ''}</div>
    <div class="t5dm-tools">${searchBar({ value: st.query, hint: 'Tìm theo khách hàng, SĐT, ghi chú', clear: !!st.query })}</div>
    <div class="t5dm-segwrap"><div class="t5dm-seg" role="tablist">${seg}</div></div>
    <div class="t5dm-body">${listBody(state, st)}</div>${toastHtml}
    <div class="t5-fabpos" style="right:16px">${fab('plus', 'Tạo đơn mới')}</div>
  </div>`;
}

/** SnackBar floating đặt TRÊN nút nổi endFloat: đỉnh FAB = 16 + 56 (+ 34 vùng an toàn iPhone), cộng lề 14 của VToast. */
const bareToastBottom = (v) => 14 + 16 + 56 + (v.device === 'iphone' ? 34 : 0);
export const draftToast = (v, type, title, message) => toast(type, title, message, { bottom: bareToastBottom(v) });

/**
 * showSalesDraftDiscardDialog: showVBottomSheet không tiêu đề; VPagePadding: "Xóa đơn nháp?" H3 w700 chữ đỏ; khe 16; câu bodyDefault textSecondary;
 * khe 24; "Xóa" secondary danger large 52 đầy ngang (viền + chữ đỏ, không nền đỏ); khe 8; "Quay lại" secondary large. Tay kéo xám (tone mặc định).
 */
export function discardSheet(d) {
  return `<div class="t5-sheetbody16">
    <h2 class="t5-h3b t5-text-danger">Xóa đơn nháp?</h2>${gap(16)}
    <p class="t5-body2">Đơn nháp của ${esc(d.customer)} sẽ bị xóa và không thể khôi phục.</p>${gap(24)}
    ${buttonLg('Xóa', { variant: 'secondary', tone: 'danger', full: true, cls: 't5-btn--sec-danger' })}${gap(8)}
    ${buttonLg('Quay lại', { variant: 'secondary', full: true })}</div>`;
}
