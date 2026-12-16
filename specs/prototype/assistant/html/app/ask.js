// AI-01 "Hỏi Mosaic Retail" (/ask) — vẽ y nguyên Flutter, không thiết kế lại. Nguồn (apps/erp/lib/features/assistant/):
//   presentation/pages/ask_assistant_page.dart            khung màn: VAppBar, ListView(đệm 16) trong cột ≤ 840, ô nhập + chân trong SafeArea(top: false) cột ≤ 840
//   presentation/widgets/assistant_suggestions.dart       lời chào + 4 câu gợi ý (pill, viền borderInput, cao ≥ 44)
//   presentation/widgets/assistant_message_bubble.dart    bong bóng hỏi / trả lời / lỗi / đang chờ
//   presentation/widgets/assistant_result_table.dart      bảng: lưới VTable khi khung bảng ≥ 600, hẹp hơn thì từng thẻ
//   presentation/widgets/assistant_composer.dart          VTextField + VButton.icon(send)
//   presentation/widgets/assistant_footer.dart            "Còn N câu hỏi hôm nay." (≤ 10) + câu nhắc
//   presentation/assistant_cell_format.dart, assistant_open_target.dart, data/models/assistant_reply.dart, logic/ask_assistant_{cubit,state}.dart
import { appBar, button, esc, icon, iconButton, input, table, TABLET } from './ds.js';

// ---------------------------------------------------------------- chữ (nguyên văn Dart)
export const GREETING = 'Chào bạn! Mình giúp bạn xem nhanh số liệu cửa hàng. Thử hỏi:';
export const SUGGESTIONS = [
  'Hôm nay bán được bao nhiêu?',
  'Hàng nào sắp hết, nên nhập bao nhiêu?',
  'Khách nào đang nợ?',
  '5 mặt hàng bán chạy tháng này?',
];
export const HINT = 'Hỏi về doanh thu, tồn kho, công nợ…';
export const LOCKED_HINT = 'Đã hết lượt hôm nay';
export const FOOTER = 'Trợ lý AI có thể hiểu nhầm câu hỏi. Số liệu trong bảng lấy trực tiếp từ dữ liệu cửa hàng.';
export const ERROR_TEXT = 'Có lỗi khi trả lời. Bạn thử lại nhé.';
export const OFFLINE_TEXT = 'Không có kết nối mạng.';
export const WAITING_TEXT = 'Đang trả lời…';
export const WAITING_SLOW_TEXT = 'Vẫn đang xử lý, chờ chút nhé…';
/** AskAssistantCubit.maxQuestionLength; AssistantFooter.remainingThreshold. */
export const MAX_QUESTION = 500;
export const REMAINING_THRESHOLD = 10;
/** Cột nội dung: ConstrainedBox(maxWidth: 840) cho cả danh sách lẫn ô nhập. */
export const COLUMN_MAX = 840;

// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/** int.round() của Dart: nửa ra xa số 0 (JS Math.round làm tròn nửa lên). */
const dartRound = (n) => Math.sign(n) * Math.round(Math.abs(n));

/** MoneyFormatter.formatMinorPlain: nhóm nghìn bằng dấu chấm. */
export function groupDigits(n) {
  const neg = n < 0;
  const digits = String(Math.abs(Math.trunc(n)));
  return `${neg ? '-' : ''}${digits.replace(/\B(?=(\d{3})+(?!\d))/g, '.')}`;
}

/** _decimal: tối đa 1 số lẻ, nghìn bằng dấu chấm, thập phân bằng dấu phẩy. */
function decimal(value) {
  const rounded = Number(value.toFixed(1));
  const whole = Math.trunc(rounded);
  const fraction = Math.round((Math.abs(rounded) - Math.abs(whole)) * 10);
  const sign = rounded < 0 ? '-' : '';
  const grouped = groupDigits(Math.abs(whole));
  return fraction === 0 ? `${sign}${grouped}` : `${sign}${grouped},${fraction}`;
}

/** formatAssistantCell(kind, value). kind: chu | tien | so | ngay | phan_tram (kiểu khác → chu như _kindFrom). */
export function formatCell(kind, value) {
  if (value == null) return '—';
  const num = typeof value === 'number' && Number.isFinite(value);
  switch (kind) {
    case 'tien': return num ? `${groupDigits(dartRound(value))}đ` : String(value);
    case 'so': return num ? decimal(value) : String(value);
    case 'phan_tram': return num ? `${decimal(value)}%` : String(value);
    case 'ngay': {
      const m = typeof value === 'string' ? /^(\d{4})-(\d{2})-(\d{2})/.exec(value) : null;
      return m ? `${m[3]}/${m[2]}/${m[1]}` : String(value);
    }
    default: return String(value);
  }
}

/** _isNumeric: tien / so / phan_tram canh phải. */
export const isNumeric = (kind) => kind === 'tien' || kind === 'so' || kind === 'phan_tram';

/** assistantOpenLocation: san_pham / khach_hang / don_ban → route; id rỗng hoặc loại lạ → null. */
export function openLocation(target) {
  if (!target) return null;
  const id = String(target.id ?? '').trim();
  if (!id) return null;
  const enc = encodeURIComponent(id);
  return { san_pham: `/products/items/${enc}/view`, khach_hang: `/partner/${enc}/view`, don_ban: `/orders/${enc}` }[target.loai] ?? null;
}

/** _drawable: có cột và có dòng. */
export const drawable = (block) => block.columns.length > 0 && block.rows.length > 0;

/**
 * Màu bong bóng trả lời: loi → (dangerBg, danger); ok / tro_chuyen → (surface, borderDefault); còn lại → (warningBg, warning).
 * Viền màu chỉ khi là "vấn đề" (khác ok / tro_chuyen). Trạng thái lạ từ server → loi (_statusFrom).
 */
const STATUSES = ['ok', 'tro_chuyen', 'ngoai_pham_vi', 'chua_ho_tro', 'tu_choi', 'khong_quyen', 'loi', 'het_luot', 'ban'];
export function replyTone(status) {
  const s = STATUSES.includes(status) ? status : 'loi';
  if (s === 'ok' || s === 'tro_chuyen') return 'plain';
  return s === 'loi' ? 'danger' : 'warning';
}

/** Có hiện nút "Thử lại" khi là tin cuối: lỗi mạng/hệ thống, hoặc trả lời ban / loi. */
export const canRetry = (m) => m.kind === 'error' || (m.kind === 'assistant' && ['ban', 'loi'].includes(m.reply.status));

/** AssistantFooter: hiện số lượt khi remaining != null và ≤ 10. */
export const showRemaining = (remaining) => remaining != null && remaining <= REMAINING_THRESHOLD;

/** Cubit: locked khi đã nhận het_luot (giữ khoá suốt phiên màn). */
export const isLocked = (messages) => messages.some((m) => m.kind === 'assistant' && m.reply.status === 'het_luot');

/** remaining = luot_con_lai của câu trả lời gần nhất có giá trị (reply.remaining ?? state.remaining). */
export function remainingOf(messages) {
  let r = null;
  for (const m of messages) if (m.kind === 'assistant' && m.reply.remaining != null) r = m.reply.remaining;
  return r;
}

/** Bề ngang khung bảng trong bong bóng: cột (≤ 840) − đệm ListView 2 × 16 − đệm bong bóng 2 × 12 − viền 2 × 1. */
export const tableWidth = (windowWidth) => Math.min(windowWidth, COLUMN_MAX) - 32 - 24 - 2;

// ---------------------------------------------------------------- vẽ

/** AssistantResultTable: tiêu đề headingH4 + khe 8, rồi lưới (≥ 600) hoặc thẻ. */
function resultTable(block, windowWidth) {
  const title = block.title ? `<h3 class="ai-table-title">${esc(block.title)}</h3>` : '';
  return `<div class="ai-result">${title}${tableWidth(windowWidth) >= TABLET ? grid(block) : cards(block)}</div>`;
}

/** _Grid: VTable, cột đầu flex 3, các cột khác flex 1; ô VText 1 dòng "…"; ô đầu chữ textBrand khi dòng mở được. onRowTap luôn gắn. */
function grid(block) {
  return table({
    headers: block.columns.map((c) => ({ title: c.name, numeric: isNumeric(c.kind) })),
    widths: block.columns.map((_, i) => (i === 0 ? 3 : 1)),
    tappable: true,
    rows: block.rows.map((row) => block.columns.map((c, i) => {
      const brand = i === 0 && openLocation(row.open) != null;
      return `<span class="ai-cell${brand ? ' is-brand' : ''}">${esc(formatCell(c.kind, row.cells[c.key]))}</span>`;
    })),
  });
}

/**
 * iPhone (< 600) — chốt Impeccable Live 2026-12-06, PA1 "Danh sách gọn" (CSS .atb ở ai.css): bỏ thẻ viền riêng; các dòng sát mép bong bóng,
 * gạch Hairline giữa dòng (và trên dòng đầu). Mỗi dòng: tên (cột đầu, 14 w600, 1 dòng "…"; chữ xanh khi mở được)
 * + dòng phụ 12 xám "nhãn giá trị · …" (giá trị đậm đen) | cột số cuối cùng nổi bên phải (nhãn 11 xám trên, số 18 w700 xanh);
 * dòng mở được thêm › 16 xám ở mép phải (chốt Live cùng ngày, PA1 "Thêm ›"; áp cả rankList).
 */
function cards(block) {
  const [first, ...rest] = block.columns;
  if (rest.length === 1 && isNumeric(rest[0].kind)) return rankList(block);
  // Cột nổi bên phải = cột SỐ cuối cùng (tiền / số / phần trăm); không có cột số thì mọi cột vào dòng phụ.
  const lastNum = rest.map((c) => isNumeric(c.kind)).lastIndexOf(true);
  const last = lastNum >= 0 ? rest[lastNum] : null;
  const mid = rest.filter((c) => c !== last);
  const val = (c, row) => esc(formatCell(c.kind, row.cells[c.key]));
  return `<div class="atb-list">${block.rows.map((row) => {
    const open = openLocation(row.open) != null;
    const tag = open ? 'button type="button"' : 'div';
    const sub = mid.length ? `<span>${mid.map((c) => `${esc(c.name)} <em>${val(c, row)}</em>`).join(' · ')}</span>` : '';
    const end = last ? `<span class="atb-row__end"><small>${esc(last.name)}</small><strong>${val(last, row)}</strong></span>` : '';
    return `<${tag} class="atb-row${open ? ' is-open' : ''}"><span class="atb-row__main"><b>${val(first, row)}</b>${sub}</span>${end}${open ? icon('chevronRight', 'atb-chev') : ''}</${open ? 'button' : 'div'}>`;
  }).join('')}</div>`;
}

/**
 * Bảng 2 cột (tên + một cột số, vd. "5 mặt hàng bán chạy") — chốt Impeccable Live 2026-12-06, PA1 "Xếp hạng" (CSS .atp ở ai.css):
 * hàng đầu nền xám ghi tên hai cột (11 w600); mỗi dòng: số thứ tự trong vòng 24 (dòng 1 nền xanh nhạt chữ xanh) · tên 14 w600 (xuống dòng) · số 14 w700 phải.
 * Thứ tự = thứ tự dòng server trả về.
 */
function rankList(block) {
  const [first, num] = block.columns;
  return `<div class="atb-list atp"><div class="atp-head"><span>${esc(first.name)}</span><span>${esc(num.name)}</span></div>${block.rows.map((row, i) => {
    const open = openLocation(row.open) != null;
    const tag = open ? 'button type="button"' : 'div';
    return `<${tag} class="atp-row${open ? ' is-open' : ''}"><span class="atp-rank${i === 0 ? ' is-top' : ''}">${i + 1}</span><b>${esc(formatCell(first.kind, row.cells[first.key]))}</b><strong>${esc(formatCell(num.kind, row.cells[num.key]))}</strong>${open ? icon('chevronRight', 'atb-chev') : ''}</${open ? 'button' : 'div'}>`;
  }).join('')}</div>`;
}

/** _Bubble: đệm 12, viền 1, bo 12. */
const bubble = (tone, inner, { full = false } = {}) => `<div class="ai-bubble ai-bubble--${tone}${full ? ' is-full' : ''}">${inner}</div>`;

/**
 * iPhone — chốt Impeccable Live 2026-12-06, PA1 "Bong bóng có avatar" (CSS .aim ở ai.css): mọi tin của trợ lý (lời chào, trả lời, chờ, lỗi)
 * = avatar ⚡ 32 tròn xanh nhạt | [nhãn "Mosaic Retail" 12 w600 xám; bong bóng giữ tone, góc trên trái 4]. Có bảng → cột phải giãn hết.
 */
const assistantMsg = (tone, inner, { full = false } = {}) => `<div class="aim-msg"><span class="aim-av">${icon('zap')}</span><div class="aim-body${full ? ' is-full' : ''}"><b class="aim-who">Mosaic Retail</b>${bubble(tone, inner, { full })}</div></div>`;

function message(m, { isLast, windowWidth }) {
  switch (m.kind) {
    case 'user':
      // ConstrainedBox(maxWidth: MediaQuery.width × 0.8) — theo CỬA SỔ, không theo cột 840.
      return `<div class="ai-row ai-row--end"><div class="ai-user" style="max-width:${windowWidth * 0.8}px">${esc(m.text)}</div></div>`;
    case 'error':
      return assistantMsg('danger', `<p class="ai-text">${esc(m.offline ? OFFLINE_TEXT : ERROR_TEXT)}</p>${isLast ? `<div class="ai-retry">${button('Thử lại', { variant: 'secondary' })}</div>` : ''}`);
    case 'assistant': {
      const blocks = m.reply.blocks.filter(drawable);
      const retry = isLast && canRetry(m) ? `<div class="ai-retry">${button('Thử lại', { variant: 'secondary' })}</div>` : '';
      const inner = `${m.reply.text ? `<p class="ai-text">${esc(m.reply.text)}</p>` : ''}${blocks.map((b) => resultTable(b, windowWidth)).join('')}${retry}`;
      // Không có bảng → Align trái (co theo chữ); có bảng → bong bóng hết bề ngang cột.
      return assistantMsg(replyTone(m.reply.status), inner, { full: blocks.length > 0 });
    }
    default: return '';
  }
}

/**
 * iPhone — chốt Impeccable Live 2026-12-06, PA1 "Như web" (CSS .aim ở ai.css): màn trống có lời chào là tin đầu
 * (avatar ⚡ 32 tròn xanh nhạt + nhãn "Mosaic Retail" 12 w600 xám + bong bóng trắng viền nhạt, góc trên trái 4);
 * 4 câu gợi ý là nút pill xanh nhạt cao 36, cuộn ngang trong dải trắng ngay trên ô nhập (gạch Hairline phía trên). Hết trống thì bỏ cả hai.
 */
const greeting = () => assistantMsg('plain', `<p class="ai-text">${esc(GREETING)}</p>`);
const suggestionChips = () => `<div class="aim-chips">${SUGGESTIONS.map((s) => `<button type="button" class="aim-chip" data-ask="${esc(s)}">${esc(s)}</button>`).join('')}</div>`;

/**
 * Màn /ask. v: { width, messages, waiting, slow, draft, focused }.
 * messages: [{ kind: 'user', text } | { kind: 'assistant', reply: { status, text, blocks, remaining } } | { kind: 'error', offline }].
 */
export function askPage(v) {
  const { messages, waiting } = v;
  const locked = isLocked(messages);
  const remaining = remainingOf(messages);
  const empty = messages.length === 0 && !waiting;
  const list = [
    empty ? greeting() : '',
    ...messages.map((m, i) => `<div class="ai-item">${message(m, { isLast: i === messages.length - 1, windowWidth: v.width })}</div>`),
    waiting ? assistantMsg('plain', `<p class="ai-text ai-text--secondary">${esc(v.slow ? WAITING_SLOW_TEXT : WAITING_TEXT)}</p>`) : '',
  ].join('');
  const footer = `${showRemaining(remaining) ? `<p class="ai-footer__remaining">Còn ${remaining} câu hỏi hôm nay.</p>` : ''}<p class="ai-footer__note">${esc(FOOTER)}</p>`;
  return `<div class="ai-page aim">
    ${appBar('Hỏi Mosaic Retail')}
    <div class="ai-scroll" data-scroll-end><div class="ai-col ai-list">${list}</div></div>
    <div class="ai-bottom"><div class="ai-col">
      ${empty ? suggestionChips() : ''}
      <div class="ai-composer">${input({ value: v.draft || '', hint: locked ? LOCKED_HINT : HINT, disabled: locked, focused: v.focused })}${iconButton('send', 'Gửi', { disabled: waiting || locked })}</div>
      <div class="ai-footer">${footer}</div>
    </div></div>
  </div>`;
}
