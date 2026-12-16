// Đợt 5 · Lãi gộp & Nhập hàng theo NCC (BJ-15) — vẽ đúng Flutter:
//   apps/erp/lib/features/inventory/presentation/reports/{gross_profit_page, gross_profit_product_sheet, supplier_purchase_page,
//   supplier_purchase_sheet}.dart, logic/reports/reports_rules.dart (marginText, unitCostText)
// Route /warehouse/reports/gross-profit, /warehouse/reports/supplier-purchases trong StoreShell; VPageScaffold web fullWidth.
// Thanh kỳ + sheet "Chọn kỳ" dùng chung report.js (đợt 4). Mẫu kỳ Tháng 11/2026 — kỳ mà "Xem báo cáo lãi gộp" của SCR-077 mở tới.
import { mobileSwitch, mobileTabPage, REPORT_TABS } from './ds.js';
import { adaptiveSheet, appBar, badge, button, esc, icon, invDenied, invEmpty, invLoading, kvRow, listRow, scaffold, segmented, table } from './ds.js';
import { byId, formatQuantity, money } from './data.js';
import { signedMoney, groupPlain } from './costing.js';
import { LAST_MONTH, periodBar } from './report.js';

// ---------------------------------------------------------------- hàm thuần (reports_rules.dart)
/** marginText: null → "—"; 35.2 → "35,2%". */
export const marginText = (pct) => (pct == null ? '—' : `${pct.toFixed(1).replace('.', ',')}%`);
/** unitCostText: "103.000 đ" · "93,64 đ" (tối đa 2 chữ số lẻ). */
export function unitCostText(v) {
  const r = Math.round(v * 100) / 100; const whole = Math.trunc(r); const cents = Math.round(Math.abs(r - whole) * 100);
  return cents === 0 ? `${groupPlain(whole)} đ` : `${groupPlain(whole)},${String(cents).padStart(2, '0').replace(/0$/, '')} đ`;
}
/** signedMoneyNoSpace: D3 — "+4.569.500đ", "−368.000đ", "0đ". */
const signedMoneyNoSpace = (v) => (v === 0 ? '0đ' : `${v > 0 ? '+' : '−'}${groupPlain(Math.abs(v))}đ`);
/** rebateText: > 0 → "−x đ"; không → "—". */
export const rebateText = (v) => (v > 0 ? signedMoney(-v) : '—');

// ---------------------------------------------------------------- dữ liệu mẫu lãi gộp tháng 11/2026
/** [id, sl bán, giá bán, sl trả, giá vốn lúc bán / đvt, điều chỉnh (lần tính 11/2026), chiết khấu NCC phần giá vốn]. */
const GP_RAW = [['nob', 29, 260000, 1, 184000, 31000, 0], ['amx', 33, 135000, 0, 95500, 0, 120000], ['enro', 6, 95000, 0, 61000, 0, 0],
  ['oxy', 20, 72000, 0, 48000, 0, 0], ['fro', 6, 185000, 0, 128000, 9000, 0], ['rc', 5, 420000, 0, 342000, -10000, 0]];
export const GP_ROWS = GP_RAW.map(([id, q, price, ret, cost, adj, rebate]) => {
  const p = byId(id);
  const revenue = q * price; const deduction = ret * price; const net = revenue - deduction;
  const cogsAtSale = (q - ret) * cost; const cogsAfter = cogsAtSale + adj - rebate; const gp = net - cogsAfter;
  return { id, name: p.name, code: p.code, uom: p.uom, revenue, deduction, net, cogsAtSale, adj, rebate, cogsAfter, gp, margin: net ? Math.round(gp / net * 1000) / 10 : null };
});
const LOSS = 2 * 184000; // Kiểm kê thiếu 2 hộp Nobivac (KK-261115-01)
const gsum = (f) => GP_ROWS.reduce((s, r) => s + f(r), 0);
export const GP_TOTALS = { net: gsum((r) => r.net), cogs: gsum((r) => r.cogsAfter), gp: gsum((r) => r.gp), loss: LOSS, after: gsum((r) => r.gp) - LOSS };
/** Đơn hoàn tất tháng 11: [mã, ngày, [[id, sl]…], có giá tạm]. */
const ORDERS = [['DH-261103-0012', '03/11/2026', [['nob', 6]], true], ['DH-261105-0018', '05/11/2026', [['amx', 12]], false], ['DH-261108-0022', '08/11/2026', [['enro', 6], ['oxy', 8]], false],
  ['DH-261112-0031', '12/11/2026', [['nob', 10]], true], ['DH-261114-0026', '14/11/2026', [['amx', 9]], false], ['DH-261118-0035', '18/11/2026', [['oxy', 12], ['fro', 6]], false],
  ['DH-261121-0040', '21/11/2026', [['amx', 9]], false], ['DH-261125-0047', '25/11/2026', [['nob', 13]], true], ['DH-261127-0051', '27/11/2026', [['rc', 5]], false], ['DH-261130-0058', '30/11/2026', [['amx', 3]], false]];
export const ORDER_ROWS = ORDERS.map(([code, date, lines, prov]) => {
  const revenue = lines.reduce((s, [id, q]) => s + q * GP_RAW.find((x) => x[0] === id)[2], 0);
  const cogs = lines.reduce((s, [id, q]) => s + q * GP_RAW.find((x) => x[0] === id)[4], 0);
  return { code, date, revenue, cogs, gp: revenue - cogs, margin: Math.round((revenue - cogs) / revenue * 1000) / 10, prov };
});

// ---------------------------------------------------------------- khung
const back = (label) => `<button type="button" class="t7-appbar__back" aria-label="${esc(label)}">${icon('arrowLeft')}</button>`;
function page(v, { title, body }) {
  const wide = v.width >= 1024;
  const html = scaffold({ appbar: appBar(title, { leading: back('Quay về Kho') }), body, placeWidth: wide ? 1120 : v.width, windowWidth: v.width });
  return wide ? html.replace(/max-width:[0-9]+px/g, '') : html;
}
const scroll = (inner) => `<div class="t7-scroll t7-pad16">${inner}</div>`;
const center = (inner) => `<div class="t7-scroll t7-pad16 t7-vcenter">${inner}</div>`;
const gap = (h) => `<i class="t7-gap" style="height:${h}px"></i>`;
const num = (t, bold = false) => `<span class="t7-mono${bold ? ' t7rp-b' : ''}">${esc(t)}</span>`;
const productCell = (name, sub) => `<div class="t7-cellname"><b>${esc(name)}</b>${sub ? `<small>${esc(sub)}</small>` : ''}</div>`;
/** VCard đệm 0 chứa các VKeyValueRow (emphasized → nhãn w600). */
const totalsCard = (rows) => `<div class="t7-card t7pf-totals">${rows.map(([l, v, em]) => kvRow(l, v, { mono: true, strong: em })).join('')}</div>`;

// ---------------------------------------------------------------- Lãi gộp
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Phép tính" — CSS .t7gpm): dải trắng trên nút kỳ viên + "khoảng ngày · đến 01/12", phân đoạn Theo sản phẩm | Theo đơn.
 * Thẻ đầu số lớn xanh (Theo sản phẩm: Lãi sau hao hụt; Theo đơn: Lãi gộp) + phép tính Doanh thu (thuần) · − Giá vốn · = Lãi gộp [tỷ lệ] · − Hao hụt / huỷ (chỉ theo sản phẩm).
 * Nhóm iOS: sản phẩm (tên; DT / GV hai dòng mono | lãi xanh + tỷ lệ ›) hoặc đơn (mã mono + "Giá tạm"; ngày · DT · GV | lãi + tỷ lệ ›). Không có đơn → khối rỗng dưới dải trên.
 */
function mobileGrossProfit(state) {
  const isProduct = state !== 'order';
  const top = `<div class="t7gpm-top"><div class="t7gpm-prow"><button type="button" class="t7gpm-period">${icon('calendar')}<span>Tháng 11/2026</span>${icon('chevronDown')}</button><span class="t7gpm-asof">01/11 – 30/11/2026 · đến 01/12</span></div>
    <div class="t7gpm-seg" role="tablist"><button type="button" role="tab" aria-selected="${isProduct}"${isProduct ? ' class="is-on"' : ''}>Theo sản phẩm</button><button type="button" role="tab" aria-selected="${!isProduct}"${isProduct ? '' : ' class="is-on"'}>Theo đơn</button></div></div>`;
  const pageOf = (inner) => `<div class="t7-page t7gpm">${appBar('Báo cáo', { leading: back('Quay về Kho') })}${mobileSwitch(REPORT_TABS, 1)}${top}<div class="t7-scroll t7gpm-scroll">${inner}</div></div>`;
  if (state === 'empty') return pageOf(`<div class="t7gpm-empty">${invEmpty({ title: 'Chưa có đơn bán trong kỳ', desc: 'Đổi khoảng ngày để xem dữ liệu khác.', fill: false })}</div>`);
  const hero = (label, big, rows, neg = false) => `<div class="t7gpm-hero"><small>${label}</small><b class="t7-mono${neg ? ' is-neg' : ''}">${big}</b><dl class="t7gpm-calc">${rows.map(([k, val, sum]) => `<div${sum ? ' class="is-sum"' : ''}><dt>${k}</dt><dd class="t7-mono">${val}</dd></div>`).join('')}</dl></div>`;
  const pct = (gp, net) => `<span class="t7gpm-pct">${marginText(Math.round(gp / net * 1000) / 10)}</span>`;
  const sec = (t, n) => `<h3 class="t7gpm-sec">${t} <span>${n}</span></h3>`;
  const row = (title, subs, gp, margin) => `<li role="button"><div class="t7gpm-t">${title}${subs.map((x) => `<span class="t7-mono">${x}</span>`).join('')}</div><div class="t7gpm-n"><b class="t7-mono${gp < 0 ? ' is-neg' : ''}">${signedMoneyNoSpace(gp)}</b><small class="t7-mono">${marginText(margin)}</small></div>${icon('chevronRight')}</li>`;
  if (isProduct) {
    const T = GP_TOTALS;
    return pageOf(`${hero('Lãi sau hao hụt', signedMoneyNoSpace(T.after), [['Doanh thu thuần', money(T.net)], ['− Giá vốn', money(T.cogs)], [`= Lãi gộp ${pct(T.gp, T.net)}`, signedMoneyNoSpace(T.gp), true], ['− Hao hụt / huỷ', money(T.loss)]], T.after < 0)}
      ${sec('Theo sản phẩm', GP_ROWS.length)}<ul class="t7gpm-group">${GP_ROWS.map((r) => row(`<b>${esc(r.name)}</b>`, [`DT ${money(r.net)}`, `GV ${money(r.cogsAfter)}`], r.gp, r.margin)).join('')}</ul>`);
  }
  const t = { r: ORDER_ROWS.reduce((x, o) => x + o.revenue, 0), c: ORDER_ROWS.reduce((x, o) => x + o.cogs, 0) };
  const prov = badge('Giá tạm', { tone: 'warning' });
  return pageOf(`${hero('Lãi gộp', signedMoneyNoSpace(t.r - t.c), [['Doanh thu', money(t.r)], ['− Giá vốn', money(t.c)], [`= Lãi gộp ${pct(t.r - t.c, t.r)}`, signedMoneyNoSpace(t.r - t.c), true]], (t.r - t.c) < 0)}
    ${sec('Theo đơn', ORDER_ROWS.length)}<ul class="t7gpm-group">${ORDER_ROWS.map((o) => row(`<b class="t7gpm-order"><span class="t7-mono">${o.code}</span>${o.prov ? prov : ''}</b>`, [`${o.date.slice(0, 5)} · DT ${money(o.revenue)}`, `GV ${money(o.cogs)}`], o.gp, o.margin)).join('')}</ul>
    <p class="t7gpm-foot">Điều chỉnh giá vốn không chia xuống từng đơn.</p>`);
}
/** state: product | order | empty | loading | error | denied (+ product-sheet / period-sheet ở main.js) */
export function grossProfitPage(state, v) {
  const wide = v.width >= 1024;
  const title = 'Lãi gộp';
  const isProduct = state !== 'order';
  if (!wide && ['product', 'order', 'empty'].includes(state)) return mobileGrossProfit(state);
  if (!wide) return mobileTabPage('Báo cáo', mobileSwitch(REPORT_TABS, 1), state === 'loading' ? scroll(invLoading(['row', 'row', 'row'])) : center(invEmpty({ title: 'Không tải được báo cáo lãi gộp.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })));
  const seg = segmented(['Theo sản phẩm', 'Theo đơn'], isProduct ? 0 : 1);
  const bar = periodBar(LAST_MONTH, { asOf: state === 'loading' || state === 'error' ? null : '01/12/2026 · 09:41' });
  const head = wide ? bar.replace('<div class="t7-start">', '<div class="t7pf-barrow">').replace(/(<\/button>)(<\/div>)/, `$1<div class="t7pf-seg">${seg}</div>$2`) : `${bar}${gap(12)}${seg}`;
  let content;
  if (state === 'loading') content = invLoading(['row', 'row', 'row']);
  else if (state === 'error') content = invEmpty({ title: 'Không tải được báo cáo lãi gộp.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false });
  else if (state === 'empty') content = invEmpty({ title: 'Chưa có đơn bán trong kỳ', desc: 'Đổi khoảng ngày để xem dữ liệu khác.', fill: false });
  else if (isProduct) {
    const T = GP_TOTALS;
    const totals = totalsCard([['Doanh thu thuần', money(T.net)], ['Giá vốn', money(T.cogs)], ['Lãi gộp', signedMoney(T.gp), true], ['Hao hụt / huỷ', money(T.loss)], ['Lãi sau hao hụt', signedMoney(T.after), true]]);
    const list = wide
      ? table([{ label: 'Sản phẩm' }, { label: 'Doanh thu thuần', numeric: true }, { label: 'Giá vốn lúc bán', numeric: true }, { label: 'Điều chỉnh', numeric: true }, { label: 'Chiết khấu NCC', numeric: true }, { label: 'Giá vốn sau điều chỉnh', numeric: true }, { label: 'Lãi gộp', numeric: true }, { label: 'Tỷ lệ', numeric: true }],
        GP_ROWS.map((r) => [productCell(r.name, `${r.code} · ${r.uom}`), num(money(r.net)), num(money(r.cogsAtSale)), num(signedMoney(r.adj)), num(rebateText(r.rebate)), num(money(r.cogsAfter)), num(signedMoney(r.gp), true), num(marginText(r.margin))]), { cls: 't7-table--click' })
      : `<div class="t7-stack8">${GP_ROWS.map((r) => listRow({ title: r.name, subtitle: `DT ${money(r.net)} · GV ${money(r.cogsAfter)}\nLãi ${signedMoney(r.gp)} · ${marginText(r.margin)}`, cls: 't7pf-2line' })).join('')}</div>`;
    content = `${totals}${gap(12)}${list}`;
  } else {
    const t = { r: ORDER_ROWS.reduce((s, o) => s + o.revenue, 0), c: ORDER_ROWS.reduce((s, o) => s + o.cogs, 0) };
    const totals = totalsCard([['Doanh thu', money(t.r)], ['Giá vốn', money(t.c)], ['Lãi gộp', signedMoney(t.r - t.c), true]]);
    const prov = badge('Giá tạm', { tone: 'warning' });
    const list = wide
      ? table([{ label: 'Đơn' }, { label: 'Ngày' }, { label: 'Doanh thu', numeric: true }, { label: 'Giá vốn lúc bán', numeric: true }, { label: 'Lãi gộp', numeric: true }, { label: 'Tỷ lệ', numeric: true }],
        ORDER_ROWS.map((o) => [`<span class="t7pf-order"><span class="t7-mono">${o.code}</span>${o.prov ? prov : ''}</span>`, num(o.date), num(money(o.revenue)), num(money(o.cogs)), num(signedMoney(o.gp), true), num(marginText(o.margin))]), { cls: 't7-table--click' })
      : `<div class="t7-stack8">${ORDER_ROWS.map((o) => listRow({ title: o.code, subtitle: `${o.date} · DT ${money(o.revenue)} · GV ${money(o.cogs)}`, trailing: `<span class="t7rp-delta"><b class="t7-mono">${esc(signedMoney(o.gp))}</b>${o.prov ? `<i class="t7-gap" style="height:2px"></i>${prov}` : ''}</span>` })).join('')}</div>`;
    content = `${totals}${gap(12)}${list}${gap(12)}<p class="t7rp-note">Điều chỉnh giá vốn không chia xuống từng đơn.</p>`;
  }
  return page(v, { title, body: scroll(`${head}${gap(12)}${content}`) });
}
/** Sheet chi tiết lãi gộp một sản phẩm: 9 dòng số + "Đóng". Thân sheet không đệm (gross_profit_product_sheet.dart) — vẽ đúng như vậy. */
export function grossProfitSheet(w, id = 'amx') {
  const r = GP_ROWS.find((x) => x.id === id);
  const rows = [['Doanh thu', money(r.revenue)], ['Giảm trừ (trả / huỷ)', money(r.deduction)], ['Doanh thu thuần', money(r.net)], ['Giá vốn lúc bán', money(r.cogsAtSale)], ['Điều chỉnh', signedMoney(r.adj)],
    ['Chiết khấu NCC', rebateText(r.rebate)], ['Giá vốn sau điều chỉnh', money(r.cogsAfter)], ['Lãi gộp', signedMoney(r.gp), true], ['Tỷ lệ', marginText(r.margin)]];
  return adaptiveSheet(w, `<div class="t7pf-sheet">${rows.map(([l, v, em]) => kvRow(l, v, { mono: true, strong: em })).join('')}${gap(16)}${button('Đóng', { variant: 'secondary', full: true })}</div>`, { title: r.name });
}

// ---------------------------------------------------------------- Nhập hàng theo NCC (tháng 11/2026)
/**
 * SupplierPurchaseRow + sản phẩm. Rà luồng 2026-12-06 (người dùng chốt): tính lại từ đúng 4 phiếu tháng 11 trong danh sách Phiếu nhận —
 * Dòng khớp biến động tồn (Frontline +24 ngày 20/11, Oxytetracycline +31 ngày 24/11, Whiskas +96 ngày 15/11); hàng không theo lô không tính lô.
 * PN-261128-02 Minh Dũng 7.460.000 · PN-261124-01 Phương Nam 1.488.000 · PN-261120-03 An Việt 4.662.000 · PN-261115-01 Mua lẻ 1.392.000 (tổng 15.002.000, 4 phiếu).
 */
export const PURCHASES = (() => {
  const mk = (name, receipts, lines, freight, trade, rebate) => {
    const purchase = lines.reduce((s, l) => s + l.paid * l.price, 0);
    const products = lines.map((l) => { const p = byId(l.id); const pv = l.paid * l.price; const landed = Math.round(pv + (freight - trade) * pv / purchase);
      return { name: p.name, code: p.code, uom: p.uom, paid: l.paid, free: l.free || 0, purchase: pv, landed, unit: landed / (l.paid + (l.free || 0)) }; });
    return { name, receipts, purchase, freight, trade, landed: purchase + freight - trade, rebate, products };
  };
  return [
    mk('Đại lý Thuốc thú y Minh Dũng', 1, [{ id: 'nob', paid: 30, price: 188000 }, { id: 'fro', paid: 14, price: 130000 }], 0, 0, 0),
    mk('Công ty TNHH Thú y An Việt', 1, [{ id: 'fro', paid: 24, price: 128000 }, { id: 'amx', paid: 17, price: 92000 }], 26000, 0, 0),
    mk('Công ty CP Dược thú y Phương Nam', 1, [{ id: 'oxy', paid: 31, price: 48000 }], 0, 0, 176700),
    mk('Mua lẻ / khác', 1, [{ id: 'wk', paid: 96, price: 14500 }], 0, 0, 0),
  ];
})();
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Phép tính" — cùng khung Lãi gộp .t7gpm + .t7spm): dải trên nút kỳ viên + "khoảng ngày · đến 01/12";
 * thẻ số lớn "Tổng giá gốc · n phiếu" + phép tính Tiền mua · + Chi phí thu mua · − Chiết khấu thương mại · = Giá gốc;
 * nhóm iOS nhà cung cấp: tên, "n phiếu (· Chiết khấu đạt mốc x)" | giá gốc ›. Chưa nhập → khối rỗng dưới dải trên.
 */
function mobileSupplierPurchase(state) {
  const top = `<div class="t7gpm-top"><div class="t7gpm-prow"><button type="button" class="t7gpm-period">${icon('calendar')}<span>Tháng 11/2026</span>${icon('chevronDown')}</button><span class="t7gpm-asof">01/11 – 30/11/2026 · đến 01/12</span></div></div>`;
  const pageOf = (inner) => `<div class="t7-page t7gpm t7spm">${appBar('Báo cáo', { leading: back('Quay về Kho') })}${mobileSwitch(REPORT_TABS, 2)}${top}<div class="t7-scroll t7gpm-scroll">${inner}</div></div>`;
  if (state === 'empty') return pageOf(`<div class="t7gpm-empty">${invEmpty({ title: 'Chưa nhập hàng trong kỳ', desc: 'Đổi khoảng ngày để xem dữ liệu khác.', fill: false })}</div>`);
  const sum = (f) => PURCHASES.reduce((t, x) => t + f(x), 0);
  const T = { purchase: sum((x) => x.purchase), freight: sum((x) => x.freight), trade: sum((x) => x.trade), landed: sum((x) => x.landed), receipts: sum((x) => x.receipts) };
  const calc = [['Tiền mua', T.purchase], ['+ Chi phí thu mua', T.freight], ['− Chiết khấu thương mại', T.trade], ['= Giá gốc', T.landed, true]];
  const hero = `<div class="t7gpm-hero"><small>Tổng giá gốc · ${T.receipts} phiếu</small><b class="t7-mono">${money(T.landed)}</b><dl class="t7gpm-calc">${calc.map(([k, val, em]) => `<div${em ? ' class="is-sum"' : ''}><dt>${k}</dt><dd class="t7-mono">${money(val)}</dd></div>`).join('')}</dl></div>`;
  const rows = PURCHASES.map((x) => `<li role="button"><div class="t7gpm-t"><b>${esc(x.name)}</b><span>${x.receipts} phiếu${x.rebate > 0 ? ` · Chiết khấu đạt mốc <span class="t7-mono">${money(x.rebate)}</span>` : ''}</span></div><div class="t7gpm-n"><b class="t7-mono">${money(x.landed)}</b></div>${icon('chevronRight')}</li>`).join('');
  return pageOf(`${hero}<h3 class="t7gpm-sec">Nhà cung cấp <span>${PURCHASES.length}</span></h3><ul class="t7gpm-group">${rows}</ul>`);
}
/** state: list | empty | loading | error | denied (+ supplier-sheet / period-sheet ở main.js) */
export function supplierPurchasePage(state, v) {
  const wide = v.width >= 1024;
  const title = 'Nhập hàng theo NCC';
  if (!wide && (state === 'list' || state === 'empty')) return mobileSupplierPurchase(state);
  if (!wide) return mobileTabPage('Báo cáo', mobileSwitch(REPORT_TABS, 2), state === 'loading' ? scroll(invLoading(['row', 'row', 'row'])) : center(invEmpty({ title: 'Không tải được báo cáo nhập hàng theo NCC.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })));
  const bar = periodBar(LAST_MONTH, { asOf: state === 'loading' || state === 'error' ? null : '01/12/2026 · 09:41' });
  let content;
  if (state === 'loading') content = invLoading(['row', 'row', 'row']);
  else if (state === 'error') content = invEmpty({ title: 'Không tải được báo cáo nhập hàng theo NCC.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false });
  else if (state === 'empty') content = invEmpty({ title: 'Chưa nhập hàng trong kỳ', desc: 'Đổi khoảng ngày để xem dữ liệu khác.', fill: false });
  else {
    const total = PURCHASES.reduce((s, x) => s + x.landed, 0);
    const list = wide
      ? table([{ label: 'Nhà cung cấp' }, { label: 'Số phiếu', numeric: true }, { label: 'Tiền mua', numeric: true }, { label: 'Chi phí thu mua', numeric: true }, { label: 'Chiết khấu thương mại', numeric: true }, { label: 'Giá gốc', numeric: true }, { label: 'Chiết khấu đạt mốc', numeric: true }],
        PURCHASES.map((s) => [`<b class="t7sp-name">${esc(s.name)}</b>`, num(String(s.receipts)), num(money(s.purchase)), num(money(s.freight)), num(money(s.trade)), num(money(s.landed), true), num(s.rebate > 0 ? money(s.rebate) : '—')]), { cls: 't7-table--click' })
      : `<div class="t7-stack8">${PURCHASES.map((s) => listRow({ title: s.name, subtitle: `Giá gốc ${money(s.landed)}`, trailing: `<span class="t7pf-c2">${s.receipts} phiếu</span>` })).join('')}</div>`;
    content = `<p class="t7rp-total">Tổng giá gốc <b class="t7-mono">${esc(money(total))}</b></p>${gap(12)}${list}`;
  }
  return page(v, { title, body: scroll(`${bar}${gap(12)}${content}`) });
}
/** Sheet một NCC: (Chiết khấu đạt mốc) + sản phẩm nhập (web bảng, iPhone VListRow plain) + "Đóng". Thân sheet không đệm — Flutter đang vậy. */
export function supplierPurchaseSheet(w, idx = 0) {
  const s = PURCHASES[idx];
  const wide = w >= 1024;
  const list = wide
    ? table([{ label: 'Sản phẩm' }, { label: 'SL mua', numeric: true }, { label: 'SL tặng', numeric: true }, { label: 'Tiền mua', numeric: true }, { label: 'Giá gốc', numeric: true }, { label: 'Đơn giá gốc', numeric: true }],
      s.products.map((p) => [productCell(p.name, `${p.code} · ${p.uom}`), num(formatQuantity(p.paid)), num(formatQuantity(p.free)), num(money(p.purchase)), num(money(p.landed)), num(`${unitCostText(p.unit)}/${p.uom}`)]))
    : `<div class="t7-stack8">${s.products.map((p) => listRow({ title: p.name, subtitle: `Mua ${formatQuantity(p.paid)} · Tặng ${formatQuantity(p.free)} ${p.uom}`, below: `<small class="t7sp-c13">Đơn giá gốc ${esc(unitCostText(p.unit))}/${esc(p.uom)}</small>`, nav: false, trailing: `<b class="t7-mono t7rp-tq">${esc(money(p.landed))}</b>` })).join('')}</div>`;
  const reb = s.rebate > 0 ? `${kvRow('Chiết khấu đạt mốc', money(s.rebate), { mono: true })}${gap(8)}` : '';
  return adaptiveSheet(w, `<div class="t7pf-sheet">${reb}${list}${gap(16)}${button('Đóng', { variant: 'secondary', full: true })}</div>`, { title: s.name });
}
