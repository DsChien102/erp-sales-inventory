// Đợt 4 — Cài đặt sản phẩm (/more/product-settings/…, route gốc ngoài khung: web không có thanh bên, thân cột 720).
// Nguồn Flutter (apps/erp/lib/features/catalog/presentation/):
//   pages/settings/product_settings_page.dart (SP-14), custom_field_groups_page.dart (SP-15), custom_field_group_detail_page.dart +
//   upsert_custom_field_group_page.dart (SP-16), upsert_custom_field_page.dart (SP-17), store_price_rule_settings_page.dart (SP-18),
//   edit_store_price_rule_page.dart (SP-19), store_price_rule_change_history_page.dart (SP-20);
//   widgets/{custom_field_group_deactivate_confirm_sheet, custom_field_deactivate_confirm_sheet, unsaved_changes_confirm_sheet,
//   store_price_rule_save_confirm_sheet, store_price_rule_change_history_entry_card, product_form_bottom_bar}.dart;
//   packages/c45_design_system/lib/src/components/v_modal.dart (showVConfirmDialog).
import { icon } from '../shared/icons.js';
import { appBar, badge, button, card, esc, field, gap, iconBox, input, scaffold, select, suffixText } from './ds.js';
import { money } from './data.js';
import { formBar } from './sub.js';

const back = () => `<button type="button" class="t2-appbar__back" aria-label="Quay lại">${icon('arrowLeft')}</button>`;
const page = (v, { title, body, bottomBar = '', arrow = false, actions = '' }) => scaffold({
  appbar: appBar(title, { leading: arrow ? back() : '', back: !arrow, actions }), body, bottomBar, placeWidth: v.width, windowWidth: v.width,
});
const center = (html) => `<div class="t2-center">${html}</div>`;
const spinner = () => center('<span class="t2-spin t2-spin--material"></span>');

// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/** Store rule: tỉ lệ × 100 toStringAsFixed(1); giá niêm yết có "+", giá sàn không. */
export const pct1 = (r) => (r * 100).toFixed(1);
export const ruleValues = (rule) => (rule ? [`+${pct1(rule.list)}%`, `${pct1(rule.floor)}%`] : ['—', '—']);
/** _formatDelta: "(+25.0% → +28.0%)"; không có giá trị trước → null. */
export const deltaText = (before, after, prefix = '') => (before == null ? null : `(${prefix}${pct1(before)}% → ${prefix}${pct1(after)}%)`);
/** Nhãn kiểu trường ở thẻ trường (_buildFieldCard) — khác nhãn ở ô chọn kiểu dữ liệu (labelVi). */
export const TYPE_CARD = { text: 'Text', number: 'Số', date: 'Ngày tháng', boolean: 'Bật/Tắt', singleSelect: 'Single select' };
// T2-F6 (2026-12-08): một bộ tên kiểu cho mọi chỗ (ô chọn web, bảng web, iPhone) — như FIELD_TYPE_VI.
export const TYPE_SELECT = { text: 'Văn bản', number: 'Số', singleSelect: 'Tuỳ chọn', date: 'Ngày', boolean: 'Có / không' };
/** Dòng phụ thẻ trường: kiểu • Bắt buộc • Tìm kiếm • Lọc • Hiển thị. */
export const fieldMeta = (f) => [TYPE_CARD[f.type], ...(f.required ? ['Bắt buộc'] : []), ...[f.search && 'Tìm kiếm', f.filter && 'Lọc', f.list && 'Hiển thị'].filter(Boolean)].join(' • ');

// ---------------------------------------------------------------- SP-14

/** ProductSettingsPage: VPageScaffold("Sản phẩm", ‹). ListView đệm 16; 2 VCard (đệm 16 / 14): VIconBox 44 (nền surface, icon primary 20, bo 12), khe 12, tiêu đề H4 w700 + mô tả 2 dòng, chevron 20. */
/** SP-14 iPhone (chốt Impeccable Live 2026-12-03): tiêu đề "Cài đặt sản phẩm" (khỏi trùng danh sách "Sản phẩm"); một khối 2 dòng — icon 36 nền xanh nhạt · tên + mô tả ngắn · ›. */
export function settingsPage(v) {
  const row = (ic, t, d) => `<li><span class="t2sx-ic">${icon(ic)}</span><span class="t2sx-t"><b>${esc(t)}</b><small>${esc(d)}</small></span><i class="t2sx-chev">${icon('chevronRight')}</i></li>`;
  const body = `<div class="t2-subscroll"><ul class="t2sx-list">${row('tag', 'Giá sàn & Giá niêm yết', 'Khung giá mặc định khi định giá sản phẩm')}${row('list', 'Nhóm & trường thông tin', 'Thông tin bổ sung cho sản phẩm')}</ul></div>`;
  return page(v, { title: 'Cài đặt sản phẩm', body });
}

// ---------------------------------------------------------------- SP-15 nhóm

export const GROUPS = [
  { name: 'Thông tin dược', emoji: '💊', fields: 4, required: 1, active: true },
  { name: 'Dinh dưỡng', emoji: '🥛', fields: 3, required: 0, active: true },
  { name: 'Quy cách cũ', emoji: '📦', fields: 2, required: 1, active: false },
];
const grip = () => `<span class="t2-grip">${icon('grip')}</span>`;

/**
 * CustomFieldGroupsPage: VPageScaffold("Nhóm & trường thông tin", ‹, action IconButton + primary). Banner vàng tự vẽ (bo 8, đệm 12) "Thứ tự … Kéo ⠿ để sắp xếp.";
 * thẻ nhóm VCard(16): tay kéo textMuted + khe 12, tên H4 w600, VBadge "Đang dùng" / "Tạm tắt" (cỡ thường), "n trường • m bắt buộc", chevron textMuted. Nhóm tắt xuống cuối.
 * Rỗng: icon inbox 64 textMuted + "Chưa có nhóm thông tin nào" + "Tạo mẫu mặc định". Lỗi: chỉ toast.
 */
export function groupsPage(kind, v) {
  const add = `<button type="button" class="t2-icon-btn t2-icon-btn--brand" aria-label="Thêm nhóm">${icon('plus')}</button>`;
  let body;
  if (kind === 'loading') body = spinner();
  else if (kind === 'empty') body = center(`<div class="t2-histstate is-muted64">${icon('inbox')}${gap(16)}<p>Chưa có nhóm thông tin nào</p>${gap(16)}${button('Tạo mẫu mặc định')}</div>`);
  else {
    // iPhone (chốt Impeccable Live 2026-12-03): hai phần "Đang dùng (n)" / "Tạm tắt (n)", mỗi phần một khối dòng — tay kéo ⠿ (chỉ nhóm đang dùng)
    // · tên + "n trường · m bắt buộc" · ›; banner vàng thành câu nhỏ dưới khối đang dùng; nhóm tắt nền xám, chữ mờ.
    const row = (g) => `<li class="${g.active ? '' : 'is-off'}">${g.active ? `<i class="t2gx-grip">${icon('grip')}</i>` : ''}<span class="t2gx-t"><b>${esc(g.name)}</b><small>${g.fields} trường · ${g.required} bắt buộc</small></span><i class="t2gx-chev">${icon('chevronRight')}</i></li>`;
    const on = GROUPS.filter((g) => g.active);
    const off = GROUPS.filter((g) => !g.active);
    body = `<div class="t2-setlist t2gx"><p class="t2gx-h">Đang dùng (${on.length})</p><ul class="t2gx-list">${on.map(row).join('')}</ul><p class="t2gx-hint">Thứ tự ở đây là thứ tự hiện trong hồ sơ sản phẩm. Giữ ${icon('grip')} và kéo để sắp xếp.</p>${off.length ? `<p class="t2gx-h">Tạm tắt (${off.length})</p><ul class="t2gx-list">${off.map(row).join('')}</ul>` : ''}</div>`;
  }
  return page(v, { title: 'Nhóm & trường thông tin', body, actions: add });
}

// ---------------------------------------------------------------- SP-16 chi tiết nhóm

export const FIELDS = [
  { name: 'Dạng bào chế', type: 'singleSelect', required: true, search: true, filter: true, list: true, active: true },
  { name: 'Hàm lượng (mg)', type: 'number', list: true, active: true }, // T2-F6: số không có "Tìm kiếm" (BR-48)
  { name: 'Kê đơn', type: 'boolean', filter: true, active: true },
  { name: 'Ghi chú cũ', type: 'text', active: false },
];

/**
 * CustomFieldGroupDetailPage: VPageScaffold(tên nhóm, ‹, action ⋮ → mở sửa nhóm). Hàng: nhãn tự vẽ "Đang dùng" (pill, đệm 8 / 2) + "n trường • m bắt buộc";
 * hàng "TRƯỜNG THÔNG TIN" | "+ Thêm trường" (chữ success 13, không vùng chạm 44); thẻ trường: tay kéo, tên H4 w600 + "*" đỏ + [nhãn "Tạm tắt"], dòng phụ, chevron.
 * Rỗng: khung trắng bo 12 đệm 40 / 16: hộp successBg + icon 32, "Chưa có trường nào" H4, câu, khe 24, "+ Thêm trường thông tin" — hai lối thêm.
 */
/** Dòng phụ trường (iPhone): "Tuỳ chọn · Tìm kiếm · Lọc · Hiện ở danh sách" — chữ Việt, bỏ "Bắt buộc" (đã có * đỏ). */
export const FIELD_TYPE_VI = { singleSelect: 'Tuỳ chọn', number: 'Số', boolean: 'Có / không', text: 'Văn bản', date: 'Ngày' };
const fieldMetaShort = (f) => [FIELD_TYPE_VI[f.type] ?? f.type, f.search && 'Tìm kiếm', f.filter && 'Lọc', f.list && 'Hiện ở danh sách'].filter(Boolean).join(' · ');

export function groupDetailPage(kind, v) {
  const active = kind !== 'inactive';
  const more = `<button type="button" class="t2-icon-btn" aria-label="Sửa nhóm">${icon('moreVert')}</button>`;
  // iPhone (chốt Impeccable Live 2026-12-03): thẻ tóm tắt (emoji 44 · tên · "n trường · m bắt buộc" · nhãn Đang dùng / Tạm tắt);
  // "Trường thông tin (n)" | "+ Thêm trường"; một khối dòng: ⠿ · tên (+ * đỏ) · "Kiểu · thuộc tính" · [Tạm tắt] · ›. Rỗng: bỏ nút thêm ở hàng trên (chỉ một lối thêm).
  const empty = kind === 'empty';
  const status = `<div class="t2fx-sum"><span class="t2fx-emo">💊</span><span class="t2fx-t"><b>Thông tin dược</b><small>${empty ? 0 : 4} trường · ${empty ? 0 : 1} bắt buộc</small></span><span class="t2fx-pill${active ? '' : ' is-off'}">${active ? 'Đang dùng' : 'Tạm tắt'}</span></div>`;
  const head = `<div class="t2fx-bar"><p class="t2fx-h">Trường thông tin (${empty ? 0 : FIELDS.length})</p>${empty ? '' : `<button type="button" class="t2fx-add">${icon('plus')}<span>Thêm trường</span></button>`}</div>`;
  let list;
  if (empty) {
    list = `<div class="t2-fieldempty"><span class="t2-fieldempty__ic">${icon('listCheck')}</span>${gap(16)}<b>Chưa có trường nào</b>${gap(8)}<p>Thêm trường đầu tiên cho nhóm này.</p>${gap(24)}${button('Thêm trường thông tin', { cls: 't2-btn--lead' })}</div>`;
  } else {
    const row = (f) => `<li class="${f.active ? '' : 'is-off'}">${f.active ? `<i class="t2fx-grip">${icon('grip')}</i>` : ''}<span class="t2fx-t"><b>${esc(f.name)}${f.required ? '<i class="t2fx-req"> *</i>' : ''}</b><small>${esc(fieldMetaShort(f))}</small></span>${f.active ? '' : '<span class="t2fx-off">Tạm tắt</span>'}<i class="t2fx-chev">${icon('chevronRight')}</i></li>`;
    list = `<ul class="t2fx-list">${FIELDS.map(row).join('')}</ul><p class="t2fx-hint">Giữ ${icon('grip')} và kéo để đổi thứ tự hiện trong hồ sơ sản phẩm.</p>`;
  }
  const body = `<div class="t2-setscroll t2fx">${status}${head}${list}</div>`;
  return page(v, { title: 'Thông tin dược', body, actions: more });
}

// ---------------------------------------------------------------- SP-16 tạo / sửa nhóm

const EMOJIS = ['💊', '🧪', '💉', '🩺', '🧬', '🧫', '🏥', '🌡️', '📦', '🏷️', '📋', '📝', '🗂️', '🧾', '🔒', '⚠️', '🐄', '🐖', '🐔', '🐟', '🐶', '🐱', '🌾', '🏭', '🥛', '🍖', '🌿', '🔬', '🧴', '🧰'];

/** Switch Material tự cấu hình: bật nền success, **tắt nền borderStrong** (VSwitch dùng borderInput đậm hơn). */
const mswitch = (on) => `<span class="t2-switch-hit"><span class="t2-switch t2-switch--light${on ? ' is-on' : ''}"><i></i></span></span>`;

/**
 * UpsertCustomFieldGroupPage: VPageScaffold("Tạo nhóm thông tin" / "Sửa nhóm thông tin", arrowBack). ListView đệm 16: "Icon" bodyDefault w600;
 * ô 56 (emoji 28) + câu nhỏ; lưới **8 cột** emoji (ô bo 8, chọn → surfaceBrand + viền primary); "Tên nhóm *" (dấu * nằm trong chữ nhãn, cùng màu);
 * [sửa: "Trạng thái hoạt động" + Switch]. bottomBar ProductFormBottomBar.
 */
/** Thân màn tạo / sửa nhóm (dùng chung trang iPhone và bản web): { sel, grid, iconBlock, name, status }.
 *  T2-F6 (2026-12-08): bỏ ô "Mô tả (tuỳ chọn)" — RPC không lưu mô tả (người dùng chốt, TH-02 KI-29). */
export function upsertGroupParts(kind) {
  const edit = kind !== 'create';
  const sel = edit ? '💊' : '📋';
  const grid = `<div class="t2-emojigrid">${EMOJIS.map((e) => `<span class="t2-emoji${e === sel ? ' is-on' : ''}">${e}</span>`).join('')}</div>`;
  const iconBlock = `<b class="t2-bodyb">Icon</b>${gap(8)}<div class="t2-iconpick"><span class="t2-iconpick__big">${sel}</span><p class="t2-small">Icon sẽ hiển thị trên card nhóm ở màn hình chi tiết sản phẩm và tạo sản phẩm.</p></div>`;
  const name = field({ label: 'Tên nhóm *', control: input({ value: edit ? 'Thông tin dược' : '', hint: 'Nhập tên nhóm' }) });
  const status = edit ? `<div class="t2-swrow"><b class="t2-bodyb">Trạng thái hoạt động</b>${mswitch(true)}</div>` : '';
  return { edit, sel, grid, iconBlock, name, status };
}

/**
 * SP-16 tạo / sửa nhóm iPhone (chốt Impeccable Live 2026-12-03): "Xem trước" thẻ nhóm (emoji · tên · số trường; tạo mới chữ mờ),
 * "Icon" lưới emoji 6 cột trong một khối, rồi "Tên nhóm *", [sửa: "Trạng thái hoạt động" + Switch]. Mỗi phần cách 20.
 */
export function upsertGroupPage(kind, v) {
  const { edit, sel, name, status } = upsertGroupParts(kind);
  const sec = (x) => `<section class="t2gq-sec">${x}</section>`;
  const prev = `<div class="t2gq-prev${edit ? ' is-set' : ''}"><span class="t2gq-big">${sel}</span><span><b>${edit ? 'Thông tin dược' : 'Tên nhóm'}</b><small>${edit ? '4 trường · 1 bắt buộc' : '0 trường · 0 bắt buộc'}</small></span></div>`;
  const grid = `<div class="t2gq-grid">${EMOJIS.map((e) => `<span class="${e === sel ? 'is-on' : ''}">${e}</span>`).join('')}</div>`;
  const body = `<div class="t2-subscroll t2gq">${sec(`<p class="t2gq-lab">Xem trước</p>${prev}`)}${sec(`<p class="t2gq-lab">Icon</p>${grid}`)}${sec(name)}${status ? sec(status) : ''}</div>`;
  return page(v, { title: edit ? 'Sửa nhóm thông tin' : 'Tạo nhóm thông tin', body, arrow: true, bottomBar: formBar({ enabled: kind === 'create-dirty' }) });
}

// ---------------------------------------------------------------- SP-17 tạo / sửa trường

/**
 * UpsertCustomFieldPage: VPageScaffold("Tạo trường thông tin" / "Cấu hình trường", arrowBack). Tên, VSelect "Kiểu dữ liệu" (+ câu cảnh báo), "Nhóm" (ô tắt mờ),
 * [Tùy chọn: nhãn bodySmall w600 | TextButton.icon "+ Thêm"; mỗi dòng: tay kéo 16 + ô + IconButton thùng rác đỏ], "THUỘC TÍNH" + khung bo 12 các hàng Switch (đệm 16 / 12, gạch ngăn),
 * [sửa: "TRẠNG THÁI" + khung "Đang dùng"]; khe 40. bottomBar ProductFormBottomBar.
 */
/** Các phần của màn tạo / sửa trường (dùng chung trang iPhone và bản web): { edit, info, opts, props, status }. */
export function upsertFieldParts(kind) {
  const edit = kind === 'edit' || kind === 'locked';
  const type = kind === 'select' || edit ? 'singleSelect' : 'text';
  const req = edit || kind === 'select';
  const warn = kind === 'locked' ? '<p class="t2-small t2-small--warn">Không đổi được kiểu dữ liệu do đã có dữ liệu.</p>' : kind === 'edit' ? '<p class="t2-small t2-small--warn">Thay đổi kiểu dữ liệu có thể ảnh hưởng đến tương thích dữ liệu cũ.</p>' : '';
  const opts = type === 'singleSelect'
    ? `${gap(24)}<div class="t2-optshead"><b>Tùy chọn</b><button type="button" class="t2-textbtn-icon t2-textbtn-icon--fg">${icon('plus')}<span>Thêm</span></button></div>${gap(12)}${['Viên nén', 'Dung dịch', 'Bột'].map((o) => `<div class="t2-optrow"><span class="t2-grip t2-grip--16">${icon('grip')}</span>${input({ value: o, hint: 'Nhập tên tùy chọn' })}<button type="button" class="t2-icon-btn t2-icon-btn--danger" aria-label="Xoá">${icon('trash')}</button></div>`).join('')}`
    : '';
  const prow = (l, on, sub = '') => `<div class="t2-proprow"><span><b>${esc(l)}</b>${sub ? `${gap(4)}<small>${esc(sub)}</small>` : ''}</span>${mswitch(on)}</div>`;
  // T2-F6 (2026-12-08): câu phụ tiếng Việt như iPhone (PROP_DESC, bỏ "readiness" / "field"); "Cho phép tìm kiếm" chỉ với Văn bản / Tuỳ chọn (BR-48).
  const propItems = [
    ['Bắt buộc', req, PROP_DESC['Bắt buộc']],
    ...(type === 'text' || type === 'singleSelect' ? [['Cho phép tìm kiếm', edit, PROP_DESC['Cho phép tìm kiếm']]] : []),
    ...(type === 'singleSelect' || type === 'boolean' ? [['Cho phép lọc', edit, PROP_DESC['Cho phép lọc']]] : []),
    ['Hiển thị trên danh sách sản phẩm', edit, PROP_DESC['Hiển thị trên danh sách sản phẩm']],
  ];
  const props = propItems.map(([l, on, sub]) => prow(l, on, sub)).join('<hr class="t2-divider">');
  const info = `${field({ label: 'Tên trường', control: input({ value: edit || kind === 'select' ? 'Dạng bào chế' : '', hint: 'Nhập tên trường' }) })}${gap(16)}
    ${field({ label: 'Kiểu dữ liệu', control: select({ value: TYPE_SELECT[type] }) })}${warn ? `${gap(8)}${warn}` : ''}${gap(16)}
    ${field({ label: 'Nhóm', control: input({ value: 'Thông tin dược', disabled: true }) })}`;
  const status = edit ? `<p class="t2-caps">TRẠNG THÁI</p>${gap(12)}<div class="t2-propbox">${prow('Đang dùng', true)}</div>` : '';
  return { edit, info, opts, props: `<p class="t2-caps">THUỘC TÍNH</p>${gap(12)}<div class="t2-propbox">${props}</div>`, propItems, status };
}

/**
 * SP-17 tạo / sửa trường iPhone (chốt Impeccable Live 2026-12-03): câu "Trong nhóm 💊 Thông tin dược" thay ô Nhóm bị khoá; Tên (T2-F6: bỏ Mô tả);
 * "Kiểu dữ liệu" là 5 ô có ký hiệu (chọn: viền xanh 2; đã có dữ liệu: các ô mờ + 🔒 câu vàng); [Tùy chọn]; "Thuộc tính" khối công tắc, mỗi dòng có câu giải thích;
 * [sửa: "Trạng thái" dòng "Đang dùng" + công tắc]. Mỗi phần cách 20.
 */
const FIELD_TYPES = [['text', 'Aa', 'Văn bản'], ['number', '123', 'Số'], ['singleSelect', '☰', 'Tuỳ chọn'], ['boolean', '◐', 'Có / không'], ['date', '📅', 'Ngày']];
export const PROP_DESC = {
  'Bắt buộc': 'Sản phẩm thiếu trường này sẽ chưa sẵn sàng bán.',
  'Cho phép tìm kiếm': 'Tìm sản phẩm theo giá trị của trường.',
  'Cho phép lọc': 'Lọc danh sách sản phẩm theo trường này.',
  'Hiển thị trên danh sách sản phẩm': 'Hiện cạnh tên sản phẩm trong danh sách (giới hạn số trường).',
};
export function upsertFieldPage(kind, v) {
  const { edit, opts, propItems } = upsertFieldParts(kind);
  const type = kind === 'select' || edit ? 'singleSelect' : 'text';
  const locked = kind === 'locked';
  const sec = (x) => `<section class="t2fq-sec">${x}</section>`;
  const lab = (t) => `<p class="t2fq-lab">${esc(t)}</p>`;
  const sw = (on) => mswitch(on);
  const info = `${field({ label: 'Tên trường', control: input({ value: edit || kind === 'select' ? 'Dạng bào chế' : '', hint: 'Ví dụ: Dạng bào chế' }) })}`;
  const warn = locked ? `<p class="t2fq-warn">${icon('lock')}<span>Không đổi được kiểu dữ liệu do đã có dữ liệu.</span></p>` : kind === 'edit' ? `<p class="t2fq-warn">${icon('info')}<span>Đổi kiểu dữ liệu có thể ảnh hưởng dữ liệu đã nhập.</span></p>` : '';
  const types = `${lab('Kiểu dữ liệu')}<div class="t2fq-types${locked ? ' is-locked' : ''}">${FIELD_TYPES.map(([k, g, t]) => `<span class="${k === type ? 'is-on' : ''}" role="radio" aria-checked="${k === type}"${locked ? ' aria-disabled="true"' : ''}><i>${g}</i>${esc(t)}</span>`).join('')}</div>${warn}`;
  const props = `${lab('Thuộc tính')}<ul class="t2fq-list">${propItems.map(([l, on]) => `<li><span class="t2fq-t"><b>${esc(l)}</b><small>${esc(PROP_DESC[l] ?? '')}</small></span>${sw(on)}</li>`).join('')}</ul>`;
  const status = edit ? sec(`${lab('Trạng thái')}<ul class="t2fq-list"><li><span class="t2fq-t"><b>Đang dùng</b></span>${sw(true)}</li></ul>`) : '';
  const body = `<div class="t2-subscroll t2fq"><p class="t2fq-ctx">Trong nhóm <b>💊 Thông tin dược</b></p>${sec(info)}${sec(types)}${opts ? sec(opts.replace(gap(24), '').replace(gap(12), '')) : ''}${sec(props)}${status}</div>`;
  return page(v, { title: edit ? 'Cấu hình trường' : 'Tạo trường thông tin', body, arrow: true, bottomBar: formBar({ enabled: kind === 'select' }) });
}

/** showVConfirmDialog → VConfirmDialog: Dialog bo 16, đệm 20, tiêu đề H3 w700 trái, câu, khe 24, Wrap phải "Hủy" | "Xác nhận" (cỡ nội dung, không đầy ngang). */
export const confirmDialog = () => `<div class="sh-scrim sh-scrim--dialog"><section class="t2-vconfirm" role="dialog" aria-modal="true" aria-label="Bật bắt buộc cho trường"><h2>Bật bắt buộc cho trường</h2>${gap(8)}<p>Sản phẩm chưa điền trường này sẽ chuyển sang "Thiếu dữ liệu". Dữ liệu hiện có không bị xoá.</p>${gap(24)}<div class="t2-vconfirm__btns">${button('Hủy', { variant: 'secondary' })}${button('Xác nhận')}</div></section></div>`;

/** Sheet "Tạm tắt …" (không tiêu đề sheet; tiêu đề tự vẽ H3 trong nội dung), "Huỷ" | "Tạm tắt" đỏ. */
const selfTitled = (title, text, primary) => `<div class="t2-lc t2-lc--top16"><h3 class="t2-h3">${esc(title)}</h3>${gap(12)}<p class="t2-sheettext">${esc(text)}</p>${gap(24)}<div class="t2-btnrow16">${button('Huỷ', { variant: 'secondary', full: true })}${button(primary, { full: true, tone: 'danger' })}</div></div>`;
export const groupDeactivateSheet = () => selfTitled('Tạm tắt nhóm này?', 'Nhóm đang có 4 trường (1 bắt buộc). Dữ liệu đã nhập trên sản phẩm sẽ được giữ lại. Nhóm sẽ không hiển thị khi tạo/sửa sản phẩm mới.', 'Tạm tắt');
export const fieldDeactivateSheet = () => selfTitled('Tạm tắt trường này?', 'Dữ liệu đã nhập trên sản phẩm sẽ được giữ lại. Trường sẽ không hiển thị khi tạo/sửa sản phẩm mới.', 'Tạm tắt');
/** UnsavedChangesConfirmSheet (sheet có tiêu đề "Thoát mà không lưu?"): câu + "Ở lại" | "Thoát" đỏ. */
export const unsavedSheet = () => `<div class="t2-lc"><p class="t2-sheettext">Thay đổi chưa lưu sẽ bị mất.</p>${gap(24)}<div class="t2-btnrow16">${button('Ở lại', { variant: 'secondary', full: true })}${button('Thoát', { full: true, tone: 'danger' })}</div></div>`;

// ---------------------------------------------------------------- SP-18 khung giá cửa hàng

export const RULE = { list: 0.28, floor: 0.14 };

/**
 * StorePriceRuleSettingsPage: VPageScaffold("Giá sàn & Giá niêm yết", ‹). ListView đệm 16 / 16: [banner lỗi đỏ + "Thử lại"], thẻ giới thiệu (icon cửa hàng 44 surfaceBrand),
 * khe 20, thẻ "CẤU HÌNH HIỆN TẠI" | "✎ Sửa" (2 hàng: icon xu hướng lên xanh "+28.0%" / **xu hướng xuống đỏ "14.0%"**), khe 20, thẻ "Lưu ý" vàng, khe 16, thẻ "Lịch sử thay đổi" ›.
 */
/**
 * SP-18 iPhone (chốt Impeccable Live 2026-12-03): câu "Áp dụng cho mọi đơn vị chọn …" thay thẻ giới thiệu; một khối — hai tỷ lệ chữ lớn cạnh nhau
 * (niêm yết chữ xanh, sàn chữ đen, không tô đỏ) + dải "Ví dụ với Giá cơ sở 100.000 đ" (mono); nút chính "Sửa khung giá" đầy ngang; Lưu ý thành câu xám;
 * dòng "Lịch sử thay đổi" (icon 36 · "Sửa gần nhất …" · ›). Chưa cấu hình: "—" + câu hướng dẫn thay dải ví dụ.
 */
export function storeRulePage(kind, v) {
  if (kind === 'loading') return page(v, { title: 'Giá sàn & Giá niêm yết', body: spinner() });
  const rule = kind === 'empty' ? null : RULE;
  const [lv, fv] = ruleValues(rule);
  const errBanner = kind === 'error' ? `<div class="t2-errbanner">${icon('error')}<span>Đã xảy ra lỗi. Vui lòng thử lại.</span><button type="button" class="t2-ctabtn t2-ctabtn--plain">Thử lại</button></div>` : '';
  const intro = '<p class="t2rx-intro">Áp dụng cho mọi đơn vị chọn <b>“Theo khung giá cửa hàng”</b>, tính từ Giá cơ sở.</p>';
  const num = (l, val, sub) => `<div><small>${esc(l)}</small><strong>${esc(val)}</strong><span>${esc(sub)}</span></div>`;
  const base = 100000;
  const ex = rule
    ? `<div class="t2rx-ex"><p>Ví dụ với Giá cơ sở <b>${esc(money(base))}</b></p><dl><dt>Giá niêm yết</dt><dd>${esc(money(base * (1 + rule.list)))}</dd><dt>Giá sàn</dt><dd>${esc(money(base * (1 + rule.floor)))}</dd></dl></div>`
    : '<div class="t2rx-ex"><p class="t2rx-empty">Chưa cấu hình khung giá cửa hàng. Nhấn Sửa để thiết lập tỷ lệ lãi và giá sàn.</p></div>';
  const cfg = `<section class="t2rx-card${rule ? '' : ' is-empty'}"><div class="t2rx-nums">${num('Giá niêm yết', lv, 'Tỷ lệ lãi')}${num('Giá sàn', fv, 'Tỷ lệ sàn')}</div>${ex}</section>`;
  const note = '<p class="t2rx-note">Giá tự cập nhật khi đổi tỷ lệ. Không áp dụng cho đơn vị chọn “Tự động riêng theo cấu hình” hoặc “Nhập thủ công”.</p>';
  const [d, t] = RULE_HIST[0].at.split(' ');
  const histSub = rule ? `Sửa gần nhất ${d.split('-').reverse().join('/')} ${t}` : 'Xem các thay đổi khung giá cửa hàng';
  const hist = `<ul class="t2sx-list"><li><span class="t2sx-ic">${icon('history')}</span><span class="t2sx-t"><b>Lịch sử thay đổi</b><small>${esc(histSub)}</small></span><i class="t2sx-chev">${icon('chevronRight')}</i></li></ul>`;
  const body = `<div class="t2-subscroll t2rx">${errBanner}${intro}${cfg}${button('Sửa khung giá', { full: true })}${note}${hist}</div>`;
  return page(v, { title: 'Giá sàn & Giá niêm yết', body });
}

// ---------------------------------------------------------------- SP-19 sửa khung giá cửa hàng

/**
 * EditStorePriceRulePage: VPageScaffold("Chỉnh sửa khung giá", ‹). Banner vàng; mỗi tỉ lệ: nhãn bodyDefault w600, khe 8, Row[VTextFormField (**ô nhiều dòng**, minLines 2, chữ H4 w600,
 * hậu tố %, helperText) | khe 8 | cột 2 nút 36 ▲ ▼ (bước 0,1)], khe 4, **helperText lặp lại** bodySmall. "XEM TRƯỚC VỚI VÍ DỤ": ô giá cơ sở ví dụ 100.000 đ + giá dự kiến (sàn chữ đỏ).
 * Lưu → sheet "Áp dụng quy tắc lên sản phẩm đã có giá?".
 */
/**
 * SP-19 iPhone (chốt Impeccable Live 2026-12-03): câu "Áp dụng cho mọi đơn vị chọn … Tính theo % trên Giá cơ sở." (một lần); một khối 2 dòng —
 * tên + "Tỷ lệ lãi / sàn" · cụm − [28.0 %] + (nút 44); lỗi sàn > niêm yết: ô viền đỏ + câu đỏ dưới dòng. "Xem trước với ví dụ": ô Giá cơ sở + 2 giá dự kiến (mono).
 * Chân màn Huỷ | Lưu thay đổi (mờ tới khi sửa).
 */
const MINUS = '<svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M5 12h14"/></svg>';
export function storeRuleEditPage(kind, v) {
  const err = kind === 'error';
  const list = '28.0';
  const floor = err ? '35.0' : '14.0';
  const intro = '<p class="t2re-intro">Áp dụng cho mọi đơn vị chọn <b>“Theo khung giá cửa hàng”</b>. Tính theo % trên Giá cơ sở.</p>';
  const row = (l, sub, val, e) => `<li><div class="t2re-row"><span class="t2re-t"><b>${esc(l)}</b><small>${esc(sub)}</small></span><span class="t2re-stepper"><button type="button" class="t2re-step" aria-label="Giảm 0,1">${MINUS}</button><span class="t2re-num${e ? ' is-invalid' : ''}"><input type="text" value="${esc(val)}" inputmode="decimal" aria-label="${esc(l)}" aria-invalid="${!!e}"><i>%</i></span><button type="button" class="t2re-step" aria-label="Tăng 0,1">${icon('plus')}</button></span></div>${e ? `<p class="t2re-err">${esc(e)}</p>` : ''}</li>`;
  const rates = `<ul class="t2re-list">${row('Giá niêm yết', 'Tỷ lệ lãi', list, null)}${row('Giá sàn', 'Tỷ lệ sàn', floor, err ? 'Giá sàn không được lớn hơn giá niêm yết.' : null)}</ul>`;
  const base = 100000;
  const prev = `<p class="t2re-h">Xem trước với ví dụ</p><section class="t2re-card"><b class="t2re-lab">Giá cơ sở (ví dụ)</b>${input({ value: '100.000', suffix: suffixText('đ') })}<dl class="t2re-dl"><dt>Giá niêm yết (dự kiến)</dt><dd class="is-brand">${esc(money(base * (1 + Number(list) / 100)))}</dd><dt>Giá sàn (dự kiến)</dt><dd>${esc(money(base * (1 + Number(floor) / 100)))}</dd></dl></section>`;
  const body = `<div class="t2-subscroll t2re">${intro}${rates}${prev}</div>`;
  return page(v, { title: 'Chỉnh sửa khung giá', body, bottomBar: formBar({ enabled: !err && kind !== 'default' }) });
}
/** StorePriceRuleSaveConfirmSheet (không tiêu đề sheet): tiêu đề tự vẽ + câu + "Hủy" | "Áp dụng". */
export const ruleSaveSheet = () => `<div class="t2-lc t2-lc--top16"><h3 class="t2-h3">Áp dụng quy tắc lên sản phẩm đã có giá?</h3>${gap(12)}<p class="t2-sheettext">Thay đổi tỷ lệ lãi/sàn sẽ tự động áp dụng và cập nhật lại giá bán cho toàn bộ sản phẩm đang sử dụng "Khung giá cửa hàng".</p>${gap(24)}<div class="t2-btnrow16">${button('Hủy', { variant: 'secondary', full: true })}${button('Áp dụng', { full: true })}</div></div>`;

// ---------------------------------------------------------------- SP-20 lịch sử khung giá cửa hàng

export const RULE_HIST = [
  // T2-F6 (2026-12-08): người làm hiện tên (TH-02 US-06.5 AC-01), không còn 8 ký tự UUID.
  { at: '2026-11-20 15:30', current: true, actor: 'Lan Anh', list: [0.25, 0.28], floor: [0.12, 0.14] },
  { at: '2026-11-02 09:10', actor: 'Minh Tuấn', list: [0.2, 0.25], floor: [0.1, 0.12] },
  { at: '2026-10-15 08:00', actor: 'Lan Anh', list: [null, 0.2], floor: [null, 0.1] },
];

/**
 * StorePriceRuleChangeHistoryPage: VPageScaffold("Lịch sử thay đổi", ‹ — cùng tiêu đề với SP-22, không ghi của gì). Banner vàng "Lịch sử chỉ ghi nhận …";
 * thẻ (bo 12, đệm 16): ngày bold | nhãn "Hiện tại"; "Bởi: 3f9a2c1b"; "Giá niêm yết  +28.0%" + "(+25.0% → +28.0%)" nhỏ phải; "Giá sàn  14.0%" + "(12.0% → 14.0%)".
 * Rỗng: icon lịch sử + "Chưa có lịch sử thay đổi". Lỗi: một dòng chữ xám.
 */
export function ruleHistoryPage(kind, v) {
  let body;
  if (kind === 'loading') body = spinner();
  else if (kind === 'error') body = center('<p class="t2-centertext">Đã xảy ra lỗi. Vui lòng thử lại.</p>');
  else {
    // iPhone (chốt Impeccable Live 2026-12-03): nhóm theo tháng ("Tháng 11/2026"), mỗi nhóm một khối dòng — cột ngày (dd/MM đậm + giờ) ·
    // "Niêm yết 25.0% → 28.0%" / "Sàn 12.0% → 14.0%" (lần đầu chỉ giá mới) / "Bởi: …"; nhãn "Hiện tại" dưới giờ; câu thông tin chữ xám ở cuối.
    const note = '<p class="t2rh-note">Chỉ ghi nhận các thay đổi khung giá cửa hàng.</p>';
    const pc = (r, plus) => `${plus ? '+' : ''}${pct1(r)}%`;
    const line = (l, p, plus) => `<span class="t2rh-line"><span>${l}</span><b>${p[0] == null ? '' : `${pc(p[0], plus)} → `}${pc(p[1], plus)}</b></span>`;
    const row = (e) => {
      const [d, t] = e.at.split(' ');
      const [y, m, dd] = d.split('-');
      return `<li><span class="t2rh-when"><b>${dd}/${m}</b><small>${t}</small>${e.current ? '<em class="t2rh-cur">Hiện tại</em>' : ''}</span><span class="t2rh-main">${line('Niêm yết', e.list, true)}${line('Sàn', e.floor, false)}<small>Bởi: ${esc(e.actor)}</small></span></li>`;
    };
    if (kind === 'empty') {
      body = `<div class="t2-histlist">${center(`<div class="t2-histstate is-empty">${icon('history')}${gap(16)}<p>Chưa có lịch sử thay đổi</p></div>`)}</div>`;
    } else {
      const months = [];
      for (const e of RULE_HIST) {
        const [y, m] = e.at.split('-');
        const k = `Tháng ${m}/${y}`;
        const g = months.find((x) => x[0] === k);
        if (g) g[1].push(e); else months.push([k, [e]]);
      }
      body = `<div class="t2-subscroll t2rh">${months.map(([k, es]) => `<p class="t2rh-h">${k}</p><ul class="t2rh-list">${es.map(row).join('')}</ul>`).join('')}${note}</div>`;
    }
  }
  return page(v, { title: 'Lịch sử thay đổi', body });
}
