// AI-01 "Hỏi Mosaic Retail" — bản WEB (≥ 1024) chốt 2026-12-03 qua Impeccable Live (phương án 3). iPhone vẫn dùng askPage (ask.js), không đổi.
// Bố cục: giữ màn ngoài khung (app bar + ←, không thanh bên) như Flutter; cột hội thoại 840 canh giữa.
//   - Tin trợ lý: biểu tượng tròn 32 + nhãn "Mosaic Retail" + bong bóng (góc trên trái nhọn). Màn trống: lời chào là tin đầu của trợ lý.
//   - Tin hỏi: bong bóng xanh canh phải, tối đa 80% CỘT (không theo cửa sổ).
//   - Đang chờ: tin trợ lý có 3 chấm động + chữ chờ.
//   - Dải nhập hết bề ngang, nền trắng, gạch trên; bên trong cột 840: câu gợi ý (chỉ khi màn trống, ngay trên ô nhập),
//     ô nhập nhiều dòng + bộ đếm N/500 + nút gửi 40, rồi "Còn N câu hỏi hôm nay." và câu nhắc.
import { button, esc, icon } from './ds.js';
import {
  ERROR_TEXT, FOOTER, GREETING, HINT, LOCKED_HINT, MAX_QUESTION, OFFLINE_TEXT, SUGGESTIONS, WAITING_SLOW_TEXT, WAITING_TEXT,
  canRetry, drawable, formatCell, isLocked, isNumeric, openLocation, remainingOf, replyTone, showRemaining,
} from './ask.js';

export const ASSISTANT_NAME = 'Mosaic Retail';

/**
 * Bảng kết quả web (chốt 2026-12-03 qua Live, thay VTable trong bong bóng): khối riêng dưới bong bóng chữ (không lồng),
 * đầu khối là tiêu đề; đầu cột chữ thường nền xám nhạt; cột đầu giãn hết chỗ còn lại và xuống dòng (không cắt "…"),
 * cột khác co theo nội dung, số canh phải chữ số đều; dòng mở được: chữ xanh + › cuối dòng + nền xanh nhạt khi rê;
 * dòng không mở được không có hiệu ứng bấm.
 */
export function resultBlock(block) {
  const head = block.title ? `<header class="aw-table-head"><h3>${esc(block.title)}</h3></header>` : '';
  const th = block.columns.map((c) => `<th class="${isNumeric(c.kind) ? 'is-num' : ''}">${esc(c.name)}</th>`).join('');
  const rows = block.rows.map((row) => {
    const open = openLocation(row.open) != null;
    const tds = block.columns.map((c, i) => `<td class="${[isNumeric(c.kind) ? 'is-num' : '', i === 0 ? 'aw-table__name' : ''].filter(Boolean).join(' ')}">${esc(formatCell(c.kind, row.cells[c.key]))}</td>`).join('');
    return `<tr${open ? ' class="is-open"' : ''}>${tds}<td class="aw-table__go">${open ? icon('chevronRight') : ''}</td></tr>`;
  }).join('');
  return `<section class="aw-table-block">${head}<table class="aw-table"><thead><tr>${th}<th class="aw-table__go" aria-hidden="true"></th></tr></thead><tbody>${rows}</tbody></table></section>`;
}

/**
 * Tin của trợ lý: biểu tượng + nhãn + bong bóng chữ (tone plain | warning | danger), rồi các khối bảng (nếu có) bên dưới.
 * Có bảng → thân tin hết cột.
 */
function assistantMsg(inner, { tone = 'plain', tables = '' } = {}) {
  const bubble = inner ? `<div class="aw-bubble aw-bubble--${tone}">${inner}</div>` : '';
  return `<div class="aw-msg"><span class="aw-avatar">${icon('zap')}</span><div class="aw-msg__body${tables ? ' is-full' : ''}"><b class="aw-who">${esc(ASSISTANT_NAME)}</b>${bubble}${tables}</div></div>`;
}

function message(m, { isLast }) {
  switch (m.kind) {
    case 'user':
      return `<div class="aw-row aw-row--end"><div class="aw-user">${esc(m.text)}</div></div>`;
    case 'error':
      return assistantMsg(`<p class="aw-text">${esc(m.offline ? OFFLINE_TEXT : ERROR_TEXT)}</p>${isLast ? `<div class="aw-retry">${button('Thử lại', { variant: 'secondary' })}</div>` : ''}`, { tone: 'danger' });
    case 'assistant': {
      const blocks = m.reply.blocks.filter(drawable);
      const retry = isLast && canRetry(m) ? `<div class="aw-retry">${button('Thử lại', { variant: 'secondary' })}</div>` : '';
      const inner = `${m.reply.text ? `<p class="aw-text">${esc(m.reply.text)}</p>` : ''}${retry}`;
      return assistantMsg(inner, { tone: replyTone(m.reply.status), tables: blocks.map(resultBlock).join('') });
    }
    default: return '';
  }
}

const waitingMsg = (slow) => assistantMsg(`<p class="aw-text aw-text--secondary aw-wait"><span class="aw-dots" aria-hidden="true"><i></i><i></i><i></i></span>${esc(slow ? WAITING_SLOW_TEXT : WAITING_TEXT)}</p>`);

/** Màn /ask trên web. v: { width, messages, waiting, slow, draft, focused }. */
export function askWebPage(v) {
  const { messages, waiting } = v;
  const locked = isLocked(messages);
  const remaining = remainingOf(messages);
  const empty = messages.length === 0 && !waiting;
  const list = [
    empty ? assistantMsg(`<p class="aw-text">${esc(GREETING)}</p>`) : '',
    ...messages.map((m, i) => message(m, { isLast: i === messages.length - 1 })),
    waiting ? waitingMsg(v.slow) : '',
  ].filter(Boolean).map((html) => `<div class="aw-item">${html}</div>`).join('');
  const draft = v.draft || '';
  const chips = empty ? `<div class="aw-chips">${SUGGESTIONS.map((s) => `<button type="button" class="aw-chip" data-ask="${esc(s)}">${esc(s)}</button>`).join('')}</div>` : '';
  const composer = `<div class="aw-composer${v.focused ? ' is-focus' : ''}${locked ? ' is-disabled' : ''}">
        <textarea rows="1" maxlength="${MAX_QUESTION}" placeholder="${esc(locked ? LOCKED_HINT : HINT)}" aria-label="Câu hỏi" enterkeyhint="send"${locked ? ' disabled' : ''}>${esc(draft)}</textarea>
        <span class="aw-count">${draft.length}/${MAX_QUESTION}</span>
        <button type="button" class="aw-send" aria-label="Gửi"${waiting || locked || !draft.trim() ? ' disabled' : ''}>${icon('send')}</button>
      </div>`;
  const footer = `${showRemaining(remaining) ? `<p class="aw-remaining">Còn ${remaining} câu hỏi hôm nay.</p>` : ''}<p class="aw-note">${esc(FOOTER)}</p>`;
  return `<div class="ai-page" data-layout="web">
    <header class="ai-appbar has-lead"><span class="ai-appbar__lead"><button type="button" class="ai-appbar__back" aria-label="Quay lại">${icon('chevronLeft')}</button></span><div class="ai-appbar__titles"><h1 class="ai-appbar__title">Hỏi Mosaic Retail</h1></div></header>
    <div class="aw-scroll" data-scroll-end><div class="aw-col aw-list" aria-live="polite">${list}</div></div>
    <div class="aw-dock"><div class="aw-col">${chips}${composer}<div class="aw-footer">${footer}</div></div></div>
  </div>`;
}
