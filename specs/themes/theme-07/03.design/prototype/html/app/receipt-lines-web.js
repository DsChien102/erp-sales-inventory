// SCR-009 Hàng thực nhận + SCR-084 Chi tiết hàng thực nhận — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Như tờ hoá đơn", lượt làm lại).
// Bước 2 của trang toàn màn lập phiếu (receiptFlowPage). Trái: tờ phiếu trình bày như hoá đơn NCC — đầu phiếu (NCC + mã | Số chứng từ, Ngày nhập, Kho),
// bảng Hàng hoá (tên, mã · ưu đãi) · Lô · Hạn dùng (từng lô một dòng nhỏ; thiếu → chữ đỏ) · SL (gồm tặng) · Đơn giá · Thành tiền; dòng chưa đủ nền đỏ nhạt,
// dòng đang sửa viền xanh; hàng cuối là ô tìm thêm sản phẩm; khối tổng góc phải (Tiền hàng, Giảm theo bậc, Thành tiền).
// Phải 360: ngăn sửa dòng đang chọn (= SCR-084): Mã lô / Hạn dùng / SL nhận từng lô, + Thêm lô khác, Đơn giá, SL tặng, ưu đãi NCC, "Xoá dòng" | "Lưu dòng".
import { button, esc, icon, skeleton } from './ds.js';
import { DRAFT_LINES, EDITOR_CASES, LINE_SETS, SUPPLIERS, invalidReason, offerText, purchaseOf } from './receipt.js';
import { receiptFlowPage } from './receipt-new-web.js';

const g = (n) => Math.round(n).toLocaleString('de-DE');
const tot = (l) => l.lots.reduce((s, x) => s + x.qty, 0);
const gross = (l) => (tot(l) - l.free) * l.price;
const inp = (v, { ph = '', unit = '', bad = false } = {}) => `<span class="t7ln-in${bad ? ' is-bad' : ''}"><input type="text" class="t7-mono" value="${esc(v)}" placeholder="${esc(ph)}">${unit ? `<em>${esc(unit)}</em>` : ''}</span>`;
const field = (label, control, { req = false, err = '', desc = '' } = {}) => `<div class="t7-field"><span class="t7-label">${esc(label)}${req ? ' *' : ''}</span>${control}${err ? `<small class="t7ln-err">${esc(err)}</small>` : desc ? `<span class="t7-fdesc">${esc(desc)}</span>` : ''}</div>`;
const offerOf = offerText;
const addRow = (query = '') => `<label class="t7hw-search t7ln-add">${icon('search')}<input type="search" value="${esc(query)}" placeholder="Thêm sản phẩm: tìm tên, mã hoặc quét mã vạch"><kbd>/</kbd></label>`;

function paper(lines, selKey, { query = '', dropdown = '', sup = 'av', doc = 'HĐ 0001523' } = {}) {
  const s = SUPPLIERS.find((x) => x.id === sup);
  const lotCell = (l) => (!l.lotTracked ? '<span class="t7sw-muted">Không theo lô</span>'
    : l.lots.map((x) => `<span class="t7ln4-lot">${x.code ? `<span class="t7-mono">${esc(x.code)}</span>` : '<em>Thiếu mã lô</em>'} · ${x.exp ? `<span class="t7-mono">${esc(x.exp)}</span>` : l.expiryRequired ? '<em>Thiếu hạn dùng</em>' : '<span class="t7sw-muted">—</span>'} · <span class="t7-mono">${x.qty || '—'}</span></span>`).join(''));
  const rows = lines.map((l) => {
    const bad = !!invalidReason(l);
    const offer = offerOf(l);
    return `<tr class="${bad ? 'is-todo' : ''}${l.key === selKey ? ' is-on' : ''}"><td><b>${esc(l.name)}</b><small>${esc(l.code)}${offer ? ` · <span class="t7ln-offer">${esc(offer)}</span>` : ''}</small></td>
      <td>${lotCell(l)}</td><td class="is-num t7-mono">${tot(l) ? `${tot(l)} ${esc(l.unit)}` : '—'}${l.free ? `<small>gồm ${l.free} tặng</small>` : ''}</td>
      <td class="is-num t7-mono">${l.price ? g(l.price) : '—'}</td><td class="is-num t7-mono"><b>${l.price && tot(l) ? g(purchaseOf(l)) : '—'}</b></td></tr>`;
  }).join('');
  const goods = lines.reduce((a, l) => a + gross(l), 0);
  const total = lines.reduce((a, l) => a + purchaseOf(l), 0);
  const empty = lines.length ? '' : '<tr class="t7ln4-none"><td colspan="5">Chưa có mặt hàng nào. Tìm sản phẩm ở dưới để thêm.</td></tr>';
  return `<section class="t7ln4-paper">
    <header class="t7ln4-top"><div><b>${esc(s.name)}</b><small class="t7-mono">${esc(s.code)}</small></div><dl><dt>Số chứng từ</dt><dd class="t7-mono">${esc(doc)}</dd><dt>Ngày nhập</dt><dd class="t7-mono">01/12/2026</dd><dt>Kho</dt><dd>Kho chính</dd></dl></header>
    <table class="t7ln4-t"><thead><tr><th>Hàng hoá</th><th>Lô · Hạn dùng · SL</th><th class="is-num">SL</th><th class="is-num">Đơn giá</th><th class="is-num">Thành tiền</th></tr></thead>
    <tbody>${rows}${empty}<tr class="t7ln4-addrow"><td colspan="5">${addRow(query)}${dropdown}</td></tr></tbody></table>
    <div class="t7ln4-tot"><div><span>Tiền hàng</span><b class="t7-mono">${g(goods)} đ</b></div>${goods !== total ? `<div><span>Giảm theo bậc</span><b class="t7-mono">−${g(goods - total)} đ</b></div>` : ''}<div class="is-total"><span>Thành tiền</span><b class="t7-mono">${g(total)} đ</b></div></div></section>`;
}

/** Ngăn sửa dòng (SCR-084 web). opts: hintsLoading, freeError. */
function drawer(l, { hintsLoading = false, freeError = false } = {}) {
  const reason = invalidReason(l);
  const lots = l.lotTracked
    ? l.lots.map((x, i) => `<div class="t7ln4-lotf">${l.lots.length > 1 ? `<div class="t7ln4-loth"><b>Lô ${i + 1}</b><a class="t7hw-link t7ln-del">Xoá lô</a></div>` : ''}
        ${field('Mã lô', inp(x.code, { ph: 'Mã trên bao bì', bad: !x.code }), { req: true, err: !x.code ? 'Nhập mã lô' : '' })}
        <div class="t7ln4-2">${field('Hạn dùng', inp(x.exp, { ph: 'dd/mm/yyyy', bad: l.expiryRequired && !x.exp }), { req: !!l.expiryRequired, err: l.expiryRequired && !x.exp ? 'Nhập hạn dùng như trên bao bì' : '' })}${field('SL nhận', inp(x.qty ? String(x.qty) : '', { unit: l.unit, bad: !x.qty }), { req: true })}</div></div>`).join('')
      + `<a class="t7hw-link t7ln4-addlot">${icon('plus')} Thêm lô khác</a>`
    : field('SL nhận', inp(String(tot(l)), { unit: l.unit }), { req: true });
  const hint = hintsLoading ? skeleton(56, { radius: 10 })
    : l.hint ? `<div class="t7ln4-hint">${icon('info')}<span><b>${esc(l.hint.name)}</b>${l.hint.lines.map((t) => `<small>${esc(t)}</small>`).join('')}</span></div>` : '<p class="t7ln4-nohint">Nhà cung cấp chưa có ưu đãi cho sản phẩm này.</p>';
  const tier = l.hint?.kind === 'tier' ? field('% giảm theo bậc', inp(String(l.tier ?? ''), { unit: '%' })) : '';
  return `<aside class="t7ln4-drawer"><header><div><h2>${esc(l.name)}</h2><small>${esc(l.code)} · ${esc(l.unit)}${l.lotTracked ? ` · theo lô${l.expiryRequired ? ', bắt buộc hạn dùng' : ''}` : ''} · <a class="t7hw-link">So sánh NCC</a></small></div><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t7ln4-db">${lots}
      <div class="t7ln4-2">${field(`Đơn giá / ${l.unit}`, inp(l.price ? g(l.price) : '', { unit: 'đ', bad: !l.price }), { req: true, desc: 'Theo hoá đơn, gồm VAT.' })}${field('SL tặng', inp(String(freeError ? tot(l) : l.free), { unit: l.unit, bad: freeError }), { err: freeError ? 'Phải nhỏ hơn SL nhận' : '', desc: 'Gồm trong SL nhận.' })}</div>
      ${tier}<div class="t7ln4-offer"><span class="t7-label">Ưu đãi nhà cung cấp</span>${hint}</div></div>
    <footer><a class="t7hw-link t7ln-del">Xoá dòng</a><span class="t7-grow"></span>${reason ? `<small class="t7ln4-why">${esc(reason)}</small>` : ''}${button('Lưu dòng', { disabled: !!reason || freeError })}</footer></aside>`;
}
const idle = `<aside class="t7ln4-drawer t7ln4-idle">${icon('mInventory')}<b>Bấm một dòng để sửa</b><span>Hoặc tìm sản phẩm ở cuối phiếu để thêm dòng mới.</span></aside>`;

const footOf = (lines) => {
  const todo = lines.filter((l) => invalidReason(l)).length;
  const reason = !lines.length ? 'Thêm ít nhất một mặt hàng' : todo ? `Còn ${todo} mặt hàng chưa xử lý` : '';
  return `<span>${esc(reason)}</span>${button('Quay lại', { variant: 'secondary' })}${button('Tiếp tục: Rà soát', { disabled: !!reason })}`;
};
const wrap = (inner, lines) => ({ page: receiptFlowPage(1, `<div class="t7ln4">${inner}</div>`, footOf(lines)).replace('t7rn-wrap--center', 't7rn-wrap--wide'), overlay: '' });

/** SCR-009 web. state: several | first | done | empty (from-product bỏ khi rà luồng 2026-12-06 — không có lối vào) */
export function webReceiptLinesPage(state) {
  const lines = LINE_SETS[state] || LINE_SETS.several;
  const sel = lines.find((l) => invalidReason(l)) || null;
  return wrap(`${paper(lines, sel?.key)}${sel ? drawer(sel) : idle}`, lines);
}
/** SCR-084 web = ngăn sửa bên phải. state: lots | untracked | offer-loading | free-error | incomplete */
export function webReceiptEditor(state) {
  if (state === 'incomplete') return webReceiptLinesPage('first');
  // Rà luồng 2026-12-06: phiếu An Việt chỉ có chiết khấu đạt mốc → ca giảm bậc / tặng vẽ trên phiếu một dòng của NCC khác (EDITOR_CASES).
  const { sup, line: l } = EDITOR_CASES[state];
  const lines = sup === 'av' ? LINE_SETS.done : [l];
  const doc = { pn: 'PG-1127', md: 'HĐ 0000871' }[sup] || 'HĐ 0001523';
  return wrap(`${paper(lines, l.key, { sup, doc })}${drawer(l, { hintsLoading: state === 'offer-loading', freeError: state === 'free-error' })}`, lines);
}
/** Web không có sheet: chọn sản phẩm = danh sách thả xuống dưới ô tìm cuối phiếu; chọn đơn vị = ô trong ngăn sửa. state: product | unit */
export function webReceiptPicker(state) {
  const lines = LINE_SETS.several;
  if (state === 'unit') {
    const l = { ...DRAFT_LINES[0] };
    const d = drawer(l).replace('<div class="t7ln4-db">', `<div class="t7ln4-db"><div class="t7-field"><span class="t7-label">Đơn vị nhập</span><span class="t7ln4-units"><a class="is-on">hộp <small>đơn vị cơ sở</small></a><a>thùng <small>= 20 hộp</small></a></span></div>`);
    return wrap(`${paper(lines, l.key)}${d}`, lines);
  }
  const opts = [['Nobivac DHPPi', 'SP-000184 · hộp, lọ', true], ['Amox 500', 'SP-000066 · hộp, vỉ', true], ['Tylosin 20%', 'SP-000122 · lọ', true], ['Frontline Plus chó 10–20kg', 'SP-000203 · tuýp, hộp', false]];
  const dd = `<ul class="t7ln4-dd">${opts.map(([n, c, inSlip]) => `<li><b>${esc(n)}</b><small>${esc(c)}</small>${inSlip ? '<em>Đã có trong phiếu · thêm lô</em>' : ''}</li>`).join('')}</ul>`;
  return wrap(`${paper(lines, null, { query: 'thú', dropdown: dd })}${idle}`, lines);
}
