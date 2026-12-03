// P3 Chi tiết chương trình — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Hai cột"). iPhone giữ supplier.js.
// Trang toàn màn "‹ Kho · Chương trình nhà cung cấp": tên + badge, dòng phụ NCC · Loại · từ ngày | nút ở đầu trang (Kết thúc chương trình đỏ viền; Sửa / Ghi nhận chiết khấu chính).
// Trái: Tiến độ (số lớn, thanh, banner đạt mốc, bảng phiếu nhập có dòng tổng Căn cứ chiết khấu) · Giá vốn dự kiến (ô Mua thêm | Đơn giá cạnh nhau) ·
// Chiết khấu đã ghi nhận · Bậc giảm giá (bảng) · Ưu đãi (Mua X tặng Y). Phải 360: Thông tin · Sản phẩm áp dụng. Nút ở đầu trang và bảng phiếu là thêm cho web.
import { badge, banner, button, esc, icon, skeleton } from './ds.js';
import { byId } from './data.js';
import { groupPlain } from './costing.js';
import { KIND_LONG, KIND_SHORT, STATUS, SUPPLIERS, formatPercent, formatProgramQuantity, prog, programSummary } from './supplier.js';

const DETAIL = { 'active-rebate': 'rcv-rebate', 'projected-short': 'rcv-rebate', reached: 'av-rebate', tier: 'md-tier', 'end-sheet': 'md-tier', bxgy: 'pn-bxgy', recorded: 'pn-rebate-q3', ended: 'av-tier-old', 'end-error': 'md-tier' };
const vnd = (v) => `${groupPlain(v)} đ`;
const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Chương trình nhà cung cấp</a>`;
const shell = (head, body) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap t7rn-wrap--wide">${head}${body}</div></div>`;
const card = (title, inner, right = '') => `<section class="t7hw-card t7pd-c"><header><h2>${esc(title)}</h2>${right}</header><div class="t7pd-cb">${inner}</div></section>`;
const dl = (rows) => `<dl class="t7cs-dl t7pd-dl">${rows.map(([k, v, m]) => `<dt>${esc(k)}</dt><dd${m ? ' class="t7-mono"' : ''}>${esc(v)}</dd>`).join('')}</dl>`;
const inp = (v, sfx) => `<span class="t7-input"><input type="text" value="${esc(v)}" class="t7-mono"><span class="t7-input__suffix">${esc(sfx)}</span></span>`;

function projected(p, extra) {
  const pr = byId(p.products[0]); const price = 342000; const base = p.receipts.reduce((s, r) => s + r[2], 0) + extra * price;
  const reach = p.progress + extra >= p.target; const est = Math.round(base * p.pct / 100);
  const avgNow = pr.cost.moving; const avgProj = Math.round((pr.physical * avgNow + extra * price - (reach ? est : 0)) / (pr.physical + extra));
  const note = reach ? `<p class="t7pd-ok">${icon('checkCircle')}Đạt mốc ${formatProgramQuantity(p.target)} ${esc(p.uom)} sau lần mua này</p>` : `<p class="t7pd-miss">Còn thiếu ${formatProgramQuantity(p.target - p.progress - extra)} ${esc(p.uom)} để đạt mốc</p>`;
  const rows = [...(reach ? [['Chiết khấu ước tính', vnd(est), 1]] : []), ['Bình quân hiện tại', `${vnd(avgNow)}/${p.uom}`, 1], ['Bình quân dự kiến', `${vnd(avgProj)}/${p.uom}`, 1]];
  return card('Giá vốn dự kiến', `<div class="t7pd-in"><label class="t7pd-f"><span class="t7-label">Mua thêm</span>${inp(extra, p.uom)}</label><label class="t7pd-f"><span class="t7-label">Đơn giá (gồm VAT)</span>${inp(groupPlain(price), `đ/${p.uom}`)}</label></div>${note}${dl(rows)}`, badge('Dự kiến, chưa ghi sổ', { tone: 'neutral' }));
}

/** state: active-rebate | projected-short | reached | tier | bxgy | recorded | ended | end-sheet | end-error | loading | not-found | error → { page, overlay } */
export function webProgramDetailPage(state, { program = null } = {}) {
  const plain = (t) => `<header class="t7rn-head"><div>${crumb}<h1>${esc(t)}</h1></div></header>`;
  const center = (ic, tone, t, d, a) => `<section class="t7hw-card"><div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b>${d ? `<p>${esc(d)}</p>` : ''}${a}</div></section>`;
  if (state === 'loading') return { page: shell(plain('Chi tiết chương trình'), `<div class="t7pd1"><div class="t7pd-col">${[0, 1].map(() => `<section class="t7hw-card t7pf-sk">${skeleton(18, { radius: 4, w: '30%' })}${skeleton(36, { radius: 6, w: '50%' })}${skeleton(10, { radius: 5 })}${skeleton(120, { radius: 8 })}</section>`).join('')}</div><div class="t7pd-col"><section class="t7hw-card t7pf-sk">${skeleton(18, { radius: 4, w: '40%' })}${skeleton(140, { radius: 8 })}</section></div></div>`) };
  if (state === 'not-found') return { page: shell(plain('Chi tiết chương trình'), center('search', '', 'Không tìm thấy chương trình', '', button('Về danh sách', { variant: 'secondary' }))) };
  if (state === 'error') return { page: shell(plain('Chi tiết chương trình'), center('error', 'danger', 'Không tải được chương trình', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' }))) };

  const p = program || prog(DETAIL[state] || 'rcv-rebate');
  const u = ` ${p.uom}`;
  const canEnd = p.status === 'ACTIVE' || p.status === 'REACHED';
  const acts = `${canEnd ? button('Kết thúc chương trình', { variant: 'secondary', tone: 'danger' }) : ''}${canEnd && !p.locked && p.status !== 'REACHED' ? button('Sửa') : ''}${p.status === 'REACHED' ? button('Ghi nhận chiết khấu') : ''}`;
  const head = `<header class="t7rn-head"><div>${crumb}<div class="t7pd-h"><h1>${esc(p.name)}</h1>${badge(STATUS[p.status][0], { tone: STATUS[p.status][1] })}</div><p class="t7cr-sub">${esc(SUPPLIERS[p.sup])} · ${KIND_SHORT[p.kind]} · từ ${esc(p.start)}${p.ended ? ` đến ${esc(p.ended)}` : ''}</p></div>${acts ? `<div class="t7pd-acts">${acts}</div>` : ''}</header>`;

  const left = [];
  if (p.kind === 'REBATE') {
    const base = p.receipts.reduce((s, r) => s + r[2], 0);
    const pct = Math.min(100, Math.round(p.progress / p.target * 100));
    const left2 = p.target - p.progress;
    const sub = left2 > 0 ? `còn ${formatProgramQuantity(left2)}${u} để đạt mốc ${formatPercent(p.pct)}%` : `vượt mốc ${formatProgramQuantity(-left2)}${u} · chiết khấu ${formatPercent(p.pct)}%`;
    const table = `<table class="t7sw-table t7pd-rt"><thead><tr><th>Ngày nhập</th><th class="is-num">Số lượng</th><th class="is-num">Tiền mua</th></tr></thead><tbody>${p.receipts.map(([d, q, m]) => `<tr><td class="t7-mono">${d}</td><td class="is-num t7-mono">${formatProgramQuantity(q)}${esc(u)}</td><td class="is-num t7-mono">${vnd(m)}</td></tr>`).join('')}</tbody><tfoot><tr><td>Căn cứ chiết khấu</td><td class="is-num t7-mono">${formatProgramQuantity(p.progress)}${esc(u)}</td><td class="is-num t7-mono">${vnd(base)}</td></tr></tfoot></table>`;
    left.push(card('Tiến độ', `${p.status === 'REACHED' ? banner('warning', 'Đã đạt mốc, chờ ghi nhận chiết khấu') : ''}<div class="t7pd-big"><b class="t7-mono">${formatProgramQuantity(p.progress)}</b><span class="t7-mono">/ ${formatProgramQuantity(p.target)}${esc(u)}</span><em>${esc(sub)}</em></div><div class="t7pd-bar${pct >= 100 ? ' is-full' : ''}"><b style="width:${pct}%"></b></div>${table}`));
    if (p.status === 'ACTIVE') left.push(projected(p, state === 'projected-short' ? 40 : 60));
    if (p.status === 'RECORDED') { const r = p.rebate; left.push(card('Chiết khấu đã ghi nhận', dl([['Chứng từ', `${r.doc} · ${r.date}`, 1], ['Số tiền', vnd(r.amount), 1], ['Giảm giá trị tồn', vnd(r.inv), 1], ['Giảm giá vốn hàng đã bán', vnd(r.cogs), 1], ['Ghi nhận lúc', r.at, 1]]))); }
  } else if (p.kind === 'TIER') {
    left.push(card('Bậc giảm giá', `<table class="t7sw-table t7pd-rt t7pd-rt--top"><thead><tr><th>Bậc</th><th class="is-num">Mua từ</th><th class="is-num">Giảm</th></tr></thead><tbody>${p.tiers.map(([q, x], i) => `<tr><td class="t7-mono">${i + 1}</td><td class="is-num t7-mono">${formatProgramQuantity(q)}${esc(u)}</td><td class="is-num t7-mono">${formatPercent(x)}%</td></tr>`).join('')}</tbody></table>`));
  } else {
    left.push(card('Ưu đãi', `<div class="t7pd-big"><b>Mua ${p.buy} tặng ${p.free}</b><span>${esc(p.uom)}</span><em>${esc(KIND_LONG[p.kind])} · áp trên từng phiếu nhận${p.locked ? ' · đã có phiếu nhận gắn nên không sửa được' : ''}</em></div>`));
  }
  const info = card('Thông tin', dl([['Nhà cung cấp', SUPPLIERS[p.sup]], ['Loại', KIND_SHORT[p.kind]], ['Bắt đầu', p.start, 1], ...(p.status === 'ENDED' && p.ended ? [['Kết thúc', p.ended, 1]] : []), ['Ưu đãi', programSummary(p)], ...(p.note ? [['Ghi chú', p.note]] : [])]));
  const prods = card(`Sản phẩm áp dụng (${p.products.length})`, p.products.map((id) => { const x = byId(id); return `<div class="t7pd-prod"><span><b>${esc(x.name)}</b><small>${esc(x.code)} · ${esc(x.uom)}</small></span>${icon('chevronRight')}</div>`; }).join(''));
  const top = state === 'end-error' ? banner('error', 'Không kết thúc được chương trình. Thử lại.') : '';
  const page = shell(head, `${top}<div class="t7pd1"><div class="t7pd-col">${left.join('')}</div><div class="t7pd-col">${info}${prods}</div></div>`);
  const overlay = state === 'end-sheet' ? `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d t7pf-endd" style="width:520px" role="alertdialog" aria-modal="true" aria-label="Kết thúc chương trình">
    <header class="t7cp-h"><div class="t7cs-t"><span class="t7hw-ic t7hw-ic--danger">${icon('alert')}</span><span><h2>Kết thúc chương trình "${esc(p.name)}"?</h2><small>Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được.</small></span></div></header>
    <footer><span class="t7-grow"></span>${button('Huỷ', { variant: 'secondary' })}${button('Kết thúc', { tone: 'danger' })}</footer></section></div>` : '';
  return { page, overlay };
}
