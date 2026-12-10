// PR-10 Lịch sử giá riêng trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01 (phương án 1 "Hộp trên bảng"; nới 1080 khi thêm cột giá / hiệu lực / lý do),
// thay màn toàn trang của Flutter. Trang nền: bảng Giá riêng (dòng đang xem tô xanh). Hộp: ← (về chi tiết) + "Lịch sử giá riêng" +
// "KH · SP · ĐV" (một lần, không lặp tên KH) + × | hàng công cụ: tìm · "Tất cả | Sửa giá" (phân đoạn) · Bộ lọc (chấm khi đang lọc) ·
// "Mới nhất trước / Cũ nhất trước" | chip đang lọc + "Xóa lọc" | bảng 6 cột Thời gian · Hoạt động · Người thực hiện (nguồn) · Giá riêng (trước → sau) · Hiệu lực ·
// Ghi chú / lý do | chân "n kết quả". Không có sheet "Chi tiết hoạt động" trên web: bảng đã hiện đủ, dòng không bấm được. Trạng thái rỗng / lỗi / không quyền vẽ trong thân, giữ chữ history.js.
// Chữ mới: tên cột, "Trước: …" dưới hiệu lực khi đổi ngày. Lọc / tìm / đảo thứ tự vẫn cục bộ như Flutter (filterActivities).
import { button, chip, esc, icon, iconBox, searchBar, skeleton } from './ds.js';
import { money } from './data.js';
import { ACT_LABEL, SOURCE_LABEL, actIcon } from './detail.js';
import { calendarDate, filterActivities, historyState } from './history.js';
import { webListPage } from './list-web.js';
import { listState } from './list.js';

// Web: không có sheet "Chi tiết hoạt động" (chốt 2026-12-01) — bảng hiện luôn giá trước → sau, hiệu lực, lý do; dòng không bấm được.
const priceCell = (a) => (a.oldPrice != null && a.newPrice != null && a.oldPrice !== a.newPrice
  ? `<span class="t4hw-old">${money(a.oldPrice)}</span><span class="t4hw-arr">→</span><b>${money(a.newPrice)}</b>`
  : `<b>${a.newPrice != null ? money(a.newPrice) : '—'}</b>`);
const effCell = (a) => `${esc(calendarDate(a.newFrom))} – ${esc(calendarDate(a.newTo))}${a.oldTo !== a.newTo && a.oldFrom != null ? `<small>Trước: ${esc(calendarDate(a.oldFrom))} – ${esc(calendarDate(a.oldTo))}</small>` : ''}`;
const tr = (a) => `<div class="t4hw-tr"><span class="t4hw-at">${esc(a.at)}</span><span class="t4hw-act">${actIcon(a, 28, 14)}<b>${esc(ACT_LABEL[a.type])}</b></span><span class="t4hw-who">${esc(a.actor)}<small>${esc(SOURCE_LABEL[a.source])}</small></span><span class="t4hw-price">${priceCell(a)}</span><span class="t4hw-eff">${effCell(a)}</span><span class="t4hw-why${a.reason ? '' : ' is-none'}">${esc(a.reason || 'Không có ghi chú')}</span></div>`;
const skelRow = () => `<div class="t4hw-tr t4hw-tr--skel">${skeleton(12, { w: '100px', radius: 4 })}<span class="t4hw-act">${skeleton(28, { w: '28px', radius: 14 })}${skeleton(14, { w: '60px', radius: 4 })}</span>${skeleton(14, { w: '100px', radius: 4 })}${skeleton(14, { w: '120px', radius: 4 })}${skeleton(12, { w: '130px', radius: 4 })}${skeleton(12, { w: '70%', radius: 4 })}</div>`;

function state({ ic, tone, title, desc, btn }) {
  return `<div class="t4hw-state">${iconBox({ ic, size: 64, iconSize: 32, circle: true, cls: `t4-ibox--tone-${tone}` })}<p class="t4hw-st">${esc(title)}</p><p class="t4hw-sd">${esc(desc)}</p>${btn ? button(btn, { variant: 'secondary' }) : ''}</div>`;
}

export function webHistoryPage(stateId) {
  // Web: không lọc theo người thực hiện (bỏ nhóm "Người thực hiện" — chốt Live 2026-12-01).
  const s = { ...historyState(stateId), actor: 'Tất cả' };
  const known = s.kind !== 'loading';
  const filtered = known ? filterActivities(s.items, { quick: s.quick, type: s.type, actor: s.actor, time: s.time, q: s.q, newestFirst: s.newestFirst }) : [];
  const isFiltered = s.type !== 'Tất cả' || s.actor !== 'Tất cả' || s.time !== 'Tất cả';
  const anyFilter = isFiltered || s.quick !== 'all';
  // Rà luồng 2026-12-06: thêm "Bật / tắt" như iPhone (ca quick-toggle trước đây lọc mà không nút nào sáng).
  const seg = [['all', 'Tất cả'], ['priceEdit', 'Sửa giá'], ['toggle', 'Bật / tắt']].map(([id, l]) => `<button type="button" class="${s.quick === id ? 'is-on' : ''}" aria-pressed="${s.quick === id}">${l}</button>`).join('');
  const tools = `<div class="t4hw-tools"><div class="t4hw-search">${searchBar({ value: s.q, hint: 'Tìm theo hành động, người thực hiện...', clear: !!s.q })}</div>
    <div class="t4hw-seg" role="group" aria-label="Lọc nhanh">${seg}</div><span class="t4hw-grow"></span>
    <button type="button" class="t4hw-tool${isFiltered ? ' is-active' : ''}" aria-label="Lọc lịch sử thay đổi">${icon('tune')}<span>Bộ lọc</span>${isFiltered ? '<i class="t4hw-dot"></i>' : ''}</button>
    <button type="button" class="t4hw-tool">${icon('swapVert')}<span>${s.newestFirst ? 'Mới nhất trước' : 'Cũ nhất trước'}</span></button></div>`;
  const tags = isFiltered ? `<div class="t4hw-tags">${s.type !== 'Tất cả' ? chip(s.type, { tone: 'primary', remove: true }) : ''}${s.time !== 'Tất cả' ? chip(s.time, { tone: 'primary', remove: true }) : ''}${button('Xóa lọc', { variant: 'tertiary', size: 'small', fg: 'danger' })}</div>` : '';
  let body;
  if (s.kind === 'no-permission') body = state({ ic: 'lock', tone: 'neutral', title: 'Bạn không có quyền xem lịch sử giá riêng', desc: 'Vui lòng liên hệ quản trị viên để được cấp quyền.', btn: 'Quay lại' });
  else if (s.kind === 'error') body = state({ ic: 'error', tone: 'danger', title: 'Không tải được lịch sử', desc: 'Không thể tải dữ liệu. Vui lòng thử lại.', btn: 'Thử lại' });
  else if (s.kind === 'loading') body = `<div class="t4hw-tb">${skelRow().repeat(5)}</div>`;
  else if (!filtered.length) {
    body = anyFilter || s.q
      ? state({ ic: 'search', tone: 'neutral', title: 'Không tìm thấy lịch sử phù hợp', desc: 'Thử điều chỉnh bộ lọc hoặc xóa bớt điều kiện lọc.', btn: 'Đặt lại bộ lọc' })
      : state({ ic: 'history', tone: 'neutral', title: 'Chưa có lịch sử thay đổi', desc: 'Giá riêng này chưa phát sinh hoạt động nào.', btn: 'Quay lại chi tiết' });
  } else {
    body = `<div class="t4hw-tb"${s.scrollEnd ? ' data-scroll-end' : ''}>${filtered.map(tr).join('')}${s.hasMore ? skelRow() : ''}</div>`;
  }
  const table = ['no-permission', 'error'].includes(s.kind) || (known && !filtered.length) ? body
    : `<div class="t4hw-th"><span>Thời gian</span><span>Hoạt động</span><span>Người thực hiện</span><span>Giá riêng</span><span>Hiệu lực</span><span>Ghi chú / lý do</span></div>${body}`;
  const showTools = !['no-permission', 'error'].includes(s.kind);
  const list = webListPage(listState('loaded')).replace('<div class="t4w-tr" tabindex="0">', '<div class="t4w-tr is-selected" tabindex="0">');
  return `${list}<div class="sh-scrim sh-scrim--dialog t4fd-scrim"><section class="t4hw" role="dialog" aria-modal="true" aria-label="Lịch sử giá riêng">
    <header class="t4fd-head"><div class="t4hw-hl"><button type="button" class="t4fd-x" aria-label="Quay lại chi tiết">${icon('arrowLeft')}</button><div><h2>Lịch sử giá riêng</h2>${known ? `<p>${esc(s.rule.customer)} · ${esc(s.rule.product)} · ${esc(s.rule.unit)}</p>` : ''}</div></div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    ${showTools ? tools : ''}${tags}
    ${table}
    ${known && showTools ? `<footer class="t4hw-foot">${filtered.length} kết quả</footer>` : ''}
  </section></div>`;
}

// ---------------------------------------------------------------- Bộ lọc lịch sử trên web (chốt Impeccable Live 2026-12-01, phương án 1)
// Bảng nổi 640 neo dưới nút "Bộ lọc" của hộp lịch sử (không phủ tối), cùng kiểu bộ lọc danh sách (list-web.js webFilterPanel):
// mỗi nhóm một hàng nút phân đoạn chọn một — "Loại hoạt động", "Thời gian". Bỏ nhóm "Người thực hiện" trên web.
// Chân "Đang chọn n bộ lọc" · "Đặt lại" · "Áp dụng" (chữ chân là mới; sheet Flutter chỉ có hai nút).
export function webHistoryFilterPanel({ type = 'Tất cả', time = 'Tất cả' } = {}) {
  const seg = (title, opts, sel) => `<div class="t4wf-row"><span class="t4wf-row__t">${title}</span><div class="t4wf-seg" role="group" aria-label="${title}">${opts.map((o) => `<button type="button" class="t4wf-seg__o${o === sel ? ' is-on' : ''}" aria-pressed="${o === sel}">${o}</button>`).join('')}</div></div>`;
  const n = [type, time].filter((v) => v !== 'Tất cả').length;
  return `<div class="sh-scrim t4wf-scrim"><section class="t4wf t4hfp" role="dialog" aria-label="Bộ lọc lịch sử">
    <div class="t4wf-body">${seg('Loại hoạt động', ['Tất cả', 'Tạo giá riêng', 'Sửa giá', 'Tắt', 'Bật lại'], type)}${seg('Thời gian', ['Tất cả', '7 ngày gần đây', '30 ngày gần đây', '90 ngày gần đây'], time)}</div>
    <footer class="t4wf-foot"><span>Đang chọn ${n} bộ lọc</span>${button('Đặt lại', { variant: 'tertiary' })}${button('Áp dụng')}</footer>
  </section></div>`;
}
