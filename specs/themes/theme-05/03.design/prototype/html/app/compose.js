// SG-02 Soạn đơn (/sales/compose?draftId=) + ô tìm sản phẩm (menu nổi), sheet rời màn, bàn phím số lượng, toast.
// Nguồn Dart (apps/erp/lib/features/sales/presentation/):
//   pages/sales_order_compose_page.dart, widgets/{sales_compose_form_body, sales_compose_customer_card, sales_compose_product_search_bar,
//   sales_compose_lines_section, sales_order_line_row, sales_order_line_quantity, sales_special_price_banner, sales_product_thumbnail,
//   sales_amount_highlight_row, sales_label_highlight_row, sales_compose_order_note_tile, sales_compose_summary_bar, sales_compose_leave_sheet}.dart,
//   support/sales_barcode_search_hint.dart, models/sales_order_draft/{sales_compose_line_vm, compose_line_stock_hint}.dart.
import {
  appBar, button, cardHeader, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, icon, iconBox, keypadSheet, scaffold,
  searchBar, skeleton, smallLoading, textAreaCounter, toast,
} from './ds.js';
import { DRAFTS, LINES, PRODUCTS, money, totals } from './data.js';

/** "Đơn nháp (N)" = số nháp của tôi ở SG-01 (rà luồng 2026-12-06: khớp danh sách nháp). */
const DRAFT_COUNT = DRAFTS.filter((d) => d.mine).length;

/** SalesStockWarning: null → không cảnh báo; ≤ 0 "Hết hàng" (đỏ); 1 "Chỉ còn 1 <đv>" (đỏ); 2 "Chỉ còn 2 <đv>" (vàng). */
export function stockWarning(stock, unit) {
  if (stock == null || stock > 2) return null;
  if (stock <= 0) return { text: 'Hết hàng', tone: 'danger' };
  return { text: `Chỉ còn ${stock} ${unit}`, tone: stock <= 1 ? 'danger' : 'warning' };
}

/** Dòng giá: "<giá áp dụng>/<đơn vị>" — không có giá niêm yết gạch ngang dù đã giảm. */
export const unitPriceLabel = (l) => `${money(l.price)}/${l.unit}`;

/**
 * SalesSpecialPriceBanner: dải chéo góc trên-trái màu success (như Flutter Banner, không bóng) + icon % trắng xoay -45°.
 * side = min(rộng, cao dòng); offset = 0.4·side; cao dải = max(10, 0.22·side); icon = 0.85·cao dải.
 */
export function ribbon(rowHeight) {
  const side = rowHeight;
  const off = side * 0.4;
  const h = Math.max(10, side * 0.22);
  const ic = h * 0.85;
  const mid = (off - h / 2) * Math.SQRT1_2;
  return `<span class="t5-ribbon" aria-hidden="true"><svg width="${side}" height="${side}" viewBox="0 0 ${side} ${side}"><rect x="${-off}" y="${off - h}" width="${off * 2}" height="${h}" transform="rotate(-45)" fill="var(--c45-v2-action-primary-default)"/></svg><i style="left:${mid - ic / 2}px;top:${mid - ic / 2}px;width:${ic}px;height:${ic}px;font-size:${ic}px">${icon('badgePercent')}</i></span>`;
}

/** SalesOrderLineQuantityControls: ô chạm 34 × 34; "−" (headingH4 16/22) và "+" (16) trong ô 24 nền surface bo 8 (không viền); ô số 30 × 20 viền borderDefault bo 8, bodySmallMono w600. */
/** SalesOrderLineQuantityControls: − | ô số | + (ô chạm 34); disabled → chữ / icon textMuted. Dùng lại ở SG-12. */
export const qtyControls = (q, { disabled = false } = {}) => `<span class="t5-qty${disabled ? ' is-off' : ''}"><span class="t5-qty__hit"><i class="t5-qty__chip">−</i></span><span class="t5-qty__hit"><b class="t5-qty__box">${q}</b></span><span class="t5-qty__hit"><i class="t5-qty__chip">${icon('plus')}</i></span></span>`;

/**
 * SalesOrderLineRow: VSwipeReveal (lộ 116 = 2 × 58: "Chiết khấu" nền successBg icon tag textBrand | "Xóa" nền dangerBg icon thùng rác đỏ — chỉ icon, không chữ),
 * nội dung đệm 8: ảnh 40 (surfaceAlt, icon hộp 20 textSecondary, bo 8) + khe 8 + [tên bodyDefault w600 cao 20 (1 dòng …);
 * hàng: (giá bodySmall textSecondary + [khe 4 + cảnh báo labelSmall 11/16 w600]) | ô số lượng] — ô số lượng nằm dưới tên, không cạnh tên.
 */
export function lineRow(l, { open = false } = {}) {
  const w = stockWarning(l.stock, l.unit);
  const h = 8 + 20 + Math.max(w ? 40 : 20, 34) + 8;
  const actions = `<span class="t5-swipe__actions"><span class="t5-swact t5-swact--tag">${icon('tag')}</span><span class="t5-swact t5-swact--del">${icon('trash')}</span></span>`;
  const row = `<div class="t5-line">
    ${iconBox({ ic: 'inventory', size: 40, iconSize: 20, radius: 8, cls: 't5-ibox--alt' })}
    <div class="t5-line__main"><b class="t5-line__name">${esc(l.name)}</b>
      <div class="t5-line__row"><div class="t5-line__price"><span>${esc(unitPriceLabel(l))}</span>${w ? `<em class="t5-line__warn t5-line__warn--${w.tone}">${esc(w.text)}</em>` : ''}</div>${qtyControls(l.qty)}</div>
    </div>${l.special ? ribbon(h) : ''}</div>`;
  return `<div class="t5-swipe${open ? ' is-open' : ''}" style="--reveal:116px">${actions}<div class="t5-swipe__child">${row}</div></div>`;
}

/** _KvRow: nhãn bodySmallMono (chữ MONO cho cả nhãn) textSecondary | giá trị bodyDefaultMono w600. */
const kv = (label, value, danger = false) => `<div class="t5-kvrow"><span>${esc(label)}</span><b${danger ? ' class="is-danger"' : ''}>${esc(value)}</b></div>`;

/**
 * Thẻ "Tóm tắt thanh toán" (VCard đệm 16, viền borderStrong): H4 bold; khe 16; "Tổng tiền hàng (N sản phẩm)" (N = số dòng, không phải tổng số lượng);
 * khe 4; "Giảm giá" (> 0 → "-…" đỏ); khe 16; SalesAmountHighlightRow "Thành tiền": nền surfaceBrand không viền, bo 8, đệm 12, nhãn labelDefault + số headingH4Mono màu textBrand.
 */
export function summaryCard(t) {
  return `<div class="t5-card t5-card--pad"><h3 class="t5-h4b">Tóm tắt thanh toán</h3>${gap(16)}
    ${kv(`Tổng tiền hàng (${t.count} sản phẩm)`, money(t.merchandise))}${gap(4)}
    ${kv('Giảm giá', t.discount > 0 ? `-${money(t.discount)}` : money(0), t.discount > 0)}${gap(16)}
    <div class="t5-hl"><span>Thành tiền</span><b>${esc(money(t.net))}</b></div></div>`;
}

/**
 * SalesComposeOrderNoteTile: VCard đệm 0; đầu thẻ (đệm 16) "Ghi chú đơn hàng" + mô tả (thu gọn: nội dung / "Chưa có ghi chú") + chevron ˅ 20 xoay khi mở;
 * mở: VDivider + khe 16 + VTextArea (3–5 dòng, bộ đếm "n/500", gợi ý "VD: Giao trước 16:00") — mô tả biến mất khi mở.
 */
export function noteTile(note, open) {
  const head = cardHeader({ title: 'Ghi chú đơn hàng', desc: open ? '' : (note || 'Chưa có ghi chú'), action: `<i class="t5-chev${open ? ' is-open' : ''}">${icon('chevronDown')}</i>`, pad: '16px' });
  return `<div class="t5-card t5-notecard">${head}${open ? `<hr class="t5-divider">${gap(16)}<div class="t5-ccontent">${textAreaCounter({ value: note, hint: 'VD: Giao trước 16:00', lines: 3, max: 500 })}</div>` : ''}</div>`;
}

/**
 * iPhone (chốt Impeccable Live 2026-12-04): hàng khách phẳng trên dải trắng — ô tròn 40 icon người + tên 15 w600 / phụ đề 12;
 * bên phải nút chữ "Chọn KH" / "Đổi KH" | gạch dọc 18 | "Tạo KH" (vùng chạm 44).
 */
function customerRow(c) {
  const sub = c.walkIn ? 'Không bắt buộc thông tin' : (c.phone || 'Chưa có số điện thoại');
  return `<div class="t5cm-cust"><span class="t5cm-av">${icon('user')}</span><div class="t5cm-ct"><b>${esc(c.name)}</b><span>${esc(sub)}</span></div>
    <button type="button" class="t5cm-tb">${c.walkIn ? 'Chọn KH' : 'Đổi KH'}</button><i class="t5cm-vr"></i><button type="button" class="t5cm-tb">Tạo KH</button></div>`;
}

/** _SuggestionTile: VCard đệm 12 không viền bo 8; ảnh 48 (icon ảnh 22 textMuted, surfaceAlt, bo 8); tên w700; khe 4; "tên TM · ĐV" bodySmall; khe 8; giá w700 … ĐV · khe 16 · tồn (chỉ con số). */
function suggestion(p) {
  return `<div class="t5-sugg">${iconBox({ ic: 'image', size: 48, iconSize: 22, radius: 8, cls: 't5-ibox--altmuted' })}
    <div class="t5-sugg__main"><b>${esc(p.name)}</b>${gap(4)}<span>${esc(p.trade ? `${p.trade} · ${p.unit}` : p.unit)}</span>${gap(8)}
      <div class="t5-sugg__foot"><b>${esc(money(p.price))}</b><span>${esc(p.unit)}</span><span class="t5-sugg__stock">${p.stock}</span></div></div></div>`;
}

/**
 * Menu nổi dưới ô tìm (MenuAnchor, lệch xuống 8): rộng = cả hàng (ô tìm + nút quét); viền borderStrong, bo 12, bóng e1, cao ≤ 350.
 * Kết quả: tối đa 4 thẻ, VDivider giữa, mỗi thẻ trong đệm 8. Rỗng / lỗi: VPagePadding dọc 40 + VEmptyState đệm 8.
 */
export function searchMenu(kind) {
  let inner = '';
  if (kind === 'results') inner = PRODUCTS.map((p) => `<div class="t5-menu__item">${suggestion(p)}</div>`).join('<hr class="t5-divider">');
  if (kind === 'empty') inner = `<div class="t5-menu__pad">${emptyState({ header: [emptyMedia('search'), emptyTitle('Không tìm thấy sản phẩm'), emptyDesc('Thử tên, SKU hoặc barcode khác.')], fill: false, cls: 't5-empty--p8' })}</div>`;
  if (kind === 'error') {
    // 2026-12-04 soát iPhone: bỏ chuỗi thô của exception — câu thân thiện cố định.
    inner = `<div class="t5-menu__pad">${emptyState({ header: [emptyMedia('alert'), emptyTitle('Không thể tìm sản phẩm'), emptyDesc('Không tải được danh sách sản phẩm. Vui lòng thử lại.')], tone: 'danger', fill: false, cls: 't5-empty--p8', content: `${gap(8)}<button type="button" class="t5-btn t5-btn--tertiary">${icon('refresh')}<span>Thử lại</span></button>` })}</div>`;
  }
  return `<div class="t5-menu${kind === 'results' ? ' t5-menu--scroll' : ''}">${inner}</div>`;
}

/** Ô tìm (iPhone 2026-12-04: bỏ nút quét — máy quét / barcode gõ thẳng vào ô): VSearchBar (hậu tố đang tải = VLoading 18 thay nút xoá); menu gợi ý rộng bằng ô. */
function searchRow(s) {
  const value = { results: '', loading: 'amox', empty: 'xyz', error: 'pate' }[s] ?? '';
  const sb = searchBar({ value, hint: 'Tìm tên, SKU hoặc barcode', clear: !!value && s !== 'loading', focused: !!s });
  const withLoad = s === 'loading' ? sb.replace('</label>', `<span class="t5-search__suffix">${smallLoading()}</span></label>`) : sb;
  return `<div class="t5-searchwrap"><div class="t5-row">${withLoad}</div>${s && s !== 'loading' ? searchMenu(s) : ''}</div>`;
}

export const CUST = {
  walkIn: { walkIn: true, name: 'Khách lẻ' },
  hung: { name: 'Nguyễn Văn Hùng', phone: '0912345678' },
  org: { name: 'Công ty CP Dược Thú y Sài Gòn', phone: null, orgNoTax: true },
};

/** Trạng thái màn soạn đơn theo ca. */
export function composeState(state) {
  const base = { customer: CUST.hung, lines: LINES, draftCount: DRAFT_COUNT, note: '', noteOpen: false, search: '', refreshing: false, pricingMessage: '', swipe: false, countLoading: false };
  switch (state) {
    case 'new': return { ...base, customer: CUST.walkIn, lines: [] };
    case 'count-loading': return { ...base, customer: CUST.walkIn, lines: [], countLoading: true };
    case 'walk-in': return { ...base, customer: CUST.walkIn, lines: LINES.slice(0, 1) };
    // Nền ca SG-05 Khách lẻ: đủ 3 dòng, pate giá niêm yết (khách lẻ không có giá riêng).
    case 'walk-in-all': return { ...base, customer: CUST.walkIn, lines: LINES.map((l) => (l.special ? { ...l, price: l.list, special: false } : l)) };
    // Rà luồng 2026-12-06: một sản phẩm + một đơn vị chỉ một dòng (BR-12) → dòng "Chỉ còn 2" là Frontline Plus, không lặp Dầu tắm.
    case 'stock': return { ...base, lines: [{ ...LINES[0], stock: 0, qty: 1, name: 'Vắc-xin 5 bệnh cho chó' }, { ...LINES[2], stock: 1 }, { id: 'l7', name: 'Frontline Plus cho chó 10–20kg', unit: 'Tuýp', price: 148000, list: 148000, qty: 1, stock: 2 }] };
    // Vừa lưu nháp: màn về đơn mới, số nháp tăng 1.
    case 'saved': return { ...base, customer: CUST.walkIn, lines: [], draftCount: DRAFT_COUNT + 1 };
    case 'many': return { ...base, lines: [...LINES, { id: 'l4', name: 'Thức ăn hạt cho chó con 1,5kg', unit: 'Túi', price: 289000, list: 289000, qty: 1, stock: 15 }, { id: 'l5', name: 'Cát vệ sinh cho mèo 10L', unit: 'Bao', price: 132000, list: 145000, qty: 3, stock: 30, special: true }, { id: 'l6', name: 'Amoxicillin 500mg', unit: 'Vỉ', price: 13000, list: 13000, qty: 10, stock: 400 }] };
    case 'org-refreshing': return { ...base, customer: CUST.org, refreshing: true, pricingMessage: 'Đã đổi khách — đang làm mới giá' };
    case 'swipe': return { ...base, swipe: true };
    case 'note-open': return { ...base, noteOpen: true, note: 'Giao trước 16:00, gọi trước khi tới' };
    case 'note-filled': return { ...base, note: 'Giao trước 16:00, gọi trước khi tới' };
    case 'search-results': return { ...base, search: 'results' };
    case 'search-loading': return { ...base, search: 'loading' };
    case 'search-empty': return { ...base, search: 'empty' };
    case 'search-error': return { ...base, search: 'error' };
    default: return base;
  }
}

/**
 * Ghi chú iPhone (chốt Impeccable Live 2026-12-04): hàng ghim trên thanh đáy — icon ghi chú + "Ghi chú đơn hàng" / nội dung hoặc "Chưa có ghi chú" + ›;
 * mở: chevron xoay xuống, mô tả ẩn, ô nhập 3 dòng có bộ đếm "n/500" ngay dưới (chiếm chỗ danh sách).
 */
function noteRow(note, open) {
  const head = `<button type="button" class="t5cm-note${open ? ' is-open' : ''}" aria-expanded="${open}"><span class="t5cm-nic">${icon('stickyNote')}</span><span class="t5cm-nt"><b>Ghi chú đơn hàng</b>${open ? '' : `<span>${esc(note || 'Chưa có ghi chú')}</span>`}</span><i class="t5cm-chev">${icon('chevronRight')}</i></button>`;
  return `<div class="t5cm-notebox">${head}${open ? `<div class="t5cm-noteedit">${textAreaCounter({ value: note, hint: 'VD: Giao trước 16:00', lines: 3, max: 500 })}</div>` : ''}</div>`;
}

/**
 * Thanh đáy iPhone (chốt 2026-12-04): "Khách phải trả" 13 xám … tổng 22 w700 số đều (làm mới giá → khung 96 × 22);
 * khe 10; lưới "Lưu nháp" (viền) 1 : "Thanh toán" (nền xanh) 1.6, cao 48. Chưa có hàng / đang làm mới → hai nút mờ.
 */
function summaryBar(st, t) {
  const empty = st.lines.length === 0;
  const busy = st.refreshing;
  return `<footer class="t5cm-foot"><div class="t5cm-sum"><span>Khách phải trả</span>${busy ? skeleton(22, { w: '96px', radius: 6 }) : `<b>${esc(money(t.net))}</b>`}</div>
    <div class="t5cm-btns">${button('Lưu nháp', { variant: 'secondary', full: true, disabled: empty || busy, cls: 't5-btn--sec-success' })}${button('Thanh toán', { full: true, disabled: empty || busy, loading: busy })}</div></footer>`;
}

/**
 * SG-02 iPhone (chốt Impeccable Live 2026-12-04, "nối tiếp Đơn nháp"): hàng ‹ 44 + "Đơn nháp (N)" chữ xanh (đang đếm → khung 100 × 32);
 * tiêu đề lớn "Tạo đơn hàng" 28 w700; dải trắng: hàng khách, [câu MST gọn: ⚠ "Chưa có mã số thuế" vàng · phần sau xám 12 — chốt Live 2026-12-04, thay banner], [câu làm mới giá], ô tìm nền xám + nút quét nền xanh nhạt 44.
 * Giữa (nền canvas): chưa có hàng → icon hộp tròn 56 + "Chưa có sản phẩm trong đơn" / "Tìm theo tên, SKU hoặc quét barcode bằng máy quét." (không hộp viền);
 * có hàng → dải trắng các dòng phẳng (vuốt trái lộ Chiết khấu | Xóa) + khối "Tóm tắt thanh toán" phẳng, cuộn chung.
 * Hàng ghi chú ghim dưới, rồi thanh đáy.
 */
export function composePage(state, v, { toastHtml = '' } = {}) {
  if (state === 'loading') {
    // 2026-12-04 soát iPhone: giữ hàng ‹ + tiêu đề lớn như mọi ca SG-02 (không đổi sang thanh tiêu đề nhỏ khi đang tải).
    return `<div class="t5-page t5cm"><div class="t5cm-nav"><button type="button" class="t5-appbar__back" aria-label="Quay lại">${icon('chevronLeft')}</button></div><div class="t5cm-bar"><h1>Tạo đơn hàng</h1></div><div class="t5-center"><span class="t5-spin t5-spin--material"></span></div></div>`;
  }
  const st = composeState(state);
  const t = totals(st.lines);
  const count = st.countLoading ? `<span class="t5cm-countsk">${skeleton(32, { w: '100px', radius: 8 })}</span>` : `<button type="button" class="t5cm-link">Đơn nháp (${st.draftCount})</button>`;
  const mid = st.lines.length === 0
    ? `<div class="t5cm-mid t5cm-mid--empty"><div class="t5cm-empty"><span class="t5cm-eic">${icon('package')}</span><b>Chưa có sản phẩm trong đơn</b><span>Tìm theo tên, SKU hoặc quét barcode bằng máy quét.</span></div></div>`
    : `<div class="t5cm-mid"><div class="t5cm-lines">${st.lines.map((l, i) => lineRow(l, { open: st.swipe && i === 1 })).join('<hr class="t5-divider">')}</div>${summaryCard(t)}</div>`;
  // 2026-12-04 soát iPhone: đang mở menu tìm → làm mờ danh sách bên dưới để menu nổi rõ, không lẫn chữ dòng hàng.
  return `<div class="t5-page t5cm${st.search && st.search !== 'loading' ? ' t5cm--searching' : ''}">
    <div class="t5cm-nav"><button type="button" class="t5-appbar__back" aria-label="Quay lại">${icon('chevronLeft')}</button>${count}</div>
    <div class="t5cm-bar"><h1>Tạo đơn hàng</h1></div>
    <div class="t5cm-band">${customerRow(st.customer)}
      ${st.customer.orgNoTax ? `<p class="t5cm-tax" role="status">${icon('alert')}<span><b>Chưa có mã số thuế</b> · Vẫn bán được, chưa thể phát hành hóa đơn điện tử.</span></p>` : ''}
      ${st.pricingMessage ? `<p class="t5cm-msg">${esc(st.pricingMessage)}</p>` : ''}
      <div class="t5cm-tools t5-pad--menu">${searchRow(st.search)}</div></div>
    ${mid}
    ${noteRow(st.note, st.noteOpen)}
    ${summaryBar(st, t)}${toastHtml}
  </div>`;
}

/** Toast nổi trên thanh đáy iPhone: thanh = 1 + 12 + 28 + 10 + 48 + 12 = 111 (+ 34 vùng an toàn). */
export const composeToast = (v, type, title, message) => toast(type, title, message, { bottom: 14 + 111 + (v.device === 'iphone' ? 34 : 0) });

/**
 * Sheet rời màn iPhone (chốt Impeccable Live 2026-12-04, "danh sách nhóm"): tiêu đề "Đơn có thay đổi chưa lưu" 18 w700;
 * nhóm 1 (viền nhạt bo 12, kẻ mảnh lề 60): "Lưu nháp và đóng" (ô icon nền xanh nhạt, chữ xanh — lựa chọn chính, đứng đầu) | "Tiếp tục soạn đơn";
 * nhóm 2 tách riêng, khe 12: "Bỏ thay đổi và đóng" (ô icon nền đỏ nhạt, chữ đỏ). Mỗi hàng cao ≥ 60: tiêu đề 15 w600 + chữ phụ 12. Không chevron.
 */
export function leaveSheet() {
  const opt = (ic, title, sub, tone = '') => `<button type="button" class="t5lv-row${tone ? ` is-${tone}` : ''}"><span class="t5lv-ic">${icon(ic)}</span><span class="t5lv-t"><b>${esc(title)}</b><span>${esc(sub)}</span></span></button>`;
  return `<div class="t5lv"><h2>Đơn có thay đổi chưa lưu</h2>
    <div class="t5lv-grp">${opt('save', 'Lưu nháp và đóng', 'Lưu thay đổi rồi thoát', 'brand')}${opt('edit', 'Tiếp tục soạn đơn', 'Giữ nguyên dữ liệu và quay lại đơn')}</div>
    <div class="t5lv-grp">${opt('trash', 'Bỏ thay đổi và đóng', 'Không lưu các thay đổi', 'danger')}</div></div>`;
}

/** Chạm ô số lượng → showVNumericKeypadSheet(quantity, "Nhập số lượng", "Đơn vị: <đv>", không thập phân → phím trái dưới trống). */
export const qtyKeypad = () => keypadSheet({ title: 'Nhập số lượng', unit: 'Đơn vị: Lon', value: '6' });
