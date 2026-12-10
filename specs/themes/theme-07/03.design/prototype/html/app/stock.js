// SCR-001 Tồn kho & khả dụng + SCR-003 Chi tiết tồn — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/stock/{stock_list_page, stock_detail_page, stock_detail_body, stock_cost_block,
//   stock_indicator_badge, stock_lot_sheet, stock_provenance_sheet}.dart
// Scaffold + VAppBar (leading Icons.arrow_back), thân cuộn đệm 16, web bó 1160 canh giữa.
// Web: danh sách luôn chọn sẵn dòng đầu (StockListState.selected) → K7Split 7 | 5: bảng | StockDetailPanel (một cột).
// iPhone: thẻ VStockRow; bấm → trang chi tiết riêng.
import { adaptiveSheet, appBar, banner, button, buttonIcon, dotBadge, esc, filterChips, icon, invDenied, invEmpty, invLoading, invStale,
  kvGroup, kvRow, listRow, searchBar, table } from './ds.js';
import { IND, NOW, POLICY, PRODUCTS, STOCK_FILTERS, byId, contextLine, asOfDot, filterCount, indicatorsOf, money, primaryIndicator, qty, visibleProducts } from './data.js';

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
  if (!wide) return mobileStockList(state);
  const page = (body, center = false) => invPage({ title: 'Tồn kho', backLabel: 'Quay về Kho', body, wide, center });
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
  const sel = (s.pick && visible.find((p) => p.id === s.pick)) || visible[0];
  return page(`<div class="t7-split75"><div class="t7-split75__main">${head}${webTable(visible, ind, sel)}</div>
      <div class="t7-split75__aside">${detailBody(sel, { wide, single: true, staff })}</div></div>`);
}

// ---------------------------------------------------------------- iPhone (chốt Impeccable Live 2026-12-04, PA2 "Thước tồn so với ngưỡng")
/** Dòng lô cần chú ý dưới thẻ: lô hết hạn (đỏ) ưu tiên, sau đó lô cận hạn (vàng). */
function lotNote(p) {
  const ex = p.lots.find((l) => l.expired);
  if (ex) return { tone: 'danger', text: `Lô ${ex.code} hết hạn ${ex.expiry} · ${qty(ex.physical, p.uom)}` };
  const nr = p.lots.find((l) => l.near);
  if (nr) return { tone: 'warning', text: `Lô ${nr.code} hết hạn ${nr.expiry} · còn ${nr.days} ngày` };
  return null;
}

/**
 * Thước tồn: khả dụng / mục tiêu (đầy = mục tiêu), vạch đen = ngưỡng; xanh / vàng (≤ ngưỡng) / đỏ (0).
 * Chưa có ngưỡng → thước gạch đứt + "Chưa có ngưỡng tồn". Dùng chung thẻ danh sách và đầu trang chi tiết iPhone.
 */
function stockMeter(p) {
  const cap = p.target ?? p.threshold;
  if (cap == null) return `<div class="t7sm-meter t7sm-meter--none" aria-hidden="true"></div><div class="t7sm-scale"><span>${esc(IND.notConfigured.label)}</span></div>`;
  const tone = p.available === 0 ? 'danger' : p.available <= p.threshold ? 'warning' : 'ok';
  const fill = Math.min(100, Math.round((p.available / cap) * 100));
  const tick = Math.round((p.threshold / cap) * 100);
  return `<div class="t7sm-meter t7sm-meter--${tone}" role="img" aria-label="Khả dụng ${p.available} trên mục tiêu ${cap}, ngưỡng ${p.threshold}"><i style="width:${fill}%"></i><em style="left:${tick}%"></em></div>
    <div class="t7sm-scale"><span>Ngưỡng ${p.threshold}</span><span>Mục tiêu ${esc(qty(cap, p.uom))}</span></div>`;
}

/**
 * Thẻ sản phẩm iPhone: tên + mã | số khả dụng (mono 20 w700 + đvt; 0 đỏ); thước tồn; chân (gạch trên): badge chỉ báo có tone + dòng lô.
 */
function mobileStockCard(p, filter) {
  const k = primaryIndicator(indicatorsOf(p), filter);
  const badge = k && IND[k].tone ? `<span class="t7-badge t7-badge--sm t7-badge--${IND[k].tone}">${esc(IND[k].label)}</span>` : '';
  const note = lotNote(p);
  const meter = stockMeter(p);
  return `<article class="t7sm-card" role="button">
    <div class="t7sm-top"><div class="t7sm-txt"><b>${esc(p.name)}</b><span>${esc(p.code)}</span></div>
      <div class="t7sm-qty${p.available === 0 ? ' is-zero' : ''}"><b class="t7-mono">${p.available}</b><small>${esc(p.uom)}</small></div></div>
    ${meter}
    ${badge || note ? `<div class="t7sm-foot">${badge}${note ? `<span class="t7sm-lot t7sm-lot--${note.tone}">${esc(note.text)}</span>` : ''}</div>` : ''}
  </article>`;
}

/** SCR-001 iPhone: app bar "Tồn kho" + phụ đề ngữ cảnh; dải công cụ trắng (ô tìm nền xám, chip lọc cuộn ngang); thân là chồng thẻ. */
function mobileStockList(state) {
  const page = (tools, body, center = false) => `<div class="t7-page t7sm">${appBar('Tồn kho', { subtitle: contextLine(), leading: back('Quay về Kho') })}
    ${tools}<div class="t7-scroll t7sm-scroll${center ? ' t7-vcenter' : ''}">${body}</div></div>`;
  if (state === 'loading') return page('', invLoading(['search', 'row', 'row', 'row', 'row']));
  if (state === 'error') return page('', invEmpty({ title: 'Không thể tải dữ liệu tồn kho', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false }), true);
  // Kho trống (rà luồng 2026-12-06): như web — câu mời + nút "Lập phiếu nhận" (mở luồng Nhận hàng).
  if (state === 'empty') return page('', invEmpty({ title: 'Chưa có dữ liệu tồn kho', desc: 'Kho chưa có hàng. Lập phiếu nhận đầu tiên để bắt đầu theo dõi tồn kho.', action: 'Lập phiếu nhận', fill: false }), true);

  const s = STOCK_STATES[state] || STOCK_STATES.loaded;
  const ind = STOCK_FILTERS.find(([k]) => k === s.filter)[2];
  const visible = visibleProducts(PRODUCTS, ind, s.query);
  const clear = s.query ? `<button type="button" class="t7sm-search__clear" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '';
  const tools = `<div class="t7sm-tools">
    <label class="t7sm-search">${icon('search')}<input type="search" value="${esc(s.query)}" placeholder="Tên, mã sản phẩm hoặc mã vạch">${clear}</label>
    ${filterChips(STOCK_FILTERS.map(([k, l, i]) => [k, l, filterCount(PRODUCTS, i)]), s.filter)}</div>`;
  const stale = s.stale ? `${invStale('Dữ liệu có thể đã cũ', 'Hãy làm mới trước khi sử dụng.', 'Làm mới')}<i class="t7-gap" style="height:12px"></i>` : '';
  if (!visible.length) {
    return page(tools, `${stale}${invEmpty({ title: 'Không có kết quả phù hợp', desc: 'Thử tên, mã sản phẩm hoặc chọn bộ lọc khác.', action: 'Xóa tìm kiếm và bộ lọc', fill: false })}`);
  }
  return page(tools, `${stale}<div class="t7sm-stack">${visible.map((p) => mobileStockCard(p, ind)).join('')}</div>`);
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
  const p = byId(DETAIL_PRODUCT[state] || 'nob');
  const subtitle = `${p.code} · ${p.uom}`;
  if (state === 'loading') return invPage({ title: p.name, subtitle, body: invLoading(['card', 'row', 'row', 'row']), wide });
  if (state === 'error') return invPage({ title: p.name, subtitle, body: invEmpty({ title: 'Không thể tải chi tiết tồn kho', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false }), wide, center: true });
  if (!wide) return mobileDetail(p, { staff: state === 'staff', stale: state === 'stale' });
  const stale = state === 'stale' ? `${invStale('Dữ liệu có thể đã cũ', `Dữ liệu đến ${asOfDot()}. Hãy làm mới trước khi sử dụng.`, 'Làm mới')}<i class="t7-gap" style="height:12px"></i>` : '';
  return invPage({ title: p.name, subtitle, wide, body: `${ctx()}<i class="t7-gap" style="height:12px"></i>${stale}${detailBody(p, { wide, staff: state === 'staff', page: true })}` });
}

// ---------------------------------------------------------------- chi tiết iPhone (chốt Impeccable Live 2026-12-04, PA1 "Thước tồn + nhóm iOS")
const chevI = () => `<i class="t7sd-chev">${icon('chevronRight')}</i>`;
const lotStatus = (l) => (l.expired ? ['danger', 'Hết hạn'] : l.near ? ['warning', `Cận hạn · còn ${l.days} ngày`] : null);

/**
 * Trang Chi tiết tồn iPhone. Đầu trang trắng hết bề ngang: Khả dụng (mono 30) + badge hết / thấp | Tồn vật lý; thước tồn;
 * dòng đỏ phần hết hạn; chân: ngữ cảnh "Kho chính · Dữ liệu đến …" | Sửa ngưỡng / Đặt ngưỡng (chủ).
 * Dưới: (dữ liệu cũ) · dải đỏ lô hết hạn + "Điều chỉnh lô hết hạn" · nhóm "Lô và hạn dùng" · nhóm "Giá vốn" (chủ) + câu phương pháp ·
 * nhóm liên kết So sánh nhà cung cấp, Nguồn và thời điểm cập nhật. Nhóm = khung trắng bo 12, dòng gạch lề 16.
 */
function mobileDetail(p, { staff = false, stale = false } = {}) {
  const inds = indicatorsOf(p);
  // Nhãn cạnh Khả dụng = chỉ báo chính như danh sách và hộp web (rà luồng 2026-12-06: Tylosin "Có lô hết hạn", không phải "Tồn thấp").
  const issue = primaryIndicator(inds);
  const badge = issue && IND[issue].tone ? `<span class="t7-badge t7-badge--sm t7-badge--${IND[issue].tone}">${esc(IND[issue].label)}</span>` : '';
  const action = staff ? '' : `<button type="button" class="t7-linkbtn">${p.threshold == null ? 'Đặt ngưỡng' : 'Sửa ngưỡng'}</button>`;
  const hero = `<section class="t7sd-hero">
    <div class="t7sd-nums"><div><span>Khả dụng ${badge}</span><b class="t7-mono${p.available === 0 ? ' is-zero' : ''}">${p.available}<small>${esc(p.uom)}</small></b></div>
      <div><span>Tồn vật lý</span><b class="t7-mono t7sd-phys">${p.physical}<small>${esc(p.uom)}</small></b></div></div>
    ${stockMeter(p)}
    ${p.expiredQty ? `<p class="t7sd-bad">Không đủ điều kiện bán: Hết hạn ${esc(qty(p.expiredQty, p.uom))}</p>` : ''}
    <div class="t7sd-herofoot"><span>${esc(contextLine())}</span>${action}</div>
  </section>`;
  const lots = p.lots.slice().sort((a, b) => key(a.expiry) - key(b.expiry) || a.code.localeCompare(b.code));
  const expired = lots.filter((l) => l.expired);
  const expiredBlock = expired.length ? `<div class="t7sd-block">${banner('error', 'Có lô hết hạn', `Lô ${expired.map((l) => l.code).join(' · ')} · ${qty(expired.reduce((s, l) => s + l.physical, 0), p.uom)} không đủ điều kiện bán.`)}
    <i class="t7-gap" style="height:8px"></i><div class="t7-start">${button('Điều chỉnh lô hết hạn', { variant: 'secondary' })}</div></div>` : '';
  const lotGroup = p.lotTracked ? `<h2 class="t7sd-sec">Lô và hạn dùng<span>${lots.length} lô</span></h2>
    <ul class="t7sd-group">${lots.map((l) => { const st = lotStatus(l); return `<li class="t7sd-row" role="button"><div class="t7sd-txt"><b>Lô ${esc(l.code)}</b><span>HSD ${esc(l.expiry)}</span>${st ? `<em class="t7sd-t--${st[0]}">${esc(st[1])}</em>` : ''}</div><b class="t7sd-val t7-mono">${esc(qty(l.physical, p.uom))}</b>${chevI()}</li>`; }).join('')}</ul>` : '';
  const c = p.cost;
  const unit = (n) => `${money(n)}/${p.uom}`;
  const official = c.provisional || c.official == null ? null : unit(c.official);
  const kv = (k, v, mono) => `<li class="t7sd-kv"><span>${k}</span><b class="${mono ? 't7-mono' : 't7sd-muted'}">${esc(v)}</b></li>`;
  const costGroup = staff ? '' : `<h2 class="t7sd-sec">Giá vốn</h2>
    <ul class="t7sd-group">${kv('Giá vốn chính thức', official ?? 'Chưa công bố', !!official)}${kv('Bình quân liên hoàn', c.moving == null ? '—' : unit(c.moving), c.moving != null)}${kv('Giá trị tồn (sổ)', money(c.ledger), true)}
      <li class="t7sd-row" role="button"><div class="t7sd-txt"><b class="t7sd-link">Lịch sử giá vốn</b></div>${chevI()}</li></ul>
    <p class="t7sd-note">Phương pháp: ${c.method === 'PERIODIC' ? 'Bình quân cuối kỳ' : 'Bình quân liên hoàn'}.${c.provisional ? ' Xuất kho đang dùng giá tạm (bình quân liên hoàn).' : ''}</p>`;
  const link = (ic, t, s) => `<li class="t7sd-row" role="button"><i class="t7sd-ico">${icon(ic)}</i><div class="t7sd-txt"><b>${t}</b><span>${s}</span></div>${chevI()}</li>`;
  const links = `<ul class="t7sd-group t7sd-group--gap">${link('coins', 'So sánh nhà cung cấp', 'Giá gốc và ưu đãi theo từng nhà cung cấp')}${link('history', 'Nguồn và thời điểm cập nhật', 'Xem nguồn số liệu và lịch sử')}</ul>`;
  const staleBlock = stale ? `<div class="t7sd-block">${invStale('Dữ liệu có thể đã cũ', `Dữ liệu đến ${asOfDot()}. Hãy làm mới trước khi sử dụng.`, 'Làm mới')}</div>` : '';
  return `<div class="t7-page t7sm t7sd">${appBar(p.name, { subtitle: `${p.code} · ${p.uom}${p.lotTracked ? ' · theo lô' : ''}`, leading: back('Quay lại') })}
    <div class="t7-scroll t7sd-scroll">${hero}${staleBlock}${expiredBlock}${lotGroup}${costGroup}${links}</div></div>`;
}

// ---------------------------------------------------------------- sheet (showVAdaptiveSheet: iPhone sheet đáy, web hộp 480)
/** Ngày HSD: "dd/mm/yyyy" hoặc "mm/yyyy" (cuối tháng). */
function expiryDate(expiry) {
  const parts = expiry.split('/').map(Number);
  return parts.length === 3 ? new Date(Date.UTC(parts[2], parts[1] - 1, parts[0])) : new Date(Date.UTC(parts[1], parts[0], 0));
}
const DAY = 86400000;
const ddmm = (d) => `${String(d.getUTCDate()).padStart(2, '0')}/${String(d.getUTCMonth() + 1).padStart(2, '0')}`;

/**
 * Sheet Lô iPhone (chốt Impeccable Live 2026-12-04, PA3 "Thước thời gian tới hạn").
 * Đầu: "Lô X" + "Tên SP · HSD …" | nút ×. Thẻ thời gian: "Còn n ngày" (xanh / vàng cận hạn) hoặc "Đã hết hạn n ngày" (đỏ) + badge;
 * thước Còn hạn (2 phần) · Cận hạn (1 phần = số ngày cận hạn theo chính sách SP) · Hết hạn (1 phần, chỉ khi đã hết hạn); vạch đen = hôm nay.
 * Dưới: Tồn vật lý | Đủ điều kiện bán (0 đỏ khi hết hạn); lô hết hạn có "Điều chỉnh lô hết hạn".
 */
function mobileLotSheet(p, l) {
  const n = Number(POLICY.overrides.find((o) => o.id === p.id)?.days ?? POLICY.defaultDays);
  const exp = expiryDate(l.expiry);
  const today = new Date(Date.UTC(+NOW.yyyy, +NOW.mo - 1, +NOW.dd));
  const nearStart = new Date(exp.getTime() - n * DAY);
  const left = Math.round((exp - today) / DAY);
  const expired = !!l.expired;
  const tone = expired ? 'danger' : l.near ? 'warning' : 'ok';
  const total = (expired ? 4 : 3) * n;
  const pos = Math.max(0, Math.min(100, (((today - nearStart) / DAY + 2 * n) / total) * 100));
  const headline = expired ? `Đã hết hạn ${-left} ngày` : `Còn ${left} ngày`;
  const badge = { danger: ['danger', 'Hết hạn'], warning: ['warning', 'Cận hạn'], ok: ['success', 'Còn hạn'] }[tone];
  const note = expired ? 'lượng của lô này không đủ điều kiện bán.' : l.near ? 'vẫn đủ điều kiện bán theo chính sách hiện tại.' : 'đủ điều kiện bán.';
  const sellable = expired ? 0 : l.physical;
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7lt" role="dialog" aria-modal="true" aria-label="Lô ${esc(l.code)}"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7lt-head"><div><h2>Lô ${esc(l.code)}</h2><p>${esc(p.name)} · HSD ${esc(l.expiry)}</p></div><button type="button" class="t7lt-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7lt-time">
      <div class="t7lt-top"><b class="t7lt-t--${tone}">${headline}</b><span class="t7-badge t7-badge--sm t7-badge--${badge[0]}">${badge[1]}</span></div>
      <div class="t7lt-track${expired ? ' is-expired' : ''}" role="img" aria-label="Hôm nay trên thước hạn dùng"><i class="t7lt-ok"></i><i class="t7lt-near"></i>${expired ? '<i class="t7lt-exp"></i>' : ''}<em style="left:${pos.toFixed(1)}%"></em></div>
      <div class="t7lt-axis${expired ? ' is-expired' : ''}"><span>Còn hạn</span><span>Cận hạn ${ddmm(nearStart)}</span><span>Hết hạn ${ddmm(exp)}</span></div>
      <p>Hôm nay ${NOW.dd}/${NOW.mo}/${NOW.yyyy} · ${note}</p>
    </div>
    <div class="t7lt-kv"><div><span>Tồn vật lý</span><b class="t7-mono">${esc(qty(l.physical, p.uom))}</b></div><div><span>Đủ điều kiện bán</span><b class="t7-mono${sellable === 0 ? ' is-zero' : ''}">${esc(qty(sellable, p.uom))}</b></div></div>
    ${expired ? `<div class="t7lt-actions">${button('Điều chỉnh lô hết hạn', { variant: 'secondary', full: true })}</div>` : ''}
  </section></div>`;
}

/** StockLotSheet (web giữ hộp cũ; iPhone: mobileLotSheet) */
export function lotSheet(p, l, windowWidth) {
  if (windowWidth < 1024) return mobileLotSheet(p, l);
  const body = `<div class="t7-pad16all">
    <p class="t7-ctx">${esc(p.name)} · HSD ${esc(l.expiry)}</p><i class="t7-gap" style="height:12px"></i>
    ${kvGroup([kvRow('Tồn vật lý', qty(l.physical, p.uom), { mono: true }), kvRow('Đủ điều kiện bán', qty(l.expired ? 0 : l.physical, p.uom), { mono: true })])}
    ${l.expired ? `<i class="t7-gap" style="height:12px"></i>${banner('error', 'Hết hạn', 'Lượng của lô này không đủ điều kiện bán.')}<i class="t7-gap" style="height:12px"></i>${button('Điều chỉnh lô hết hạn', { variant: 'secondary', full: true })}` : ''}
    ${l.near ? `<i class="t7-gap" style="height:12px"></i>${banner('warning', 'Cận hạn', `Còn ${l.days} ngày · vẫn đủ điều kiện bán theo chính sách hiện tại.`)}` : ''}
  </div>`;
  return adaptiveSheet(windowWidth, body, { title: `Lô ${l.code}` });
}

/** StockProvenanceSheet (mở từ trang chi tiết: có "Xem thẻ kho và lịch sử"; "Mở phiếu nhận" không hiện vì trang không truyền onOpenReceipt). */
/** Sheet Nguồn và thời điểm cập nhật (iPhone). Rà luồng 2026-12-06: dòng "Nhận hàng gần nhất" bấm được (›) — mở Phiếu nhận đã ghi, như hộp web. */
export function provenanceSheet(p, windowWidth) {
  const mv = p.movement;
  const sign = mv.delta > 0 ? '+' : '';
  const body = `<div class="t7-pad16all">
    <p class="t7-ctx">${esc(p.name)} · Kho chính</p><i class="t7-gap" style="height:12px"></i>
    ${kvGroup([kvRow('Dữ liệu đến', asOfDot(), { mono: true }), kvRow(`${mv.label} gần nhất`, `${mv.date} · ${sign}${qty(mv.delta, p.uom)}`, { mono: true }).replace('<div class="t7-kv">', '<div class="t7-kv t7-kv--link" role="button" aria-label="Mở phiếu nhận gần nhất">').replace(/<\/b><\/div>$/, `</b>${icon('chevronRight')}</div>`)])}
    <i class="t7-gap" style="height:12px"></i>${buttonIcon('Xem thẻ kho và lịch sử', 'history', { variant: 'secondary', full: true })}
  </div>`;
  return adaptiveSheet(windowWidth, body, { title: 'Nguồn và thời điểm cập nhật' });
}

