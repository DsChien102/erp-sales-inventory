// SCR-055 · Thẻ kho — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Trang toàn màn"). iPhone giữ report.js.
// Trang toàn màn "‹ Kho · Báo cáo": "Thẻ kho · <tên>" + dòng mã · đvt · khoảng ngày · Số liệu đến | nút kỳ. Một thẻ: nhóm nút lô (hoặc câu "không theo lô");
// dải 5 số Đầu kỳ · Nhập (xanh) · Xuất (đỏ) · Cuối kỳ · Giá trị cuối kỳ (trừ nhân viên); sổ Ngày · Chứng từ · Diễn giải (người làm dưới) · Lô · Nhập · Xuất · Tồn ›,
// dòng Tồn đầu / cuối kỳ nền xám. Màu Nhập/Xuất, giá trị trong dải số, người làm trên web là thêm cho web.
import { button, esc, icon, skeleton } from './ds.js';
import { byId } from './data.js';
import { CARD_LINES, LAST_MONTH, movementLabel, reportPeriodLabel, reportPeriodRange, stockCard } from './report.js';

const AS_OF = '01/12/2026 · 09:41';
const q = (n) => n.toLocaleString('de-DE');
const money = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
const periodBtn = `<button type="button" class="t7-btn t7-btn--secondary t7rr-period">${icon('calendar')}<span>${reportPeriodLabel(LAST_MONTH)}</span>${icon('chevronDown')}</button>`;

/** state: lots | lot-filter | no-lot | staff | empty | loading | error | denied */
export function webStockCardPage(state) {
  const id = state === 'no-lot' ? 'amx' : 'nob';
  const p = byId(id);
  const bare = ['loading', 'error', 'denied'].includes(state);
  const sub = bare ? '' : `${p.code} · ${p.uom} · ${reportPeriodRange(LAST_MONTH)}${state === 'loading' ? '' : ` · Số liệu đến ${AS_OF}`}`;
  const shell = (body, withPeriod = true) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap t7rn-wrap--wide"><header class="t7rn-head"><div><a class="t7rn-crumb">${icon('chevronLeft')}Kho · Báo cáo</a><h1>${bare ? 'Thẻ kho' : `Thẻ kho · ${esc(p.name)}`}</h1>${sub ? `<p class="t7cr-sub">${esc(sub)}</p>` : ''}</div>${withPeriod ? periodBtn : ''}</header>${body}</div></div>`;
  const center = (ic, tone, t, d, a) => `<section class="t7hw-card"><div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b><p>${esc(d)}</p>${a}</div></section>`;
  if (state === 'denied') return shell(center('lock', '', 'Bạn chưa có quyền xem thẻ kho', 'Liên hệ chủ cửa hàng để được cấp quyền xem Kho.', button('Về Kho', { variant: 'secondary' })), false);
  if (state === 'error') return shell(center('error', 'danger', 'Không tải được thẻ kho.', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' })));
  if (state === 'loading') return shell(`<section class="t7hw-card t7pf-sk">${skeleton(40, { radius: 8, w: '40%' })}${skeleton(64, { radius: 10 })}${skeleton(220, { radius: 8 })}</section>`);

  const lot = state === 'lot-filter' ? 'DH2507' : null;
  const c = stockCard(id, lot);
  if (state === 'empty') Object.assign(c, { in: 0, out: 0, closing: c.opening, rows: [] });
  const L = CARD_LINES[id];
  const tracked = p.lotTracked;
  const staff = state === 'staff';
  const tool = tracked
    ? `<div class="t7k-seg" role="tablist">${[[null, 'Tất cả lô', L.lots.reduce((s, l) => s + l[2], 0)], ...L.lots.map(([code, , close]) => [code, `Lô ${code}`, close])].map(([code, t, n]) => `<a class="t7k-pill${code === lot ? ' is-on' : ''}" role="tab" aria-selected="${code === lot}">${esc(t)}<em>${q(n)}</em></a>`).join('')}</div>`
    : `<p class="t7kc-nolot">${icon('info')}Sản phẩm không quản lý theo lô.</p>`;
  const value = lot ? 70 * 185000 : L.value;
  const cells = [['Đầu kỳ', q(c.opening)], ['Nhập', c.in ? `+${q(c.in)}` : '0', 'is-in'], ['Xuất', c.out ? `−${q(c.out)}` : '0', 'is-out'], ['Cuối kỳ', q(c.closing)], ...(staff || state === 'empty' ? [] : [['Giá trị cuối kỳ', money(value), '', 'đ']])];
  const strip = `<div class="t7cr1-strip t7kc-s" style="grid-template-columns:repeat(${cells.length},1fr)">${cells.map(([k, v, cls = '', u = p.uom]) => `<div class="${cls}"><span>${k} (${u})</span><b class="t7-mono">${v}</b></div>`).join('')}</div>`;
  let list;
  if (!c.rows.length) list = `<div class="t7sw-none"><b>Không có biến động trong kỳ</b><span>Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.</span>${button(lot ? 'Xem tất cả' : 'Xem tháng trước', { variant: 'secondary' })}</div>`;
  else {
    const span = tracked ? 6 : 5;
    const edge = (t, v) => `<tr class="t7kc-edge"><td colspan="${span}">${t}</td><td class="is-num t7-mono">${q(v)}</td><td></td></tr>`;
    list = `<table class="t7sw-table t7sw-table--click t7kc-t"><thead><tr><th>Ngày</th><th>Chứng từ</th><th>Diễn giải</th>${tracked ? '<th>Lô</th>' : ''}<th class="is-num">Nhập</th><th class="is-num">Xuất</th><th class="is-num">Tồn</th><th></th></tr></thead><tbody>
      ${edge('Tồn đầu kỳ · 01/11/2026', c.opening)}${c.rows.map((r) => `<tr><td class="t7-mono">${r.date}</td><td class="t7-mono">${esc(r.doc)}</td><td><b class="t7vl-b">${esc(movementLabel(r.kind, r.intent, r.reason))}</b>${r.actor ? `<small class="t7vl-s">${esc(r.actor)}</small>` : ''}</td>${tracked ? `<td class="t7-mono">${esc(r.lotCode || '—')}</td>` : ''}<td class="is-num t7-mono t7nx-in">${r.delta > 0 ? `+${q(r.delta)}` : ''}</td><td class="is-num t7-mono t7nx-out">${r.delta < 0 ? `−${q(-r.delta)}` : ''}</td><td class="is-num t7-mono"><b>${q(r.balance)}</b></td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`).join('')}${edge('Tồn cuối kỳ · 30/11/2026', c.closing)}</tbody></table>`;
  }
  return shell(`<section class="t7hw-card"><div class="t7k-tool">${tool}</div>${strip}${list}</section>`);
}
