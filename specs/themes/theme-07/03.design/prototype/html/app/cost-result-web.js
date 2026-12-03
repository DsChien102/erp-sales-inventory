// SCR-077 Kết quả công bố giá vốn — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Toast + hộp 560", cùng kiểu phiếu nhận / biên bản kiểm kê). iPhone giữ costing.js.
// Web không có trang kết quả (quy tắc 2026-12-02): công bố xong về tab Giá trị kho — dòng "Chốt kỳ 11/2026 · Đã công bố" lên đầu bảng Giá vốn — toast giữa phía trên,
// mở sẵn hộp 560: ✓ "Đã công bố giá vốn 11/2026" + câu; 2 ô số điều chỉnh (Giá vốn xuất · Giá trị tồn); Kỳ ghi nhận · Phương pháp · Sản phẩm có giá vốn mới · Công bố lúc;
// chân Xem báo cáo lãi gộp | Xem báo cáo tồn (nút chữ) · Đóng. Chưa công bố: hộp vàng chỉ Kỳ ghi nhận; tải / không quyền / lỗi: nội dung trong hộp.
import { badge, button, esc, icon, skeleton } from './ds.js';
import { TOTALS, signedMoney } from './costing.js';
import { webValuationPage } from './valuation-web.js';

const NEWROW = `<tr><td><b class="t7vl-b">Chốt kỳ 11/2026</b><small class="t7vl-s">Công bố 01/12/2026 · 09:41</small></td><td class="is-num"><span class="t7-mono">${esc(signedMoney(TOTALS.valueAdjust))}</span></td><td>${badge('Đã công bố', { tone: 'success' })}</td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`;
const toastHtml = (tone, msg) => `<div class="t7-toast t7-toast--${tone} t7rd-toast" role="status"><span class="t7-toast__icon">${icon(tone === 'success' ? 'check' : 'alert')}</span><span class="t7-toast__msg">${esc(msg)}</span><button type="button" class="t7-toast__close" aria-label="Đóng">${icon('close')}</button></div>`;
const dl = (rows) => `<dl class="t7cs-dl">${rows.map(([k, v, mono]) => `<dt>${esc(k)}</dt><dd${mono ? ' class="t7-mono"' : ''}>${esc(v)}</dd>`).join('')}</dl>`;
const dialog = ({ ic = 'check', tone = '', title, sub = '', body, foot }) => `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d" style="width:560px" role="dialog" aria-modal="true" aria-label="${esc(title)}">
  <header class="t7cp-h"><div class="t7cs-t"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><span><h2>${esc(title)}</h2>${sub ? `<small>${esc(sub)}</small>` : ''}</span></div><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
  ${body ? `<div class="t7cp-b">${body}</div>` : ''}<footer>${foot}</footer></section></div>`;
const close = `<span class="t7-grow"></span>${button('Đóng')}`;

/** state: published | not-published | loading | denied | error → { page, overlay } */
export function webCostResult(state) {
  if (state === 'published') {
    const page = webValuationPage('todo-empty').replace('<tbody><tr>', `<tbody>${NEWROW}<tr>`);
    const nums = `<div class="t7cp-n"><div><span>Điều chỉnh giá vốn xuất</span><b class="t7-mono">${esc(signedMoney(TOTALS.cogsAdjust))}</b></div><div><span>Điều chỉnh giá trị tồn</span><b class="t7-mono">${esc(signedMoney(TOTALS.valueAdjust))}</b></div></div>`;
    const body = `${nums}${dl([['Kỳ ghi nhận', '11/2026', true], ['Phương pháp', 'Bình quân liên hoàn'], ['Sản phẩm có giá vốn mới', '7', true], ['Công bố lúc', '01/12/2026 · 09:41', true]])}`;
    const foot = `${button('Xem báo cáo lãi gộp', { variant: 'tertiary' })}${button('Xem báo cáo tồn', { variant: 'tertiary' })}${close}`;
    return { page, overlay: dialog({ title: 'Đã công bố giá vốn 11/2026', sub: 'Phần chênh lệch đã được ghi; giá vốn chính thức mới đã có hiệu lực.', body, foot }) + toastHtml('success', 'Đã công bố giá vốn 11/2026 · giá vốn mới đã có hiệu lực') };
  }
  const page = webValuationPage('todo');
  if (state === 'not-published') return { page, overlay: dialog({ ic: 'alert', tone: 'warn', title: 'Chưa công bố giá vốn', sub: 'Không có điều chỉnh hoặc phiên bản giá vốn mới.', body: dl([['Kỳ ghi nhận', '11/2026', true]]), foot: close }) };
  if (state === 'loading') return { page, overlay: dialog({ ic: 'coins', title: 'Kết quả công bố giá vốn', body: `${skeleton(76, { radius: 10 })}${skeleton(18, { radius: 4, w: '70%' })}${skeleton(18, { radius: 4, w: '55%' })}`, foot: close }) };
  if (state === 'denied') return { page, overlay: dialog({ ic: 'lock', tone: 'warn', title: 'Bạn chưa có quyền xem kết quả công bố giá vốn', sub: 'Chỉ chủ cửa hàng xem và công bố giá vốn.', foot: close }) };
  return { page, overlay: dialog({ ic: 'error', tone: 'danger', title: 'Không tải được kết quả công bố giá vốn', sub: 'Kiểm tra kết nối rồi thử lại.', foot: `<span class="t7-grow"></span>${button('Đóng', { variant: 'secondary' })}${button('Thử lại')}` }) };
}
