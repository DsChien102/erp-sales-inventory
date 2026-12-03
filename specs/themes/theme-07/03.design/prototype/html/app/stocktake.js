// Đợt 3 · Kiểm kê (G5-5, BJ-08 + điều chỉnh có lý do) — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/stocktake/{stocktake_list_page, stocktake_create_page, stocktake_count_page,
//   stocktake_recount_page, stocktake_result_page}.dart + widgets/{stocktake_line_card, stocktake_recount_card, stocktake_confirm_sheet,
//   stocktake_scope_sheet, stocktake_unexpected_sheet}.dart, logic/stocktake/stocktake_rules.dart
// Route /warehouse/stocktakes/* trong StoreShell (web thanh bên, bó 1120), ngoài nhánh tab (iPhone không thanh dưới).
// VPageScaffold: web contentMaxWidth fullWidth (kín 1120), iPhone mặc định. bottomBar = thanh đáy VPageScaffold (gạch trên, nền surface).
import { adaptiveSheet, appBar, badge, banner, button, editCell, esc, fieldLabel, filterChips, icon, input, invEmpty, invLoading, invStale,
  kvGroup, kvRow, listRow, radio, scaffold, searchBar, segmented, select, table } from './ds.js';
import { qty } from './data.js';

// ---------------------------------------------------------------- dữ liệu mẫu
export const SESSIONS = [
  { id: 's1', code: 'KK-261201-01', scope: 'Toàn kho', counter: 'Lê Quốc Bảo', status: 'counting', counted: 3, lines: 10, variance: 0, opened: '01/12 08:30' },
  { id: 's2', code: 'KK-261128-02', scope: 'Tylosin 20%', counter: 'Phạm Thu Hà', status: 'recount', counted: 2, lines: 2, variance: 1, opened: '28/11 16:05' },
  { id: 's3', code: 'KK-261115-01', scope: 'Toàn kho', counter: 'Lê Quốc Bảo', status: 'completed', counted: 10, lines: 10, variance: 2, opened: '15/11 07:45' },
  { id: 's4', code: 'KK-261110-01', scope: 'Nobivac DHPPi · Lô DH2507', counter: 'Phạm Thu Hà', status: 'completed', counted: 1, lines: 1, variance: 0, opened: '10/11 09:12' },
  { id: 's5', code: 'KK-261102-01', scope: 'Toàn kho', counter: 'Lê Quốc Bảo', status: 'cancelled', counted: 4, lines: 10, variance: 0, opened: '02/11 14:30' },
];
const BADGE = { counting: ['Đang đếm', 'info'], recount: ['Đếm lại', 'warning'], completed: ['Đã xong', 'success'], cancelled: ['Đã hủy', 'neutral'] };
/** stocktakeListSubtitle */
const subtitleOf = (r) => `${r.scope} · ${r.counter} · ${{ counting: `Đã đếm ${r.counted}/${r.lines}`, recount: `${r.variance} mặt hàng lệch`, completed: r.variance ? `${r.variance} mặt hàng lệch` : 'Khớp sổ', cancelled: 'Đã hủy' }[r.status]}`;

/** Dòng đếm của phiên toàn kho (10 dòng: sản phẩm × lô). book: số sổ (chỉ hiện sau lần đếm đầu). */
export const LINES = [
  { id: 'a', name: 'Enrofloxacin 10%', code: 'SP-000091', lot: null, uom: 'chai', book: 0 },
  { id: 'b', name: 'Tylosin 20%', code: 'SP-000122', lot: 'TY2408', uom: 'lọ', book: 11, expired: true },
  { id: 'c', name: 'Tylosin 20%', code: 'SP-000122', lot: 'TY2511', uom: 'lọ', book: 3 },
  { id: 'd', name: 'Amox 500', code: 'SP-000066', lot: null, uom: 'hộp', book: 41 },
  { id: 'e', name: 'Nobivac DHPPi', code: 'SP-000184', lot: 'DH2509', uom: 'hộp', book: 50 },
  { id: 'f', name: 'Nobivac DHPPi', code: 'SP-000184', lot: 'DH2507', uom: 'hộp', book: 70 },
  { id: 'g', name: 'Frontline Plus chó 10–20kg', code: 'SP-000203', lot: 'FP2606', uom: 'tuýp', book: 36 },
  { id: 'h', name: 'Royal Canin Mini Adult 2kg', code: 'SP-000031', lot: null, uom: 'gói', book: 18 },
  { id: 'i', name: 'Pate Whiskas cá ngừ 85g', code: 'SP-000045', lot: 'WK2603', uom: 'lon', book: 96 },
  { id: 'j', name: 'Oxytetracycline LA', code: 'SP-000147', lot: null, uom: 'chai', book: 11 },
];
/** stocktakeLineSub: "mã · Lô X · Bán được" (khoảng trắng không ngắt). */
const lineSub = (l) => `${l.code} · ${l.lot ? `Lô ${l.lot}` : 'Không theo lô'} · ${l.expired ? 'Hết hạn' : 'Bán được'}`;
/** varianceLabel: "Thiếu 2 hộp" / "Thừa 1 lọ". */
const varianceLabel = (v, uom) => `${v < 0 ? 'Thiếu' : 'Thừa'} ${qty(Math.abs(v), uom)}`;

// ---------------------------------------------------------------- khung
const back = (label = 'Quay lại') => `<button type="button" class="t7-appbar__back" aria-label="${esc(label)}">${icon('arrowLeft')}</button>`;
/** VPageScaffold fullWidth trên web (kín cột 1120), bottomBar = thanh đáy có gạch. */
function page(v, { title, subtitle = '', leading = back(), body, bottom = '' }) {
  const wide = v.width >= 1024;
  const html = scaffold({ appbar: appBar(title, { subtitle, leading }), body, bottomBar: bottom, placeWidth: wide ? 100000 : v.width, windowWidth: v.width });
  return wide ? html.replace(/max-width:[0-9]+px/g, '') : html;
}
const scroll = (inner) => `<div class="t7-scroll t7-pad16">${inner}</div>`;
/** Thanh đáy kiểu kiểm kê: web hàng canh phải [lý do] [nút]; iPhone InventoryReasonFooter. */
function footBar(wide, label, blocker, { tone = '', warn = '' } = {}) {
  const w = warn ? `${banner('warning', warn)}<i class="t7-gap" style="height:12px"></i>` : '';
  if (wide) return `<div class="t7st-foot">${w}<div class="t7st-foot__row">${blocker ? `<span>${esc(blocker)}</span>` : ''}${button(label, { disabled: !!blocker, tone })}</div></div>`;
  return `<div class="t7st-foot">${w}<div class="t7rc-rfoot">${blocker ? `<p>${esc(blocker)}</p>` : ''}${button(label, { full: true, disabled: !!blocker, tone })}</div></div>`;
}

// ---------------------------------------------------------------- SCR-042 danh sách phiên
/** state: loaded | filter-counting | empty | filter-empty | loading | error */
export function stocktakeListPage(state, v) {
  const wide = v.width >= 1024;
  const foot = `<div class="t7st-foot">${wide ? `<div class="t7-foot t7-foot--web">${button('Tạo phiên kiểm kê')}</div>` : button('Tạo phiên kiểm kê', { full: true })}</div>`;
  if (state === 'loading') return page(v, { title: 'Kiểm kê kho', leading: back('Quay về Kho'), body: scroll(invLoading(['search', 'row', 'row', 'row'])) });
  if (state === 'error') return page(v, { title: 'Kiểm kê kho', leading: back('Quay về Kho'), body: `<div class="t7-scroll t7-pad16 t7-vcenter">${invEmpty({ title: 'Không tải được danh sách kiểm kê', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false })}</div>` });
  if (state === 'empty') return page(v, { title: 'Kiểm kê kho', leading: back('Quay về Kho'), body: scroll(invEmpty({ title: 'Chưa có phiên kiểm kê', desc: 'Tạo phiên để đếm toàn kho hoặc một nhóm hàng.', fill: false })), bottom: foot });
  const filter = state === 'filter-counting' ? 'COUNTING' : state === 'filter-empty' ? 'RECOUNT' : 'ALL';
  const counts = { ALL: 5, COUNTING: 1, RECOUNT: 1, DONE: 3 };
  let rows = SESSIONS;
  if (filter === 'COUNTING') rows = rows.filter((r) => r.status === 'counting');
  if (state === 'filter-empty') rows = [];
  const chips = filterChips([['ALL', 'Tất cả', counts.ALL], ['COUNTING', 'Đang đếm', counts.COUNTING], ['RECOUNT', 'Đếm lại', counts.RECOUNT], ['DONE', 'Đã xong', counts.DONE]], filter);
  const search = searchBar({ hint: 'Tìm phiên kiểm kê', value: state === 'filter-empty' ? 'KK-2610' : '' });
  let content;
  if (!rows.length) content = invEmpty({ title: 'Không tìm thấy phiên kiểm kê', desc: 'Thử từ khóa hoặc bộ lọc khác.', action: 'Xem tất cả', fill: false });
  else if (wide) content = table([{ label: 'Phiên' }, { label: 'Phạm vi' }, { label: 'Người đếm' }, { label: 'Đã đếm', numeric: true }, { label: 'Mở lúc' }, { label: 'Tình trạng' }],
    rows.map((r) => [`<span class="t7-mono t7st-c">${esc(r.code)}</span>`, `<span class="t7-cell14">${esc(r.scope)}</span>`, `<span class="t7-cell14">${esc(r.counter)}</span>`,
      `<span class="t7-mono t7st-c">${r.status === 'counting' ? `${r.counted}/${r.lines}` : `${r.variance} lệch`}</span>`, `<span class="t7-mono t7st-c">${esc(r.opened)}</span>`, badge(BADGE[r.status][0], { tone: BADGE[r.status][1] })]), { cls: 't7-table--click' });
  else content = `<div class="t7-stack8">${rows.map((r) => listRow({ title: r.code, subtitle: subtitleOf(r), trailing: badge(BADGE[r.status][0], { tone: BADGE[r.status][1] }) })).join('')}</div>`;
  return page(v, { title: 'Kiểm kê kho', leading: back('Quay về Kho'), body: scroll(`${search}<i class="t7-gap" style="height:12px"></i>${chips}<i class="t7-gap" style="height:12px"></i>${content}`), bottom: foot });
}

// ---------------------------------------------------------------- SCR-043 tạo phiên
const CREATE = {
  all: { kind: 0, target: null, count: 10, items: LINES.map((l) => (l.lot ? `${l.name} · Lô ${l.lot}` : l.name)) },
  product: { kind: 1, target: 'Nobivac DHPPi', count: 2, items: ['Nobivac DHPPi · Lô DH2509', 'Nobivac DHPPi · Lô DH2507'] },
  'lot-unpicked': { kind: 2, target: null, count: 0, items: [] },
  'from-expired': { kind: 2, target: 'Tylosin 20% · Lô TY2408', count: 1, items: ['Tylosin 20% · Lô TY2408'] }, // ?lotId= từ Chi tiết tồn
  'reason-empty': { kind: 0, target: null, count: 10, reason: '', items: [] },
  conflict: { kind: 0, target: null, count: 10, conflict: true, items: [] },
  'submit-error': { kind: 1, target: 'Tylosin 20%', count: 2, submitError: true, items: ['Tylosin 20% · Lô TY2408', 'Tylosin 20% · Lô TY2511'] },
};
/** state: all | product | lot-unpicked | from-expired | reason-empty | conflict | submit-error | loading | error */
export function stocktakeCreatePage(state, v) {
  const wide = v.width >= 1024;
  if (state === 'loading') return page(v, { title: 'Tạo phiên kiểm kê', body: scroll(invLoading(['card', 'row', 'row'])) });
  if (state === 'error') return page(v, { title: 'Tạo phiên kiểm kê', body: `<div class="t7-scroll t7-pad16 t7-vcenter">${invEmpty({ title: 'Không tải được dữ liệu kiểm kê', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })}</div>` });
  const s = { reason: 'Kiểm kê định kỳ', ...CREATE[state] };
  if (state === 'all') s.items = CREATE.all.items;
  const known = s.kind === 0 || !!s.target;
  const scopeName = s.kind === 0 ? 'Toàn kho' : s.target;
  const choices = [['Toàn kho', '10 mặt hàng'], ['Sản phẩm', s.kind === 1 && s.target ? `${s.count} mặt hàng` : ''], ['Lô', s.kind === 2 && s.target ? '1 mặt hàng' : '']];
  const choiceList = `<div class="t7st-choices">${choices.map(([l, h], i) => `<div class="t7st-choice" role="radio" aria-checked="${i === s.kind}">${radio(i === s.kind)}<span><b>${l}</b>${h ? `<small>${esc(h)}</small>` : ''}</span></div>`).join('')}</div>`;
  const pick = s.kind === 0 ? '' : `<i class="t7-gap" style="height:8px"></i><div class="t7st-pick">${s.target ? `<span>${esc(s.target)}</span><b>Đổi</b>` : '<b class="t7st-pick__c">Chọn phạm vi cụ thể</b>'}</div>`;
  const main = `${s.conflict ? `${invStale('Phạm vi đang có phiên khác', 'KK-261201-01 đang kiểm Toàn kho. Mở phiên đó hoặc chọn phạm vi khác.', 'Mở phiên đang kiểm')}<i class="t7-gap" style="height:16px"></i>` : ''}
    <div class="t7-field">${fieldLabel('Phạm vi')}${choiceList}</div>${pick}
    <i class="t7-gap" style="height:16px"></i><div class="t7-field">${fieldLabel('Người đếm')}${select({ value: 'Lê Quốc Bảo' })}</div>
    <i class="t7-gap" style="height:16px"></i><div class="t7-field${s.reason ? '' : ' is-invalid'}">${fieldLabel('Lý do kiểm kê')}${input({ value: s.reason, hint: 'Nhập lý do kiểm kê', invalid: !s.reason })}${s.reason ? '' : '<span class="t7-error">Nhập lý do kiểm kê</span>'}</div>
    ${known ? `<i class="t7-gap" style="height:16px"></i>${banner('info', 'Khi mở phiên', `${s.count} mặt hàng sẽ được đếm.\nHàng vẫn bán, nhận bình thường; chênh lệch tính theo tồn lúc ghi nhận.`)}` : ''}`;
  const shown = s.items.slice(0, 8);
  const aside = `<div class="t7st-aside">${kvGroup([kvRow('Phạm vi', scopeName || '—'), kvRow('Người đếm', 'Lê Quốc Bảo')]).replace('<div class="t7-kvg">', '<div class="t7-kvg"><b class="t7st-kvt">Tóm tắt</b>')}
    ${known && shown.length ? `<i class="t7-gap" style="height:16px"></i><b class="t7-h4">Mặt hàng trong phạm vi</b><i class="t7-gap" style="height:8px"></i>${shown.map((x) => `<p class="t7st-bul"><span>•&nbsp;&nbsp;</span>${esc(x)}</p>`).join('')}${s.items.length > 8 ? `<p class="t7-small">và ${s.items.length - 8} mặt hàng khác</p>` : ''}` : ''}</div>`;
  const body = wide ? `<div class="t7-split75 t7st-split"><div class="t7st-split__a">${main}</div><div class="t7st-split__b">${aside}</div></div>` : main;
  const blocker = !known ? 'Chọn phạm vi cụ thể' : !s.reason ? 'Nhập lý do kiểm kê' : '';
  return page(v, { title: 'Tạo phiên kiểm kê', body: scroll(body), bottom: footBar(wide, 'Mở phiên kiểm kê', blocker, { warn: s.submitError ? 'Không mở được phiên' : '' }).replace('</div></div></div>', s.submitError ? '</div></div></div>' : '</div></div></div>') });
}
/** Sheet chọn phạm vi (showVAdaptiveSheet "Chọn phạm vi"). */
export const scopeSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all">${searchBar({ hint: 'Tìm kiếm' })}<i class="t7-gap" style="height:8px"></i>
  ${[['Nobivac DHPPi', 'SP-000184 · 2 mặt hàng'], ['Tylosin 20%', 'SP-000122 · 2 mặt hàng'], ['Amox 500', 'SP-000066 · 1 mặt hàng'], ['Frontline Plus chó 10–20kg', 'SP-000203 · 1 mặt hàng']].map(([t, s]) => listRow({ title: t, subtitle: s })).join('')}</div>`, { title: 'Chọn phạm vi' });
/** showStocktakeConfirmSheet: câu xám (+ ô lý do) + "Quay lại" | nút xác nhận (đỏ nếu danger). */
export function confirmSheet(w, { title, desc, confirm, danger = false, reason = false, reasonValue = '' }) {
  const body = `<div class="t7-pad16all"><p class="t7-body2">${esc(desc)}</p>
    ${reason ? `<i class="t7-gap" style="height:12px"></i><div class="t7-field">${fieldLabel('Lý do', true)}${input({ value: reasonValue, hint: 'Bắt buộc để lưu lịch sử quyết định.' })}</div>` : ''}
    <i class="t7-gap" style="height:16px"></i><div class="t7-row2 t7-row2--8">${button('Quay lại', { variant: 'secondary', full: true })}${button(confirm, { full: true, tone: danger ? 'danger' : '', disabled: reason && !reasonValue })}</div></div>`;
  return adaptiveSheet(w, body, { title });
}

// ---------------------------------------------------------------- SCR-044 đếm mù
const COUNTS = { a: '0', b: '11', d: '39' };
/** state: partial | all-counted | filter-done | no-result | unexpected | lock-lost | conflict | submit-error | loading | error */
export function stocktakeCountPage(state, v) {
  const wide = v.width >= 1024;
  const subtitle = 'KK-261201-01 · Toàn kho · Lê Quốc Bảo';
  const base = (body, bottom = '', leading = back()) => page(v, { title: 'Đếm mù', subtitle, leading, body, bottom });
  if (state === 'loading') return base(scroll(invLoading(['text', 'search', 'row', 'row'])));
  if (state === 'error') return page(v, { title: 'Đếm mù', body: `<div class="t7-scroll t7-pad16 t7-vcenter">${invEmpty({ title: 'Không tải được phiên kiểm kê', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })}</div>` });
  if (state === 'lock-lost') return base(scroll(invStale('Phiên không còn hiệu lực', 'Phiên đã bị hủy. Số đã đếm vẫn được lưu.', 'Về kiểm kê')), '', '');
  if (state === 'conflict') return base(scroll(invStale('Người khác vừa nộp phiên này', 'Tải lại để xem bước hiện hành của phiên.', 'Tải lại')), '', '');
  const lines = state === 'unexpected' ? [...LINES, { id: 'x', name: 'Bravecto chó 10–20kg', code: 'SP-000210', lot: 'BV2701', uom: 'viên', unexpected: true }] : LINES;
  const inputs = state === 'all-counted' || state === 'submit-error' ? Object.fromEntries(lines.map((l) => [l.id, String(l.book ?? 1)])) : { ...COUNTS, ...(state === 'unexpected' ? { x: '2' } : {}) };
  const counted = lines.filter((l) => inputs[l.id] !== undefined).length;
  const filter = state === 'filter-done' ? 'DONE' : 'TODO';
  let visible = lines.filter((l) => (filter === 'DONE' ? inputs[l.id] !== undefined : inputs[l.id] === undefined));
  if (state === 'no-result') visible = [];
  if (state === 'unexpected') visible = [lines[lines.length - 1], ...visible];
  const chips = filterChips([['TODO', 'Chưa đếm', lines.length - counted], ['DONE', 'Đã đếm', counted], ['ALL', 'Tất cả', lines.length]], filter);
  let list;
  if (!visible.length && filter === 'TODO' && state !== 'no-result') list = '<p class="t7-small t7st-pad12">Đã đếm hết các mặt hàng.</p>';
  else if (!visible.length) list = `<div class="t7st-pad16">${invEmpty({ title: 'Không tìm thấy sản phẩm', desc: 'Thử mã, tên hoặc bộ lọc khác.', fill: false })}</div>`;
  else if (wide) list = `<div class="t7st-maxw820">${table([{ label: 'Sản phẩm' }, { label: 'Lô' }, { label: 'Tình trạng' }, { label: 'Đếm được', numeric: true, w: '172px' }],
    visible.map((l) => [`<div class="t7-cellname"><b>${esc(l.name)}</b><small>${esc(l.code)}</small>${l.unexpected ? `<span class="t7st-b">${badge('Hàng thực tế', { tone: 'info' })}</span>` : ''}</div>`, `<span class="t7-cell14">${l.lot ? `Lô ${esc(l.lot)}` : 'Không theo lô'}</span>`, `<span class="t7-cell14">${l.expired ? 'Hết hạn' : 'Bán được'}</span>`,
      editCell({ value: inputs[l.id] ?? '', unit: l.uom, wide: true, maxW: 140 })]))}</div>`;
  else list = `<div class="t7st-cards">${visible.map((l) => `<div class="t7st-lcard"><span><b>${esc(l.name)}</b><small>${esc(lineSub(l))}</small>${l.unexpected ? `<span class="t7st-b">${badge('Hàng thực tế', { tone: 'info' })}</span>` : ''}</span><span class="t7st-lcard__in">${editCell({ value: inputs[l.id] ?? '', unit: l.uom })}</span></div>`).join('')}</div>`;
  const pct = Math.round(counted / lines.length * 100);
  const body = `<p class="t7-small">Số lượng theo sổ chỉ xuất hiện sau khi nộp lần đếm đầu.</p><i class="t7-gap" style="height:12px"></i>
    <div class="t7st-prog"><i style="width:${pct}%"></i></div><i class="t7-gap" style="height:4px"></i><p class="t7st-cap">Đã đếm ${counted}/${lines.length} mặt hàng</p>
    <i class="t7-gap" style="height:16px"></i>${searchBar({ hint: 'Tìm hoặc quét sản phẩm trong phạm vi', value: state === 'no-result' ? 'xyz' : '', clear: state === 'no-result' })}<i class="t7-gap" style="height:12px"></i>${chips}<i class="t7-gap" style="height:12px"></i>${list}
    <i class="t7-gap" style="height:16px"></i><div class="t7-start">${button('Thêm hàng thực tế', { variant: 'secondary' })}</div><i class="t7-gap" style="height:8px"></i><div class="t7-start">${button('Hủy phiên', { variant: 'tertiary', tone: 'danger' })}</div>`;
  const missing = lines.length - counted;
  return base(scroll(body), footBar(wide, 'Nộp kết quả đếm', missing ? `Còn ${missing} mặt hàng chưa đếm` : '', { warn: state === 'submit-error' ? 'Không nộp được kết quả. Vui lòng thử lại.' : '' }));
}
/** Sheet "Thêm hàng thực tế". */
export const unexpectedSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all">${searchBar({ hint: 'Tìm hoặc quét sản phẩm' })}<i class="t7-gap" style="height:8px"></i>
  ${[['Bravecto chó 10–20kg', 'SP-000210 · viên'], ['NexGard Spectra M', 'SP-000215 · viên'], ['Vitamin B12 thú y', 'SP-000233 · lọ']].map(([t, s]) => listRow({ title: t, subtitle: s })).join('')}</div>`, { title: 'Thêm hàng thực tế' });

// ---------------------------------------------------------------- SCR-045 chênh lệch và đếm lại
const VAR = [{ ...LINES[3], first: 39, v: -2 }, { ...LINES[1], first: 10, v: -1 }];
/** state: default | filled | lock-lost | submit-error */
export function stocktakeRecountPage(state, v) {
  const wide = v.width >= 1024;
  const sub = 'KK-261201-01 · Đếm lại lần 1';
  const reasons = ['Thất thoát', 'Hỏng', 'Hết hạn'];
  if (state === 'lock-lost') return page(v, { title: 'Chênh lệch và đếm lại', subtitle: sub, leading: '', body: scroll(invStale('Phiên không còn hiệu lực', 'Phiên đã bị hủy hoặc đã mở khóa. Số đã đếm vẫn được lưu.', 'Về kiểm kê')) });
  const inputs = state === 'filled' || state === 'submit-error' ? { d: '39', b: '10' } : { d: '' , b: '' };
  const strip = `<div class="t7rc-strip">${[['Mặt hàng lệch', '2'], ['Khớp', '8']].map(([k, val]) => `<div><small>${k}</small><b class="t7-mono">${val}</b></div>`).join('')}</div>`;
  let list;
  if (wide) list = table([{ label: 'Sản phẩm' }, { label: 'Lô' }, { label: 'Theo sổ', numeric: true }, { label: 'Đếm đầu', numeric: true }, { label: 'Chênh lệch' }, { label: 'Lý do' }, { label: 'Đếm lại', w: '300px' }],
    VAR.map((l, i) => [`<div class="t7-cellname"><b>${esc(l.name)}</b><small>${esc(l.code)}</small></div>`, `<span class="t7-cell14">${l.lot ? `Lô ${esc(l.lot)}` : 'Không theo lô'}</span>`, `<span class="t7-mono">${esc(qty(l.book, l.uom))}</span>`, `<span class="t7-mono">${esc(qty(l.first, l.uom))}</span>`,
      badge(varianceLabel(l.v, l.uom), { tone: 'warning' }), `<div class="t7st-seg">${segmented(reasons, i === 1 ? 2 : 0)}</div>`,
      `<div class="t7st-rc">${editCell({ value: inputs[l.id], unit: l.uom, wide: true })}${button(`Vẫn ${qty(l.first, l.uom)}`, { variant: 'secondary' })}</div>`]));
  else list = `<div class="t7st-cards">${VAR.map((l, i) => `<div class="t7st-rcard"><div class="t7st-rcard__h"><span><b>${esc(l.lot ? `${l.name} · Lô ${l.lot}` : l.name)}</b><small>Theo sổ ${esc(qty(l.book, l.uom))} · Đếm đầu ${esc(qty(l.first, l.uom))}</small></span>${badge(varianceLabel(l.v, l.uom), { tone: 'warning' })}</div>
    <i class="t7-gap" style="height:12px"></i><div class="t7st-rc">${editCell({ value: inputs[l.id], unit: l.uom })}${button(`Vẫn ${qty(l.first, l.uom)}`, { variant: 'secondary' })}</div>
    <i class="t7-gap" style="height:8px"></i><small class="t7st-rl">Lý do</small><i class="t7-gap" style="height:4px"></i>${segmented(reasons, i === 1 ? 2 : 0)}</div>`).join('')}</div>`;
  const body = `<p class="t7-small">Kết quả vòng trước được giữ nguyên trong lịch sử.</p><i class="t7-gap" style="height:12px"></i>${strip}<i class="t7-gap" style="height:16px"></i>${list}
    <i class="t7-gap" style="height:12px"></i><div class="t7-start">${button('Xem 8 mặt hàng khớp', { variant: 'tertiary' })}</div><i class="t7-gap" style="height:8px"></i><div class="t7-start">${button('Hủy phiên', { variant: 'tertiary', tone: 'danger' })}</div>`;
  const missing = Object.values(inputs).filter((x) => !x).length;
  return page(v, { title: 'Chênh lệch và đếm lại', subtitle: sub, body: scroll(body), bottom: footBar(wide, 'Ghi nhận điều chỉnh', missing ? `Còn ${missing} mặt hàng chưa đếm lại` : '', { warn: state === 'submit-error' ? 'Không ghi nhận được. Vui lòng thử lại.' : '' }) });
}
/** Sheet "Mặt hàng khớp". */
export const matchedSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all">${LINES.filter((l) => !['b', 'd'].includes(l.id)).slice(0, 6).map((l) => listRow({ title: l.lot ? `${l.name} · Lô ${l.lot}` : l.name, subtitle: `${l.code} · Theo sổ ${qty(l.book, l.uom)} · Đếm được ${qty(l.book, l.uom)}`, trailing: badge('Khớp', { tone: 'success' }), nav: false })).join('')}<i class="t7-gap" style="height:16px"></i>${button('Đóng', { variant: 'secondary', full: true })}</div>`, { title: 'Mặt hàng khớp' });

// ---------------------------------------------------------------- SCR-047 kết quả (K4ResultPage)
/** state: adjusted | matched | cancelled */
export function stocktakeResultPage(state, v) {
  const wide = v.width >= 1024;
  const kind = state === 'cancelled' ? 'warning' : 'success';
  const title = { adjusted: 'Đã hoàn tất kiểm kê', matched: 'Đã hoàn tất kiểm kê', cancelled: 'Đã hủy phiên' }[state];
  const desc = { adjusted: 'Điều chỉnh chênh lệch đã được ghi vào tồn kho.', matched: 'Kết quả thực tế khớp số sổ. Không cần tạo điều chỉnh.', cancelled: 'Không tạo điều chỉnh. Lịch sử đếm được giữ.' }[state];
  const facts = {
    adjusted: [kvRow('Phiên', 'KK-261201-01', { mono: true }), kvRow('Phạm vi', 'Toàn kho'), kvRow('Đã điều chỉnh', '2 dòng'), kvRow('Thiếu / thừa', 'Thiếu 2 · thừa 0 mặt hàng'), kvRow('Giá trị điều chỉnh', '-265.500đ'), kvRow('Người ghi nhận', 'Phạm Thu Hà'), kvRow('Ghi nhận lúc', '01/12/2026 10:15'),
      kvRow('Tồn kho đã đổi', 'Amox 500 41 hộp → 39 hộp', { mono: true }), kvRow('Tồn kho đã đổi', 'Tylosin 20% 11 lọ → 10 lọ', { mono: true })],
    matched: [kvRow('Phiên', 'KK-261110-01', { mono: true }), kvRow('Phạm vi', 'Nobivac DHPPi · Lô DH2507'), kvRow('Hoàn tất lúc', '10/11/2026 09:40')],
    cancelled: [kvRow('Phiên', 'KK-261102-01', { mono: true }), kvRow('Phạm vi', 'Toàn kho'), kvRow('Lý do', 'Mở nhầm phạm vi'), kvRow('Thời điểm', '02/11/2026 14:52')],
  }[state];
  const acts = state === 'cancelled' ? [['Về kiểm kê', true]] : [['Về kiểm kê', false], ['Xem tồn kho', true]];
  const next = wide ? `<div class="t7-foot t7-foot--web">${acts.map(([l, p]) => button(l, { variant: p ? 'primary' : 'secondary' })).join('')}</div>`
    : acts.length === 1 ? button(acts[0][0], { full: true }) : `<div class="t7-row2 t7-row2--8">${acts.map(([l, p]) => button(l, { variant: p ? 'primary' : 'secondary', full: true })).join('')}</div>`;
  const body = `<i class="t7-gap" style="height:16px"></i><div class="t7rc-k4icon${kind === 'warning' ? ' t7st-k4warn' : ''}">${icon(kind === 'warning' ? 'alert' : 'checkCircle')}</div><i class="t7-gap" style="height:12px"></i>
    <h2 class="t7rc-k4t">${title}</h2><i class="t7-gap" style="height:4px"></i><p class="t7-body2 t7-center">${desc}</p><i class="t7-gap" style="height:16px"></i>${kvGroup(facts)}<i class="t7-gap" style="height:16px"></i>${next}`;
  const html = scaffold({ appbar: appBar('Kết quả kiểm kê', { leading: back() }), body: scroll(body), placeWidth: wide ? 1120 : v.width, windowWidth: v.width });
  return html;
}
