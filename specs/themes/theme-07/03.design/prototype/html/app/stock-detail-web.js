// SCR-003 Chi tiết tồn — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (phương án 1 "Hộp 900 trên bảng Tồn kho", kiểu chi tiết đơn T5).
// Mở từ dòng bảng ở tab Tồn kho của trang Kho web (stock-web.js). iPhone giữ stock.js.
import { button, esc, icon, skeleton } from './ds.js';
import { IND, asOfDot, byId, indicatorsOf, money, primaryIndicator, qty } from './data.js';
import { webStockListPage } from './stock-web.js';
import { VERSIONS, groupPlain, methodCopy, signedMoney } from './costing.js';
import { COMPARE, STATUS, SUPPLIERS, formatProgramQuantity, prog } from './supplier.js';

const lotTone = (l) => (l.expired ? 'danger' : l.near ? 'warning' : '');
const lotPill = (l) => (l.expired ? '<em class="t7hw-pill t7hw-pill--danger">Hết hạn</em>' : l.near ? `<em class="t7hw-pill t7hw-pill--warning">Cận hạn · còn ${l.days} ngày</em>` : '<span class="t7sw-muted">—</span>');
const sortLots = (p) => p.lots.slice().sort((a, b) => (a.expired ? -1 : 0) - (b.expired ? -1 : 0) || (a.near ? -1 : 0) - (b.near ? -1 : 0));

/** "Sửa ngưỡng" / "Đặt ngưỡng" mở tab Chính sách tồn với hộp sửa ngưỡng của sản phẩm (policy-web.js webThresholdSingle) — web chỉ sửa ngưỡng ở đó. */
function stats(p, { staff = false } = {}) {
  const k = primaryIndicator(indicatorsOf(p));
  return `<div class="t7sd-stats">
    <div class="t7sd-stat t7sd-stat--main"><span>Khả dụng</span><b class="t7-mono${p.available === 0 ? ' is-danger' : ''}">${esc(qty(p.available, p.uom))}</b>${k && IND[k].tone ? `<em class="t7hw-pill t7hw-pill--${IND[k].tone}">${esc(IND[k].label)}</em>` : ''}</div>
    <div class="t7sd-stat"><span>Tồn vật lý</span><b class="t7-mono">${esc(qty(p.physical, p.uom))}</b>${p.expiredQty ? `<small>${esc(qty(p.expiredQty, p.uom))} hết hạn, không bán được</small>` : ''}</div>
    ${`<div class="t7sd-stat"><span>Ngưỡng / mục tiêu</span><b class="t7-mono">${p.threshold == null ? '—' : `${p.threshold} / ${p.target}`}</b>${staff ? '' : `<a class="t7hw-link">${p.threshold == null ? 'Đặt ngưỡng' : 'Sửa ngưỡng'}</a>`}</div>`}
  </div>`;
}
function lotsTable(p) {
  if (!p.lotTracked) return '<p class="t7sd-note">Sản phẩm không quản lý theo lô.</p>';
  return `<table class="t7sw-table t7sd-lots"><thead><tr><th>Lô</th><th>HSD</th><th class="is-num">Tồn</th><th>Tình trạng</th><th></th></tr></thead><tbody>${sortLots(p).map((l) => `<tr><td><b>Lô ${esc(l.code)}</b></td><td><span class="t7-mono t7sd-hsd t7sd-hsd--${lotTone(l)}">${esc(l.expiry)}</span></td><td class="is-num"><span class="t7-mono">${esc(qty(l.physical, p.uom))}</span></td><td>${lotPill(l)}</td><td class="is-num">${l.expired ? button('Điều chỉnh', { variant: 'secondary', size: 'small' }) : ''}</td></tr>`).join('')}</tbody></table>`;
}
function cost(p) {
  const c = p.cost;
  const unit = (n) => `${money(n)}/${p.uom}`;
  return `<dl class="t7sd-kv"><dt>Giá vốn chính thức</dt><dd${c.provisional ? ' class="t7sd-muted"' : ' class="t7-mono"'}>${c.provisional || c.official == null ? 'Chưa công bố' : esc(unit(c.official))}</dd>
    <dt>Bình quân liên hoàn</dt><dd class="t7-mono">${esc(unit(c.moving))}</dd><dt>Giá trị tồn (sổ)</dt><dd class="t7-mono">${esc(money(c.ledger))}</dd></dl>
    <p class="t7sd-note">Phương pháp: ${c.method === 'PERIODIC' ? 'Bình quân cuối kỳ' : 'Bình quân liên hoàn'}${c.provisional ? '. Xuất kho đang dùng giá tạm (bình quân liên hoàn).' : ''}</p>`;
}
const source = (p) => `<dl class="t7sd-kv"><dt>Dữ liệu đến</dt><dd class="t7-mono">${esc(asOfDot())}</dd><dt>${esc(p.movement.label)} gần nhất</dt><dd class="t7-mono">${esc(p.movement.date)} · ${p.movement.delta > 0 ? '+' : ''}${esc(qty(p.movement.delta, p.uom))}</dd></dl>`;
const expiredBanner = (p) => (p.expiredQty ? `<div class="t7sd-alert">${icon('error')}<span><b>Có lô hết hạn.</b> ${esc(qty(p.expiredQty, p.uom))} không đủ điều kiện bán.</span>${button('Điều chỉnh lô hết hạn', { variant: 'secondary', size: 'small' })}</div>` : '');
const titleBlock = (p) => `<div class="t7sd-title"><h2>${esc(p.name)}</h2><small>${esc(p.code)} · ${esc(p.uom)}${p.lotTracked ? ' · theo lô' : ''}</small></div>`;

// ---------------------------------------------------------------- hộp 900 trên bảng Tồn kho (chốt PA1)
const shellDialog = (label, head, body, foot = '') => `<div class="sh-scrim sh-scrim--dialog"><section class="t7sd-dialog" role="dialog" aria-modal="true" aria-label="${esc(label)}">
    <header class="t7sd-dialog__h">${head}<button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t7sd-dialog__b">${body}</div>${foot ? `<footer class="t7sd-dialog__f">${foot}</footer>` : ''}</section></div>`;
const center = (ic, tone, title, desc, action) => `<div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(title)}</b><p>${esc(desc)}</p>${action}</div>`;

const PRODUCT = { lots: 'nob', expired: 'tylo', 'no-threshold': 'oxy', out: 'enro', normal: 'rc', staff: 'tylo', stale: 'nob', loading: 'nob', error: 'nob', denied: 'nob' };

/**
 * SCR-003 web: hộp 900 trên bảng Tồn kho (tab Tồn kho của trang Kho). Trả { page, overlay }.
 * state: lots | expired | no-threshold | out | normal | staff | stale | loading | error | denied
 * Không có sheet lô / nguồn trên web: HSD, số ngày còn lại, nút điều chỉnh nằm ngay trong bảng lô; nguồn cập nhật là thẻ trong hộp.
 */
export function webStockDetail(state, { product = null } = {}) {
  const p = byId(product || PRODUCT[state] || 'nob');
  const page = webStockListPage('loaded', { staff: state === 'staff' });
  if (state === 'denied') return { page, overlay: shellDialog('Chi tiết tồn kho', '<div class="t7sd-title"><h2>Chi tiết tồn kho</h2></div>', center('lock', '', 'Bạn chưa có quyền xem tồn kho', 'Bạn chưa được cấp quyền xem tồn kho. Liên hệ chủ cửa hàng nếu cần.', button('Về Kho', { variant: 'secondary' }))) };
  if (state === 'error') return { page, overlay: shellDialog(p.name, titleBlock(p), center('error', 'danger', 'Không thể tải chi tiết tồn kho', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', button('Thử lại', { variant: 'secondary' }))) };
  if (state === 'loading') {
    const sk = (h, w = '100%') => skeleton(h, { radius: 12, w });
    return { page, overlay: shellDialog(p.name, titleBlock(p), `<div class="t7sd-stats">${sk(96)}${sk(96)}${sk(96)}</div>${sk(160)}<div class="t7sd-2">${sk(120)}${sk(120)}</div>`) };
  }
  const staff = state === 'staff';
  const stale = state === 'stale' ? `<div class="t7sw-stale">${icon('alert')}<span><b>Dữ liệu có thể đã cũ.</b> Dữ liệu đến ${esc(asOfDot())}. Hãy làm mới trước khi sử dụng.</span>${button('Làm mới', { variant: 'secondary', size: 'small' })}</div>` : '';
  const body = `${stale}${stats(p, { staff })}${expiredBanner(p)}
      <h3>Lô và hạn dùng</h3>${lotsTable(p)}
      <div class="t7sd-2">${staff ? '' : `<section><h3>Giá vốn</h3>${cost(p)}</section>`}<section><h3>Nguồn cập nhật</h3>${source(p)}</section></div>`;
  const foot = `${staff ? '' : button('Lịch sử giá vốn', { variant: 'tertiary' })}<span class="t7-grow"></span>${button('So sánh nhà cung cấp', { variant: 'secondary' })}${button('Xem thẻ kho', { variant: 'secondary' })}`;
  return { page, overlay: shellDialog(p.name, titleBlock(p), body, foot) };
}


/**
 * Hộp "Lịch sử giá vốn" web (chốt Impeccable Live 2026-12-02, PA1 "Bảng so sánh"): mở từ chân hộp Chi tiết tồn, hộp 640 đè lên.
 * Đầu: tên SP · mã · "giá vốn chính thức theo <đvt>". Bảng Ngày công bố · Lần tính (Chốt kỳ / Cập nhật giữa kỳ + kỳ, mã nhỏ) · Giá vốn / đvt
 * (dòng đang dùng nền xanh nhạt + nhãn "Đang dùng") · Thay đổi so với lần trước (+đ và %; lần cũ nhất "Lần đầu công bố") · ›; bấm dòng mở
 * lần tính đã công bố (🆕 — Flutter chỉ liệt kê). Câu ⓘ phương pháp. Chân "Đóng" canh phải. state: list | empty | loading | error.
 */
export function webCostVersionsDialog(state, product) {
  const p = product;
  const head = `<header class="t7pa-h"><div><h2>Lịch sử giá vốn</h2><p>${esc(p.name)} · ${esc(p.code)} · giá vốn chính thức theo ${esc(p.uom)}</p></div><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>`;
  const cols = `<thead><tr><th>Ngày công bố</th><th>Lần tính</th><th class="is-num">Giá vốn / ${esc(p.uom)}</th><th class="is-num">Thay đổi</th><th></th></tr></thead>`;
  let body;
  if (state === 'loading') {
    const sk = `<tr><td>${skeleton(14, { radius: 4, w: '80px' })}</td><td>${skeleton(14, { radius: 4, w: '140px' })}</td><td class="is-num">${skeleton(14, { radius: 4, w: '90px' })}</td><td class="is-num">${skeleton(14, { radius: 4, w: '70px' })}</td><td></td></tr>`;
    body = `<table class="t7sw-table t7cv-table">${cols}<tbody>${sk.repeat(3)}</tbody></table>`;
  } else if (state === 'error') {
    body = `<div class="t7sw-none"><b>Không tải được lịch sử giá vốn</b><span>Kiểm tra kết nối rồi thử lại.</span>${button('Thử lại', { variant: 'secondary' })}</div>`;
  } else if (state === 'empty') {
    body = `<div class="t7sw-none"><b>Chưa có giá vốn chính thức</b><span>Sản phẩm đang dùng giá tạm theo ${esc(methodCopy(p.cost.method)[0].toLowerCase())} cho tới lần công bố đầu tiên.</span></div>`;
  } else {
    const num = (s) => Number(s.replace(/\D/g, ''));
    const rows = VERSIONS.map(([c, , d, code], i) => {
      const [, yymm, k] = code.match(/GV-(\d{4})-([CG])/);
      const run = `${k === 'C' ? 'Chốt kỳ' : 'Cập nhật giữa kỳ'} ${yymm.slice(2)}/20${yymm.slice(0, 2)}`;
      const prev = VERSIONS[i + 1];
      const diff = prev ? num(c) - num(prev[0]) : null;
      const change = diff == null ? '<span class="t7cv-first">Lần đầu công bố</span>'
        : `<span class="t7cv-delta"><b class="t7-mono">${signedMoney(diff)}</b><small>${diff >= 0 ? '+' : '−'}${(Math.abs(diff) / num(prev[0]) * 100).toFixed(1).replace('.', ',')}%</small></span>`;
      return `<tr${i === 0 ? ' class="is-current"' : ''}><td><span class="t7-mono">${d}</span></td><td><span class="t7cv-run"><b>${run}</b><small class="t7-mono">${code}</small></span></td><td class="is-num"><span class="t7cv-price"><b class="t7-mono">${c}</b>${i === 0 ? '<span class="t7-badge t7-badge--sm t7-badge--success">Đang dùng</span>' : ''}</span></td><td class="is-num">${change}</td><td><span class="t7cv-chev">${icon('chevronRight')}</span></td></tr>`;
    }).join('');
    body = `<table class="t7sw-table t7sw-table--click t7cv-table">${cols}<tbody>${rows}</tbody></table>
      <p class="t7cv-note">${icon('info')}Phương pháp ${esc(methodCopy(p.cost.method)[0])}. Bấm một dòng để xem lần tính đã công bố.</p>`;
  }
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t7pa t7pa--640" role="dialog" aria-modal="true" aria-label="Lịch sử giá vốn">${head}<div class="t7pa-b">${body}</div><footer class="t7pa-f t7pa-f--end">${button('Đóng', { variant: 'secondary' })}</footer></section></div>`;
}

/**
 * P5 So sánh nhà cung cấp — web (chốt Impeccable Live 2026-12-02, PA1 "Ngay trong hộp Chi tiết tồn"): bấm "So sánh nhà cung cấp" ở chân hộp 900
 * → cùng hộp đổi nội dung (không trang riêng, không hộp chồng). Đầu: "‹ Chi tiết tồn" + "So sánh nhà cung cấp" + "tên · mã · giá theo đvt" + ×.
 * Thẻ bảng Nhà cung cấp (+ "Rẻ nhất") · Giá gốc gần nhất (+ ngày) · Bình quân giá gốc (+ "+x% so với rẻ nhất" / "Thấp nhất") · Đã nhập
 * (mua + tặng, số lần) · Ưu đãi (chương trình + nhãn + tiến độ | "Đang có chương trình khác" + Xem chương trình | "Chưa có ưu đãi" + Thêm ưu đãi
 * → Tạo chương trình chọn sẵn NCC + SP); dòng "Mua lẻ / khác" nền xám. Câu ⓘ cách tính rẻ nhất. Chân "Đóng". state: default | empty | loading | error.
 */
export function webSupplierCompare(state) {
  const p = byId('nob');
  const page = webStockListPage('loaded');
  const head = `<div class="t7sd-title"><a class="t7cmp-back">${icon('chevronLeft')}Chi tiết tồn</a><h2>So sánh nhà cung cấp</h2><small>${esc(p.name)} · ${esc(p.code)} · giá theo ${esc(p.uom)}</small></div>`;
  const foot = `<span class="t7-grow"></span>${button('Đóng', { variant: 'secondary' })}`;
  const box = (body) => ({ page, overlay: shellDialog('So sánh nhà cung cấp', head, body, foot) });
  const cols = `<thead><tr><th>Nhà cung cấp</th><th class="is-num">Giá gốc gần nhất</th><th class="is-num">Bình quân giá gốc</th><th class="is-num">Đã nhập</th><th>Ưu đãi</th></tr></thead>`;
  if (state === 'loading') {
    const sk = `<tr><td>${skeleton(14, { radius: 4, w: '180px' })}</td>${[90, 90, 70].map((w) => `<td class="is-num">${skeleton(14, { radius: 4, w: `${w}px` })}</td>`).join('')}<td>${skeleton(14, { radius: 4, w: '160px' })}</td></tr>`;
    return box(`<div class="t7cmp-card"><table class="t7sw-table t7cmp-table">${cols}<tbody>${sk.repeat(4)}</tbody></table></div>`);
  }
  if (state === 'error') return box(center('error', 'danger', 'Không tải được so sánh', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' })));
  if (state === 'empty') return box(center('store', '', 'Chưa nhập sản phẩm này từ nhà cung cấp nào', 'So sánh sẽ có sau phiếu nhận đầu tiên.', ''));
  const min = Math.min(...COMPARE.filter((r) => !r.system).map((r) => r.avg));
  const pct = (x) => `+${((x - min) / min * 100).toFixed(1).replace('.', ',')}%`;
  const num = (b, s) => `<span class="t7cmp-num"><b class="t7-mono">${b}</b><small>${s}</small></span>`;
  const offer = (r) => {
    if (r.system) return '<span class="t7sw-muted">—</span>';
    if (r.program) {
      const x = prog(r.program);
      const bar = x.kind === 'REBATE' ? `<span class="t7cmp-prog"><i><b style="width:${Math.round(Math.min(1, x.progress / x.target) * 100)}%"></b></i><small class="t7-mono">${formatProgramQuantity(x.progress)} / ${formatProgramQuantity(x.target)} ${esc(x.uom)}</small></span>` : '';
      return `<span class="t7cmp-off"><span class="t7cmp-offt"><b>${esc(x.name)}</b><span class="t7-badge t7-badge--sm t7-badge--${STATUS[x.status][1]}">${STATUS[x.status][0]}</span></span>${bar}</span>`;
    }
    if (r.other) return `<span class="t7cmp-off"><small>Đang có chương trình khác: ${esc(prog(r.other).name)}</small><a class="t7hw-link">Xem chương trình</a></span>`;
    return `<span class="t7cmp-off"><small>Chưa có ưu đãi</small><a class="t7hw-link">${icon('plus')} Thêm ưu đãi</a></span>`;
  };
  const rows = COMPARE.map((r) => {
    const best = !r.system && r.avg === min;
    return `<tr${r.system ? ' class="is-muted"' : ''}><td><span class="t7cmp-name"><b>${esc(r.name || SUPPLIERS[r.id])}</b>${best ? '<span class="t7-badge t7-badge--sm t7-badge--success">Rẻ nhất</span>' : ''}</span></td>
      <td class="is-num">${num(`${groupPlain(r.last)} đ`, `<span class="t7-mono">${r.on}</span>`)}</td>
      <td class="is-num">${num(`${groupPlain(r.avg)} đ`, r.system ? '—' : best ? 'Thấp nhất' : `<span class="t7-mono">${pct(r.avg)}</span> so với rẻ nhất`)}</td>
      <td class="is-num">${num(`${formatProgramQuantity(r.paid)}${r.free ? ` + ${formatProgramQuantity(r.free)}` : ''} ${esc(p.uom)}`, `${r.n} lần nhập${r.free ? ' · có tặng' : ''}`)}</td>
      <td>${offer(r)}</td></tr>`;
  }).join('');
  return box(`<div class="t7cmp-card"><table class="t7sw-table t7cmp-table">${cols}<tbody>${rows}</tbody></table></div>
    <p class="t7cmp-note">${icon('info')}Rẻ nhất tính theo bình quân giá gốc các lần nhập. "Mua lẻ / khác" là hàng nhập không gắn nhà cung cấp.</p>`);
}
