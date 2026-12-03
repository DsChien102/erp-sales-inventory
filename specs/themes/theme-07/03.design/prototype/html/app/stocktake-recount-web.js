// SCR-045 Chênh lệch và đếm lại — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Nối tiếp bảng Đếm mù"). iPhone giữ stocktake.js.
// Bước 3 của trang toàn màn kiểm kê (stocktakeFlowPage, "Đếm lại · KK-…"). Một thẻ như Đếm mù: đầu thẻ "2 mặt hàng lệch · 8 khớp sổ" | câu ⓘ
// "Kết quả lần đếm đầu được giữ nguyên trong lịch sử."; nhóm nút viên Cần đếm lại · Khớp · Tất cả (thay sheet "Mặt hàng khớp") | "Enter sang dòng tiếp";
// bảng Sản phẩm · Lô · Theo sổ · Đếm đầu · Chênh lệch (badge vàng) · Đếm lại (ô số + "Vẫn n") · Lý do (chip Thất thoát · Hỏng · Hết hạn).
// Chân: "Hủy phiên" đỏ trái · lý do chặn · "Ghi nhận điều chỉnh" (→ hộp xác nhận).
import { badge, button, esc, icon } from './ds.js';
import { seg } from './hub-web.js';
import { LINES, confirmSheet } from './stocktake.js';
import { stocktakeFlowPage } from './stocktake-new-web.js';

const VAR = [{ ...LINES[3], first: 39, v: -2, reason: 0 }, { ...LINES[1], first: 10, v: -1, reason: 2 }];
const MATCH = LINES.filter((l) => !['b', 'd'].includes(l.id));
const REASONS = ['Thất thoát', 'Hỏng', 'Hết hạn'];
const TITLE = 'Đếm lại · KK-261201-01';
const q = (n, u) => `${n} ${u}`;
const lotCell = (l) => (l.lot ? `<span class="t7-mono">${esc(l.lot)}</span>` : '<span class="t7sw-muted">Không theo lô</span>');
const varLbl = (l) => `${l.v < 0 ? 'Thiếu' : 'Thừa'} ${Math.abs(l.v)} ${l.uom}`;
const num = (v, uom, focus = false) => `<span class="t7ln-in t7cn-in${focus ? ' is-focus' : ''}"><input type="text" inputmode="numeric" class="t7-mono" value="${esc(v ?? '')}" placeholder="—"><em>${esc(uom)}</em></span>`;
const pills = (on) => `<span class="t7rq-pills" role="radiogroup" aria-label="Lý do">${REASONS.map((r, i) => `<a class="t7sc-chip${i === on ? ' is-on' : ''}" role="radio" aria-checked="${i === on}">${r}</a>`).join('')}</span>`;

/** state: default | filled | matched-sheet (web: lọc "Khớp") | confirm | submit-error | lock-lost */
export function webStocktakeRecountPage(state) {
  const foot = (reason, on, warn = '') => `<a class="t7hw-link t7ln-del t7cn-cancel">Hủy phiên</a>${warn ? `<span class="t7sc-warn">${icon('alert')}${esc(warn)}</span>` : `<span>${esc(reason)}</span>`}${button('Ghi nhận điều chỉnh', { disabled: !on })}`;
  if (state === 'lock-lost') {
    const body = `<section class="t7hw-card t7cn1"><div class="t7sd-center"><span class="t7hw-ic t7hw-ic--warn">${icon('lock')}</span><b>Phiên không còn hiệu lực</b><p>Phiên đã bị hủy hoặc đã mở khóa. Số đã đếm vẫn được lưu.</p>${button('Về kiểm kê', { variant: 'secondary' })}</div></section>`;
    return { page: stocktakeFlowPage(2, TITLE, body, '<span></span>', { wide: true }), overlay: '' };
  }
  const filled = ['filled', 'submit-error', 'confirm'].includes(state);
  const inputs = filled ? { d: '39', b: '10' } : { d: '', b: '' };
  const matched = state === 'matched-sheet';
  const head = matched
    ? '<thead><tr><th>Sản phẩm</th><th>Lô</th><th class="is-num">Theo sổ</th><th class="is-num">Đếm đầu</th><th>Chênh lệch</th><th></th><th></th></tr></thead>'
    : '<thead><tr><th>Sản phẩm</th><th>Lô</th><th class="is-num">Theo sổ</th><th class="is-num">Đếm đầu</th><th>Chênh lệch</th><th class="is-num">Đếm lại</th><th>Lý do</th></tr></thead>';
  const firstEmpty = VAR.find((l) => !inputs[l.id]);
  const rows = matched
    ? MATCH.map((l) => `<tr><td><b>${esc(l.name)}</b><small>${esc(l.code)}</small></td><td>${lotCell(l)}</td><td class="is-num t7-mono">${q(l.book, l.uom)}</td><td class="is-num t7-mono">${q(l.book, l.uom)}</td><td>${badge('Khớp', { tone: 'success', small: true })}</td><td></td><td></td></tr>`).join('')
    : VAR.map((l) => `<tr class="${l === firstEmpty ? 'is-on' : ''}"><td><b>${esc(l.name)}</b><small>${esc(l.code)}</small></td><td>${lotCell(l)}</td>
      <td class="is-num t7-mono">${q(l.book, l.uom)}</td><td class="is-num t7-mono">${q(l.first, l.uom)}</td><td>${badge(varLbl(l), { tone: 'warning', small: true })}</td>
      <td class="is-num"><span class="t7rq-rc">${num(inputs[l.id], l.uom, l === firstEmpty)}<a class="t7hw-link">Vẫn ${l.first}</a></span></td><td>${pills(l.reason)}</td></tr>`).join('');
  const body = `<section class="t7hw-card t7cn1"><header class="t7cn1-h"><div class="t7rq-sum"><span><b class="t7-mono t7rq-warn">${VAR.length}</b> mặt hàng lệch</span><span><b class="t7-mono">${MATCH.length}</b> khớp sổ</span></div>
      <p class="t7ln-note">${icon('info')}Kết quả lần đếm đầu được giữ nguyên trong lịch sử.</p></header>
    <div class="t7k-tool"><div class="t7sl-left">${seg([['Cần đếm lại', VAR.length, !matched], ['Khớp', MATCH.length, matched], ['Tất cả', VAR.length + MATCH.length, false]])}</div>${matched ? '' : '<span class="t7cn-kbd"><kbd>Enter</kbd> sang dòng tiếp</span>'}</div>
    <table class="t7sw-table t7cn-t t7rq-t">${head}<tbody>${rows}</tbody></table></section>`;
  const missing = VAR.filter((l) => !inputs[l.id]).length;
  const f = foot(missing ? `Còn ${missing} mặt hàng chưa đếm lại` : '', !missing, state === 'submit-error' ? 'Không ghi nhận được. Vui lòng thử lại.' : '');
  const overlay = state === 'confirm' ? confirmSheet(1280, { title: 'Ghi nhận điều chỉnh?', desc: 'Kết quả đếm lại được lưu, không sửa được. Dòng còn lệch được điều chỉnh vào tồn kho theo số đếm.', confirm: 'Ghi nhận' }) : '';
  return { page: stocktakeFlowPage(2, TITLE, body, f, { wide: true }), overlay };
}
