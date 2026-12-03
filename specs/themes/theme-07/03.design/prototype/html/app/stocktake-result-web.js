// SCR-047 Kết quả kiểm kê — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Biên bản kiểm kê", cùng kiểu tờ phiếu nhận). iPhone giữ stocktake.js.
// Web không có trang kết quả (quy tắc 2026-12-02): ghi nhận / hủy xong về tab "Kiểm kê" (phiên chuyển sang nhóm "Đã kết thúc"), toast giữa phía trên,
// mở sẵn hộp 960 biên bản: đầu biên bản (Phạm vi, Người đếm, Mở lúc, Người ghi nhận, Lý do, Ghi nhận lúc); bảng "Điều chỉnh vào tồn kho"
// Sản phẩm · Lô · Sổ · Đếm đầu · Đếm lại · Chênh lệch · Lý do · Giá trị; cuối: "n mặt hàng khớp sổ" | khối tổng "Giá trị điều chỉnh".
// Chân: In biên bản | Xem tồn kho · Đóng. Hộp này cũng là chi tiết phiên đã xong khi bấm "Xem kết quả" ở bảng.
import { badge, button, esc, icon } from './ds.js';
import { LINES, SESSIONS } from './stocktake.js';
import { webStocktakeListPage } from './stocktake-web.js';

const g = (n) => Math.round(n).toLocaleString('de-DE');
const ADJ = [{ ...LINES[3], first: 39, re: 39, v: -2, val: 195500, reason: 'Thất thoát' }, { ...LINES[1], first: 10, re: 10, v: -1, val: 70000, reason: 'Hết hạn' }];
const varLbl = (l) => `${l.v < 0 ? 'Thiếu' : 'Thừa'} ${Math.abs(l.v)} ${l.uom}`;
const lotCell = (l) => (l.lot ? `<span class="t7-mono">${esc(l.lot)}</span>` : '<span class="t7sw-muted">Không theo lô</span>');

const CASES = {
  adjusted: {
    code: 'KK-261201-01', tag: ['Đã xong', 'success'], sub: 'Toàn kho · Kiểm kê định kỳ · ghi nhận 01/12/2026 10:15', toast: ['success', 'Đã ghi nhận kiểm kê KK-261201-01 · tồn kho đã điều chỉnh'],
    facts: [['Phạm vi', 'Toàn kho'], ['Người đếm', 'Lê Quốc Bảo'], ['Mở lúc', '01/12 08:30', true], ['Ghi nhận', 'Phạm Thu Hà'], ['Lý do', 'Kiểm kê định kỳ'], ['Ghi nhận lúc', '01/12 10:15', true]],
    adj: ADJ, matched: 8,
  },
  matched: {
    code: 'KK-261110-01', tag: ['Đã xong', 'success'], sub: 'Nobivac DHPPi · Lô DH2507 · hoàn tất 10/11/2026 09:40', toast: ['success', 'Đã hoàn tất kiểm kê KK-261110-01 · khớp sổ, không điều chỉnh'],
    facts: [['Phạm vi', 'Nobivac DHPPi · Lô DH2507'], ['Người đếm', 'Phạm Thu Hà'], ['Mở lúc', '10/11 09:12', true], ['Hoàn tất lúc', '10/11 09:40', true]],
    adj: [], matched: 1,
  },
  cancelled: {
    code: 'KK-261102-01', tag: ['Đã hủy', 'neutral'], sub: 'Toàn kho · hủy 02/11/2026 14:52', toast: ['warning', 'Đã hủy phiên KK-261102-01 · không tạo điều chỉnh'],
    facts: [['Phạm vi', 'Toàn kho'], ['Người đếm', 'Lê Quốc Bảo'], ['Mở lúc', '02/11 14:30', true], ['Đã đếm', '4/10 mặt hàng'], ['Lý do hủy', 'Mở nhầm phạm vi'], ['Hủy lúc', '02/11 14:52', true]],
    adj: null, matched: 0,
  },
};

/** state: adjusted | matched | cancelled */
export function webStocktakeResult(state) {
  const c = CASES[state] || CASES.adjusted;
  const sessions = state === 'adjusted' ? SESSIONS.map((r) => (r.id === 's1' ? { ...r, status: 'completed', counted: 10, variance: 2 } : r)) : SESSIONS;
  const page = webStocktakeListPage('loaded', { sessions });
  const dl = c.facts.map(([k, val, mono]) => `<dt>${esc(k)}</dt><dd${mono ? ' class="t7-mono"' : ''}>${esc(val)}</dd>`).join('');
  let content;
  if (c.adj === null) {
    content = `<div class="t7rs-empty">${icon('info')}<span><b>Phiên đã hủy, không tạo điều chỉnh.</b>Toàn bộ lịch sử đếm (4/10 mặt hàng) được giữ.</span></div>`;
  } else if (!c.adj.length) {
    content = `<div class="t7rs-empty is-ok">${icon('check')}<span><b>Kết quả thực tế khớp số sổ.</b>Không cần tạo điều chỉnh. ${c.matched} mặt hàng khớp.</span></div>`;
  } else {
    const rows = c.adj.map((l) => `<tr><td><b>${esc(l.name)}</b><small>${esc(l.code)}</small></td><td>${lotCell(l)}</td><td class="is-num t7-mono">${l.book}</td><td class="is-num t7-mono">${l.first}</td><td class="is-num t7-mono">${l.re}</td><td>${badge(varLbl(l), { tone: 'warning', small: true })}</td><td>${esc(l.reason)}</td><td class="is-num t7-mono">−${g(l.val)}</td></tr>`).join('');
    const total = c.adj.reduce((a, l) => a + l.val, 0);
    content = `<p class="t7rs-cap">Điều chỉnh vào tồn kho (${c.adj.length})</p>
      <table class="t7ln4-t t7rv-t"><thead><tr><th>Sản phẩm</th><th>Lô</th><th class="is-num">Sổ</th><th class="is-num">Đếm đầu</th><th class="is-num">Đếm lại</th><th>Chênh lệch</th><th>Lý do</th><th class="is-num">Giá trị</th></tr></thead><tbody>${rows}</tbody></table>
      <div class="t7rv-bottom"><p class="t7ln-note">${icon('check')}${c.matched} mặt hàng khớp sổ, không điều chỉnh.</p><div class="t7ln4-tot t7rd-tot"><div class="is-total"><span>Giá trị điều chỉnh</span><b class="t7-mono">−${g(total)} đ</b></div></div></div>`;
  }
  const paper = `<section class="t7ln4-paper t7rd-paper"><header class="t7ln4-top"><div><b>Biên bản kiểm kê</b><small class="t7-mono">${esc(c.code)}</small></div><dl>${dl}</dl></header>${content}</section>`;
  const head = `<div class="t7sd-title"><h2>Phiên <span class="t7-mono">${esc(c.code)}</span> ${badge(c.tag[0], { tone: c.tag[1] })}</h2><small>${esc(c.sub)}</small></div>`;
  const foot = `${button('In biên bản', { variant: 'tertiary' })}<span class="t7-grow"></span>${state === 'cancelled' ? '' : button('Xem tồn kho', { variant: 'secondary' })}${button('Đóng')}`;
  const dialog = `<div class="sh-scrim sh-scrim--dialog"><section class="t7sd-dialog t7rd t7rd--result" role="dialog" aria-modal="true" aria-label="Phiên ${esc(c.code)}">
    <header class="t7sd-dialog__h">${head}<button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header><div class="t7sd-dialog__b">${paper}</div><footer class="t7sd-dialog__f">${foot}</footer></section></div>`;
  const toast = `<div class="t7-toast t7-toast--${c.toast[0]} t7rd-toast" role="status"><span class="t7-toast__icon">${icon(c.toast[0] === 'success' ? 'check' : 'alert')}</span><span class="t7-toast__msg">${esc(c.toast[1])}</span><button type="button" class="t7-toast__close" aria-label="Đóng">${icon('close')}</button></div>`;
  return { page, overlay: dialog + toast };
}
