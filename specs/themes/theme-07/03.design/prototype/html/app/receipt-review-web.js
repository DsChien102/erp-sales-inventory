// SCR-010 Rà soát nhận hàng — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Tờ phiếu đầy đủ"). iPhone giữ receipt.js.
// Bước 3 của trang toàn màn lập phiếu (receiptFlowPage). Tờ phiếu như bước 2 (đầu phiếu NCC + mã | Số chứng từ, Ngày nhập, Kho),
// dòng "3 mặt hàng · 4 lô" + "Sửa hàng thực nhận" (về bước 2); bảng Hàng hoá · Lô (mã · HSD · SL từng lô) · SL nhận · Giá mua (đã giảm bậc)
// · Chi phí · Chiết khấu · Giá gốc · Đơn giá gốc; cuối tờ: ghi chú cách phân bổ | khối tổng có ô Chi phí thu mua, Chiết khấu thương mại, Tổng giá gốc.
// Web không có sheet chi tiết dòng: lô, giảm bậc, tặng đã nằm trên bảng. Chân: câu tác động · Quay lại · Ghi nhận.
import { banner, button, esc, icon } from './ds.js';
import { LINE_SETS, SUPPLIERS, costBreakdown } from './receipt.js';
import { receiptFlowPage } from './receipt-new-web.js';

const g = (n) => Math.round(n).toLocaleString('de-DE');
const tot = (l) => l.lots.reduce((s, x) => s + x.qty, 0);
const offerOf = (l) => [l.tier ? `Giảm ${l.tier}%` : '', l.free ? `tặng ${l.free} ${l.unit}` : ''].filter(Boolean).join(' · ');
const money = (v, bad = false) => `<span class="t7ln-in t7rv-money${bad ? ' is-bad' : ''}"><input type="text" class="t7-mono" value="${g(v)}"><em>đ</em></span>`;
const lotsOf = (l) => (l.lotTracked
  ? l.lots.map((x) => `<span class="t7rv-lot"><span class="t7-mono">${esc(x.code)}</span> · HSD <span class="t7-mono">${esc(x.exp)}</span> · <span class="t7-mono">${x.qty}</span> ${esc(l.unit)}</span>`).join('')
  : '<span class="t7rv-lot">Không theo lô</span>');

/** state: default | attention | network-error | discount-too-large | submitting | line-sheet (web: không sheet → như default). */
export function webReceiptReviewPage(state) {
  const lines = LINE_SETS.done;
  const freight = 300000;
  const discount = state === 'discount-too-large' ? 99000000 : 150000;
  const b = costBreakdown(lines, freight, discount);
  const s = SUPPLIERS[0];
  const lotCount = lines.reduce((a, l) => a + (l.lotTracked ? l.lots.length : 0), 0);
  const banners = [
    state === 'attention' ? banner('info', 'Ưu đãi đã cập nhật', 'Ưu đãi cho Nobivac DHPPi đã thay đổi thành "Giảm theo bậc · An Việt Q4/2026".') : '',
    state === 'network-error' ? banner('error', 'Chưa ghi nhận được do mất kết nối.', '', { footer: button('Thử lại', { size: 'small' }) }) : '',
  ].filter(Boolean).join('');
  const rows = b.rows.map((r) => `<tr><td><b>${esc(r.l.name)}</b><small>${esc(r.l.code)}${offerOf(r.l) ? ` · <span class="t7ln-offer">${esc(offerOf(r.l))}</span>` : ''}</small>${lotsOf(r.l)}</td>
    <td class="is-num t7-mono">${tot(r.l)} ${esc(r.l.unit)}${r.l.free ? `<small>gồm ${r.l.free} tặng</small>` : ''}</td>
    <td class="is-num t7-mono">${g(r.purchase)}${r.tier ? `<small>đã giảm ${g(r.tier)}</small>` : ''}</td>
    <td class="is-num t7-mono">+${g(r.freight)}</td><td class="is-num t7-mono t7rv-minus">−${g(r.discount)}</td>
    <td class="is-num t7-mono"><b>${b.tooLarge ? '—' : g(r.landed)}</b></td><td class="is-num t7-mono">${b.tooLarge ? '—' : `${g(r.unit)}<small>/ ${esc(r.l.unit)}</small>`}</td></tr>`).join('');
  const paper = `<section class="t7ln4-paper t7rv">
    <header class="t7ln4-top"><div><b>${esc(s.name)}</b><small class="t7-mono">${esc(s.code)}</small></div><dl><dt>Số chứng từ</dt><dd class="t7-mono">HĐ 0001523</dd><dt>Ngày nhập</dt><dd class="t7-mono">01/12/2026</dd><dt>Kho</dt><dd>Kho chính</dd></dl></header>
    <div class="t7rv-cap"><span>${lines.length} mặt hàng · ${lotCount} lô</span><a class="t7hw-link">${icon('edit')} Sửa hàng thực nhận</a></div>
    <table class="t7ln4-t t7rv-t"><thead><tr><th>Hàng hoá · Lô</th><th class="is-num">SL nhận</th><th class="is-num">Giá mua</th><th class="is-num">Chi phí</th><th class="is-num">Chiết khấu</th><th class="is-num">Giá gốc</th><th class="is-num">Đơn giá gốc</th></tr></thead><tbody>${rows}</tbody></table>
    <div class="t7rv-bottom"><p class="t7ln-note">${icon('info')}Chi phí và chiết khấu chia cho từng dòng theo tỷ lệ giá mua.</p>
      <div class="t7rv-tot"><div><span>Giá mua (sau ưu đãi)</span><b class="t7-mono">${g(b.purchaseTotal)} đ</b></div>
        <label><span>Chi phí thu mua <small>vận chuyển, bốc xếp</small></span>${money(freight)}</label>
        <label><span>Chiết khấu thương mại <small>trên hoá đơn</small></span>${money(discount, b.tooLarge)}</label>
        ${b.tooLarge ? '<small class="t7ln-err">Chiết khấu không được lớn hơn tổng giá mua và chi phí</small>' : ''}
        <div class="is-total"><span>Tổng giá gốc</span><b class="t7-mono">${b.tooLarge ? '—' : `${g(b.landedTotal)} đ`}</b></div></div></div></section>`;
  const busy = state === 'submitting';
  const foot = `<span>${b.tooLarge ? '' : 'Ghi nhận xong: tăng tồn kho và cập nhật giá vốn theo giá gốc.'}</span>${button('Quay lại', { variant: 'secondary', disabled: busy })}${button('Ghi nhận', { loading: busy, disabled: b.tooLarge })}`;
  const page = receiptFlowPage(2, `${banners ? `<div class="t7rv-banners">${banners}</div>` : ''}${paper}`, foot).replace('t7rn-wrap--center', 't7rn-wrap--wide');
  return { page, overlay: '' };
}
