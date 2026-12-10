// SP-14 Cài đặt sản phẩm trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01.
// Trong khung (thanh bên, "Quản lý" sáng): cột trái 300 = tiêu đề "Sản phẩm" + 2 mục (mục đang chọn nền xanh nhạt);
// cột phải mở luôn nội dung mục: SP-18 "Giá sàn & Giá niêm yết" (mặc định) hoặc SP-15 "Nhóm & trường thông tin" (không nút ‹).
// Màn sâu hơn (sửa quy tắc, lịch sử, chi tiết / tạo nhóm, trường) giữ trang riêng như cũ. iPhone giữ settingsPage.
import { icon } from '../shared/icons.js';
import { esc } from './ds.js';

export const SETTINGS_ITEMS = [
  ['tag', 'Giá sàn & Giá niêm yết', 'Cấu hình khung giá cửa hàng dùng làm mặc định khi định giá sản phẩm'],
  ['list', 'Nhóm & trường thông tin', 'Cấu hình các nhóm và trường thông tin bổ sung cho sản phẩm'],
];

/** active: 0 = khung giá cửa hàng, 1 = nhóm & trường; right: HTML trang của mục (storeRulePage / groupsPage).
 *  back (T2-F6, 2026-12-08): cửa sổ 840–1023 không có thanh bên, route ngoài nhánh tab nên không có thanh dưới → nút ← trước "Sản phẩm" về Thiết lập (/more/settings). */
export function settingsWebPage(active, right, back = false) {
  const nav = SETTINGS_ITEMS.map(([ic, t, d], i) => `<button type="button" class="t2st-nav__i${i === active ? ' is-on' : ''}"${i === active ? ' aria-current="page"' : ''}><span class="t2st-nav__ic">${icon(ic)}</span><span><b>${esc(t)}</b><small>${esc(d)}</small></span></button>`).join('');
  const h1 = back ? `<div class="t2st-navhead"><button type="button" class="t2st-back" aria-label="Quay lại">${icon('arrowLeft')}</button><h1>Sản phẩm</h1></div>` : '<h1>Sản phẩm</h1>';
  return `<div class="t2-page t2st2"><nav class="t2st-nav" aria-label="Cài đặt sản phẩm">${h1}${nav}</nav><section class="t2st2-main">${right}</section></div>`;
}

// SP-15 nhóm & trường thông tin trên web (chốt Impeccable Live 2026-12-01): cột phải của trang thiết lập.
// Tiêu đề + nút viền "+ Thêm nhóm"; câu hướng dẫn kéo thả thành dòng chữ xám (không banner vàng);
// bảng: tay kéo · Nhóm (emoji + tên) · Trường ("n trường • m bắt buộc") · Trạng thái (badge) · ›.
import { GROUPS } from './settings.js';
import { badge } from './ds.js';

export function groupsWebBody(kind) {
  const head = `<header class="t2gr-head"><h2>Nhóm &amp; trường thông tin</h2>${kind === 'loaded' ? `<button type="button" class="t2-btn t2-btn--secondary t2gr-add">${icon('plus')}<span>Thêm nhóm</span></button>` : ''}</header>`;
  if (kind === 'loading') return `<div class="t2gr">${head}<div class="t2gr-state"><span class="t2-spin t2-spin--material"></span></div></div>`;
  if (kind === 'empty') return `<div class="t2gr">${head}<div class="t2gr-state t2gr-state--empty">${icon('inbox')}<p>Chưa có nhóm thông tin nào</p><button type="button" class="t2-btn t2-btn--primary"><span>Tạo mẫu mặc định</span></button></div></div>`;
  const grip = `<span class="t2gr-grip" aria-hidden="true">${icon('grip')}</span>`;
  const rows = GROUPS.map((g) => `<div class="t2gr-tr${g.active ? '' : ' is-off'}" role="row">${grip}<span class="t2gr-name"><i>${g.emoji}</i><b>${esc(g.name)}</b></span><span class="t2gr-meta">${g.fields} trường • ${g.required} bắt buộc</span><span>${badge(g.active ? 'Đang dùng' : 'Tạm tắt', { tone: g.active ? 'success' : 'neutral', small: true })}</span><span class="t2gr-chev">${icon('chevronRight')}</span></div>`).join('');
  return `<div class="t2gr">${head}<p class="t2gr-hint">${icon('info')}<span>Thứ tự nhóm và trường sẽ hiển thị tương ứng trong màn hình sản phẩm. Kéo <i class="t2gr-gripi">${icon('grip')}</i> để sắp xếp.</span></p><div class="t2gr-table" role="table"><div class="t2gr-tr t2gr-tr--head" role="row"><span></span><span>Nhóm</span><span>Trường</span><span>Trạng thái</span><span></span></div>${rows}</div></div>`;
}

// SP-16 chi tiết nhóm trên web (chốt Impeccable Live 2026-12-01): cột phải của trang thiết lập (mục 2 sáng).
// Đường dẫn "‹ Nhóm & trường thông tin"; đầu: emoji 48 + tên + pill trạng thái + "n trường • m bắt buộc" + nút viền "Sửa nhóm" | "+ Thêm trường";
// "TRƯỜNG THÔNG TIN" + bảng: tay kéo · Tên trường (*) · Kiểu · Thuộc tính (chip) · [Tạm tắt] · ›. Rỗng: khung như iPhone.
// T2-F6 (2026-12-08): cột Kiểu dùng tên tiếng Việt như iPhone (FIELD_TYPE_VI), bỏ "Text" / "Single select".
import { FIELDS, FIELD_TYPE_VI } from './settings.js';

export function groupDetailWebBody(kind) {
  const active = kind !== 'inactive';
  const empty = kind === 'empty';
  const btn = (ic, l) => `<button type="button" class="t2-btn t2-btn--secondary t2gd-btn">${icon(ic)}<span>${l}</span></button>`;
  const head = `<nav class="t2gd-crumb"><button type="button" class="t2gd-back">${icon('chevronLeft')}<span>Nhóm &amp; trường thông tin</span></button></nav>
    <header class="t2gd-head"><span class="t2gd-emo">💊</span><div><h2>Thông tin dược</h2><p><span class="t2-pill${active ? ' is-on' : ''}">${active ? 'Đang dùng' : 'Tạm tắt'}</span><span>${empty ? 0 : 4} trường • ${empty ? 0 : 1} bắt buộc</span></p></div><span class="t2gd-acts">${btn('edit', 'Sửa nhóm')}${btn('plus', 'Thêm trường')}</span></header>`;
  if (empty) return `<div class="t2gr">${head}<div class="t2gd-empty"><span class="t2gd-empty__ic">${icon('listCheck')}</span><b>Chưa có trường nào</b><p>Thêm trường đầu tiên cho nhóm này.</p></div></div>`;
  const grip = `<span class="t2gr-grip" aria-hidden="true">${icon('grip')}</span>`;
  const flags = (f) => [f.required && 'Bắt buộc', f.search && 'Tìm kiếm', f.filter && 'Lọc', f.list && 'Hiển thị'].filter(Boolean);
  const rows = FIELDS.map((f) => `<div class="t2gr-tr t2gd-tr${f.active ? '' : ' is-off'}" role="row">${grip}<span class="t2gr-name"><b>${esc(f.name)}</b>${f.required ? '<i class="t2-req">*</i>' : ''}</span><span class="t2gr-meta">${FIELD_TYPE_VI[f.type]}</span><span class="t2gd-flags">${flags(f).map((x) => `<em>${x}</em>`).join('') || '<i class="t2gd-none">—</i>'}</span><span>${f.active ? '' : badge('Tạm tắt', { tone: 'neutral', small: true })}</span><span class="t2gr-chev">${icon('chevronRight')}</span></div>`).join('');
  return `<div class="t2gr">${head}<p class="t2-caps t2gd-caps">TRƯỜNG THÔNG TIN</p><div class="t2gr-table" role="table"><div class="t2gr-tr t2gd-tr t2gr-tr--head" role="row"><span></span><span>Tên trường</span><span>Kiểu</span><span>Thuộc tính</span><span></span><span></span></div>${rows}</div></div>`;
}

// SP-16 tạo / sửa nhóm trên web (chốt Impeccable Live 2026-12-01): thân của formDialog 600 (pcc-web.js) mở trên trang thiết lập.
// Ô icon 56×44 đứng cạnh ô "Tên nhóm *" trên một hàng; câu gợi ý icon; lưới emoji 10 cột thu trong khung cao 2 hàng có cuộn;
// sửa → (T2-F6 2026-12-08: bỏ "Mô tả (tuỳ chọn)", RPC không lưu)  thêm "Trạng thái hoạt động". Chữ và ô như upsertGroupParts (settings.js).
export function upsertGroupWebBody(P) {
  return `<div class="t2ug-row"><div class="t2ug-ic"><span class="t2-label">Icon</span><button type="button" class="t2ug-big" aria-label="Chọn icon">${P.sel}</button></div><div class="t2ug-name">${P.name}</div></div><p class="t2-small t2ug-hint">Icon sẽ hiển thị trên card nhóm ở màn hình chi tiết sản phẩm và tạo sản phẩm.</p><div class="t2ug-grid">${P.grid}</div>${P.status ? `<div class="t2ug-status">${P.status}</div>` : ''}`;
}

// SP-17 "THUỘC TÍNH" trên web (chốt Impeccable Live 2026-12-01): nhóm chip bật / tắt thay các hàng công tắc.
// Chip tắt: viền xám + dấu +; bật: nền xanh nhạt + dấu ✓. Câu phụ của thuộc tính đang bật hiện dưới nhóm chip.
export function propChips(items) {
  const chips = items.map(([l, on]) => `<button type="button" class="t2pp-chip${on ? ' is-on' : ''}" aria-pressed="${on}">${icon(on ? 'check' : 'plus')}<span>${esc(l)}</span></button>`).join('');
  const notes = items.filter(([, on, sub]) => on && sub).map(([, , sub]) => `<li>${esc(sub)}</li>`).join('');
  return `<p class="t2-caps">THUỘC TÍNH</p><div class="t2pp" role="group" aria-label="Thuộc tính">${chips}</div>${notes ? `<ul class="t2pp-notes">${notes}</ul>` : ''}`;
}

// SP-18 khung giá cửa hàng trên web (chốt Impeccable Live 2026-12-01): cột phải của trang thiết lập (mục 1 sáng).
// Tiêu đề + câu giới thiệu + nút viền "✎ Sửa"; "CẤU HÌNH HIỆN TẠI" = 2 ô số lớn cạnh nhau (không tô đỏ giá sàn);
// dải ví dụ Giá cơ sở 80.000 đ → Giá niêm yết · Giá sàn (tính từ tỷ lệ); "Lưu ý" thành danh sách chữ xám; "Lịch sử thay đổi ›".
import { RULE, ruleValues } from './settings.js';
import { money } from './data.js';

export function storeRuleWebBody(kind) {
  const head = `<header class="t2sr-head"><div><h2>Giá sàn &amp; Giá niêm yết</h2><p>Các đơn vị chọn <strong>"Theo khung giá cửa hàng"</strong> sẽ tự động áp dụng tỷ lệ dưới đây để tính Giá niêm yết và Giá sàn từ Giá cơ sở.</p></div>${kind === 'loading' ? '' : `<button type="button" class="t2-btn t2-btn--secondary t2sr-edit">${icon('edit')}<span>Sửa</span></button>`}</header>`;
  if (kind === 'loading') return `<div class="t2sr">${head}<div class="t2gr-state"><span class="t2-spin t2-spin--material"></span></div></div>`;
  const rule = kind === 'empty' ? null : RULE;
  const [lv, fv] = ruleValues(rule);
  const err = kind === 'error' ? `<div class="t2-errbanner t2sr-err">${icon('error')}<span>Đã xảy ra lỗi. Vui lòng thử lại.</span><button type="button" class="t2-ctabtn t2-ctabtn--plain">Thử lại</button></div>` : '';
  const tile = (ic, l, sub, val) => `<div class="t2sr-tile"><span class="t2sr-ic">${icon(ic)}</span><span class="t2sr-tile__l"><b>${l}</b><small>${sub}</small></span><strong>${val}</strong></div>`;
  const base = 80000;
  const ex = rule ? `<div class="t2sr-ex"><span><small>Giá cơ sở</small><b>${money(base)}</b></span>${icon('arrowRight')}<span><small>Giá niêm yết</small><b>${money(base * (1 + rule.list))}</b></span><span><small>Giá sàn</small><b>${money(base * (1 + rule.floor))}</b></span></div>` : '';
  const empty = rule ? '' : '<p class="t2-small t2sr-emptynote">Chưa cấu hình khung giá cửa hàng. Nhấn Sửa để thiết lập tỷ lệ lãi và giá sàn.</p>';
  return `<div class="t2sr">${err}${head}<p class="t2-caps t2sr-caps">CẤU HÌNH HIỆN TẠI</p>${empty}<div class="t2sr-tiles">${tile('trendingUp', 'Giá niêm yết', 'Tỷ lệ lãi so với Giá cơ sở', lv)}${tile('trendingDown', 'Giá sàn', 'Tỷ lệ sàn so với Giá cơ sở', fv)}</div>${ex}
    <div class="t2sr-notes"><b>${icon('info')}Lưu ý</b><ul><li>Giá sẽ tự cập nhật cho các đơn vị chọn <strong>"Theo khung giá cửa hàng"</strong>.</li><li>Không áp dụng cho đơn vị chọn <strong>"Tự động riêng theo cấu hình"</strong> hoặc <strong>"Nhập thủ công"</strong>.</li></ul></div>
    <button type="button" class="t2sr-hist">${icon('history')}<span><b>Lịch sử thay đổi</b><small>Xem các thay đổi khung giá cửa hàng</small></span>${icon('chevronRight')}</button></div>`;
}

// SP-19 chỉnh sửa khung giá cửa hàng trên web (chốt Impeccable Live 2026-12-01): thân của formDialog 600 mở trên SP-18.
// Câu thông tin chữ xám; 2 ô % một dòng cạnh nhau (▲ ▼ trong ô, câu "Tính theo % trên Giá cơ sở" một lần);
// "XEM TRƯỚC VỚI VÍ DỤ": ô giá cơ sở ví dụ + giá dự kiến (chữ đen). Lỗi "Giá sàn không được lớn hơn giá niêm yết." dưới ô sàn.
export function storeRuleEditWebBody(kind) {
  const err = kind === 'error';
  const list = 28;
  const floor = err ? 35 : 14;
  const pct = (label, val, e) => `<div class="t2re-f"><span class="t2-label">${label}</span><div class="t2re-in${e ? ' is-invalid' : ''}"><input value="${val.toFixed(1)}" inputmode="decimal" aria-invalid="${!!e}"><span class="t2re-suf">%</span><span class="t2re-step"><button type="button" aria-label="Tăng 0,1">${icon('chevronUp')}</button><button type="button" aria-label="Giảm 0,1">${icon('chevronDown')}</button></span></div>${e ? `<small class="is-err">${e}</small>` : '<small>Tính theo % trên Giá cơ sở</small>'}</div>`;
  const base = 100000;
  return `<p class="t2re-info">${icon('info')}<span>Tỷ lệ dưới đây sẽ được áp dụng cho mọi đơn vị chọn <strong>"Theo khung giá cửa hàng"</strong>.</span></p>
    <div class="t2re-pair">${pct('Giá niêm yết (tỷ lệ lãi)', list)}${pct('Giá sàn (tỷ lệ sàn)', floor, err ? 'Giá sàn không được lớn hơn giá niêm yết.' : '')}</div>
    <div class="t2re-prev"><span class="t2-caps">XEM TRƯỚC VỚI VÍ DỤ</span><div class="t2re-base"><span class="t2-label">Giá cơ sở (ví dụ)</span><div class="t2re-in t2re-in--money"><input value="100.000"><span class="t2re-suf">đ</span></div></div>
    <dl><dt>Giá niêm yết (dự kiến)</dt><dd>${money(base * (1 + list / 100))}</dd><dt>Giá sàn (dự kiến)</dt><dd>${money(base * (1 + floor / 100))}</dd></dl></div>`;
}

// SP-20 lịch sử khung giá cửa hàng trên web (chốt Impeccable Live 2026-12-01): hộp thoại bảng 760 trên SP-18 (cùng khuôn SP-22).
// Câu thông tin chữ xám; bảng Thời gian (+ "Hiện tại") · Giá niêm yết · Giá sàn (tỷ lệ đậm + "trước → sau") · Người làm.
import { RULE_HIST, pct1 } from './settings.js';

export function ruleHistoryDialog(kind) {
  let body;
  if (kind === 'loading') body = '<div class="t2fd-loading"><span class="t2-spin t2-spin--material"></span></div>';
  else if (kind === 'error') body = '<p class="t2pb-err">Đã xảy ra lỗi. Vui lòng thử lại.</p>';
  else {
    const info = `<p class="t2re-info">${icon('info')}<span>Lịch sử chỉ ghi nhận các thay đổi khung giá cửa hàng.</span></p>`;
    if (kind === 'empty') body = `${info}<div class="t2hs-state is-empty">${icon('history')}<p>Chưa có lịch sử thay đổi</p></div>`;
    else {
      const val = (pair, plus) => `<b>${plus ? '+' : ''}${pct1(pair[1])}%</b>${pair[0] != null ? `<small>${plus ? '+' : ''}${pct1(pair[0])}% → ${plus ? '+' : ''}${pct1(pair[1])}%</small>` : ''}`;
      const rows = RULE_HIST.map((e) => `<div class="t2rh-tr" role="row"><span class="t2rh-at"><time>${esc(e.at)}</time>${e.current ? '<em class="t2rh-cur">Hiện tại</em>' : ''}</span><span class="is-num t2rh-v">${val(e.list, true)}</span><span class="is-num t2rh-v">${val(e.floor)}</span><span class="t2rh-who">${esc(e.actor)}</span></div>`).join('');
      body = `${info}<div class="t2rh-table" role="table"><div class="t2rh-tr t2rh-tr--head" role="row"><span>Thời gian</span><span class="is-num">Giá niêm yết</span><span class="is-num">Giá sàn</span><span>Người làm</span></div>${rows}</div>`;
    }
  }
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t2-dialog t2rh-dlg" role="dialog" aria-modal="true" aria-label="Lịch sử thay đổi">
    <div class="t2cl-head"><div><h2>Lịch sử thay đổi</h2></div><button type="button" class="t2lc-close" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t2rh-body">${body}</div></section></div>`;
}
