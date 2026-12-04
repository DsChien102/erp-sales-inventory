// PR-10 Lịch sử giá riêng (+ sheet "Bộ lọc lịch sử", "Chi tiết hoạt động").
// Nguồn Flutter (apps/erp/lib/features/pricing/):
//   presentation/pages/pricing_history_page.dart
//   presentation/widgets/{price_rule_history_view, price_rule_history_timeline_tile, price_rule_history_states,
//     price_rule_history_filter_sheet, price_rule_activity_detail_sheet, price_rule_history_shared}.dart
//   logic/price_rule_history_{cubit,state}.dart (hasSensitivePermission không bao giờ bị đặt false)
// Tìm, chip "Sửa giá", bộ lọc và đảo thứ tự đều lọc CỤC BỘ trên các dòng đã tải (không gọi máy chủ).
import { button, card, chip, esc, icon, skeleton } from './ds.js';
import { ACTIVITIES, DETAIL, money } from './data.js';
import { ACT_ICON, ACT_LABEL, ACT_LABEL_DETAIL, ACT_TONE, SOURCE_LABEL, actIcon } from './detail.js';

// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/** _filtered: chip "Sửa giá" giữ cả "Tạo giá riêng"; tìm theo nhãn hoạt động + tên người (không theo lý do, giá); đảo thứ tự = đảo danh sách đã tải. */
export function filterActivities(items, { quick = 'all', type = 'Tất cả', actor = 'Tất cả', time = 'Tất cả', q = '', newestFirst = true, today = TODAY } = {}) {
  const query = q.trim().toLowerCase();
  let list = items.filter((a) => {
    if (quick === 'priceEdit' && !(a.type === 'updated' || a.type === 'created')) return false;
    if (quick === 'toggle' && !(a.type === 'disabled' || a.type === 'reenabled')) return false;
    if (type !== 'Tất cả' && ACT_LABEL[a.type] !== type) return false;
    if (actor !== 'Tất cả' && a.actor !== actor) return false;
    if (time !== 'Tất cả' && !withinDays(a.at, Number(time.split(' ')[0]), today)) return false;
    if (!query) return true;
    return ACT_LABEL[a.type].toLowerCase().includes(query) || a.actor.toLowerCase().includes(query);
  });
  if (!newestFirst) list = [...list].reverse();
  return list;
}

/** Ngày "hôm nay" của dữ liệu mẫu (matchesTimeRange dùng DateTime.now()). */
export const TODAY = new Date(2026, 10, 22, 9, 41);
/** matchesTimeRange: createdAt sau (bây giờ − n ngày). at dạng "dd/MM/yyyy HH:mm". */
export function withinDays(at, days, today = TODAY) {
  const [d, m, rest] = at.split('/');
  const [y, hm] = rest.split(' ');
  const [h, min] = hm.split(':');
  const t = new Date(Number(y), Number(m) - 1, Number(d), Number(h), Number(min));
  return t > new Date(today.getTime() - days * 86400000);
}

/** VDateTime.parseAndFormatCalendarDate: null / rỗng → "Không giới hạn" (kể cả ngày bắt đầu); "2026-07-01" → "01/07/2026". */
export function calendarDate(s) {
  if (!s) return 'Không giới hạn';
  const [y, m, d] = s.split('-');
  return `${d.padStart(2, '0')}/${m.padStart(2, '0')}/${y}`;
}

/** _formatDiffMoney (sheet hoạt động): null → "-" (gạch ngắn; nơi khác dùng "—"); có dấu +/- đúng. */
export const diffMoney = (n) => (n == null ? '-' : n > 0 ? `+${money(n)}` : n < 0 ? `-${money(-n)}` : money(n));

// ---------------------------------------------------------------- trạng thái

export function historyState(state) {
  const base = { kind: 'loaded', items: ACTIVITIES, quick: 'all', type: 'Tất cả', actor: 'Tất cả', time: 'Tất cả', q: '', newestFirst: true, hasMore: false, rule: DETAIL };
  switch (state) {
    case 'loading': return { ...base, kind: 'loading' };
    case 'quick-price': return { ...base, quick: 'priceEdit' };
    case 'quick-toggle': return { ...base, quick: 'toggle' };
    case 'search': return { ...base, q: 'đức' };
    case 'filtered': return { ...base, type: 'Sửa giá', time: '90 ngày gần đây' };
    case 'filtered-actor': return { ...base, actor: 'Trần Minh Đức' };
    case 'oldest': return { ...base, newestFirst: false };
    case 'more': return { ...base, hasMore: true, scrollEnd: true };
    case 'empty': return { ...base, items: [] };
    case 'no-result': return { ...base, q: 'giá sàn' };
    case 'error': return { ...base, kind: 'error' };
    case 'no-permission': return { ...base, kind: 'no-permission' };
    case 'long-name': return { ...base, rule: { ...DETAIL, product: 'Dầu tắm trị ve rận cho chó mèo 250ml', unit: 'Chai' } };
    default: return base;
  }
}

// ---------------------------------------------------------------- PR-10

// ---------------------------------------------------------------- PR-10 iPhone (thiết kế lại, chốt qua Impeccable Live 2026-12-04)
// Phương án "nhóm theo tháng" (CSS .t4mh-*): ← "Lịch sử" + 🔍 + lọc (chấm khi đang lọc); tên KH + SP · ĐV một lần (xuống dòng, không tràn);
// nút chuyển Tất cả | Đổi giá | Bật / tắt (có số); dòng "n hoạt động · Mới nhất trước ⇅"; hàng "Đang lọc: … Xóa lọc" ghi đủ cả người thực hiện;
// danh sách gom theo tháng, mỗi dòng: chấm icon + đường dọc | việc · ngày giờ / thay đổi / người | ›. Cuối: "Đã hiện toàn bộ lịch sử".
// Web (history-web.js) không đổi.

const histSum = (a) => (a.type === 'updated' && a.oldPrice != null ? `${money(a.oldPrice)} → ${money(a.newPrice)}` : a.reason ? a.reason : a.newPrice != null ? `Giá ${money(a.newPrice)}` : '');
const monthOf = (at) => `Tháng ${Number(at.slice(3, 5))}/${at.slice(6, 10)}`;

/** Gom các dòng (giữ thứ tự) theo tháng: [[“Tháng 10/2026”, [a…]], …]. */
export function groupByMonth(items) {
  const out = [];
  for (const a of items) {
    const m = monthOf(a.at);
    if (out.length && out[out.length - 1][0] === m) out[out.length - 1][1].push(a);
    else out.push([m, [a]]);
  }
  return out;
}

function monthRow(a, last) {
  const sum = histSum(a);
  return `<li class="t4mh-row"><span class="t4mh-rail"><span class="t4md-hdot is-${ACT_TONE[a.type]}">${icon(ACT_ICON[a.type])}</span>${last ? '' : '<i></i>'}</span>
    <span class="t4mh-main"><span class="t4mh-top"><b>${esc(ACT_LABEL_DETAIL[a.type])}</b><time>${esc(a.at.slice(0, 5))} · ${esc(a.at.slice(11))}</time></span>${sum ? `<span class="t4mh-sum">${esc(sum)}</span>` : ''}<small>${esc(a.actor)}</small></span>${icon('chevronRight')}</li>`;
}

const mState = ({ ic, tone, title, desc, btn = '' }) => `<div class="t4mh-state"><span class="t4mh-sic is-${tone}">${icon(ic)}</span><b>${esc(title)}</b><p>${esc(desc)}</p>${btn ? button(btn, { variant: 'secondary' }) : ''}</div>`;

function mobileHistoryBody(s) {
  if (s.kind === 'no-permission') return mState({ ic: 'lock', tone: 'neutral', title: 'Bạn không có quyền xem lịch sử giá riêng', desc: 'Liên hệ quản trị viên để được cấp quyền.', btn: 'Quay lại' });
  if (s.kind === 'error') return mState({ ic: 'error', tone: 'danger', title: 'Không tải được lịch sử', desc: 'Kiểm tra kết nối rồi thử lại.', btn: 'Thử lại' });
  if (s.kind === 'loading') return `<div class="t4md-scroll t4mh-skel">${skeleton(44, { radius: 8 })}${skeleton(40, { radius: 10 })}${skeleton(260, { radius: 12 })}</div>`;
  const opts = { type: s.type, actor: s.actor, time: s.time, q: s.q, newestFirst: s.newestFirst };
  const filtered = filterActivities(s.items, { ...opts, quick: s.quick });
  const count = (quick) => filterActivities(s.items, { ...opts, quick }).length;
  const ctx = `<div class="t4mh-ctx"><b>${esc(s.rule.customer)}</b><span>${esc(s.rule.product)} · ${esc(s.rule.unit)}</span></div>`;
  if (!s.items.length) {
    return `<div class="t4md-scroll">${ctx}${mState({ ic: 'history', tone: 'neutral', title: 'Chưa có lịch sử thay đổi', desc: 'Giá riêng này chưa phát sinh hoạt động nào.', btn: 'Quay lại chi tiết' })}</div>`;
  }
  const seg = `<div class="t4mh-seg">${[['all', 'Tất cả'], ['priceEdit', 'Đổi giá'], ['toggle', 'Bật / tắt']].map(([k, l]) => `<button type="button" class="${s.quick === k ? 'is-on' : ''}">${l} <small>${count(k)}</small></button>`).join('')}</div>`;
  const labels = [s.type !== 'Tất cả' ? s.type : '', s.actor !== 'Tất cả' ? s.actor : '', s.time !== 'Tất cả' ? s.time : ''].filter(Boolean);
  const on = labels.length ? `<div class="t4mh-on"><span>Đang lọc: <b>${esc(labels.join(' · '))}</b></span><button type="button">Xóa lọc</button></div>` : '';
  const meta = `<div class="t4mh-meta"><span>${filtered.length} hoạt động</span><button type="button">${s.newestFirst ? 'Mới nhất trước' : 'Cũ nhất trước'}${icon('swapVert')}</button></div>`;
  let list;
  if (!filtered.length) {
    list = mState({ ic: 'search', tone: 'neutral', title: 'Không tìm thấy hoạt động phù hợp', desc: s.q ? `Không có hoạt động nào khớp “${s.q}”. Tìm theo tên việc hoặc người thực hiện.` : 'Thử bỏ bớt điều kiện lọc.', btn: s.q ? 'Xóa từ khóa' : 'Xóa lọc' });
  } else {
    list = groupByMonth(filtered).map(([m, items]) => `<p class="t4md-cap">${m}</p><div class="t4md-group"><ul class="t4mh-list">${items.map((a, i) => monthRow(a, i === items.length - 1)).join('')}</ul></div>`).join('')
      + (s.hasMore ? `<div class="t4mh-more">${skeleton(14, { w: '140px', radius: 7 })}</div>` : '<p class="t4mh-end">Đã hiện toàn bộ lịch sử</p>');
  }
  return `<div class="t4md-scroll"${s.scrollEnd ? ' data-scroll-end' : ''}>${ctx}${seg}${on}${meta}${list}</div>`;
}

export function historyPage(state, v) {
  const s = { ...historyState(state), actor: 'Tất cả' }; // không còn lọc theo người (như web)
  const anyFilter = s.type !== 'Tất cả' || s.actor !== 'Tất cả' || s.time !== 'Tất cả';
  const ready = s.kind === 'loaded' && s.items.length > 0;
  const head = s.q
    ? `<header class="t4md-bar t4mh-bar--search"><button type="button" class="t4md-back" aria-label="Quay lại">${icon('arrowLeft')}</button><label class="t4mh-q">${icon('search')}<input value="${esc(s.q)}" aria-label="Tìm theo việc hoặc người thực hiện"><button type="button" aria-label="Xóa">${icon('close')}</button></label></header>`
    : `<header class="t4md-bar"><button type="button" class="t4md-back" aria-label="Quay lại">${icon('arrowLeft')}</button><h1>Lịch sử</h1>${ready ? `<button type="button" class="t4md-back" aria-label="Tìm">${icon('search')}</button><button type="button" class="t4md-back t4mh-f${anyFilter ? ' is-on' : ''}" aria-label="Lọc lịch sử">${icon('tune')}${anyFilter ? '<i></i>' : ''}</button>` : ''}</header>`;
  return `<div class="t4-page t4md t4mh">${head}${mobileHistoryBody(s)}</div>`;
}

// ---------------------------------------------------------------- sheet

/** _openFilterSheet: {'Tất cả', …tên người}.toList()..sort() — sắp theo mã ký tự nên "Tất cả" (chữ "ấ") rơi về CUỐI. */
export const actorOptions = (items) => ['Tất cả', ...new Set(items.map((a) => a.actor))].sort();

/**
 * PriceRuleHistoryFilterSheet: sheet không tiêu đề; tự vẽ "Bộ lọc lịch sử" H3 w700 (không gạch, không ×); 3 nhóm (nhãn bodyDefault w600 + khe 4 + chip).
 * Chip theo selected (khác bộ lọc danh sách: có đổi màu). "Người thực hiện" lấy từ các dòng đã tải; "Thời gian" có 90 ngày (danh sách chỉ 7 / 30).
 */
// iPhone (2026-12-04, người dùng yêu cầu): bỏ nhóm "Người thực hiện" — chỉ còn Loại hoạt động + Thời gian (web cũng đã bỏ).
export function historyFilterSheet({ type = 'Tất cả', time = 'Tất cả' } = {}) {
  const group = (title, opts, sel) => `<p class="t4-hf-title">${esc(title)}</p><div class="t4-fs-wrap">${opts.map((o) => chip(o, { tone: o === sel ? 'primary' : 'neutral' })).join('')}</div>`;
  return `<div class="t4-sheetpad t4-sheetpad--top8">
    <p class="t4-h3b">Bộ lọc lịch sử</p><i class="t4-gap" style="height:16px"></i>
    ${group('Loại hoạt động', ['Tất cả', 'Tạo giá riêng', 'Sửa giá', 'Tắt', 'Bật lại'], type)}<i class="t4-gap" style="height:16px"></i>
    ${group('Thời gian', ['Tất cả', '7 ngày gần đây', '30 ngày gần đây', '90 ngày gần đây'], time)}<i class="t4-gap" style="height:24px"></i>
    <div class="t4-row2">${button('Đặt lại', { variant: 'secondary', full: true })}${button('Áp dụng', { full: true })}</div>
  </div>`;
}

/**
 * PriceRuleActivityDetailSheet: tiêu đề "Chi tiết hoạt động" + gạch. Thẻ đầu (VIconBox tròn 44 + nhãn chi tiết w700 / "ngày · người" caption / "Nguồn: …" caption muted);
 * thẻ "So sánh trước / sau" (bảng Trường | Trước | Sau, flex 3 / 4 / 4; luôn đủ 4 hàng kể cả không đổi); thẻ "Ghi chú / lý do" (không có → nghiêng);
 * "Xem chi tiết giá riêng >" nút viền đầy ngang (chữ ">" trong nhãn). Không có quyền nhạy cảm → banner "Quyền hạn chế" (không bao giờ xảy ra).
 */
export function activitySheet(a) {
  const drow = (label, before, after, hi = false) => `<div class="t4-diff"><span>${esc(label)}</span><b>${esc(before)}</b><b class="${hi ? 'is-hi' : ''}">${esc(after)}</b></div>`;
  const reason = a.reason ? `<p class="t4-small2">${esc(a.reason)}</p>` : `<p class="t4-small2"${a.reason == null ? ' style="font-style:italic"' : ''}>Không có ghi chú</p>`;
  return `<div class="t4-sheetpad t4-sheetpad--top8">
    ${card(`<div class="t4-acthead">${actIcon(a, 44, 22)}<div><b>${esc(ACT_LABEL_DETAIL[a.type])}</b><span>${esc(a.at)} · ${esc(a.actor)}</span><span class="is-muted">Nguồn: ${esc(SOURCE_LABEL[a.source])}</span></div></div>`)}
    <i class="t4-gap" style="height:16px"></i>
    ${card(`<b class="t4-cardtitle">So sánh trước / sau</b><i class="t4-gap" style="height:8px"></i><hr class="t4-divider"><i class="t4-gap" style="height:8px"></i>
      <div class="t4-diff t4-diff--head"><span>Trường</span><span>Trước</span><span>Sau</span></div><i class="t4-gap" style="height:4px"></i>
      ${drow('Giá riêng', a.oldPrice != null ? money(a.oldPrice) : '—', a.newPrice != null ? money(a.newPrice) : '—', true)}<i class="t4-gap" style="height:4px"></i>
      ${drow('Ngày bắt đầu', calendarDate(a.oldFrom), calendarDate(a.newFrom))}<i class="t4-gap" style="height:4px"></i>
      ${drow('Ngày kết thúc', calendarDate(a.oldTo), calendarDate(a.newTo), a.oldTo !== a.newTo)}<i class="t4-gap" style="height:4px"></i>
      ${drow('Chênh lệch giá sàn', diffMoney(a.oldFloorDiff), diffMoney(a.newFloorDiff), a.newFloorDiff != null)}`)}
    <i class="t4-gap" style="height:16px"></i>
    ${card(`<b class="t4-cardtitle">Ghi chú / lý do</b><i class="t4-gap" style="height:4px"></i>${reason}`)}
    <i class="t4-gap" style="height:24px"></i>
    ${button('Xem chi tiết giá riêng >', { variant: 'secondary', full: true })}
  </div>`;
}

