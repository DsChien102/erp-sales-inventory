// Thiết lập HĐĐT bản web (≥ 1024), chốt qua Impeccable Live 2026-12-03 (PA2 "Danh sách – chi tiết").
// Web chỉ còn MỘT trang "Hóa đơn điện tử" (người dùng chốt 2026-12-03: bỏ trang riêng HD-02 / HD-04 / HD-05 trên web):
//   - nằm TRONG khung cửa hàng (thanh bên, "Quản lý" sáng) thay vì route trần có ←; đầu trang "‹ Thiết lập" + "Hóa đơn điện tử" 22
//     + dòng "MISA meInvoice · Sẵn sàng / Chưa sẵn sàng phát hành" (bỏ khối mức sẵn sàng 2026-12-03);
//   - thân là MỘT thẻ hai cột: trái 320 = 3 mục (Kết nối MISA · Cấu hình phát hành · Tự động hóa), phụ đề mục còn thiếu tô vàng;
//     phải = nội dung mục đang chọn mở tại chỗ (form / thông tin kết nối, chọn mẫu, công tắc tự động), nút canh phải dưới gạch.
//   - HD-01 mở mục = completeTarget (đích "Xem và hoàn tất"), đã sẵn sàng → Kết nối MISA. Ca HD-02 / 04 / 05 = trang này mở mục tương ứng;
//     HD-03 = hộp thoại 480 đè lên trang. Toast nổi giữa đáy vùng nội dung (rộng 420).
// iPhone giữ setup.js (trang riêng từng màn) đúng Flutter.
import { banner, button, esc, field, icon, input, loadingDot, passwordInput, fieldWithDesc, toast, vswitch } from './ds.js';
import { commonState, updatedAt, syncedAt } from './common.js';
import { TEMPLATES, LEGAL } from './data.js';
import {
  AUTHORITY_WITH_TAX_CODE, AUTOMATION_ROWS, ERROR_BANNER, ISSUANCE_INTRO, LEAVE, NO_TEMPLATES, PROVIDER_NAME, automationDirty, automationState,
  automationSubtitle, completeTarget, connectionState, connectionSubtitle, connectionTone, disconnectFrom, infoKind, issuanceCanSave,
  issuanceDirty, issuanceState, issuanceSubtitle, issueLocked, keepLabel, lockNote, overviewState, showsForm, statusValue, templateMissing,
  templateSymbolValue,
} from './setup.js';

const crumb = `<nav class="t8w-crumb" aria-label="Đường dẫn"><a>${icon('chevronLeft')}<span>Thiết lập</span></a></nav>`;
const head = (sub) => `<header class="t8w-head"><div><h1>Hóa đơn điện tử</h1>${sub ? `<p>${esc(sub)}</p>` : ''}</div></header>`;
const frame = (inner) => `<div class="t8w-page"><div class="t8w t8w--wide">${crumb}${inner}</div></div>`;

/** Hàng khoá – giá trị; giá trị là HTML đã thoát. */
const kv = (rows) => `<dl class="t8w-kv">${rows.filter(Boolean).map(([k, val, cls = '']) => `<div><dt>${esc(k)}</dt><dd class="${cls}">${val}</dd></div>`).join('')}</dl>`;
const hint = (t) => `<p class="t8w-hint">${esc(t)}</p>`;
const actions = (inner) => `<div class="t8w-actions">${inner}</div>`;
/** Toast web: nổi giữa đáy vùng nội dung (sau thanh bên 84), rộng 420. */
const webToast = (t) => (t ? toast(t[0], '', t[1], { bottom: 24, left: 84 + (1196 - 420) / 2 - 31, width: 420 + 62, action: t[2] || '' }) : '');

/** Mục cột trái. tone: 'warn' vàng (mục đang thiếu) / 'danger' đỏ (lỗi kết nối, rà luồng 2026-12-06). */
function item(ic, title, sub, { on = false, enabled = true, tone = '' } = {}) {
  return `<button type="button" class="t8w-item${on ? ' is-on' : ''}${enabled ? '' : ' is-disabled'}"${on ? ' aria-current="true"' : ''}${enabled ? '' : ' disabled'}>
    <span class="t8w-row__ic">${icon(ic)}</span><span class="t8w-row__t"><b>${esc(title)}</b><span class="${tone ? `t8w-${tone}` : ''}">${esc(sub)}</span></span></button>`;
}

// ---------------------------------------------------------------- nội dung cột phải

/** Kết nối MISA. c = connectionState (HD-02); form khi chưa kết nối / kết nối lại, còn lại thông tin + hành động. */
function connectionPane(c) {
  if (showsForm(c.status, c.reconnectMode)) {
    return `<h2>Kết nối MISA</h2>
      ${kv([['Nhà cung cấp', esc(PROVIDER_NAME)], ['Mã số thuế đơn vị phát hành', esc(LEGAL.taxCode), 't8w-mono'], c.reconnectMode && c.masked ? ['Tài khoản đang dùng', esc(c.masked)] : null])}
      ${hint('Mã số thuế được lấy từ Hồ sơ pháp lý của Tổ chức.')}
      <div class="t8w-form">
        ${field({ label: 'Tài khoản MISA', required: true, control: input({ value: c.account, hint: 'Nhập tài khoản MISA', invalid: !!c.accountError, disabled: c.submitting }), error: c.accountError })}
        ${fieldWithDesc({ label: 'Mật khẩu MISA', required: true, control: passwordInput({ value: c.password, hint: 'Nhập mật khẩu MISA', invalid: !!c.passwordError, disabled: c.submitting }), error: c.passwordError })}
      </div>
      ${hint('Mật khẩu được bảo mật và không hiển thị lại sau khi kết nối.')}
      ${actions(`${c.reconnectMode ? button('Hủy', { variant: 'secondary', disabled: c.submitting }) : ''}${button(c.reconnectMode ? 'Kết nối lại' : 'Kết nối', { loading: c.submitting })}`)}`;
  }
  const kind = infoKind(c.status);
  const tone = { connected: 't8-tone-success', pending: 't8-tone-info', error: 't8-tone-danger' }[kind];
  const status = `${esc(statusValue(c.status))}${kind === 'pending' ? ` ${loadingDot(14, 2, 'info')}` : ''}`;
  const extra = {
    pending: banner('info', 'Đang chờ kết nối', 'Hệ thống đang tự động hoàn tất kết nối với MISA meInvoice.'),
    error: banner('error', ...ERROR_BANNER),
  }[kind];
  const dis = button('Ngắt kết nối', { variant: 'secondary', tone: 'danger', disabled: c.submitting });
  return `<h2>Kết nối MISA</h2>
    ${kv([['Trạng thái', status, tone], ['Nhà cung cấp', esc(PROVIDER_NAME)], c.masked ? ['Tài khoản', esc(c.masked)] : null, ['MST đơn vị phát hành', esc(LEGAL.taxCode), 't8w-mono']])}
    ${c.lastChecked ? hint(updatedAt(c.lastChecked)) : ''}
    ${extra ? `<div class="t8w-mt16">${extra}</div>` : ''}
    ${actions(kind === 'error' ? `${dis}${button('Kết nối lại', { disabled: c.submitting })}` : dis)}`;
}

/**
 * Cấu hình phát hành. i = issuanceState (HD-04). Web (chốt Live 2026-12-03, PA1): bỏ ô chọn + menu xổ và thẻ "Thông tin mẫu";
 * mọi mẫu hiện sẵn thành dòng chọn một (nút tròn 18): ký hiệu (mono w600) + "Loại hóa đơn · Cấp mã"; dòng chọn nền surfaceBrand viền xanh.
 * Nhãn "Mẫu hóa đơn *" cùng hàng "Đồng bộ gần nhất" (phải); lỗi → khung dòng viền đỏ + chữ lỗi thay dòng đồng bộ. Đang lưu: danh sách mờ 0.4.
 * Ca 'menu' (iPhone mở menu xổ) trên web không có menu → như 'selected'.
 * Rà luồng 2026-12-06: "Hủy" (đưa về mẫu đã lưu) và "Lưu" mờ khi chưa đổi; chưa lưu mẫu nào thì "Lưu" vẫn bấm được (báo lỗi bắt buộc);
 * MISA không trả mẫu → banner vàng thay danh sách, "Lưu" mờ; câu giới thiệu mới (bỏ "và hình thức ký số").
 */
function issuancePane(i) {
  const foot = actions(`${button('Hủy', { variant: 'secondary', disabled: i.submitting || !issuanceDirty(i) })}${button('Lưu', { loading: i.submitting, disabled: !issuanceCanSave(i) })}`);
  if (!i.templates.length) {
    return `<h2>Cấu hình phát hành</h2><p class="t8w-lead">${esc(ISSUANCE_INTRO)}</p><div class="t8w-mt16">${banner('warning', ...NO_TEMPLATES)}</div>${foot}`;
  }
  const meta = i.error ? `<span class="t8i-err">${esc(i.error)}</span>` : i.synced ? `<span class="t8i-sync">${esc(syncedAt(i.synced))}</span>` : '';
  const rows = i.templates.map((t) => {
    const on = t.templateId === i.selectedId;
    return `<label class="t8i-opt${on ? ' is-on' : ''}"><span class="t8i-dot" role="radio" aria-checked="${on}"></span>
      <span class="t8i-opt__t"><b class="t8w-mono">${esc(templateSymbolValue(t))}</b><span>${esc(t.name)} · ${esc(AUTHORITY_WITH_TAX_CODE)}</span></span></label>`;
  }).join('');
  return `<h2>Cấu hình phát hành</h2>
    <p class="t8w-lead">${esc(ISSUANCE_INTRO)}</p>
    <div class="t8i-lbl"><span>Mẫu hóa đơn<i aria-hidden="true"> *</i></span>${meta}</div>
    <div class="t8i-radios${i.error ? ' is-invalid' : ''}${i.submitting ? ' is-disabled' : ''}" role="radiogroup" aria-label="Mẫu hóa đơn">${rows}</div>
    ${foot}`;
}

/**
 * Tự động hóa. a = automationState (HD-05). Web (chốt Live 2026-12-03, PA1 "Dòng có icon"): khung viền một lớp, mỗi quy tắc một dòng
 * [ô icon 36 (fileText / mail), tên 14 w700 + mô tả 13 xám ngay dưới tên, công tắc phải]. Đang lưu: chỉ công tắc mờ, chữ giữ màu (như Flutter).
 * Rà luồng 2026-12-06: hai dòng ngang hàng (bỏ thụt dòng gửi email — hai cờ độc lập, B6); chưa sẵn sàng + cờ đang tắt → công tắc
 * "Tự động phát hành" khoá + ghi chú vàng "Cần kết nối MISA… Hoàn tất ›" (B4); "Hủy" / "Lưu" mờ khi chưa đổi.
 */
function automationPane(a) {
  const locked = issueLocked(a);
  const row = ([ic, title, desc], on, enabled, note = '') => `<div class="t8a-row"><span class="t8a-ic">${icon(ic === 'fileCheck' ? 'fileText' : ic)}</span>
    <span class="t8a-t"><b>${esc(title)}</b><span>${esc(desc)}</span>${note}</span>${vswitch(on, { disabled: !enabled })}</div>`;
  const dirty = automationDirty(a);
  return `<h2>Tự động hóa</h2>
    <div class="t8a-list">
      ${row(AUTOMATION_ROWS[0], a.autoIssue, !a.submitting && !locked, locked ? lockNote('t8a-lock') : '')}
      ${row(AUTOMATION_ROWS[1], a.autoSend, !a.submitting)}
    </div>
    ${actions(`${button('Hủy', { variant: 'secondary', disabled: a.submitting || !dirty })}${button('Lưu', { loading: a.submitting, disabled: !dirty })}`)}`;
}

// ---------------------------------------------------------------- trang

/** s = trạng thái tổng quan, section = mục mở, pane = HTML cột phải. */
function settingsPage(s, section, pane) {
  const issEnabled = s.connection === 'connected';
  const list = `<aside class="t8w-ld__list">
    ${item('key', 'Kết nối MISA', connectionSubtitle(s.connection), { on: section === 'connection', tone: connectionTone(s.connection) })}
    ${item('fileCheck', 'Cấu hình phát hành', issuanceSubtitle(s.templateId, s.templates, s.connection), { on: section === 'issuance', enabled: issEnabled, tone: issEnabled && (!s.templateId || templateMissing(s)) ? 'warn' : '' })}
    ${item('tune', 'Tự động hóa', automationSubtitle(s.policy), { on: section === 'automation' })}</aside>`;
  return frame(`${head(`${PROVIDER_NAME} · ${s.isReady ? 'Sẵn sàng phát hành' : 'Chưa sẵn sàng phát hành'}`)}
    <div class="t8w-ld">${list}<section class="t8w-ld__detail">${pane}</section></div>`);
}

/** Tổng quan dựng từ các phần (cho ca HD-02 / 04 / 05). Cột trái và đầu trang chỉ dùng giá trị ĐÃ LƯU (rà luồng 2026-12-06, A6–A8). */
function summary(connection, templateId, policy = { autoIssue: false, autoSend: false }) {
  const isReady = connection === 'connected' && !!templateId;
  return { connection, templateId, policy, isReady, blockerCount: isReady ? 0 : 1, templates: connection === 'connected' ? TEMPLATES : [] };
}

const stateFrame = (st) => frame(`${head('')}<div class="t8w-state">${st}</div>`);

/**
 * Trang thiết lập HĐĐT web cho một ca. screen: overview | connection | disconnect | issuance | automation.
 * Trả { page, overlay } để main.js đặt vào khung cửa hàng (overlay = toast; hộp thoại HD-03 do main.js thêm).
 */
export function webEinvoicePage(screen, kind) {
  // Ca 'error' của HD-02 là kết nối lỗi, không phải lỗi tải.
  const common = screen === 'connection' && kind === 'error' ? '' : commonState(kind === 'load-error' ? 'error' : kind);
  if (common) return { page: stateFrame(common), overlay: '' };

  if (screen === 'overview') {
    const s = overviewState(kind);
    const section = completeTarget(s) || 'connection';
    const pane = section === 'issuance'
      ? issuancePane({ ...issuanceState('empty'), savedId: s.templateId, selectedId: s.templateId })
      : connectionPane({ ...connectionState('form'), status: s.connection });
    return { page: settingsPage(s, section, pane), overlay: '' };
  }
  if (screen === 'connection' || screen === 'disconnect') {
    const c = connectionState(screen === 'disconnect' ? disconnectFrom(kind) : kind);
    // Chưa kết nối: chưa chọn được mẫu (chưa tải danh sách); còn lại coi như đã chọn mẫu 1.
    const s = summary(c.reconnectMode ? 'reconnectRequired' : c.status, c.status === 'disconnected' ? null : TEMPLATES[0].templateId);
    return { page: settingsPage(s, 'connection', connectionPane(c)), overlay: webToast(c.toast) };
  }
  if (screen === 'issuance') {
    const i = issuanceState(kind);
    return { page: settingsPage(summary(i.connection, i.savedId), 'issuance', issuancePane(i)), overlay: webToast(i.toast) + (i.leave ? webLeaveDialog() : '') };
  }
  if (screen === 'automation') {
    const a = automationState(kind);
    // Chưa sẵn sàng: đã kết nối, chưa chọn mẫu (mục còn thiếu là Cấu hình phát hành).
    return { page: settingsPage(summary('connected', a.ready ? TEMPLATES[0].templateId : null, a.saved), 'automation', automationPane(a)), overlay: webToast(a.toast) };
  }
  return { page: '', overlay: '' };
}

/**
 * HD-03 web (chốt Live 2026-12-03, PA1 "Gọn"): hộp thoại 440, tiêu đề 18 w700 + nút × (không gạch), đoạn giải thích xám,
 * chân phải hai nút ngang: "Giữ kết nối" (viền) | "Ngắt kết nối" (nền đỏ). iPhone giữ disconnectSheet (sheet đáy, nút dọc đầy ngang).
 */
export function webDisconnectDialog(status = 'connected') {
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t8-dialog t8d" role="dialog" aria-modal="true" aria-label="Ngắt kết nối MISA?">
    <div class="t8d-head"><h2>Ngắt kết nối MISA?</h2><button type="button" class="t8-icon-btn t8d-x" aria-label="Đóng">${icon('close')}</button></div>
    <p class="t8d-text">Sau khi ngắt kết nối, không thể phát hành hóa đơn điện tử mới. Hóa đơn và lịch sử đã phát sinh vẫn được giữ nguyên.</p>
    <footer class="t8d-foot">${button(keepLabel(status), { variant: 'secondary' })}${button('Ngắt kết nối', { tone: 'danger' })}</footer></section></div>`;
}

/** Hộp "Bỏ thay đổi?" (rà luồng 2026-12-06, B3): đổi mục ở cột trái / rời trang khi cột phải có thay đổi chưa lưu. Cùng khuôn hộp HD-03. */
export function webLeaveDialog() {
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t8-dialog t8d" role="dialog" aria-modal="true" aria-label="${esc(LEAVE.title)}">
    <div class="t8d-head"><h2>${esc(LEAVE.title)}</h2><button type="button" class="t8-icon-btn t8d-x" aria-label="Đóng">${icon('close')}</button></div>
    <p class="t8d-text">${esc(LEAVE.text)}</p>
    <footer class="t8d-foot">${button(LEAVE.keep, { variant: 'secondary' })}${button(LEAVE.discard, { tone: 'danger' })}</footer></section></div>`;
}
