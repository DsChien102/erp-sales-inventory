// Màn con của SG-09 trên web (khung ≥ 1024): hộp chồng lên hộp Chi tiết đơn hàng web (detail-web.js) trên bảng Đơn hàng.
// SG-09b Thanh toán & công nợ — chốt Impeccable Live 2026-12-01 (phương án 1 "Hộp 600"): đầu ← (về chi tiết) + tiêu đề + "#mã · khách" mono + ×;
// "Tình trạng hiện tại" thành lưới ô số 3 cột (Trạng thái · Tổng đơn · Đã thanh toán TM/CK · [Đã cấn trừ] · Còn phải thu (vàng) · [Hẹn thanh toán]);
// [Từ đơn hàng gốc] / [Từ phiếu đổi/trả #…] dạng bảng 2 cột; "Giao dịch" dạng bảng (cấn trừ có › sang đơn đối ứng). Giữ chữ của subpages.js.
import { badge, esc, icon } from './ds.js';
import { RETURN_SLIPS, diffText } from './detail.js';
import { money } from './data.js';
import { HISTORY, HISTORY_CTX, PAY, SETTLEMENT_LABEL, displayActorName, paidMethodRows, SLIPS_TWO, slipMoneyLine, transactionLabel } from './subpages.js';

const btn = (ic, label) => `<button type="button" class="t5pa-x" aria-label="${label}">${icon(ic)}</button>`;
const kvTable = (rows) => `<div class="t5pd-tbl">${rows.map(([l, v, link]) => `<div class="t5pd-tr${link ? ' is-link' : ''}"><span>${esc(l)}</span><span class="is-num">${esc(typeof v === 'number' ? money(v) : v)}${link ? icon('chevronRight') : ''}</span></div>`).join('')}</div>`;

export function webPaymentDialog(state = 'paid') {
  const p = PAY[state] || PAY.paid;
  const cells = [
    ['Trạng thái', SETTLEMENT_LABEL[p.status], 'is-text'],
    ['Tổng đơn', money(p.total), ''],
    ...paidMethodRows(p).map(([l, a]) => [l, money(a), '']),
    ...(p.offset ? [['Đã cấn trừ', money(p.offset), '']] : []),
    ['Còn phải thu', money(p.outstanding), p.outstanding > 0 ? 'is-warn' : ''],
    ...(p.due ? [['Hẹn thanh toán', p.due, '']] : []),
  ];
  const pad = (3 - (cells.length % 3)) % 3; // ô trống cho đủ hàng 3 cột
  const stats = `<div class="t5pd-stats">${cells.map(([l, v, cls]) => `<div class="${cls}"><small>${esc(l)}</small><b>${esc(v)}</b></div>`).join('')}${'<div aria-hidden="true"></div>'.repeat(pad)}</div>`;
  const original = p.original ? `<p class="t5pd-cap">Từ đơn hàng gốc</p>${kvTable([['Tổng đơn', p.original.total], ...(p.original.cash > 0 ? [['Đã thanh toán (TM)', p.original.cash]] : []), ...(p.original.bank > 0 ? [['Đã thanh toán (CK)', p.original.bank]] : []), ['Còn phải thu', p.original.outstanding]])}` : '';
  const slips = (p.slips || []).map((s) => `<p class="t5pd-cap">Từ phiếu đổi/trả #${esc(s.number)}</p>${kvTable([slipMoneyLine(s.diff)])}`).join('');
  const tx = p.tx.length ? `<p class="t5pd-cap">Giao dịch</p>${kvTable(p.tx.map((t) => [transactionLabel(t), t.amount, t.method === 'offset']))}` : '';
  return `<div class="sh-scrim t5qc-scrim t5qc-scrim--top"><section class="t5pd" role="dialog" aria-modal="true" aria-label="Thanh toán & công nợ">
    <div class="t5pd-head">${btn('arrowLeft', 'Quay lại')}<div><h2>Thanh toán &amp; công nợ</h2><p class="t5pd-ctx">#${esc(p.order)} · ${esc(p.customer)}</p></div><span class="t5c-grow"></span>${btn('close', 'Đóng')}</div>
    <div class="t5pd-body"><p class="t5pd-cap">Tình trạng hiện tại</p>${stats}${original}${slips}${tx}</div></section></div>`;
}

// ---------------------------------------------------------------- SG-09c Lịch sử trên web
// Hộp 600 chồng lên chi tiết (← về chi tiết), chốt Impeccable Live 2026-12-01 (phương án 1 "Dòng thời gian dọc"): mỗi mốc = tròn 36 có icon theo loại
// + vạch nối; tiêu đề w600 + số tiền mono; "<người> · <thời gian>". MỚI NHẤT LÊN ĐẦU (TH-05; Flutter đang cũ → mới), mốc mới nhất icon nền xanh nhạt.
// 🔧 Gộp mốc trùng (RPC ghi 2 sự kiện hủy → 1 "Hủy đơn hàng") và ẩn mốc có tiêu đề là mã thô chưa dịch (sales_reporting_cancellation_recorded.v1).
const HS_ICON = { 'Hoàn tất đơn hàng': 'checkCircle', 'Ghi nhận thanh toán': 'coins', 'Hoàn tất đổi/trả': 'history', 'Ghi nhận hoàn tiền': 'rotate', 'Hủy đơn hàng': 'xCircle' };

export function webHistoryDialog(state = 'default') {
  const seen = new Set();
  const items = (HISTORY[state] || HISTORY.default)
    .filter(([t, amt, , at]) => { const k = `${t}|${amt}|${at}`; if (/^[a-z_]+\.v\d+$/.test(t) || seen.has(k)) return false; seen.add(k); return true; })
    .reverse();
  const list = items.map(([t, amt, who, at], i) => `<li class="${i === 0 ? 'is-new' : ''}"><i class="t5hs-dot">${icon(HS_ICON[t] || 'info')}</i><div><p><b>${esc(t)}</b>${amt ? `<em>${money(amt)}</em>` : ''}</p><small>${esc(displayActorName(who))} · ${esc(at)}</small></div></li>`).join('');
  return `<div class="sh-scrim t5qc-scrim t5qc-scrim--top"><section class="t5pd t5hs" role="dialog" aria-modal="true" aria-label="Lịch sử">
    <div class="t5pd-head">${btn('arrowLeft', 'Quay lại')}<div><h2>Lịch sử</h2><p class="t5pd-ctx">#${esc(HISTORY_CTX[state] || HISTORY_CTX.default)}</p></div><span class="t5c-grow"></span>${btn('close', 'Đóng')}</div>
    <ol class="t5hs-tl">${list}</ol></section></div>`;
}

// ---------------------------------------------------------------- SG-09d Phiếu đổi/trả của đơn trên web
// Hộp 600 chồng lên chi tiết (← về chi tiết), chốt Impeccable Live 2026-12-01 (phương án 1 "Bảng"): "Các lần đổi/trả (n)" + bảng
// Số phiếu (mono) · Thời gian · Trạng thái (badge) · Chênh lệch (xanh = khách trả thêm, vàng = hoàn lại) · ›. Phiếu thiếu mã: mờ, không ›, không bấm được.
export function webReturnListDialog(state = 'list') {
  let slips = state === 'single' ? RETURN_SLIPS : SLIPS_TWO;
  if (state === 'no-identity') slips = [{ ...SLIPS_TWO[0], id: '' }, SLIPS_TWO[1]];
  const diff = (d) => `<span class="t5rl-diff ${d > 0 ? 'is-in' : d < 0 ? 'is-out' : ''}">${esc(diffText(d))}</span>`;
  const rows = slips.map((s) => `<div class="t5rl-tr${s.id ? '' : ' is-off'}"${s.id ? ' role="button" tabindex="0"' : ''}><span class="t5rl-no">${esc(s.number)}</span><span class="t5rl-at">${esc(s.at)}</span><span>${badge(s.status, { tone: 'success', small: true })}</span><span class="is-num">${diff(s.diff)}</span>${s.id ? `<i class="t5r-chev">${icon('chevronRight')}</i>` : '<span></span>'}</div>`).join('');
  return `<div class="sh-scrim t5qc-scrim t5qc-scrim--top"><section class="t5pd t5rl" role="dialog" aria-modal="true" aria-label="Phiếu đổi/trả">
    <div class="t5pd-head">${btn('arrowLeft', 'Quay lại')}<div><h2>Phiếu đổi/trả</h2><p class="t5pd-ctx">Đơn DH-000130 · Nguyễn Văn Hùng</p></div><span class="t5c-grow"></span>${btn('close', 'Đóng')}</div>
    <div class="t5pd-body"><p class="t5pd-cap">Các lần đổi/trả (${slips.length})</p><div class="t5rl-tbl"><div class="t5rl-tr is-head"><span>Số phiếu</span><span>Thời gian</span><span>Trạng thái</span><span class="is-num">Chênh lệch</span><span></span></div>${rows}</div></div></section></div>`;
}
