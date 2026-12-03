// SCR-055 · Nhập hàng theo NCC — bản web (≥ 1024), chốt Impeccable Live 2026-12-03 (PA2 "Mở tại chỗ"). iPhone giữ profit.js.
// Nằm trong tab "Báo cáo" của trang Kho (nút "Nhập hàng theo NCC" của nhóm chọn báo cáo sáng; không còn trang riêng có ←). Hàng công cụ: nhóm chọn báo cáo | nút kỳ.
// Đầu thẻ: số lớn "Tổng giá gốc" + Tiền mua · Chi phí thu mua (+) · Chiết khấu thương mại (−). Bảng NCC: tên + "n phiếu · n sản phẩm", thanh tỷ trọng giá gốc,
// Chi phí − chiết khấu (có dấu), Giá gốc (đậm), Chiết khấu đạt mốc (xanh / —). Bấm dòng mở bảng sản phẩm ngay dưới dòng (thay sheet "Chi tiết NCC"):
// Sản phẩm · SL mua · SL tặng · Tiền mua · Giá gốc · Đơn giá gốc. Đưa vào tab, đầu thẻ, thanh tỷ trọng, mở tại chỗ là thêm cho web.
import { button, esc, icon, skeleton } from './ds.js';
import { formatQuantity } from './data.js';
import { kho, seg } from './hub-web.js';
import { LAST_MONTH, reportPeriodLabel, reportPeriodRange } from './report.js';
import { PURCHASES, unitCostText } from './profit.js';

const AS_OF = '01/12/2026 · 09:41';
const REPORTS = ['Nhập – xuất – tồn', 'Lãi gộp', 'Nhập hàng theo NCC'];
const money = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
const sgn = (n) => (n === 0 ? '0 đ' : `${n < 0 ? '−' : '+'}${money(Math.abs(n))}`);
const reb = (v) => (v > 0 ? `<span class="t7np-reb t7-mono">${money(v)}</span>` : '<span class="t7sw-muted">—</span>');

/** state: list | supplier-sheet (dòng Minh Dũng mở) | empty | loading | error | denied → { page, overlay } */
export function webSupplierPurchasePage(state) {
  const wrap = (inner) => kho('loaded', 'history', true, inner);
  const period = `<span class="t7nxp-w"><button type="button" class="t7-btn t7-btn--secondary t7rr-period">${icon('calendar')}<span>${reportPeriodLabel(LAST_MONTH)}</span>${icon('chevronDown')}</button></span>`;
  const tool = `<div class="t7k-tool">${seg(REPORTS.map((l, i) => [l, null, i === 2]))}<div class="t7rr-right">${period}</div></div>`;
  if (state === 'denied') return { page: wrap(`<section class="t7hw-card t7hw1-start"><span class="t7hw-ic">${icon('lock')}</span><div><h2>Bạn chưa có quyền xem báo cáo nhập hàng</h2><p>Chỉ chủ cửa hàng xem báo cáo nhập hàng.</p>${button('Về Kho', { variant: 'secondary' })}</div></section>`) };
  const none = (t, d, a = '') => `<div class="t7sw-none"><b>${esc(t)}</b><span>${esc(d)}</span>${a}</div>`;
  if (state === 'loading') return { page: wrap(`<section class="t7hw-card">${tool}<div class="t7np-head">${skeleton(34, { radius: 6, w: '240px' })}</div><div class="t7gp-sk">${skeleton(14, { radius: 4 }).repeat(4)}</div></section>`) };
  if (state === 'error') return { page: wrap(`<section class="t7hw-card">${tool}${none('Không tải được báo cáo nhập hàng theo NCC.', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' }))}</section>`) };
  if (state === 'empty') return { page: wrap(`<section class="t7hw-card">${tool}${none('Chưa nhập hàng trong kỳ', 'Đổi khoảng ngày để xem dữ liệu khác.')}</section>`) };

  const sum = (f) => PURCHASES.reduce((s, x) => s + f(x), 0);
  const T = { landed: sum((x) => x.landed), purchase: sum((x) => x.purchase), freight: sum((x) => x.freight), trade: sum((x) => x.trade) };
  const max = Math.max(...PURCHASES.map((s) => s.landed));
  const openIdx = state === 'supplier-sheet' ? 0 : -1;
  const head = `<div class="t7np-head"><div><span>Tổng giá gốc</span><b class="t7-mono">${money(T.landed)}</b></div><p>Tiền mua <b class="t7-mono">${money(T.purchase)}</b><i></i>Chi phí thu mua <b class="t7-mono">+${money(T.freight)}</b><i></i>Chiết khấu thương mại <b class="t7-mono">−${money(T.trade)}</b></p></div>`;
  const products = (s) => `<tr class="t7np-sub"><td colspan="5"><table class="t7np-pt"><thead><tr><th>Sản phẩm</th><th class="is-num">SL mua</th><th class="is-num">SL tặng</th><th class="is-num">Tiền mua</th><th class="is-num">Giá gốc</th><th class="is-num">Đơn giá gốc</th></tr></thead><tbody>${s.products.map((p) => `<tr><td><span class="t7sw-name"><b>${esc(p.name)}</b><small>${esc(p.code)} · ${esc(p.uom)}</small></span></td><td class="is-num t7-mono">${formatQuantity(p.paid)}</td><td class="is-num t7-mono">${p.free ? formatQuantity(p.free) : '—'}</td><td class="is-num t7-mono">${money(p.purchase)}</td><td class="is-num t7-mono"><b>${money(p.landed)}</b></td><td class="is-num t7-mono">${esc(unitCostText(p.unit))}/${esc(p.uom)}</td></tr>`).join('')}</tbody></table></td></tr>`;
  const rows = PURCHASES.map((s, i) => {
    const open = i === openIdx;
    return `<tr class="t7np-row${open ? ' is-open' : ''}" aria-expanded="${open}"><td><span class="t7np-cell"><span class="t7np-caret">${icon(open ? 'chevronDown' : 'chevronRight')}</span><span class="t7sw-name"><b>${esc(s.name)}</b><small>${s.receipts} phiếu · ${s.products.length} sản phẩm</small></span></span></td><td class="t7np-share"><span class="t7np-track"><i style="width:${(s.landed / max * 100).toFixed(1)}%"></i></span><span class="t7-mono">${Math.round(s.landed / T.landed * 100)}%</span></td><td class="is-num t7-mono">${sgn(s.freight - s.trade)}</td><td class="is-num t7-mono"><b>${money(s.landed)}</b></td><td class="is-num">${reb(s.rebate)}</td></tr>${open ? products(s) : ''}`;
  }).join('');
  const table = `<table class="t7sw-table t7sw-table--click t7rr-table t7np-t"><thead><tr><th>Nhà cung cấp</th><th>Tỷ trọng giá gốc</th><th class="is-num">Chi phí − chiết khấu</th><th class="is-num">Giá gốc</th><th class="is-num">Chiết khấu đạt mốc</th></tr></thead><tbody>${rows}</tbody></table>`;
  const foot = `<footer class="t7rr-foot"><span>${reportPeriodRange(LAST_MONTH)} · Số liệu đến ${AS_OF}</span><span>Bấm một nhà cung cấp để xem sản phẩm đã nhập</span></footer>`;
  return { page: wrap(`<section class="t7hw-card">${tool}${head}${table}${foot}</section>`), overlay: '' };
}
