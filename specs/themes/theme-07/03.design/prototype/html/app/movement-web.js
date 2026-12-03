// SCR-056 Chi tiết biến động — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Hộp 640 trên Thẻ kho"). iPhone giữ report.js.
// Bấm dòng sổ ở Thẻ kho → hộp 640 (dòng vừa bấm sáng): đầu "<Diễn giải> <chứng từ>" + "<sản phẩm> · Lô …" | ×; khối lớn Trước → Sau (±số đỏ / xanh ở giữa);
// "Nguồn" 3 mốc nằm ngang; Ngày nghiệp vụ · Ngày ghi nhận · Người thực hiện · Tác động giá trị (trừ nhân viên); chân Đóng | Mở phiếu gốc.
// Khối Trước → Sau dạng hình, mốc ngang, gộp Giá trị vào thông tin là thêm cho web.
import { button, esc, icon, skeleton } from './ds.js';
import { byId } from './data.js';
import { MOVES, movementLabel } from './report.js';
import { webStockCardPage } from './stock-card-web.js';
import { webReportPage } from './report-web.js';

const q = (n) => n.toLocaleString('de-DE');
const sm = (n) => `${n < 0 ? '−' : '+'}${Math.abs(n).toLocaleString('de-DE')} đ`;
const dialog = (head, body, foot) => `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d" style="width:640px" role="dialog" aria-modal="true" aria-label="Chi tiết biến động">
  <header class="t7cp-h">${head}<button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>${body ? `<div class="t7cp-b">${body}</div>` : ''}<footer><span class="t7-grow"></span>${foot}</footer></section></div>`;
const plainHead = (ic, tone, t, d = '') => `<div class="t7cs-t"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><span><h2>${esc(t)}</h2>${d ? `<small>${esc(d)}</small>` : ''}</span></div>`;

/** state: sale | count | receipt | staff | loading | error | denied → { page, overlay } */
export function webMovementPage(state) {
  const bgState = state === 'staff' ? 'no-lot' : 'lots';
  // Ca Kiểm kê (Tylosin): prototype chưa có sổ Tylosin → nền là bảng NXT tháng 11 thay vì thẻ kho Nobivac.
  let page = state === 'count' ? webReportPage('last-month') : webStockCardPage(bgState);
  const close = button('Đóng', { variant: 'secondary' });
  if (state === 'loading') return { page, overlay: dialog(plainHead('receipt', '', 'Chi tiết biến động'), `${skeleton(96, { radius: 12 })}${skeleton(60, { radius: 8 })}${skeleton(120, { radius: 8 })}`, close) };
  if (state === 'error') return { page, overlay: dialog(plainHead('error', 'danger', 'Không tải được chi tiết biến động.', 'Kiểm tra kết nối rồi thử lại.'), '', `${close}${button('Thử lại')}`) };
  if (state === 'denied') return { page, overlay: dialog(plainHead('lock', 'warn', 'Bạn chưa có quyền xem chi tiết biến động', 'Liên hệ chủ cửa hàng để được cấp quyền xem Kho.'), '', close) };

  const m = MOVES[state] || MOVES.sale;
  const p = byId(m.id);
  const after = m.before + m.delta;
  const label = movementLabel(m.kind, m.intent, m.reason);
  const lot = p.lotTracked && m.lot ? m.lot : '';
  // dòng sổ tương ứng sáng lên (bản prototype: chỉ khớp được khi dòng có trên thẻ kho đang vẽ)
  page = page.replace(`<td class="t7-mono">${esc(m.doc)}</td>`, `<td class="t7-mono">${esc(m.doc)}</td><!--sel-->`).replace(/<tr>(<td class="t7-mono">[^<]*<\/td><td class="t7-mono">[^<]*<\/td><!--sel-->)/, '<tr class="is-sel">$1');
  const out = m.delta < 0;
  const hero = `<div class="t7mv-hero"><div><span>Trước</span><b class="t7-mono">${q(m.before)}</b></div><div class="t7mv-arrow"><em class="t7-mono ${out ? 'is-out' : 'is-in'}">${out ? '−' : '+'}${q(Math.abs(m.delta))} ${esc(p.uom)}</em>${icon('chevronRight')}</div><div><span>Sau</span><b class="t7-mono">${q(after)}</b></div><small>${esc(p.uom)}${lot ? ` · Lô ${esc(lot)}` : ''}</small></div>`;
  const move = m.delta === 0 ? 'Tồn không đổi' : `${out ? 'Tồn giảm' : 'Tồn tăng'} ${q(Math.abs(m.delta))} ${p.uom}`;
  const steps = [['checkCircle', m.doc, 'Giao dịch nguồn được hoàn tất'], ['info', 'Đã ghi nhận kho', m.at], ['edit', move, `Số dư sau biến động: ${q(after)} ${p.uom}`]];
  const tl = `<ol class="t7mv-h">${steps.map(([ic, t, d]) => `<li><i>${icon(ic)}</i><b>${esc(t)}</b><small>${esc(d)}</small></li>`).join('')}</ol>`;
  const rows = [['Ngày nghiệp vụ', m.date, 1], ['Ngày ghi nhận', m.at, 1], ['Người thực hiện', m.actor], ...(m.value == null ? [] : [['Tác động giá trị', sm(m.value), 1]])];
  const dl = `<dl class="t7cs-dl t7pd-dl">${rows.map(([k, v, mono]) => `<dt>${esc(k)}</dt><dd${mono ? ' class="t7-mono"' : ''}>${esc(v)}</dd>`).join('')}</dl>`;
  const head = `<div class="t7cs-t"><span class="t7hw-ic${out ? ' t7hw-ic--danger' : ''}">${icon(out ? 'receipt' : 'box')}</span><span><h2>${esc(label)} <span class="t7-mono">${esc(m.doc)}</span></h2><small>${esc(p.name)}${lot ? ` · Lô ${esc(lot)}` : ''}</small></span></div>`;
  return { page, overlay: dialog(head, `${hero}<span class="t7cp-cap">Nguồn</span>${tl}${dl}`, `${close}${button('Mở phiếu gốc')}`) };
}
