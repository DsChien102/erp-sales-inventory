// Đợt 3 · Kiểm kê (G5-5, BJ-08 + điều chỉnh có lý do) — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/stocktake/{stocktake_list_page, stocktake_create_page, stocktake_count_page,
//   stocktake_recount_page, stocktake_result_page}.dart + widgets/{stocktake_line_card, stocktake_recount_card, stocktake_confirm_sheet,
//   stocktake_scope_sheet, stocktake_unexpected_sheet}.dart, logic/stocktake/stocktake_rules.dart
// Route /warehouse/stocktakes/* trong StoreShell (web thanh bên, bó 1120), ngoài nhánh tab (iPhone không thanh dưới).
// VPageScaffold: web contentMaxWidth fullWidth (kín 1120), iPhone mặc định. bottomBar = thanh đáy VPageScaffold (gạch trên, nền surface).
import { closeBtn } from './ds.js';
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

// ---------------------------------------------------------------- SCR-042 iPhone (chốt Impeccable Live 2026-12-05, PA2 "Sổ phiên" — CSS .t7stm)
// App bar + phụ đề "n phiên đang làm · n đã đóng" + nút "+" tròn; dải công cụ chỉ ô tìm (bỏ chip lọc); danh sách một nhóm mới nhất trước:
// khối ngày | phạm vi + badge trạng thái, "mã · người đếm", thanh tiến độ (đang đếm) hoặc kết quả màu (khớp sổ / lệch / đếm lại / đã huỷ).
const resultOf = (r) => ({ counting: `Đã đếm ${r.counted}/${r.lines}`, recount: `${r.variance} mặt hàng lệch · cần đếm lại`, completed: r.variance ? `${r.variance} mặt hàng lệch · đã điều chỉnh` : 'Khớp sổ', cancelled: `Dừng ở ${r.counted}/${r.lines}, không điều chỉnh tồn` }[r.status]);
function mobileStocktakeList(state) {
  const open = SESSIONS.filter((r) => r.status === 'counting' || r.status === 'recount').length;
  const add = '<button type="button" class="t7stm-add" aria-label="Tạo phiên kiểm kê">' + icon('plus') + '</button>';
  const bar = appBar('Kiểm kê kho', { subtitle: ['empty', 'loading', 'error'].includes(state) ? '' : `${open} phiên đang làm · ${SESSIONS.length - open} đã đóng`, leading: back('Quay về Kho'), actions: state === 'loading' || state === 'error' ? '' : add });
  const query = { 'filter-counting': 'Lê Quốc Bảo', 'filter-empty': 'KK-2610' }[state] || '';
  const tools = `<div class="t7stm-tools"><label class="t7stm-search">${icon('search')}<input type="search" value="${esc(query)}" placeholder="Mã phiên, phạm vi, người đếm"></label></div>`;
  const msg = (inner) => `<div class="t7stm-msg">${inner}</div>`;
  let content;
  if (state === 'loading') content = invLoading(['row', 'row', 'row']);
  else if (state === 'error') content = msg(invEmpty({ title: 'Không tải được danh sách kiểm kê', desc: 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', action: 'Thử lại', fill: false }));
  else if (state === 'empty') content = msg(invEmpty({ title: 'Chưa có phiên kiểm kê', desc: 'Bấm + để đếm toàn kho, một sản phẩm hoặc một lô.', action: 'Tạo phiên kiểm kê', fill: false }));
  else {
    let rows = SESSIONS;
    if (state === 'filter-counting') rows = rows.filter((r) => r.counter === 'Lê Quốc Bảo' && r.status !== 'cancelled');
    if (state === 'filter-empty') rows = [];
    content = !rows.length ? msg(invEmpty({ title: 'Không tìm thấy phiên kiểm kê', desc: 'Thử mã phiên, phạm vi hoặc người đếm khác.', action: 'Xoá tìm kiếm', fill: false }))
      : `<p class="t7stm-cap">${rows.length} phiên · mới nhất trước</p><ul class="t7stm-list">${rows.map((r) => {
        const [d, m] = r.opened.split(' ')[0].split('/');
        const pct = Math.round(r.counted / r.lines * 100);
        return `<li role="button"><span class="t7stm-date"><b class="t7-mono">${d}</b><small>Th${+m}</small></span>
          <div class="t7stm-txt"><div class="t7stm-t"><b>${esc(r.scope)}</b>${badge(BADGE[r.status][0], { tone: BADGE[r.status][1] })}</div><span><span class="t7-mono">${esc(r.code)}</span> · ${esc(r.counter)}</span>
          ${r.status === 'counting' ? `<div class="t7stm-prog"><div class="t7stm-meter" role="progressbar" aria-valuenow="${r.counted}" aria-valuemax="${r.lines}"><i style="width:${pct}%"></i></div><span class="t7-mono">${r.counted}/${r.lines}</span></div>`
            : `<em class="t7stm-res t7stm-res--${r.status}${r.variance ? ' is-var' : ''}">${resultOf(r)}</em>`}</div></li>`;
      }).join('')}</ul>`;
  }
  return `<div class="t7-page t7stm">${bar}${state === 'loading' || state === 'error' || state === 'empty' ? '' : tools}<div class="t7-scroll t7stm-scroll">${content}</div></div>`;
}

// ---------------------------------------------------------------- SCR-042 danh sách phiên
/** state: loaded | filter-counting | empty | filter-empty | loading | error */
export function stocktakeListPage(state, v) {
  const wide = v.width >= 1024;
  if (!wide) return mobileStocktakeList(state);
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
// SCR-043 iPhone (chốt Impeccable Live 2026-12-05, PA1 "Phân đoạn + thẻ sẽ đếm" — CSS .t7stc): app bar × ; "Kiểm kê gì" phân đoạn Toàn kho | Sản phẩm | Lô
// (+ dòng chọn SP / lô khi không phải toàn kho); thẻ số lớn "n mặt hàng sẽ được đếm" + 3 dòng xem trước + "Xem cả n mặt hàng"; "Thông tin phiên":
// dòng Người đếm ›, ô Lý do kiểm kê; chú thích "Hàng vẫn bán, nhận bình thường…"; đáy (lý do chặn) + "Mở phiên · n mặt hàng".
function mobileStocktakeCreate(s, state) {
  const known = s.kind === 0 || !!s.target;
  const chev = `<i class="t7stc-chev">${icon('chevronRight')}</i>`;
  const seg = `<div class="t7stc-seg" role="radiogroup" aria-label="Phạm vi">${['Toàn kho', 'Sản phẩm', 'Lô'].map((t, i) => `<button type="button" role="radio" aria-checked="${i === s.kind}"${i === s.kind ? ' class="is-on"' : ''}>${t}</button>`).join('')}</div>`;
  const pick = s.kind === 0 ? '' : s.target
    ? `<button type="button" class="t7stc-pick"><span><small>${s.kind === 1 ? 'Sản phẩm' : 'Lô'}</small><b>${esc(s.target)}</b></span><em>Đổi</em></button>`
    : `<button type="button" class="t7stc-pick is-empty"><span><b>${s.kind === 1 ? 'Chọn sản phẩm' : 'Chọn lô'}</b><small>Bắt buộc với phạm vi này</small></span>${chev}</button>`;
  const items = s.items.length ? s.items : CREATE.all.items;
  const split = (x) => { const i = x.indexOf(' · Lô '); return i < 0 ? [x, 'Không theo lô'] : [x.slice(0, i), x.slice(i + 3)]; };
  const desc = { 0: 'Toàn bộ sản phẩm × lô đang có trong kho', 1: 'Mọi lô của sản phẩm đã chọn', 2: 'Riêng lô đã chọn' }[s.kind];
  const sum = known ? `<div class="t7stc-sum"><div class="t7stc-big"><b class="t7-mono">${s.count}</b><span>mặt hàng sẽ được đếm<small>${desc}</small></span></div>
    <ul class="t7stc-items">${items.slice(0, 3).map((x) => { const [a, b] = split(x); return `<li><span>${esc(a)}</span><small>${esc(b)}</small></li>`; }).join('')}</ul>
    ${s.count > 3 ? `<button type="button" class="t7stc-link">Xem cả ${s.count} mặt hàng ${icon('chevronRight')}</button>` : ''}</div>` : '';
  const conflict = s.conflict ? `<div class="t7stc-block">${invStale('Phạm vi đang có phiên khác', 'KK-261201-01 đang kiểm Toàn kho. Mở phiên đó hoặc chọn phạm vi khác.', 'Mở phiên đang kiểm')}</div>` : '';
  const reason = `<label class="t7stc-field${s.reason ? '' : ' is-invalid'}"><span>Lý do kiểm kê</span><span class="t7stc-input"><input type="text" value="${esc(s.reason)}" placeholder="Nhập lý do kiểm kê"></span>${s.reason ? '' : '<small>Nhập lý do kiểm kê</small>'}</label>`;
  const body = `${conflict}<h3 class="t7stc-sec">Kiểm kê gì</h3>${seg}${pick}${sum}
    <h3 class="t7stc-sec">Thông tin phiên</h3><ul class="t7stc-group"><li role="button"><span>Người đếm</span><b>Lê Quốc Bảo</b>${chev}</li></ul>${reason}
    <p class="t7stc-note">${icon('info')}<span>Hàng vẫn bán, nhận bình thường trong lúc kiểm; chênh lệch tính theo tồn lúc ghi nhận.</span></p>`;
  const blocker = !known ? (s.kind === 1 ? 'Chọn sản phẩm cần kiểm' : 'Chọn lô cần kiểm') : !s.reason ? 'Nhập lý do kiểm kê' : '';
  const bottom = `${s.submitError ? banner('warning', 'Không mở được phiên', 'Kiểm tra kết nối rồi thử lại.') : ''}${blocker ? `<p class="t7stc-why">${esc(blocker)}</p>` : ''}${button(known ? `Mở phiên · ${s.count} mặt hàng` : 'Mở phiên kiểm kê', { full: true, disabled: !!blocker || !!s.conflict })}`;
  return `<div class="t7-page t7stc">${appBar('Tạo phiên kiểm kê', { leading: `<button type="button" class="t7-appbar__back" aria-label="Đóng">${icon('close')}</button>` })}
    <div class="t7-scroll t7stc-scroll">${body}</div><div class="t7stc-bottom">${bottom}</div></div>`;
}
/** state: all | product | lot-unpicked | from-expired | reason-empty | conflict | submit-error | loading | error */
export function stocktakeCreatePage(state, v) {
  const wide = v.width >= 1024;
  if (state === 'loading') return page(v, { title: 'Tạo phiên kiểm kê', leading: wide ? undefined : closeBtn(), body: scroll(invLoading(['card', 'row', 'row'])) });
  if (state === 'error') return page(v, { title: 'Tạo phiên kiểm kê', leading: wide ? undefined : closeBtn(), body: `<div class="t7-scroll t7-pad16 t7-vcenter">${invEmpty({ title: 'Không tải được dữ liệu kiểm kê', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })}</div>` });
  const s = { reason: 'Kiểm kê định kỳ', ...CREATE[state] };
  if (state === 'all') s.items = CREATE.all.items;
  if (!wide) return mobileStocktakeCreate(s, state);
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
// SCR-044 iPhone (chốt Impeccable Live 2026-12-05, PA1 "Danh sách đếm nhanh" — CSS .t7bcm): app bar "Đếm mù" + "mã · phạm vi" + ⋯ (Hủy phiên nằm trong menu);
// dải trắng cố định: thanh tiến độ + n/N, ô tìm, phân đoạn Chưa đếm | Đã đếm | Tất cả; câu ⓘ đếm mù một dòng; nhóm dòng tên + lô (Hết hạn đỏ)
// | ô số 112 kèm đvt; "+ Thêm hàng thực tế" viền đứt cuối danh sách; đáy "Còn n mặt hàng chưa đếm" + "Nộp kết quả đếm".
function mobileStocktakeCount(state, { lines, inputs, counted, filter, visible }) {
  const more = `<button type="button" class="t7bcm-more" aria-label="Thao tác khác: Hủy phiên">${icon('moreVert')}</button>`;
  const bar = appBar('Đếm mù', { subtitle: 'KK-261201-01 · Toàn kho', leading: back(), actions: more });
  const pct = Math.round(counted / lines.length * 100);
  const segs = [['TODO', 'Chưa đếm', lines.length - counted], ['DONE', 'Đã đếm', counted], ['ALL', 'Tất cả', lines.length]];
  const q = state === 'no-result' ? 'xyz' : '';
  const tools = `<div class="t7bcm-tools"><div class="t7bcm-prog"><div class="t7bcm-meter" role="progressbar" aria-valuenow="${counted}" aria-valuemax="${lines.length}" aria-label="Đã đếm"><i style="width:${pct}%"></i></div><b class="t7-mono">${counted}/${lines.length}</b></div>
    <label class="t7bcm-search">${icon('search')}<input type="search" value="${q}" placeholder="Tìm hoặc quét sản phẩm trong phạm vi">${q ? `<button type="button" class="t7bcm-clear" aria-label="Xoá">${icon('close')}</button>` : ''}</label>
    <div class="t7bcm-seg" role="tablist">${segs.map(([k, t, n]) => `<button type="button" role="tab" aria-selected="${k === filter}"${k === filter ? ' class="is-on"' : ''}>${t} <b>${n}</b></button>`).join('')}</div></div>`;
  const meta = (l) => `${l.lot ? `Lô ${esc(l.lot)}` : 'Không theo lô'}${l.expired ? ' · <em class="t7bcm-exp">Hết hạn</em>' : ''}`;
  let list;
  if (!visible.length && filter === 'TODO' && state !== 'no-result') list = `<div class="t7bcm-done">${icon('checkCircle')}<b>Đã đếm hết ${lines.length} mặt hàng</b><span>Kiểm lại ở "Đã đếm" rồi nộp kết quả.</span></div>`;
  else if (!visible.length) list = `<div class="t7bcm-msg">${invEmpty({ title: 'Không tìm thấy sản phẩm', desc: 'Thử mã, tên hoặc bộ lọc khác.', fill: false })}</div>`;
  else list = `<ul class="t7bcm-group">${visible.map((l) => `<li><div class="t7bcm-gl"><b>${esc(l.name)}</b><span>${meta(l)}</span>${l.unexpected ? badge('Hàng thực tế', { tone: 'info', small: true }) : ''}</div>
    <span class="t7bcm-qty"><input type="text" inputmode="numeric" value="${esc(inputs[l.id] ?? '')}" placeholder="—" aria-label="Số đếm ${esc(l.name)}"><em>${esc(l.uom)}</em></span></li>`).join('')}</ul>`;
  const body = `<p class="t7bcm-blind">${icon('eye')}<span>Đếm mù: số theo sổ chỉ hiện sau khi nộp lần đếm đầu.</span></p>${list}
    <button type="button" class="t7bcm-add">${icon('plus')} Thêm hàng thực tế <small>có trong kho nhưng ngoài danh sách</small></button>`;
  const missing = lines.length - counted;
  const bottom = `${state === 'submit-error' ? banner('warning', 'Không nộp được kết quả. Vui lòng thử lại.') : ''}${missing ? `<p class="t7bcm-why">Còn ${missing} mặt hàng chưa đếm</p>` : ''}${button('Nộp kết quả đếm', { full: true, disabled: !!missing })}`;
  return `<div class="t7-page t7bcm">${bar}${tools}<div class="t7-scroll t7bcm-scroll">${body}</div><div class="t7bcm-bottom">${bottom}</div></div>`;
}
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
  if (!wide) return mobileStocktakeCount(state, { lines, inputs, counted, filter, visible });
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
// SCR-045 iPhone (chốt Impeccable Live 2026-12-05, PA3 "Bảng đối chiếu" — CSS .t7rcv): app bar + ⋯ (Hủy phiên trong menu);
// dải 3 ô Mặt hàng lệch (vàng) | Khớp + "Xem ›" (mở sheet Mặt hàng khớp) | Đã đếm lại n/N; câu lịch sử; đầu cột Theo sổ · Đếm đầu · Đếm lại;
// mỗi mặt hàng một thẻ: tên + lô (Hết hạn đỏ) + badge thiếu | hàng 3 cột số thẳng hàng (Đếm đầu vàng, ô đếm lại 128) | "Vẫn n" viên phải | Lý do phân đoạn.
function mobileStocktakeRecount(state, inputs, reasons) {
  const more = `<button type="button" class="t7rcv-more" aria-label="Thao tác khác: Hủy phiên">${icon('moreVert')}</button>`;
  const bar = appBar('Chênh lệch và đếm lại', { subtitle: 'KK-261201-01 · Đếm lại lần 1', leading: back(), actions: more });
  const done = VAR.filter((l) => inputs[l.id]).length;
  const sum = `<div class="t7rcv-sum"><div><small>Mặt hàng lệch</small><b class="t7-mono">${VAR.length}</b></div><button type="button" aria-label="Xem 8 mặt hàng khớp"><small>Khớp</small><b class="t7-mono">8</b><span>Xem ${icon('chevronRight')}</span></button><div><small>Đã đếm lại</small><b class="t7-mono">${done}/${VAR.length}</b></div></div>`;
  const lot = (l) => `${l.lot ? `Lô ${esc(l.lot)}` : 'Không theo lô'}${l.expired ? ' · <em class="t7rcv-exp">Hết hạn</em>' : ''}`;
  const seg = (sel) => `<div class="t7rcv-rs" role="radiogroup" aria-label="Lý do">${reasons.map((r, i) => `<button type="button" role="radio" aria-checked="${i === sel}"${i === sel ? ' class="is-on"' : ''}>${r}</button>`).join('')}</div>`;
  const cards = VAR.map((l, i) => `<section class="t7rcv-card"><div class="t7rcv-head"><div><b>${esc(l.name)}</b><span>${lot(l)}</span></div>${badge(varianceLabel(l.v, l.uom), { tone: 'warning', small: true })}</div>
    <div class="t7rcv-row"><span class="t7-mono">${l.book}<em>${esc(l.uom)}</em></span><span class="t7-mono is-first">${l.first}<em>${esc(l.uom)}</em></span><span class="t7rcv-qty"><input type="text" inputmode="numeric" value="${esc(inputs[l.id])}" placeholder="—" aria-label="Đếm lại ${esc(l.name)}"><em>${esc(l.uom)}</em></span></div>
    <div class="t7rcv-foot"><button type="button" class="t7rcv-keep">Vẫn ${esc(qty(l.first, l.uom))}</button></div>
    <div class="t7rcv-reason"><small>Lý do</small>${seg(i === 1 ? 2 : 0)}</div></section>`).join('');
  const body = `${sum}<p class="t7rcv-note">Kết quả vòng trước được giữ nguyên trong lịch sử.</p><div class="t7rcv-colh" aria-hidden="true"><span>Theo sổ</span><span>Đếm đầu</span><span>Đếm lại</span></div>${cards}`;
  const missing = VAR.length - done;
  const bottom = `${state === 'submit-error' ? banner('warning', 'Không ghi nhận được. Vui lòng thử lại.') : ''}${missing ? `<p class="t7rcv-why">Còn ${missing} mặt hàng chưa đếm lại</p>` : ''}${button('Ghi nhận điều chỉnh', { full: true, disabled: !!missing })}`;
  return `<div class="t7-page t7rcv">${bar}<div class="t7-scroll t7rcv-scroll">${body}</div><div class="t7rcv-bottom">${bottom}</div></div>`;
}
/** state: default | filled | lock-lost | submit-error */
export function stocktakeRecountPage(state, v) {
  const wide = v.width >= 1024;
  const sub = 'KK-261201-01 · Đếm lại lần 1';
  const reasons = ['Thất thoát', 'Hỏng', 'Hết hạn'];
  if (state === 'lock-lost') return page(v, { title: 'Chênh lệch và đếm lại', subtitle: sub, leading: '', body: scroll(invStale('Phiên không còn hiệu lực', 'Phiên đã bị hủy hoặc đã mở khóa. Số đã đếm vẫn được lưu.', 'Về kiểm kê')) });
  const inputs = state === 'filled' || state === 'submit-error' ? { d: '39', b: '10' } : { d: '' , b: '' };
  if (!wide) return mobileStocktakeRecount(state, inputs, reasons);
  const strip = `<div class="t7rc-strip">${[['Mặt hàng lệch', '2'], ['Khớp', '8']].map(([k, val]) => `<div><small>${k}</small><b class="t7-mono">${val}</b></div>`).join('')}</div>`;
  const list = table([{ label: 'Sản phẩm' }, { label: 'Lô' }, { label: 'Theo sổ', numeric: true }, { label: 'Đếm đầu', numeric: true }, { label: 'Chênh lệch' }, { label: 'Lý do' }, { label: 'Đếm lại', w: '300px' }],
    VAR.map((l, i) => [`<div class="t7-cellname"><b>${esc(l.name)}</b><small>${esc(l.code)}</small></div>`, `<span class="t7-cell14">${l.lot ? `Lô ${esc(l.lot)}` : 'Không theo lô'}</span>`, `<span class="t7-mono">${esc(qty(l.book, l.uom))}</span>`, `<span class="t7-mono">${esc(qty(l.first, l.uom))}</span>`,
      badge(varianceLabel(l.v, l.uom), { tone: 'warning' }), `<div class="t7st-seg">${segmented(reasons, i === 1 ? 2 : 0)}</div>`,
      `<div class="t7st-rc">${editCell({ value: inputs[l.id], unit: l.uom, wide: true })}${button(`Vẫn ${qty(l.first, l.uom)}`, { variant: 'secondary' })}</div>`]));
  const body = `<p class="t7-small">Kết quả vòng trước được giữ nguyên trong lịch sử.</p><i class="t7-gap" style="height:12px"></i>${strip}<i class="t7-gap" style="height:16px"></i>${list}
    <i class="t7-gap" style="height:12px"></i><div class="t7-start">${button('Xem 8 mặt hàng khớp', { variant: 'tertiary' })}</div><i class="t7-gap" style="height:8px"></i><div class="t7-start">${button('Hủy phiên', { variant: 'tertiary', tone: 'danger' })}</div>`;
  const missing = Object.values(inputs).filter((x) => !x).length;
  return page(v, { title: 'Chênh lệch và đếm lại', subtitle: sub, body: scroll(body), bottom: footBar(wide, 'Ghi nhận điều chỉnh', missing ? `Còn ${missing} mặt hàng chưa đếm lại` : '', { warn: state === 'submit-error' ? 'Không ghi nhận được. Vui lòng thử lại.' : '' }) });
}
/** Sheet "Mặt hàng khớp". iPhone (chốt Impeccable Live 2026-12-05, PA1 "Danh sách nhóm iOS" — CSS .t7mm, cùng khung sheet Lịch sử giá vốn):
 * nền canvas, tiêu đề + "n mặt hàng · Đếm được bằng số theo sổ" + nút × tròn; nhóm dòng tên | lô · mã, phải số mono + ✓ Khớp; bỏ nút "Đóng". */
function mobileMatchedSheet() {
  const items = LINES.filter((l) => !['b', 'd'].includes(l.id));
  const rows = items.map((l) => `<li><div class="t7mm-t"><b>${esc(l.name)}</b><span>${l.lot ? `Lô ${esc(l.lot)}` : 'Không theo lô'} · ${esc(l.code)}</span></div><div class="t7mm-n"><b class="t7-mono">${esc(qty(l.book, l.uom))}</b><small>${icon('check')}Khớp</small></div></li>`).join('');
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7mm" role="dialog" aria-modal="true" aria-label="Mặt hàng khớp"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7mm-head"><div><h2>Mặt hàng khớp</h2><p>${items.length} mặt hàng · Đếm được bằng số theo sổ</p></div><button type="button" class="t7mm-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7mm-body"><ul class="t7mm-group">${rows}</ul></div></section></div>`;
}
export const matchedSheet = (w) => w < 1024 ? mobileMatchedSheet() : adaptiveSheet(w, `<div class="t7-pad16all">${LINES.filter((l) => !['b', 'd'].includes(l.id)).slice(0, 6).map((l) => listRow({ title: l.lot ? `${l.name} · Lô ${l.lot}` : l.name, subtitle: `${l.code} · Theo sổ ${qty(l.book, l.uom)} · Đếm được ${qty(l.book, l.uom)}`, trailing: badge('Khớp', { tone: 'success' }), nav: false })).join('')}<i class="t7-gap" style="height:16px"></i>${button('Đóng', { variant: 'secondary', full: true })}</div>`, { title: 'Mặt hàng khớp' });

// ---------------------------------------------------------------- SCR-047 kết quả (K4ResultPage)
// SCR-047 iPhone (chốt Impeccable Live 2026-12-05, PA3 "Biên lai" — CSS .t7kq): một tờ biên lai trên nền canvas: dấu ✓ tròn (vàng ! khi hủy),
// tiêu đề + mô tả, giá trị điều chỉnh chữ lớn + "n dòng · Thiếu · thừa"; đường cắt nét đứt; "Tồn kho đã đổi" từng dòng 41 → 39 hộp + badge Thiếu;
// chân tờ thông tin phiên; hai nút cố định đáy (Đã hủy: chỉ "Về kiểm kê"). Khớp sổ / Đã hủy không có khối giá trị và thay đổi tồn.
function mobileStocktakeResult(state) {
  const back = `<button type="button" class="t7-appbar__back" aria-label="Đóng">${icon('close')}</button>`;
  const warn = state === 'cancelled';
  const head = {
    adjusted: ['Đã hoàn tất kiểm kê', 'Điều chỉnh chênh lệch đã được ghi vào tồn kho.'],
    matched: ['Đã hoàn tất kiểm kê', 'Kết quả thực tế khớp số sổ. Không cần tạo điều chỉnh.'],
    cancelled: ['Đã hủy phiên', 'Không tạo điều chỉnh. Lịch sử đếm được giữ.'],
  }[state];
  const meta = {
    adjusted: [['Phiên', 'KK-261201-01', true], ['Phạm vi', 'Toàn kho'], ['Người ghi nhận', 'Phạm Thu Hà'], ['Ghi nhận lúc', '01/12/2026 10:15']],
    matched: [['Phiên', 'KK-261110-01', true], ['Phạm vi', 'Nobivac DHPPi · Lô DH2507'], ['Hoàn tất lúc', '10/11/2026 09:40']],
    cancelled: [['Phiên', 'KK-261102-01', true], ['Phạm vi', 'Toàn kho'], ['Lý do', 'Mở nhầm phạm vi'], ['Thời điểm', '02/11/2026 14:52']],
  }[state];
  const changes = [[LINES[3], 41, 39], [{ ...LINES[1] }, 11, 10]];
  const amt = state === 'adjusted' ? `<div class="t7kq-amt"><small>Giá trị điều chỉnh</small><b class="t7-mono">-265.500đ</b><span>2 dòng · Thiếu 2 · thừa 0 mặt hàng</span></div>` : '';
  const mid = state === 'adjusted' ? `<div class="t7kq-cut" aria-hidden="true"></div><div class="t7kq-mid"><h3>Tồn kho đã đổi</h3><ul>${changes.map(([l, a, b]) => `<li><div class="t7kq-ct"><b>${esc(l.name)}</b><span>${l.lot ? `Lô ${esc(l.lot)}` : 'Không theo lô'}</span></div>
    <div class="t7kq-cn"><span class="t7-mono" aria-label="${a} thành ${b} ${esc(l.uom)}"><s>${a}</s>${icon('arrowRight')}<b>${b}</b> ${esc(l.uom)}</span>${badge(varianceLabel(b - a, l.uom), { tone: 'warning', small: true })}</div></li>`).join('')}</ul></div>` : '';
  const slip = `<article class="t7kq-slip"><div class="t7kq-top"><span class="t7kq-ic${warn ? ' is-warn' : ''}">${icon(warn ? 'alert' : 'check')}</span><h2>${head[0]}</h2><p>${head[1]}</p>${amt}</div>${mid}
    <dl class="t7kq-meta">${meta.map(([k, val, m]) => `<div><dt>${k}</dt><dd${m ? ' class="t7-mono"' : ''}>${esc(val)}</dd></div>`).join('')}</dl></article>`;
  const acts = warn ? button('Về kiểm kê', { full: true }) : `<div class="t7kq-acts">${button('Về kiểm kê', { variant: 'secondary', full: true })}${button('Xem tồn kho', { full: true })}</div>`;
  return `<div class="t7-page t7kq">${appBar('Kết quả kiểm kê', { leading: back })}<div class="t7-scroll t7kq-scroll">${slip}</div><div class="t7kq-bottom">${acts}</div></div>`;
}
/** state: adjusted | matched | cancelled */
export function stocktakeResultPage(state, v) {
  const wide = v.width >= 1024;
  if (!wide) return mobileStocktakeResult(state);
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
