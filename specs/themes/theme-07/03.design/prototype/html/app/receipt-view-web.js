// SCR-012 Kết quả nhận hàng + SCR-011 Phiếu nhận đã ghi — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Tờ phiếu như hoá đơn"). iPhone giữ receipt.js.
// Web không có trang kết quả (quy tắc 2026-12-02): ghi xong về tab "Nhận hàng" — phiếu vừa ghi đứng đầu bảng (nền xanh nhạt), toast giữa phía trên (hộp lùi xuống dưới toast),
// mở sẵn hộp 960 phiếu vừa ghi. Hộp = tờ phiếu như bước 2/3 (chỉ đọc): đầu phiếu NCC + mã | Số phiếu, Số chứng từ, Ngày nhập, Kho, Người nhận;
// bảng Hàng hoá · Lô · SL nhận · Giá mua · Chi phí · Chiết khấu · Giá gốc · Đơn giá gốc; khối tổng Giá mua / Chi phí / Chiết khấu / Tổng giá gốc.
// Chân kết quả: In phiếu | Xem tồn kho · Nhận tiếp. Đạt mốc: dải vàng "Chương trình đạt mốc" + "Xem chương trình" (🆕 Flutter chưa có lối).
// Mở từ bảng phiếu (SCR-011): cùng hộp, không toast, chân In phiếu | Đóng.
import { button, esc, icon, skeleton } from './ds.js';
import { DETAIL_COST, DETAIL_LINES, LINE_SETS, RECEIPTS, SUPPLIERS, costBreakdown, offerText } from './receipt.js';
import { webReceiptListPage } from './receipt-web.js';

const g = (n) => Math.round(n).toLocaleString('de-DE');
const tot = (l) => l.lots.reduce((s, x) => s + x.qty, 0);
const offerOf = offerText;
const lotsOf = (l) => (l.lotTracked
  ? l.lots.map((z) => `<span class="t7rv-lot"><span class="t7-mono">${esc(z.code)}</span> · HSD <span class="t7-mono">${esc(z.exp)}</span> · <span class="t7-mono">${z.qty}</span> ${esc(l.unit)}</span>`).join('')
  : '<span class="t7rv-lot">Không theo lô</span>');
const F = 300000; const D = 150000;
const lines = LINE_SETS.done;
const lotCount = lines.reduce((a, l) => a + (l.lotTracked ? l.lots.length : 0), 0);
const s = SUPPLIERS[0];

const dialog = (no, head, body, foot, cls = '') => `<div class="sh-scrim sh-scrim--dialog"><section class="t7sd-dialog t7rd${cls}" role="dialog" aria-modal="true" aria-label="Phiếu nhận ${esc(no)}">
  <header class="t7sd-dialog__h">${head}<button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
  <div class="t7sd-dialog__b">${body}</div><footer class="t7sd-dialog__f">${foot}</footer></section></div>`;
// PN-261201-02 = phiếu vừa ghi (LINE_SETS.done, HĐ 0001523); PN-261201-01 = phiếu sáng 01/12 mở từ bảng (DETAIL_LINES, HĐ 0001498, 9.845.000 đ) — rà luồng 2026-12-06.
const SLIP = { 'PN-261201-02': { lines, F, D, doc: 'HĐ 0001523' }, 'PN-261201-01': { lines: DETAIL_LINES, F: DETAIL_COST.freight, D: DETAIL_COST.discount, doc: 'HĐ 0001498' } };
const title = (no) => `<div class="t7sd-title"><h2>Phiếu nhận <span class="t7-mono">${esc(no)}</span></h2><small>${esc(s.name)} · <span class="t7-mono">${SLIP[no].doc}</span> · 01/12/2026</small></div>`;

/** Tờ phiếu chỉ đọc. */
function paper(no, by) {
  const { lines, F, D, doc } = SLIP[no];
  const b = costBreakdown(lines, F, D);
  const rows = b.rows.map((r) => `<tr><td><b>${esc(r.l.name)}</b><small>${esc(r.l.code)}${offerOf(r.l) ? ` · <span class="t7ln-offer">${esc(offerOf(r.l))}</span>` : ''}</small>${lotsOf(r.l)}</td>
    <td class="is-num t7-mono">${tot(r.l)} ${esc(r.l.unit)}${r.l.free ? `<small>gồm ${r.l.free} tặng</small>` : ''}</td><td class="is-num t7-mono">${g(r.purchase)}</td>
    <td class="is-num t7-mono">+${g(r.freight)}</td><td class="is-num t7-mono t7rv-minus">−${g(r.discount)}</td><td class="is-num t7-mono"><b>${g(r.landed)}</b></td><td class="is-num t7-mono">${g(r.unit)}<small>/ ${esc(r.l.unit)}</small></td></tr>`).join('');
  return `<section class="t7ln4-paper t7rd-paper">
    <header class="t7ln4-top"><div><b>${esc(s.name)}</b><small class="t7-mono">${esc(s.code)}</small></div><dl><dt>Số phiếu</dt><dd class="t7-mono">${esc(no)}</dd><dt>Số chứng từ</dt><dd class="t7-mono">${doc}</dd><dt>Ngày nhập</dt><dd class="t7-mono">01/12/2026</dd><dt>Kho</dt><dd>Kho chính</dd><dt>Người nhận</dt><dd>${esc(by)}</dd></dl></header>
    <table class="t7ln4-t t7rv-t"><thead><tr><th>Hàng hoá · Lô</th><th class="is-num">SL nhận</th><th class="is-num">Giá mua</th><th class="is-num">Chi phí</th><th class="is-num">Chiết khấu</th><th class="is-num">Giá gốc</th><th class="is-num">Đơn giá gốc</th></tr></thead><tbody>${rows}</tbody></table>
    <div class="t7ln4-tot t7rd-tot"><div><span>Giá mua</span><b class="t7-mono">${g(b.purchaseTotal)} đ</b></div><div><span>Chi phí thu mua</span><b class="t7-mono">+${g(F)} đ</b></div><div><span>Chiết khấu thương mại</span><b class="t7-mono">−${g(D)} đ</b></div><div class="is-total"><span>Tổng giá gốc</span><b class="t7-mono">${g(b.landedTotal)} đ</b></div></div></section>`;
}

/** SCR-012 web. state: success | reached */
export function webReceiptResult(state) {
  const no = 'PN-261201-02';
  const landed = costBreakdown(lines, F, D).landedTotal;
  const newRow = `<tr class="t7rd-new"><td><span class="t7rl-no"><b class="t7-mono">${no}</b><small>${esc(s.name)}</small></span></td><td><span class="t7-mono">01/12/2026</span></td><td class="is-num"><span class="t7-mono">${lines.length} / ${lotCount}</span></td><td>Phạm Thu Hà</td><td class="is-num"><b class="t7-mono">${g(landed)} đ</b></td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`;
  const page = webReceiptListPage('loaded').replace('<tbody>', `<tbody>${newRow}`).replace(/Hiển thị (\d+) \/ (\d+)/, (m, a, c) => `Hiển thị ${+a + 1} / ${+c + 1}`);
  const reached = state === 'reached'
    ? `<div class="t7rd-reached">${icon('alert')}<span><b>Chương trình đạt mốc</b>Chiết khấu đạt mốc · An Việt 2026 — có thể ghi nhận chiết khấu.</span>${button('Xem chương trình', { variant: 'secondary', size: 'small' })}</div>` : '';
  const foot = `${button('In phiếu', { variant: 'tertiary' })}<span class="t7-grow"></span>${button('Xem tồn kho', { variant: 'secondary' })}${button('Nhận tiếp')}`;
  const toast = `<div class="t7-toast t7-toast--success t7rd-toast" role="status"><span class="t7-toast__icon">${icon('check')}</span><span class="t7-toast__msg">Đã ghi nhận phiếu ${no} · tồn kho đã tăng</span><button type="button" class="t7-toast__close" aria-label="Đóng">${icon('close')}</button></div>`;
  return { page, overlay: dialog(no, title(no), `${reached}${paper(no, 'Phạm Thu Hà')}`, foot, ' t7rd--result') + toast };
}

/** SCR-011 web (mở từ bảng phiếu). state: loaded | loading | not-found | error */
export function webReceiptDetail(state) {
  const r = RECEIPTS[0];
  const page = webReceiptListPage('loaded');
  const close = `${button('In phiếu', { variant: 'tertiary', disabled: state !== 'loaded' })}<span class="t7-grow"></span>${button('Đóng', { variant: 'secondary' })}`;
  if (state === 'loaded') return { page, overlay: dialog(r.no, title(r.no), paper(r.no, r.by), close) };
  const head = `<div class="t7sd-title"><h2>Phiếu nhận <span class="t7-mono">${esc(r.no)}</span></h2></div>`; // cùng tiêu đề ca Phiếu (rà luồng 2026-12-06)
  const center = (ic, tone, t, d, act = '') => `<div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b><p>${esc(d)}</p>${act}</div>`;
  const body = {
    loading: `${skeleton(120, { radius: 12 })}${skeleton(220, { radius: 12 })}`,
    'not-found': center('inbox', '', 'Không tìm thấy phiếu nhận hàng.', 'Phiếu có thể đã bị xoá hoặc đường dẫn không đúng.'),
    error: center('error', 'danger', 'Đã có lỗi xảy ra khi tải phiếu nhận.', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' })),
  }[state];
  return { page, overlay: dialog(r.no, head, body, close) };
}
