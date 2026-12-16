// SCR-055 · Lãi gộp — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA2 "Từ doanh thu đến lãi"). iPhone giữ profit.js.
// Nằm trong tab "Báo cáo" của trang Kho (nút "Lãi gộp" của nhóm chọn báo cáo; không còn trang riêng có ←). Hàng công cụ: nhóm chọn báo cáo | nút kỳ (thả xuống như NXT).
// Khối cầu nối: số lớn "Lãi sau hao hụt" + câu doanh thu thuần · tỷ lệ | "Theo sản phẩm | Theo đơn"; thanh ngang chia đoạn trên 100% doanh thu thuần
// (Giá vốn xám · Hao hụt đỏ · Lãi sau hao hụt xanh) + chú thích số và "Lãi gộp …". Bảng gọn 5 cột (Sản phẩm · Doanh thu thuần · Giá vốn sau điều chỉnh · Lãi gộp · Tỷ lệ ›);
// bấm dòng mở hộp 520 "Phép tính có dấu" (Live 2026-12-03 PA1: nhóm Doanh thu / Giá vốn có − + =, dải Lãi gộp + tỷ lệ; Điều chỉnh, Chiết khấu NCC ở đây). Theo đơn: thanh Giá vốn | Lãi gộp, bảng đơn + badge "Giá tạm".
// Đưa vào tab, tỷ lệ tổng, thanh chia đoạn là thêm cho web.
import { badge, button, esc, icon, skeleton } from './ds.js';
import { kho, seg } from './hub-web.js';
import { LAST_MONTH, reportPeriodLabel, reportPeriodRange } from './report.js';
import { periodMenu } from './report-web.js';
import { GP_ROWS, GP_TOTALS as T, ORDER_ROWS, marginText } from './profit.js';

const AS_OF = '01/12/2026 · 09:41';
const REPORTS = ['Nhập – xuất – tồn', 'Lãi gộp', 'Nhập hàng theo NCC'];
const money = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
const sm = (n) => (n === 0 ? '0 đ' : `${n < 0 ? '−' : '+'}${Math.abs(Math.round(n)).toLocaleString('de-DE')} đ`);
const name = (r) => `<span class="t7sw-name"><b>${esc(r.name)}</b><small>${esc(r.code)} · ${esc(r.uom)}</small></span>`;

/** state: product | order | product-sheet | period-sheet | empty | loading | error | denied → { page, overlay } */
export function webGrossProfitPage(state) {
  const wrap = (inner) => kho('loaded', 'history', true, inner);
  const open = state === 'period-sheet';
  const period = `<span class="t7nxp-w"><button type="button" class="t7-btn t7-btn--secondary t7rr-period${open ? ' is-open' : ''}">${icon('calendar')}<span>${reportPeriodLabel(LAST_MONTH)}</span>${icon('chevronDown')}</button>${open ? periodMenu('last') : ''}</span>`;
  const tool = `<div class="t7k-tool">${seg(REPORTS.map((l, i) => [l, null, i === 1]))}<div class="t7rr-right">${period}</div></div>`;
  const none = (t, d, a = '') => `<div class="t7sw-none"><b>${esc(t)}</b><span>${esc(d)}</span>${a}</div>`;
  if (state === 'loading') return { page: wrap(`<section class="t7hw-card">${tool}<div class="t7gp2">${skeleton(34, { radius: 6, w: '30%' })}${skeleton(16, { radius: 8 })}${skeleton(14, { radius: 4, w: '60%' })}</div><div class="t7gp-sk">${skeleton(14, { radius: 4 }).repeat(5)}</div></section>`) };
  if (state === 'error') return { page: wrap(`<section class="t7hw-card">${tool}${none('Không tải được báo cáo lãi gộp.', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' }))}</section>`) };
  if (state === 'empty') return { page: wrap(`<section class="t7hw-card">${tool}${none('Chưa có đơn bán trong kỳ', 'Đổi khoảng ngày để xem dữ liệu khác.')}</section>`) };

  const byOrder = state === 'order';
  const view = seg([['Theo sản phẩm', null, !byOrder], ['Theo đơn', null, byOrder]]);
  const foot = (extra) => `<footer class="t7rr-foot"><span>${reportPeriodRange(LAST_MONTH)} · Số liệu đến ${AS_OF}</span><span>${extra}</span></footer>`;
  let bridge; let table; let note;
  if (!byOrder) {
    const showBar = T.net > 0 && T.cogs >= 0 && T.loss >= 0 && T.after >= 0;
    const w = (v) => `${(Math.max(0, v) / T.net * 100).toFixed(1)}%`;
    bridge = `<div class="t7gp2"><div class="t7gp2-h"><div><span>Lãi sau hao hụt</span><b class="t7-mono${T.after < 0 ? ' is-neg' : ''}">${sm(T.after)}</b><small>trên doanh thu thuần ${money(T.net)} · tỷ lệ lãi gộp ${marginText(T.net > 0 ? T.gp / T.net * 100 : null)}</small></div>${view}</div>
      ${showBar ? `<div class="t7gp2-bar"><b class="is-cogs" style="width:${w(T.cogs)}"></b><b class="is-loss" style="width:${w(T.loss)}"></b><b class="is-gp" style="width:${w(T.after)}"></b></div>` : ''}
      <div class="t7gp2-leg"><span><em class="is-cogs"></em>Giá vốn <b class="t7-mono">${money(T.cogs)}</b></span><span><em class="is-loss"></em>Hao hụt / huỷ <b class="t7-mono">${money(T.loss)}</b></span><span><em class="is-gp"></em>Lãi sau hao hụt <b class="t7-mono">${money(T.after)}</b></span><span class="t7gp2-gp">Lãi gộp <b class="t7-mono">${sm(T.gp)}</b></span></div></div>`;
    table = `<table class="t7sw-table t7sw-table--click t7rr-table t7gp-t"><thead><tr><th>Sản phẩm</th><th class="is-num">Doanh thu thuần</th><th class="is-num">Giá vốn sau điều chỉnh</th><th class="is-num">Lãi gộp</th><th class="is-num">Tỷ lệ</th><th></th></tr></thead><tbody>${GP_ROWS.map((r) => `<tr class="${state === 'product-sheet' && r.id === 'amx' ? 'is-sel' : ''}"><td>${name(r)}</td><td class="is-num t7-mono">${money(r.net)}</td><td class="is-num t7-mono">${money(r.cogsAfter)}</td><td class="is-num t7-mono"><b>${sm(r.gp)}</b></td><td class="is-num t7-mono">${marginText(r.margin)}</td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`).join('')}</tbody></table>`;
    note = foot(`Hao hụt / huỷ ${money(T.loss)} không chia theo sản phẩm`);
  } else {
    const r = ORDER_ROWS.reduce((s, o) => s + o.revenue, 0); const c = ORDER_ROWS.reduce((s, o) => s + o.cogs, 0);
    const gp = r - c;
    const showBar = r > 0 && c >= 0 && gp >= 0;
    const w = (v) => `${(Math.max(0, v) / r * 100).toFixed(1)}%`;
    bridge = `<div class="t7gp2"><div class="t7gp2-h"><div><span>Lãi gộp</span><b class="t7-mono${gp < 0 ? ' is-neg' : ''}">${sm(gp)}</b><small>trên doanh thu ${money(r)} · ${ORDER_ROWS.length} đơn · tỷ lệ ${marginText(r > 0 ? gp / r * 100 : null)}</small></div>${view}</div>
      ${showBar ? `<div class="t7gp2-bar"><b class="is-cogs" style="width:${w(c)}"></b><b class="is-gp" style="width:${w(gp)}"></b></div>` : ''}
      <div class="t7gp2-leg"><span><em class="is-cogs"></em>Giá vốn lúc bán <b class="t7-mono">${money(c)}</b></span><span><em class="is-gp"></em>Lãi gộp <b class="t7-mono">${money(gp)}</b></span></div></div>`;
    const prov = badge('Giá tạm', { tone: 'warning' });
    table = `<table class="t7sw-table t7sw-table--click t7rr-table t7gp-t"><thead><tr><th>Đơn</th><th>Ngày</th><th class="is-num">Doanh thu</th><th class="is-num">Giá vốn lúc bán</th><th class="is-num">Lãi gộp</th><th class="is-num">Tỷ lệ</th><th></th></tr></thead><tbody>${ORDER_ROWS.map((o) => `<tr><td><span class="t7pf-order"><span class="t7-mono">${o.code}</span>${o.prov ? prov : ''}</span></td><td class="t7-mono">${o.date}</td><td class="is-num t7-mono">${money(o.revenue)}</td><td class="is-num t7-mono">${money(o.cogs)}</td><td class="is-num t7-mono"><b>${sm(o.gp)}</b></td><td class="is-num t7-mono">${marginText(o.margin)}</td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`).join('')}</tbody></table>`;
    note = foot('Điều chỉnh giá vốn không chia xuống từng đơn.');
  }
  const page = wrap(`<section class="t7hw-card">${tool}${bridge}${table}${note}</section>`);
  let overlay = '';
  if (state === 'product-sheet') {
    const r = GP_ROWS.find((x) => x.id === 'amx');
    // Hộp chi tiết (Live 2026-12-03 PA1 "Phép tính có dấu"): hai nhóm Doanh thu / Giá vốn, dòng có dấu − + =, dải kết quả Lãi gộp + tỷ lệ ở đáy thân hộp.
    const ln = (op, k, v, cls = '') => `<div class="t7gq-l${cls ? ` ${cls}` : ''}"><i>${op}</i><span>${esc(k)}</span><b class="t7-mono">${esc(v)}</b></div>`;
    overlay = `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d" style="width:520px" role="dialog" aria-modal="true" aria-label="${esc(r.name)}">
      <header class="t7cp-h"><div class="t7cs-t"><span class="t7hw-ic">${icon('coins')}</span><span><h2>${esc(r.name)}</h2><small>${esc(r.code)} · ${esc(r.uom)} · ${reportPeriodLabel(LAST_MONTH)}</small></span></div><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
      <div class="t7cp-b t7gq">
        <div class="t7gq-g"><h3>Doanh thu</h3>${ln('', 'Doanh thu', money(r.revenue))}${ln('−', 'Giảm trừ (trả / huỷ)', money(r.deduction))}${ln('=', 'Doanh thu thuần', money(r.net), 'is-sum')}</div>
        <div class="t7gq-g"><h3>Giá vốn</h3>${ln('', 'Giá vốn lúc bán', money(r.cogsAtSale))}${ln(r.adj < 0 ? '−' : '+', 'Điều chỉnh', money(Math.abs(r.adj)))}${ln('−', 'Chiết khấu NCC', money(r.rebate))}${ln('=', 'Giá vốn sau điều chỉnh', money(r.cogsAfter), 'is-sum')}</div>
        <div class="t7gq-end"><span>Lãi gộp<small>Doanh thu thuần − Giá vốn sau điều chỉnh</small></span><span><b class="t7-mono${r.gp < 0 ? ' is-neg' : ''}">${sm(r.gp)}</b><small>Tỷ lệ ${marginText(r.margin)}</small></span></div>
      </div>
      <footer><span class="t7-grow"></span>${button('Đóng')}</footer></section></div>`;
  }
  return { page, overlay };
}
