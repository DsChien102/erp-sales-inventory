// SCR-001 Tồn kho & khả dụng + SCR-003 Chi tiết tồn — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/stock/{stock_list_page, stock_detail_page, stock_detail_body, stock_cost_block,
//   stock_indicator_badge, stock_lot_sheet, stock_provenance_sheet}.dart
// Scaffold + VAppBar (leading Icons.arrow_back), thân cuộn đệm 16, web bó 1160 canh giữa.
// Web: danh sách luôn chọn sẵn dòng đầu (StockListState.selected) → K7Split 7 | 5: bảng | StockDetailPanel (một cột).
// iPhone: thẻ VStockRow; bấm → trang chi tiết riêng.
import { adaptiveSheet, appBar, banner, button, buttonIcon, dotBadge, esc, filterChips, icon, invDenied, invEmpty, invLoading, invStale,
  kvGroup, kvRow, listRow, searchBar, stockRow, table } from './ds.js';
import { IND, PRODUCTS, STOCK_FILTERS, byId, contextLine, asOfDot, filterCount, indicatorsOf, money, primaryIndicator, qty, visibleProducts } from './data.js';

const back = (label, ic = 'arrowLeft') => `<button type="button" class="t7-appbar__back" aria-label="${esc(label)}">${icon(ic)}</button>`;
const ctx = (text = contextLine()) => `<p class="t7-ctx">${esc(text)}</p>`;
/** Khung trang Kho không dùng VPageScaffold: app bar + thân cuộn đệm 16, web bó maxW canh giữa. */
/** backIcon: 'arrowLeft' = leading Icons.arrow_back tự đặt; 'chevronLeft' = nút ← mặc định của VAppBar (showBackButton, không leading). */
export function invPage({ title, subtitle = '', backLabel = 'Quay lại', backIcon = 'arrowLeft', body, maxW = 1160, wide, bottom = '', toastHtml = '', center = false, noBack = false }) {
  return `<div class="t7-page">${appBar(title, { subtitle, leading: noBack ? '' : back(backLabel, backIcon) })}
    <div class="t7-scroll t7-pad16${center ? ' t7-vcenter' : ''}"><div class="t7-maxw" style="max-width:${wide ? `${maxW}px` : 'none'}">${body}</div></div>${bottom}${toastHtml}</div>`;
}

// ---------------------------------------------------------------- chỉ báo
/** StockIndicatorBadge: không chỉ báo → "Bình thường" success; có tone → chấm (danger: chấm rỗng); "Chưa có ngưỡng tồn" → neutral nền borderDefault. */
export function indicatorBadge(p, filter = null) {
  const k = primaryIndicator(indicatorsOf(p), filter);
  if (!k) return dotBadge('Bình thường', { tone: 'success' }).replace('<i class="t7-dot" aria-hidden="true"></i>', '');
  const ind = IND[k];
  if (ind.tone) return dotBadge(ind.label, { tone: ind.tone, hollow: ind.tone === 'danger' });
  return `<span class="t7-badge t7-badge--nc">${esc(ind.label)}</span>`;
}
/** _rowBadge (iPhone): chỉ chỉ báo có tone. */
const rowBadge = (p, filter) => {
  const k = primaryIndicator(indicatorsOf(p), filter);
  if (!k || !IND[k].tone) return '';
  return dotBadge(IND[k].label, { tone: IND[k].tone, hollow: IND[k].tone === 'danger' });
};
/** _rowSubtitle: mã; chỉ báo chính là "Chưa có ngưỡng tồn" → "mã · Chưa có ngưỡng tồn". */
const rowSubtitle = (p, filter) => (primaryIndicator(indicatorsOf(p), filter) === 'notConfigured' ? `${p.code} · ${IND.notConfigured.label}` : p.code);

const mobileRow = (p, filter) => stockRow({ title: p.name, subtitle: rowSubtitle(p, filter), quantity: qty(p.available, p.uom), badgeHtml: rowBadge(p, filter) });

function webTable(list, filter, selected) {
  return table([
    { label: 'Sản phẩm' }, { label: 'Khả dụng', numeric: true }, { label: 'Tồn vật lý', numeric: true }, { label: 'Chỉ báo' },
  ], list.map((p) => [
    `<div class="t7-cellname"><b>${esc(p.name)}</b><small>${esc(p.code)}</small></div>`,
    `<b class="t7-mono t7-num">${esc(qty(p.available, p.uom))}</b>`,
    `<span class="t7-mono t7-num t7-w400">${esc(qty(p.physical, p.uom))}</span>`,
    indicatorBadge(p, filter),
  ]), { selected: list.indexOf(selected), cls: 't7-table--click' });
}

const STOCK_STATES = {
  loaded: { filter: 'all', query: '' },
  'filter-low': { filter: 'low', query: '' },
  search: { filter: 'all', query: 'amox' },
  'no-result': { filter: 'expired', query: 'royal' },
  stale: { filter: 'all', query: '', stale: true },
  selected: { filter: 'all', query: '', pick: 'tylo' },
};

/** SCR-001. state: loaded | filter-low | search | no-result | stale | selected | empty | loading | error | denied */
export function stockListPage(state, v, { staff = false } = {}) {
  const wide = v.width >= 1024;
  const page = (body, center = false) => invPage({ title: 'Tồn kho', backLabel: 'Quay về Kho', body, wide, center });
  if (state === 'denied') return page(invDenied('xem tồn kho', 'Bạn chưa được cấp quyền xem tồn kho. Liên hệ chủ cửa hàng nếu cần.'), true);
  if (state === 'loading') return page(invLoading(['search', 'row', 'row', 'row', 'row']));
  if (state === 'error') return page(invEmpty({ title: 'Không thể tải dữ liệu tồn kho', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false }), true);
  if (state === 'empty') return page(`${ctx()}<i class="t7-gap" style="height:12px"></i>${invEmpty({ title: 'Chưa có dữ liệu tồn kho', desc: 'Không có dữ liệu trong kho hiện tại.', fill: false })}`);

  const s = STOCK_STATES[state] || STOCK_STATES.loaded;
  const ind = STOCK_FILTERS.find(([k]) => k === s.filter)[2];
  const visible = visibleProducts(PRODUCTS, ind, s.query);
  const head = `${ctx()}<i class="t7-gap" style="height:12px"></i>
    ${s.stale ? `${invStale('Dữ liệu có thể đã cũ', 'Hãy làm mới trước khi sử dụng.', 'Làm mới')}<i class="t7-gap" style="height:12px"></i>` : ''}
    ${searchBar({ hint: 'Tên, mã sản phẩm hoặc mã vạch', value: s.query, clear: !!s.query })}<i class="t7-gap" style="height:12px"></i>
    ${filterChips(STOCK_FILTERS.map(([k, l, i]) => [k, l, filterCount(PRODUCTS, i)]), s.filter)}<i class="t7-gap" style="height:12px"></i>`;

  if (!visible.length) {
    return page(`${head}${invEmpty({ title: 'Không có kết quả phù hợp', desc: 'Thử tên, mã sản phẩm hoặc chọn bộ lọc khác.', action: 'Xóa tìm kiếm và bộ lọc', fill: false })}`);
  }
  if (wide) {
    const sel = (s.pick && visible.find((p) => p.id === s.pick)) || visible[0];
    return page(`<div class="t7-split75"><div class="t7-split75__main">${head}${webTable(visible, ind, sel)}</div>
      <div class="t7-split75__aside">${detailBody(sel, { wide, single: true, staff })}</div></div>`);
  }
  return page(`${head}<div class="t7-stack8">${visible.map((p) => mobileRow(p, ind)).join('')}</div>`);
}

// ---------------------------------------------------------------- chi tiết
/** StockHeroCard */
function heroCard(p, { staff }) {
  const inds = indicatorsOf(p);
  const issue = inds.includes('out') ? 'out' : inds.includes('low') ? 'low' : null;
  const hasNote = (p.expiredQty || 0) > 0;
  const hasPolicy = p.threshold != null;
  const badgeHtml = issue ? dotBadge(IND[issue].label, { tone: IND[issue].tone, hollow: IND[issue].tone === 'danger' }) : '';
  const policy = hasPolicy ? `<div class="t7-hero__foot${hasNote ? '' : ' t7-hero__foot--line'}"><span>Ngưỡng ${p.threshold} · Mục tiêu ${esc(qty(p.target ?? p.threshold, p.uom))}</span>${staff ? '' : '<button type="button" class="t7-linkbtn">Sửa ngưỡng</button>'}</div>` : '';
  return `<div class="t7-hero">
    <span class="t7-hero__label">Khả dụng</span>
    <div class="t7-hero__main"><b class="t7-mono">${esc(qty(p.available, p.uom))}</b>${badgeHtml}</div>
    <div class="t7-hero__row"><div><small>Tồn vật lý</small><b class="t7-mono">${esc(qty(p.physical, p.uom))}</b></div><div></div><div></div></div>
    ${hasNote ? `<p class="t7-hero__note">Không đủ điều kiện bán: Hết hạn ${esc(qty(p.expiredQty, p.uom))}</p>` : ''}
    ${policy}
  </div>`;
}

/** StockCostBlock (chỉ chủ cửa hàng: detail.cost != null). */
function costBlock(p, { showVersions = true } = {}) {
  const c = p.cost;
  const unit = (n) => `${money(n)}/${p.uom}`;
  const official = c.provisional || c.official == null ? 'Chưa công bố' : unit(c.official);
  return `<div class="t7-cost">
    <span class="t7-ctxlabel">Giá vốn</span>
    ${kvRow('Giá vốn chính thức', official, { mono: !c.provisional && c.official != null })}
    ${kvRow('Bình quân liên hoàn', c.moving == null ? '—' : unit(c.moving), { mono: c.moving != null })}
    ${kvRow('Giá trị tồn (sổ)', money(c.ledger), { mono: true })}
    ${showVersions ? `<div class="t7-cost__btn">${button('Lịch sử giá vốn', { variant: 'tertiary' })}</div>` : ''}
    <div class="t7-cost__foot"><span>Phương pháp: ${c.method === 'PERIODIC' ? 'Bình quân cuối kỳ' : 'Bình quân liên hoàn'}</span>${c.provisional ? '<span>Xuất kho đang dùng giá tạm (bình quân liên hoàn).</span>' : ''}</div>
  </div>`;
}

const lotBadge = (l) => (l.expired ? dotBadge('Hết hạn', { tone: 'danger', hollow: true }) : l.near ? dotBadge('Cận hạn', { tone: 'warning' }) : '');

/**
 * StockDetailBody. single: một cột (cột phải web của danh sách); không single + web: hai cột 5 | 7 khe 24.
 * page: trang chi tiết riêng (có "Điều chỉnh lô hết hạn" và "So sánh nhà cung cấp"); panel (cột phải danh sách) không có.
 */
export function detailBody(p, { wide, single = false, staff = false, page = false }) {
  const sortedLots = p.lots.slice().sort((a, b) => key(a.expiry) - key(b.expiry) || a.code.localeCompare(b.code));
  const expiredLots = sortedLots.filter((l) => l.expired);
  const expiredQty = expiredLots.reduce((s, l) => s + l.physical, 0);
  const summary = `<div class="t7-stackcol">${heroCard(p, { staff })}
    ${expiredLots.length ? `<i class="t7-gap" style="height:12px"></i>${banner('error', 'Có lô hết hạn', `Lô ${expiredLots.map((l) => l.code).join(' · ')} · ${qty(expiredQty, p.uom)} không đủ điều kiện bán.`)}${page ? `<i class="t7-gap" style="height:8px"></i><div class="t7-start">${button('Điều chỉnh lô hết hạn', { variant: 'secondary' })}</div>` : ''}` : ''}
    ${p.threshold == null ? `<i class="t7-gap" style="height:8px"></i><p class="t7-ctx">Chưa cấu hình ngưỡng tồn; chưa thể xác định trạng thái tồn thấp/bình thường.</p>${staff ? '' : `<i class="t7-gap" style="height:8px"></i><div class="t7-start">${button('Đặt ngưỡng tồn', { variant: 'secondary' })}</div>`}` : ''}
    ${staff ? '' : `<i class="t7-gap" style="height:12px"></i>${costBlock(p)}`}
  </div>`;

  const lotRow = (l) => listRow({ title: `Lô ${l.code}`, subtitle: `HSD ${l.expiry} · Tồn ${qty(l.physical, p.uom)}`, trailing: lotBadge(l), asCard: true });
  const lots = p.lotTracked ? `<section class="t7-section"><div class="t7-section__head"><h2 class="t7-section__title">Lô và hạn dùng</h2><span class="t7-ctx">${sortedLots.length} lô</span></div>
      ${wide ? table([{ label: 'Lô' }, { label: 'HSD' }, { label: 'Tồn', numeric: true }, { label: 'Tình trạng' }], sortedLots.map((l) => [
        `<b class="t7-cellb">Lô ${esc(l.code)}</b>`, `<span class="t7-mono t7-w400">${esc(l.expiry)}</span>`, `<span class="t7-mono t7-num t7-w400">${esc(qty(l.physical, p.uom))}</span>`, lotBadge(l)]), { cls: 't7-table--click' })
        : `<div class="t7-stack8">${sortedLots.map(lotRow).join('')}</div>`}</section><i class="t7-gap" style="height:12px"></i>` : '';
  const more = `<div class="t7-stackcol">${lots}
    ${page ? `${listRow({ title: 'So sánh nhà cung cấp', subtitle: 'Giá gốc và ưu đãi theo từng nhà cung cấp', lead: 'coins', asCard: true })}<i class="t7-gap" style="height:12px"></i>` : ''}
    ${listRow({ title: 'Nguồn và thời điểm cập nhật', subtitle: 'Xem nguồn số liệu và lịch sử', lead: 'history', asCard: true })}</div>`;

  if (wide && !single) return `<div class="t7-detail2"><div class="t7-detail2__a">${summary}</div><div class="t7-detail2__b">${more}</div></div>`;
  return `<div class="t7-stackcol">${summary}<i class="t7-gap" style="height:${single ? 16 : 12}px"></i>${more}</div>`;
}
function key(expiry) {
  const parts = expiry.split('/').map(Number);
  if (parts.length === 3) return parts[2] * 10000 + parts[1] * 100 + parts[0];
  if (parts.length === 2) return parts[1] * 10000 + parts[0] * 100 + 31;
  return parts[0] * 10000 + 1231;
}

const DETAIL_PRODUCT = { lots: 'nob', expired: 'tylo', 'no-threshold': 'oxy', out: 'enro', normal: 'rc', staff: 'tylo', stale: 'nob' };

/** SCR-003. state: lots | expired | no-threshold | out | normal | staff | stale | loading | error | denied */
export function stockDetailPage(state, v) {
  const wide = v.width >= 1024;
  if (state === 'denied') return invPage({ title: 'Chi tiết tồn kho', body: invDenied('xem tồn kho', 'Bạn chưa được cấp quyền xem tồn kho. Liên hệ chủ cửa hàng nếu cần.'), wide, center: true });
  const p = byId(DETAIL_PRODUCT[state] || 'nob');
  const subtitle = `${p.code} · ${p.uom}`;
  if (state === 'loading') return invPage({ title: p.name, subtitle, body: invLoading(['card', 'row', 'row', 'row']), wide });
  if (state === 'error') return invPage({ title: p.name, subtitle, body: invEmpty({ title: 'Không thể tải chi tiết tồn kho', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false }), wide, center: true });
  const stale = state === 'stale' ? `${invStale('Dữ liệu có thể đã cũ', `Dữ liệu đến ${asOfDot()}. Hãy làm mới trước khi sử dụng.`, 'Làm mới')}<i class="t7-gap" style="height:12px"></i>` : '';
  return invPage({ title: p.name, subtitle, wide, body: `${ctx()}<i class="t7-gap" style="height:12px"></i>${stale}${detailBody(p, { wide, staff: state === 'staff', page: true })}` });
}

// ---------------------------------------------------------------- sheet (showVAdaptiveSheet: iPhone sheet đáy, web hộp 480)
/** StockLotSheet */
export function lotSheet(p, l, windowWidth) {
  const body = `<div class="t7-pad16all">
    <p class="t7-ctx">${esc(p.name)} · HSD ${esc(l.expiry)}</p><i class="t7-gap" style="height:12px"></i>
    ${kvGroup([kvRow('Tồn vật lý', qty(l.physical, p.uom), { mono: true }), kvRow('Đủ điều kiện bán', qty(l.expired ? 0 : l.physical, p.uom), { mono: true })])}
    ${l.expired ? `<i class="t7-gap" style="height:12px"></i>${banner('error', 'Hết hạn', 'Lượng của lô này không đủ điều kiện bán.')}<i class="t7-gap" style="height:12px"></i>${button('Điều chỉnh lô hết hạn', { variant: 'secondary', full: true })}` : ''}
    ${l.near ? `<i class="t7-gap" style="height:12px"></i>${banner('warning', 'Cận hạn', `Còn ${l.days} ngày · vẫn đủ điều kiện bán theo chính sách hiện tại.`)}` : ''}
  </div>`;
  return adaptiveSheet(windowWidth, body, { title: `Lô ${l.code}` });
}

/** StockProvenanceSheet (mở từ trang chi tiết: có "Xem thẻ kho và lịch sử"; "Mở phiếu nhận" không hiện vì trang không truyền onOpenReceipt). */
export function provenanceSheet(p, windowWidth) {
  const mv = p.movement;
  const sign = mv.delta > 0 ? '+' : '';
  const body = `<div class="t7-pad16all">
    <p class="t7-ctx">${esc(p.name)} · Kho chính</p><i class="t7-gap" style="height:12px"></i>
    ${kvGroup([kvRow('Dữ liệu đến', asOfDot(), { mono: true }), kvRow(`${mv.label} gần nhất`, `${mv.date} · ${sign}${qty(mv.delta, p.uom)}`, { mono: true })])}
    <i class="t7-gap" style="height:12px"></i>${buttonIcon('Xem thẻ kho và lịch sử', 'history', { variant: 'secondary', full: true })}
  </div>`;
  return adaptiveSheet(windowWidth, body, { title: 'Nguồn và thời điểm cập nhật' });
}

