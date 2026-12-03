// P4 · kết quả Ghi nhận chiết khấu — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Toast + hộp 600"). iPhone giữ supplier.js.
// Web không trang kết quả: ghi xong về Chi tiết chương trình (trạng thái Đã ghi nhận) + toast + hộp 600: ✓ "Đã ghi nhận chiết khấu" + câu; 2 ô số (Giảm giá trị tồn ·
// Giảm giá vốn hàng đã bán); bảng "Tồn kho đã đổi" (Bình quân cũ · mới · Giảm — cột Giảm thêm cho web); Chứng từ; chân Về Kho | Đóng. Tải / lỗi: nội dung trong hộp.
import { button, esc, icon, skeleton } from './ds.js';
import { groupPlain } from './costing.js';
import { REBATE as R, SUPPLIERS, prog } from './supplier.js';
import { webProgramDetailPage } from './program-detail-web.js';

const vnd = (v) => `${groupPlain(v)} đ`;
const AV = { ...prog('av-rebate'), status: 'RECORDED', rebate: { doc: 'CK-AV-2611', date: '01/12/2026', amount: R.proposed, inv: R.inv, cogs: R.cogs, at: '01/12/2026 09:41' } };
const toast = `<div class="t7-toast t7-toast--success t7rd-toast" role="status"><span class="t7-toast__icon">${icon('check')}</span><span class="t7-toast__msg">Đã ghi nhận chiết khấu ${vnd(R.proposed)} · bình quân ${R.alloc.length} sản phẩm đã giảm</span><button type="button" class="t7-toast__close" aria-label="Đóng">${icon('close')}</button></div>`;
const dialog = ({ ic = 'check', tone = '', title, sub = '', body = '', foot }) => `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d" style="width:600px" role="dialog" aria-modal="true" aria-label="${esc(title)}">
  <header class="t7cp-h"><div class="t7cs-t"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><span><h2>${esc(title)}</h2>${sub ? `<small>${esc(sub)}</small>` : ''}</span></div><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
  ${body ? `<div class="t7cp-b">${body}</div>` : ''}<footer>${foot}</footer></section></div>`;

/** state: done | stock-changed | loading | error → { page, overlay } */
export function webRebateResult(state) {
  const page = webProgramDetailPage('recorded', { program: AV }).page;
  if (state === 'loading') return { page, overlay: dialog({ ic: 'coins', title: 'Kết quả ghi nhận chiết khấu', body: `${skeleton(76, { radius: 10 })}${skeleton(96, { radius: 8 })}`, foot: `<span class="t7-grow"></span>${button('Đóng')}` }) };
  if (state === 'error') return { page, overlay: dialog({ ic: 'error', tone: 'danger', title: 'Không tải được kết quả chiết khấu', sub: 'Kiểm tra kết nối rồi thử lại.', foot: `<span class="t7-grow"></span>${button('Đóng', { variant: 'secondary' })}${button('Thử lại')}` }) };
  const nums = `<div class="t7cp-n"><div><span>Giảm giá trị tồn</span><b class="t7-mono">${vnd(R.inv)}</b></div><div><span>Giảm giá vốn hàng đã bán</span><b class="t7-mono">${vnd(R.cogs)}</b></div></div>`;
  const table = `<table class="t7sw-table t7rx-t"><thead><tr><th>Sản phẩm</th><th class="is-num">Bình quân cũ (đ/${AV.uom})</th><th class="is-num">Bình quân mới</th><th class="is-num">Giảm</th></tr></thead><tbody>${R.alloc.map((a) => `<tr><td><b class="t7vl-b">${esc(a.name)}</b></td><td class="is-num t7-mono">${groupPlain(a.before)}</td><td class="is-num t7-mono"><b>${groupPlain(a.after)}</b></td><td class="is-num t7-mono t7rx-dn">−${groupPlain(a.before - a.after)}</td></tr>`).join('')}</tbody></table>`;
  const note = state === 'stock-changed' ? `<p class="t7rx-note">${icon('info')}Tồn đã đổi từ lúc xem trước, số đã tính lại theo tồn hiện tại.</p>` : '';
  const body = `${nums}${note}<span class="t7cp-cap">Tồn kho đã đổi</span>${table}<dl class="t7cs-dl"><dt>Chứng từ</dt><dd class="t7-mono">${AV.rebate.doc} · ${AV.rebate.date}</dd></dl>`;
  const foot = `${button('Về Kho', { variant: 'tertiary' })}<span class="t7-grow"></span>${button('Đóng')}`;
  return { page, overlay: dialog({ title: 'Đã ghi nhận chiết khấu', sub: `${vnd(R.proposed)} từ ${SUPPLIERS[AV.sup]} cho chương trình "${AV.name}".`, body, foot }) + toast };
}
