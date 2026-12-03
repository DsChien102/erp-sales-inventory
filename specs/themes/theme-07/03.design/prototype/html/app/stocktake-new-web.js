// SCR-043 Tạo phiên kiểm kê — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Thẻ 720 + thanh bước", cùng kiểu Lập phiếu nhận). iPhone giữ stocktake.js.
// Trang toàn màn của luồng kiểm kê (quy tắc 2026-12-02): "‹ Kho · Kiểm kê" + tiêu đề + thanh bước Tạo phiên · Đếm mù · Đếm lại · Ghi nhận
// (stocktakeFlowPage — dùng lại cho các bước sau). Thẻ 720: "Phạm vi *" 3 ô chọn (Toàn kho · Theo sản phẩm · Theo lô; chọn SP / lô = ô tìm
// thả xuống ngay dưới, không sheet); "Người đếm *" ô chọn từng thành viên; "Lý do kiểm kê *" + gợi ý bấm nhanh; câu ⓘ đếm mù.
// Chân dính đáy: "Sẽ đếm n mặt hàng" / lý do chặn · Huỷ · "Mở phiên kiểm kê" → hộp xác nhận 480.
import { button, esc, icon, skeleton } from './ds.js';
import { confirmSheet } from './stocktake.js';

const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Kiểm kê</a>`;
const STEPS = ['Tạo phiên', 'Đếm mù', 'Đếm lại', 'Ghi nhận'];
/** Thanh bước luồng kiểm kê. step: 0…3 */
export const stocktakeSteps = (step) => `<ol class="t7rn-steps">${STEPS.map((t, i) => `<li class="${i === step ? 'is-on' : i < step ? 'is-done' : ''}"><i>${i < step ? icon('check') : i + 1}</i><span>${t}</span></li>`).join('<li class="t7rn-sep" aria-hidden="true"></li>')}</ol>`;
/** Khung trang toàn màn của luồng kiểm kê. opts.wide: bỏ cột 720 giữa. */
export const stocktakeFlowPage = (step, title, body, foot, { wide = false } = {}) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap ${wide ? 't7rn-wrap--wide' : 't7rn-wrap--center'}">
  <header class="t7rn-head"><div>${crumb}<h1>${esc(title)}</h1></div>${stocktakeSteps(step)}</header>${body}</div><footer class="t7rn-foot">${foot}</footer></div>`;

const radio = (on) => `<span class="t7rn-radio${on ? ' is-on' : ''}"></span>`;
const opt = (t, d, on) => `<button type="button" class="t7rn-opt${on ? ' is-on' : ''}" aria-pressed="${on}">${radio(on)}<span class="t7rn-t"><b>${esc(t)}</b>${d ? `<small>${esc(d)}</small>` : ''}</span></button>`;
const PEOPLE = [['Lê Quốc Bảo', 'Nhân viên kho'], ['Phạm Thu Hà', 'Chủ cửa hàng']];
const REASONS = ['Kiểm kê định kỳ', 'Nghi lệch tồn', 'Hàng hết hạn / hư hỏng'];
const PRODUCTS = [['Nobivac DHPPi', 'SP-000184 · 2 mặt hàng'], ['Tylosin 20%', 'SP-000122 · 2 mặt hàng'], ['Amox 500', 'SP-000066 · 1 mặt hàng'], ['Frontline Plus chó 10–20kg', 'SP-000203 · 1 mặt hàng']];

/** kind: 0 toàn kho | 1 sản phẩm | 2 lô. target: phạm vi đã chọn. */
const STATE = {
  all: { kind: 0, count: 10 },
  product: { kind: 1, target: 'Nobivac DHPPi', detail: 'SP-000184 · Lô DH2509, DH2507', count: 2 },
  'lot-unpicked': { kind: 2, count: 0 },
  'from-expired': { kind: 2, target: 'Tylosin 20% · Lô TY2408', detail: 'Hết hạn 31/10/2026 · mở từ Chi tiết tồn', count: 1 },
  'reason-empty': { kind: 0, count: 10, reason: '' },
  conflict: { kind: 0, count: 10, conflict: true },
  'submit-error': { kind: 1, target: 'Tylosin 20%', detail: 'SP-000122 · Lô TY2408, TY2511', count: 2, submitError: true },
  'scope-sheet': { kind: 1, count: 0, query: 'Tylo' },
  confirm: { kind: 0, count: 10 },
};

/** state: all | product | lot-unpicked | from-expired | reason-empty | conflict | submit-error | scope-sheet | confirm | loading | error */
export function webStocktakeCreatePage(state) {
  const foot = (note, on, warn = '') => `${warn ? `<span class="t7sc-warn">${icon('alert')}${esc(warn)}</span>` : `<span>${esc(note)}</span>`}${button('Huỷ', { variant: 'secondary' })}${button('Mở phiên kiểm kê', { disabled: !on })}`;
  if (state === 'loading') {
    const body = `<section class="t7hw-card t7rn-card"><div class="t7rn-sec">${skeleton(22, { radius: 6, w: '120px' })}<div class="t7sc-3">${skeleton(64, { radius: 10 }).repeat(3)}</div></div><div class="t7rn-sec">${skeleton(22, { radius: 6, w: '120px' })}<div class="t7rn-list">${skeleton(64, { radius: 10 }).repeat(2)}</div></div></section>`;
    return { page: stocktakeFlowPage(0, 'Tạo phiên kiểm kê', body, foot('', false)), overlay: '' };
  }
  if (state === 'error') {
    const body = `<section class="t7hw-card t7rn-card"><div class="t7sd-center"><span class="t7hw-ic t7hw-ic--danger">${icon('error')}</span><b>Không tải được dữ liệu kiểm kê</b><p>Kiểm tra kết nối rồi thử lại.</p>${button('Thử lại', { variant: 'secondary' })}</div></section>`;
    return { page: stocktakeFlowPage(0, 'Tạo phiên kiểm kê', body, foot('', false)), overlay: '' };
  }
  const s = { reason: 'Kiểm kê định kỳ', ...STATE[state] };
  const known = s.kind === 0 || !!s.target;
  const scopes = [['Toàn kho', '10 mặt hàng · 8 sản phẩm'], ['Theo sản phẩm', 'Chọn một sản phẩm'], ['Theo lô', 'Chọn lô cụ thể, vd. lô hết hạn']];
  let pick = '';
  if (s.kind && s.target) {
    pick = `<div class="t7sc-picked">${icon(s.kind === 1 ? 'mInventory' : 'alert')}<span class="t7rn-t"><b>${esc(s.target)}</b><small>${esc(s.detail)} · ${s.count} mặt hàng</small></span><a class="t7hw-link">Đổi</a></div>`;
  } else if (s.kind) {
    const q = s.query || '';
    const list = q ? `<ul class="t7ln4-dd t7sc-dd">${PRODUCTS.filter(([n]) => n.toLowerCase().includes(q.toLowerCase())).map(([n, c]) => `<li><b>${esc(n)}</b><small>${esc(c)}</small></li>`).join('')}</ul>` : '';
    pick = `<div class="t7sc-find"><label class="t7hw-search">${icon('search')}<input type="search" value="${esc(q)}" placeholder="${s.kind === 1 ? 'Tìm sản phẩm theo tên, mã' : 'Tìm lô theo mã lô hoặc tên sản phẩm'}"></label>${list}</div>`;
  }
  const conflict = s.conflict ? `<div class="t7sc-conflict">${icon('alert')}<span><b>Phạm vi đang có phiên khác</b>KK-261201-01 đang kiểm Toàn kho. Mở phiên đó hoặc chọn phạm vi khác.</span>${button('Mở phiên đang kiểm', { variant: 'secondary', size: 'small' })}</div>` : '';
  const reasonOk = !!s.reason;
  const body = `${conflict}<section class="t7hw-card t7rn-card">
    <div class="t7rn-sec"><h2>Phạm vi <i>*</i></h2><div class="t7sc-3">${scopes.map(([t, d], i) => opt(t, d, i === s.kind)).join('')}</div>${pick}</div>
    <div class="t7rn-sec"><h2>Người đếm <i>*</i></h2><div class="t7rn-list">${PEOPLE.map(([n, r], i) => opt(n, r, i === 0)).join('')}</div></div>
    <div class="t7rn-sec"><div class="t7-field${reasonOk ? '' : ' is-invalid'}"><span class="t7-label">Lý do kiểm kê <i class="t7sc-req">*</i></span><span class="t7-input${reasonOk ? '' : ' is-invalid'}"><input type="text" value="${esc(s.reason)}" placeholder="Nhập lý do kiểm kê" aria-invalid="${!reasonOk}"></span>
      ${reasonOk ? '' : '<span class="t7-error">Nhập lý do kiểm kê</span>'}<span class="t7sc-chips">${REASONS.map((r) => `<a class="t7sc-chip${r === s.reason ? ' is-on' : ''}">${esc(r)}</a>`).join('')}</span></div>
      <p class="t7ln-note">${icon('info')}Đếm mù: người đếm không thấy số sổ cho tới khi nộp lần đếm đầu. Hàng vẫn bán, nhận bình thường trong lúc kiểm.</p></div></section>`;
  const blocker = !known ? 'Chọn phạm vi cụ thể' : !reasonOk ? 'Nhập lý do kiểm kê' : s.conflict ? 'Chọn phạm vi khác' : '';
  const note = blocker || `Sẽ đếm ${s.count} mặt hàng`;
  const page = stocktakeFlowPage(0, 'Tạo phiên kiểm kê', body, foot(note, !blocker, s.submitError ? 'Không mở được phiên. Kiểm tra kết nối rồi thử lại.' : ''));
  const overlay = state === 'confirm' ? confirmSheet(1280, { title: 'Mở phiên kiểm kê?', desc: 'Phiên sẽ đếm 10 mặt hàng. Hàng vẫn bán, nhận bình thường trong lúc kiểm.', confirm: 'Mở phiên' }) : '';
  return { page, overlay };
}
