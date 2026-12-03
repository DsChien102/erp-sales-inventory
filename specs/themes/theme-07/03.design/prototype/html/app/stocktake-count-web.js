// SCR-044 Đếm mù — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Bảng đếm liền"). iPhone giữ stocktake.js.
// Bước 2 của trang toàn màn kiểm kê (stocktakeFlowPage, "Đếm mù · KK-…"). Một thẻ: đầu thẻ tiến độ "3/10 mặt hàng đã đếm" + thanh | câu ⓘ đếm mù;
// hàng công cụ nhóm nút viên Chưa đếm · Đã đếm · Tất cả + ô tìm / quét | gợi ý "Enter sang dòng tiếp"; bảng # · Sản phẩm (mã) · Lô · Tình trạng lô
// · Đếm được (ô số + đvt, dòng đang gõ nền xanh); hàng cuối = ô "Thêm hàng thực tế" (tìm / quét, thả xuống — web không sheet).
// Chân: "Hủy phiên" (chữ đỏ, trái → hộp có lý do) · lý do chặn · "Nộp kết quả đếm" (→ hộp xác nhận). Không bao giờ hiện số sổ.
import { badge, button, esc, icon, skeleton } from './ds.js';
import { seg } from './hub-web.js';
import { LINES, confirmSheet } from './stocktake.js';
import { stocktakeFlowPage } from './stocktake-new-web.js';

const COUNTS = { a: '0', b: '11', d: '39' };
const BRAVECTO = { id: 'x', name: 'Bravecto chó 10–20kg', code: 'SP-000210', lot: 'BV2701', uom: 'viên', unexpected: true };
const TITLE = 'Đếm mù · KK-261201-01';
const num = (v, uom, focus = false) => `<span class="t7ln-in t7cn-in${focus ? ' is-focus' : ''}"><input type="text" inputmode="numeric" class="t7-mono" value="${esc(v ?? '')}" placeholder="—"><em>${esc(uom)}</em></span>`;
const lotState = (l) => (l.unexpected ? badge('Hàng thực tế', { tone: 'info', small: true }) : l.expired ? badge('Hết hạn', { tone: 'danger', small: true }) : '<span class="t7sw-muted">Bán được</span>');
const addRow = (query = '', dropdown = '') => `<tr class="t7cn-addrow"><td></td><td colspan="4"><label class="t7hw-search t7ln-add">${icon('plus')}<input type="search" value="${esc(query)}" placeholder="Thêm hàng thực tế ngoài phạm vi: tìm tên, mã hoặc quét mã vạch"></label>${dropdown}</td></tr>`;

/** state: partial | all-counted | filter-done | no-result | unexpected | unexpected-sheet | confirm | cancel | submit-error | lock-lost | conflict | loading | error */
export function webStocktakeCountPage(state) {
  const foot = (reason, on, { warn = '', cancel = true } = {}) => `${cancel ? '<a class="t7hw-link t7ln-del t7cn-cancel">Hủy phiên</a>' : ''}${warn ? `<span class="t7sc-warn">${icon('alert')}${esc(warn)}</span>` : `<span>${esc(reason)}</span>`}${button('Nộp kết quả đếm', { disabled: !on })}`;
  const card = (inner) => `<section class="t7hw-card t7cn1">${inner}</section>`;
  const center = (ic, tone, t, d, act) => card(`<div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b><p>${esc(d)}</p>${act}</div>`);
  const out = (body, f, overlay = '') => ({ page: stocktakeFlowPage(1, TITLE, body, f, { wide: true }), overlay });
  if (state === 'loading') return out(card(`<div class="t7cn1-h">${skeleton(32, { radius: 6, w: '240px' })}</div><div class="t7k-tool">${skeleton(40, { radius: 8, w: '520px' })}</div>${skeleton(52, { radius: 0 }).repeat(5)}`), foot('', false, { cancel: false }));
  if (state === 'error') return out(center('error', 'danger', 'Không tải được phiên kiểm kê', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' })), '<span></span>');
  if (state === 'lock-lost') return out(center('lock', 'warn', 'Phiên không còn hiệu lực', 'Phiên đã bị hủy. Số đã đếm vẫn được lưu.', button('Về kiểm kê', { variant: 'secondary' })), '<span></span>');
  if (state === 'conflict') return out(center('alert', 'warn', 'Người khác vừa nộp phiên này', 'Tải lại để xem bước hiện hành của phiên.', button('Tải lại', { variant: 'secondary' })), '<span></span>');

  const withX = ['unexpected', 'unexpected-sheet'].includes(state);
  const lines = withX ? [...LINES, BRAVECTO] : LINES;
  const full = ['all-counted', 'submit-error', 'confirm'].includes(state);
  const inputs = full ? Object.fromEntries(lines.map((l) => [l.id, String(l.book ?? 1)])) : { ...COUNTS, ...(withX ? { x: '2' } : {}) };
  const counted = lines.filter((l) => inputs[l.id] !== undefined).length;
  const filter = state === 'filter-done' ? 1 : 0;
  let rows = lines.filter((l) => (filter ? inputs[l.id] !== undefined : inputs[l.id] === undefined));
  if (withX) rows = [BRAVECTO, ...rows];
  if (state === 'no-result') rows = [];
  const firstTodo = rows.find((l) => inputs[l.id] === undefined);
  const tr = (l) => `<tr class="${l === firstTodo ? 'is-on' : ''}"><td class="t7cn-idx t7-mono">${l.unexpected ? '+' : LINES.indexOf(l) + 1}</td><td><b>${esc(l.name)}</b><small>${esc(l.code)}</small></td>
    <td>${l.lot ? `<span class="t7-mono">${esc(l.lot)}</span>` : '<span class="t7sw-muted">Không theo lô</span>'}</td><td>${lotState(l)}</td><td class="is-num">${num(inputs[l.id], l.uom, l === firstTodo)}</td></tr>`;
  let tbody;
  if (state === 'no-result') tbody = '<tr class="t7ln4-none"><td colspan="5"><b>Không tìm thấy sản phẩm</b><br>Thử mã, tên hoặc bộ lọc khác.</td></tr>';
  else if (!rows.length) tbody = `<tr class="t7ln4-none"><td colspan="5">${icon('check')} Đã đếm hết các mặt hàng. Kiểm lại ở "Đã đếm" hoặc nộp kết quả.</td></tr>`;
  else tbody = rows.map(tr).join('');
  const dd = state === 'unexpected-sheet' ? `<ul class="t7ln4-dd">${[['Bravecto chó 10–20kg', 'SP-000210 · viên'], ['NexGard Spectra M', 'SP-000215 · viên'], ['Vitamin B12 thú y', 'SP-000233 · lọ']].map(([n, c]) => `<li><b>${esc(n)}</b><small>${esc(c)}</small></li>`).join('')}</ul>` : '';
  const query = state === 'no-result' ? 'xyz' : '';
  const body = card(`<header class="t7cn1-h"><div class="t7cn1-p"><b class="t7-mono">${counted}<small>/${lines.length}</small></b><span>mặt hàng đã đếm</span><i class="t7cn-bar"><b style="width:${(counted / lines.length) * 100}%"></b></i></div>
      <p class="t7ln-note">${icon('info')}Số theo sổ chỉ hiện sau khi nộp lần đếm đầu.</p></header>
    <div class="t7k-tool"><div class="t7sl-left">${seg([['Chưa đếm', lines.length - counted, !filter], ['Đã đếm', counted, !!filter], ['Tất cả', lines.length, false]])}
      <label class="t7hw-search t7cn-search">${icon('search')}<input type="search" value="${query}" placeholder="Tìm hoặc quét sản phẩm">${query ? `<button type="button" class="t7sw-x" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '<kbd>/</kbd>'}</label></div><span class="t7cn-kbd"><kbd>Enter</kbd> sang dòng tiếp</span></div>
    <table class="t7sw-table t7cn-t"><thead><tr><th>#</th><th>Sản phẩm</th><th>Lô</th><th>Tình trạng lô</th><th class="is-num">Đếm được</th></tr></thead><tbody>${tbody}${addRow(state === 'unexpected-sheet' ? 'Brav' : '', dd)}</tbody></table>`);
  const missing = lines.length - counted;
  const f = foot(missing ? `Còn ${missing} mặt hàng chưa đếm` : '', !missing, { warn: state === 'submit-error' ? 'Không nộp được kết quả. Vui lòng thử lại.' : '' });
  let overlay = '';
  if (state === 'confirm') overlay = confirmSheet(1280, { title: 'Nộp lần đếm đầu?', desc: 'Sau khi nộp, số sổ và chênh lệch mới được hiển thị. Không sửa được lần đếm này.', confirm: 'Nộp kết quả' });
  if (state === 'cancel') overlay = confirmSheet(1280, { title: 'Hủy phiên kiểm kê?', desc: 'Không tạo điều chỉnh; toàn bộ lịch sử đếm được giữ.', confirm: 'Hủy phiên', danger: true, reason: true });
  return out(body, f, overlay);
}
