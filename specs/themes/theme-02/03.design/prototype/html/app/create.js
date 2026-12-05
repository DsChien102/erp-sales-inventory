// SP-03 Tạo nhanh sản phẩm (/products/items/new, ngoài khung: web không có thanh bên) + sheet "Thêm ảnh sản phẩm".
// Web (≥ 1024) thiết kế lại 2026-11-30: createPageWeb (mục lục trái + form một trang). iPhone thiết kế lại 2026-12-03: mỗi bước một màn (createPage).
// Nguồn Flutter (apps/erp/lib/features/catalog/):
//   presentation/pages/product_guided_create_page.dart, widgets/{product_guided_create_body, product_guided_fields,
//     product_guided_step_identification, product_guided_step_images, product_guided_step_base_unit, product_guided_step_base_cost,
//     product_guided_step_price_bands, product_guided_step_custom_fields, product_guided_step_note, product_image_picker_panel,
//     image_picker/{product_image_grid_item, product_image_add_sheet}, tenant_measurement_unit_search_field,
//     custom_fields/product_custom_field_input_widget}.dart
//   logic/{product_guided_create_state, product_guided_create_cubit}.dart, presentation/mappers/guided_price_band_submission_resolver.dart
import { icon } from '../shared/icons.js';
import { DESKTOP } from '../shared/shell.js';
import { appBar, button, esc, field, gap, input, select, suffixText, textAreaCounter, toast, vswitch } from './ds.js';
import { CF_GROUPS, TENANT_UNITS, money, photo } from './data.js';

// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/** Dart double.toString(): số nguyên vẫn có ".0"; còn lại như JS (giữ cả sai số dấu phẩy động). */
export const dartDouble = (n) => (Number.isInteger(n) ? `${n}.0` : String(n));

/** _buildCalculatedPriceDisplay: phần trăm = tỉ lệ × 100 (double), in thẳng vào nhãn "(+…%)". */
export const pricePercentLabel = (title, percent) => `${title} (+${dartDouble(percent)}%)`;

/** ProductGuidedCreateState.stepCount = 6 + số nhóm thông tin bổ sung; tiêu đề bước nhóm i = "${6 + i}. tên", Ghi chú = "${6 + n}. Ghi chú". */
export function stepTitles(groups) {
  return [
    '1. Nhận diện', '2. Ảnh', '3. Đơn vị cơ sở', '4. Giá cơ sở', '5. Khung giá bán',
    ...groups.map((g, i) => `${6 + i}. ${g.name}`),
    `${6 + groups.length}. Ghi chú`,
  ];
}

/** Đơn vị cơ sở đã chốt: có chữ và không còn đang gõ trong ô gợi ý (sửa 2026-12-06: chữ gõ dở không chảy sang bước giá). */
export const unitSet = (s) => !!s.baseUnit.trim() && !s.unitFocus;

/** hasAnyData: tên, tên TM, SKU, barcode, ảnh, ĐVT, giá cơ sở, ghi chú (không xét khung giá, trường bổ sung, ô gạt lô). */
export function hasAnyData(s) {
  return ['name', 'tradeName', 'sku', 'barcode', 'baseUnit', 'baseCost', 'note'].some((k) => (s[k] || '').trim() !== '') || (s.images || []).length > 0;
}

/** _normalize của TenantMeasurementUnitSearchField: bỏ dấu, chữ thường; khớp khi tên chứa từ khoá. */
export function foldUnit(s) {
  return String(s).toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/đ/g, 'd');
}
export const matchUnits = (units, q) => (q.trim() ? units.filter((u) => foldUnit(u).includes(foldUnit(q.trim()))) : units);

// ---------------------------------------------------------------- phần nhỏ

/** ProductGuidedFields.buildLabel: đệm dưới 4 trái 4, bodySmall **w700 textSecondary** (khác VFieldLabel 14 w600 textPrimary). */
const guidedLabel = (t) => `<span class="t2-glabel">${esc(t)}</span>`;

/** ProductGuidedFields.buildInputDecoration → TextField Material: nền background, viền borderDefault bo 8, đệm 12 / 8 (≈ 40 cao). */
const materialField = ({ value = '', hint = '', focus = false }) => `<span class="t2-mfield${focus ? ' is-focus' : ''}"><input type="text" value="${esc(value)}" placeholder="${esc(hint)}"></span>`;

/** buildNavigationButtons: Row(spaceBetween)[TextButton "Bỏ qua" (bodyDefault textSecondary) | VButton "Tiếp"]; bước cuối không có cả hai. */
const navButtons = ({ skip = true, next = true } = {}) => `<div class="t2-stepnav">${skip ? '<button type="button" class="t2-skipbtn">Bỏ qua</button>' : '<span></span>'}${next ? button('Tiếp') : ''}</div>`;

/** Hộp cảnh báo tự vẽ: đệm 12, nền warningBg, bo 8, viền warning 30%, chữ warning. */
const warnBox = (text, small = false) => `<div class="t2-warnbox${small ? ' t2-warnbox--small' : ''}">${esc(text)}</div>`;

/** VTextField(label: …) legacy = vFieldShell(VFieldLabel + VInput + VFieldError). */
const vtext = (label, { value = '', hint = '', required = false, error = null, suffix = '' } = {}) => field({ label, required, error, control: input({ value, hint, invalid: !!error, suffix }) });

// ---------------------------------------------------------------- các bước

function stepIdentification(s, nav = true) {
  const qr = `<button type="button" class="t2-suffixbtn" aria-label="Quét mã">${icon('qrScan')}</button>`;
  const dup = s.dupName ? `${gap(8)}<button type="button" class="t2-textbtn-icon">${icon('externalLink')}<span>Mở sản phẩm "${esc(s.dupName)}"</span></button>` : '';
  const lot = s.lot;
  return `${vtext('Tên nội bộ', { value: s.name, hint: 'Ví dụ: Amoxicillin 500mg', required: true, error: s.nameError ? 'Tên nội bộ không được bỏ trống' : null })}
    ${gap(12)}${vtext('Tên thương mại', { value: s.tradeName, hint: 'Tên hiển thị cho khách' })}
    ${gap(12)}<div class="t2-row2 t2-row2--start">
      ${vtext('SKU', { value: s.sku, hint: 'Nhập mã SKU', error: s.skuError })}
      ${vtext('Barcode', { value: s.barcode, hint: 'Quét hoặc nhập', error: s.barcodeError, suffix: qr })}
    </div>${dup}
    ${gap(12)}<div class="t2-row2 t2-row2--16">
      <span class="t2-switchpair"><span>Quản lý theo lô</span>${vswitch(lot)}</span>
      <span class="t2-switchpair${lot ? '' : ' is-muted'}"><span>Bắt buộc hạn dùng</span>${vswitch(s.expiry, { disabled: !lot })}</span>
    </div>
    ${nav ? `${gap(16)}${navButtons()}` : ''}`;
}

/**
 * ProductImageGridItem: viền (lỗi danger · ảnh bìa success 2 · còn lại borderDefault 1), bo 12; nhãn "Mặc định" (nền success, chữ 10 w700 trắng,
 * đệm 6 / 3, bo dưới phải 12) góc trên trái; nút × tròn 24 (nền surface, icon 14 textSecondary) cách góc 4.
 * Đang tải: phủ surface 80% + vòng 24 nét 2.5 + "Đang tải" 10 w500 primary. Lỗi: phủ + error_outline 24 + câu lỗi 10 danger.
 */
function imageTile(img) {
  const cls = img.failed ? ' is-failed' : img.cover ? ' is-cover' : '';
  const over = img.uploading ? `<span class="t2-imgtile__over"><span class="t2-spin24"></span><b class="is-primary">Đang tải</b></span>`
    : img.failed ? `<span class="t2-imgtile__over">${icon('error')}<b class="is-danger">${esc(img.failed)}</b></span>` : '';
  const tag = img.cover && !img.failed && !img.uploading ? '<b class="t2-imgtile__tag">Mặc định</b>' : '';
  return `<span class="t2-imgtile${cls}"><img src="${photo(img.hue)}" alt="">${over}${tag}<span class="t2-imgtile__x">${icon('close')}</span></span>`;
}

function stepImages(s, nav = true, mobile = false) {
  const imgs = s.images;
  const max = 8;
  const add = imgs.length < max ? `<span class="t2-imgtile t2-imgtile--add">${icon('plus')}${gap(4)}<b>Thêm</b></span>` : '';
  const hint = imgs.length < max
    ? `<p class="t2-small">Chạm vào ảnh để đặt làm ảnh mặc định. Tối đa ${max} ảnh.</p>`
    : `<p class="t2-small"><b class="t2-warn-b">Đã đạt tối đa ${max} ảnh. </b>Xóa bớt ảnh nếu muốn thêm ảnh mới.</p>`;
  return `<div class="t2-imggrid">${imgs.map(imageTile).join('')}${add}</div>
    ${imgs.length ? `${gap(16)}<button type="button" class="t2-linkbold">Xem gallery</button>` : ''}
    ${gap(16)}${hint}
    ${!imgs.length && !mobile ? `${gap(8)}<p class="t2-caption">Chưa có ảnh</p>` : ''}
    ${imgs.some((i) => i.failed) ? `${gap(8)}<p class="t2-caption">Một số ảnh tải lên thất bại — bạn vẫn có thể lưu sản phẩm với ảnh đã tải thành công.</p>` : ''}
    ${nav ? `${gap(16)}${navButtons()}` : ''}`;
}

/**
 * TenantMeasurementUnitSearchField: overlay ở root (Material elevation 8, bo 8, viền borderDefault), rộng bằng ô, cách 4 phía dưới;
 * đệm 12, cao ≤ 250; dòng: icon sell_outlined 18 + khe 8 + tên bodyDefault, đệm dọc 8. Chỉ hiện khi ô đang focus và có kết quả.
 */
function stepBaseUnit(s, nav = true, mobile = false) {
  const matches = s.unitFocus ? matchUnits(TENANT_UNITS, s.baseUnit) : [];
  if (mobile) {
    // iPhone (chốt Live 2026-12-03): mô tả ở tiêu đề bước, không nhãn lặp; ô VInput 44; gợi ý là danh sách gọn ngay dưới ô (dòng 44).
    const field = input({ value: s.baseUnit, hint: 'Ví dụ: hộp, thùng...' }).replace('class="t2-input', `class="t2-input${s.unitFocus ? ' is-focus' : ''}`);
    return `${field}${matches.length ? `<ul class="t2cm-unitlist">${matches.map((u) => `<li>${icon('tag')}<span>${esc(u)}</span></li>`).join('')}</ul>` : ''}`;
  }
  const drop = matches.length ? `<div class="t2-unitdrop">${matches.map((u) => `<span class="t2-unitdrop__row">${icon('tag')}<span>${esc(u)}</span></span>`).join('')}</div>` : '';
  return `<p class="t2-small">Đơn vị gốc để tính tồn/giá. Có thể bổ sung sau.</p>${gap(12)}
    ${guidedLabel('Đơn vị cơ sở')}<span class="t2-unitwrap">${materialField({ value: s.baseUnit, hint: 'Ví dụ: hộp, thùng...', focus: s.unitFocus })}${drop}</span>
    ${nav ? `${gap(8)}${gap(16)}${navButtons()}` : ''}`;
}

function stepBaseCost(s, nav = true) {
  const tail = nav ? `${gap(16)}${navButtons()}` : '';
  if (!unitSet(s)) return `${warnBox('Cần thiết lập đơn vị cơ sở ở bước trước rồi mới nhập được giá cơ sở.')}${tail}`;
  return `<p class="t2-small">Nhập giá cơ sở của sản phẩm. Giá này dùng để tính gợi ý giá bán.</p>${gap(12)}
    ${guidedLabel(`Giá cơ sở (${s.baseUnit})`)}${input({ value: s.baseCost, hint: 'Nhập giá cơ sở', suffix: suffixText('đ') })}
    ${tail}`;
}

/** _buildPricingMethodCard: đệm dọc 8, bo 12; chọn → nền primary 8% + viền primary 1.5 + chữ bodySmall primary bold; không → surface + borderDefault + textSecondary. */
const methodCards = (m) => `<div class="t2-methods">${[['storeRule', 'Giá cửa hàng'], ['customAuto', 'Tự động riêng'], ['manual', 'Thủ công']].map(([k, l]) => `<button type="button" class="t2-method${m === k ? ' is-on' : ''}">${esc(l)}</button>`).join('')}</div>`;

/** _buildPricePreviewRow: đệm 12, surface, viền borderDefault, bo 12; [tiêu đề bodySmall w700 textSecondary, khe 4, phụ bodySmall textMuted] | giá headingH3 bold primary. */
const previewRow = (title, value, sub) => `<div class="t2-preview"><span><b>${esc(title)}</b>${gap(4)}<span>${esc(sub)}</span></span><strong>${esc(value)}</strong></div>`;
function calculated(base, markup, floor) {
  return `${previewRow(pricePercentLabel('Giá niêm yết gợi ý', markup), money(base * (1 + markup / 100)), 'Giá bán chuẩn chưa chiết khấu')}${gap(8)}${previewRow(pricePercentLabel('Giá bán sàn gợi ý', floor), money(base * (1 + floor / 100)), 'Giá tối thiểu nhân viên được phép bán')}`;
}

function stepPriceBands(s, nav = true, mobile = false) {
  const tail = nav ? `${gap(16)}${navButtons()}` : '';
  if (!unitSet(s)) return `${warnBox('Cần thiết lập đơn vị cơ sở ở bước trước rồi mới nhập được khung giá bán.')}${tail}`;
  const base = Number(String(s.baseCost).replace(/\./g, '')) || 0;
  if (mobile) return priceBandsMobile(s, base);
  let body = '';
  if (s.method === 'storeRule') {
    if (s.ruleLoading) body = '<div class="t2-ruleload"><span class="t2-spin t2-spin--material"></span></div>';
    else if (s.ruleUnavailable) body = warnBox(s.ruleUnavailable, true);
    else body = `<p class="t2-small">Quy tắc: ${esc(s.ruleName)}</p>${gap(12)}${calculated(base, s.ruleList * 100, s.ruleFloor * 100)}`;
  } else if (s.method === 'customAuto') {
    const pct = (label, val) => `<span class="t2-colfield">${guidedLabel(label)}${input({ value: val, suffix: suffixText('%') })}</span>`;
    const ok = s.markup !== '' && s.floorMarkup !== '';
    body = `<div class="t2-row2">${pct('Lãi cơ sở', s.markup)}${pct('Giá sàn', s.floorMarkup)}</div>${gap(16)}
      ${ok ? calculated(base, Number(s.markup), Number(s.floorMarkup)) : '<p class="t2-small t2-small--muted">Nhập tỷ lệ % để xem gợi ý giá.</p>'}`;
  } else {
    const moneyField = (label, val, err) => `<span class="t2-colfield">${guidedLabel(label)}${field({ control: input({ value: val, hint: '0', suffix: suffixText('đ'), invalid: !!err }), error: err })}</span>`;
    body = `<div class="t2-row2 t2-row2--start">${moneyField('Giá niêm yết', s.listPrice, null)}${moneyField('Giá bán sàn', s.floorPrice, s.manualError)}</div>${gap(12)}
      <div class="t2-warnrow">${icon('info')}<span>Giá nhập thủ công sẽ không tự động cập nhật khi giá cơ sở thay đổi.</span></div>`;
  }
  return `<p class="t2-small">Thiết lập giá bán của sản phẩm. Bạn có thể chọn cách định giá tự động hoặc nhập thủ công.</p>${gap(12)}
    ${methodCards(s.method)}${gap(16)}${body}${tail}`;
}

/** Phần trăm gọn cho iPhone: tối đa 2 số lẻ, dấu phẩy thập phân ("28", "12,5") — thay double.toString() in cả sai số. */
export const pctShort = (p) => Number(Number(p).toFixed(2)).toLocaleString('de-DE');

/**
 * Bước 5 iPhone (chốt Live 2026-12-03): mô tả ở tiêu đề bước; cách tính là thanh phân đoạn 3 ô;
 * giá gợi ý trong một thẻ hai dòng [tên + "+n%" xanh, phụ xám | số tiền 17 đậm]. Thủ công giữ hai ô tiền + dòng lưu ý.
 */
function priceBandsMobile(s, base) {
  const seg = `<div class="t2cm-seg" role="radiogroup">${[['storeRule', 'Giá cửa hàng'], ['customAuto', 'Tự động riêng'], ['manual', 'Thủ công']].map(([k, l]) => `<button type="button" class="${s.method === k ? 'is-on' : ''}" role="radio" aria-checked="${s.method === k}">${esc(l)}</button>`).join('')}</div>`;
  const row = (t, p, sub) => `<li><span><b>${esc(t)} <em>+${pctShort(p)}%</em></b><small>${esc(sub)}</small></span><strong>${esc(money(base * (1 + p / 100)))}</strong></li>`;
  const card = (list, floor) => `<ul class="t2cm-pricecard">${row('Giá niêm yết gợi ý', list, 'Giá bán chuẩn chưa chiết khấu')}${row('Giá bán sàn gợi ý', floor, 'Giá tối thiểu nhân viên được phép bán')}</ul>`;
  let body;
  if (s.method === 'storeRule') {
    if (s.ruleLoading) body = '<div class="t2-ruleload"><span class="t2-spin t2-spin--material"></span></div>';
    else if (s.ruleUnavailable) body = `${gap(16)}${warnBox(s.ruleUnavailable, true)}`;
    else body = `<p class="t2cm-rule">Quy tắc: ${esc(s.ruleName)}</p>${card(s.ruleList * 100, s.ruleFloor * 100)}`;
  } else if (s.method === 'customAuto') {
    const pct = (label, val) => `<span class="t2-colfield">${guidedLabel(label)}${input({ value: val, suffix: suffixText('%') })}</span>`;
    const ok = s.markup !== '' && s.floorMarkup !== '';
    body = `${gap(16)}<div class="t2-row2">${pct('Lãi cơ sở', s.markup)}${pct('Giá sàn', s.floorMarkup)}</div>${gap(16)}
      ${ok ? card(Number(s.markup), Number(s.floorMarkup)) : '<p class="t2-small t2-small--muted">Nhập tỷ lệ % để xem gợi ý giá.</p>'}`;
  } else {
    const moneyField = (label, val, err) => `<span class="t2-colfield">${guidedLabel(label)}${field({ control: input({ value: val, hint: '0', suffix: suffixText('đ'), invalid: !!err }), error: err })}</span>`;
    body = `${gap(16)}<div class="t2-row2 t2-row2--start">${moneyField('Giá niêm yết', s.listPrice, null)}${moneyField('Giá bán sàn', s.floorPrice, s.manualError)}</div>${gap(12)}
      <div class="t2-warnrow">${icon('info')}<span>Giá nhập thủ công sẽ không tự động cập nhật khi giá cơ sở thay đổi.</span></div>`;
  }
  return `${seg}${body}`;
}

/** ProductCustomFieldInputWidget: mỗi trường đệm dưới 24. text / number → VTextField(label); chọn một → VSelect(label, "— Chọn —"); có / không → VSwitch(label + " *"); ngày → VDatePicker(label). */
function stepCustomFields(s, group, last, nav = true, mobile = false) {
  const err = s.cfErrors || {};
  if (mobile) return customFieldsMobile(s, group, err);
  const one = (f) => {
    const v = (s.cf || {})[f.name];
    let ctl;
    if (f.type === 'singleSelect') ctl = field({ label: f.name, required: f.required, error: err[f.name], control: select({ value: v, hint: '— Chọn —' }) });
    else if (f.type === 'boolean') ctl = vswitch(!!v, { label: f.name + (f.required ? ' *' : '') });
    else if (f.type === 'date') ctl = field({ label: f.name, required: f.required, control: `<span class="t2-date">${icon('calendar')}<span>${esc(v || 'Chọn ngày')}</span></span>` });
    else ctl = vtext(f.name, { value: v || '', required: f.required, error: err[f.name] });
    return `<div class="t2-cfinput">${ctl}</div>`;
  };
  return `${group.fields.map(one).join('')}${nav ? `${gap(16)}${navButtons({ next: !last })}` : ''}`;
}

/**
 * Bước nhóm thông tin bổ sung trên iPhone (chốt Live 2026-12-03): một khối kiểu Cài đặt iOS, mỗi trường một dòng ≥ 52:
 * tên trái (bắt buộc → " *" đỏ; lỗi → tên đỏ + câu lỗi nhỏ bên dưới), giá trị phải: chọn một / ngày → chữ + ›, số / chữ → ô nhập canh phải, có / không → công tắc.
 */
function customFieldsMobile(s, group, err) {
  const rows = group.fields.map((f) => {
    const v = (s.cf || {})[f.name];
    const e = err[f.name];
    let val;
    if (f.type === 'singleSelect' || f.type === 'date') {
      const ph = f.type === 'date' ? 'Chọn ngày' : '— Chọn —';
      val = `<span class="t2cmf-v${v ? '' : ' is-ph'}">${esc(v || ph)}${icon('chevronRight')}</span>`;
    } else if (f.type === 'boolean') val = `<span class="t2-switch-hit"><span class="t2-switch${v ? ' is-on' : ''}"><i></i></span></span>`;
    else val = `<input class="t2cmf-in" type="text" value="${esc(v || '')}" placeholder="Nhập"${e ? ' aria-invalid="true"' : ''}>`;
    return `<li class="${e ? 'is-invalid' : ''}"><span class="t2cmf-l"><span>${esc(f.name)}${f.required ? '<i> *</i>' : ''}</span>${e ? `<small>${esc(e)}</small>` : ''}</span>${val}</li>`;
  }).join('');
  return `<ul class="t2cmf">${rows}</ul>`;
}

function stepNote(s, nav = true) { // bước cuối không có Bỏ qua / Tiếp
  return `${guidedLabel('Nội dung ghi chú')}${textAreaCounter({ value: s.note, hint: 'Ví dụ: Hàng nhập từ NCC A, khách hay hỏi tên cũ ABC...', lines: 4, max: 500 })}
    ${gap(8)}<p class="t2-small">Ghi chú riêng cho bạn. Không hiển thị cho khách hàng.</p>`;
}

// ---------------------------------------------------------------- trang

/**
 * SP-03 iPhone (thiết kế lại, chốt Impeccable Live 2026-12-03 — "mỗi bước một màn"):
 *   thanh tiêu đề ← · "Tạo nhanh sản phẩm" · nút chữ "Lưu" (tắt khi !hasAnyData; đang lưu → vòng xoay);
 *   dải tiến độ N đoạn (xong = xanh, đang làm = xanh đậm, lỗi = đỏ) + "Bước i/N · Tiếp theo: <mục sau>";
 *   thân chỉ một bước: tiêu đề 22 + mô tả + nội dung bước (bước 1 có hộp mẹo "Chỉ cần tên nội bộ là lưu được…");
 *   chân dính "Bỏ qua" | "Tiếp" (bước cuối: "Lưu sản phẩm" đủ ngang).
 *   Ca không mở bước nào (active = -1: đã gập / đang lưu / lỗi lưu) → màn "Các mục": danh sách mục + trạng thái, chân Huỷ | Lưu sản phẩm.
 *   Toast nằm trên chân (không đè nút).
 */
const STEP_SUBS = ['Tên nội bộ, tên thương mại, SKU, barcode', 'Ảnh bìa và ảnh phụ', 'Đơn vị gốc để tính tồn/giá. Có thể bổ sung sau.', 'Thiết lập giá cơ sở ban đầu', 'Thiết lập giá bán của sản phẩm. Bạn có thể chọn cách định giá tự động hoặc nhập thủ công.'];
const CREATE_TIP = 'Chỉ cần tên nội bộ là lưu được. Các mục khác bổ sung sau cũng được.';

export function createPage(s, v) {
  if (v.width >= DESKTOP) return createPageWeb(s, v);
  const titles = stepTitles(s.groups).map((t) => t.replace(/^\d+\.\s*/, ''));
  const n = titles.length;
  const status = sectionStatus(s);
  const subs = [...STEP_SUBS, ...s.groups.map((g) => `${g.fields.filter((f) => (s.cf || {})[f.name] != null && (s.cf || {})[f.name] !== '').length}/${g.fields.length} trường đã điền`), 'Nhắc chính bạn: nguồn hàng, lưu ý riêng...'];
  const content = [
    () => stepIdentification(s, false), () => stepImages(s, false, true), () => stepBaseUnit(s, false, true), () => stepBaseCost(s, false), () => stepPriceBands(s, false, true),
    ...s.groups.map((g) => () => stepCustomFields(s, g, true, false, true)), () => stepNote(s, false),
  ];
  const i = s.active;
  const saving = s.submitting;
  const canSave = hasAnyData(s);
  const segs = titles.map((_, k) => `<i class="${k === i ? 'is-on' : status[k][1] ? `is-${status[k][1]}` : ''}"></i>`).join('');
  const progress = i >= 0
    ? `<p><b>Bước ${i + 1}/${n}</b>${i < n - 1 ? ` · Tiếp theo: ${esc(titles[i + 1])}` : ''}</p>`
    : `<p><b>${status.filter(([, st]) => st === 'done').length}/${n}</b> mục đã nhập</p>`;
  let body;
  let foot;
  if (i >= 0) {
    body = `<h2 class="t2cm-h">${esc(titles[i])}</h2><p class="t2cm-d">${esc(subs[i])}</p><div class="t2cm-form">${content[i]()}</div>${i === 0 ? `<p class="t2cm-tip">${icon('info')}<span>${CREATE_TIP}</span></p>` : ''}`;
    foot = i < n - 1
      ? `<div class="t2-stickyfoot t2cm-foot"><button type="button" class="t2-skipbtn">Bỏ qua</button>${button('Tiếp', { cls: 't2cm-next' })}</div>`
      : `<div class="t2-stickyfoot">${button('Lưu sản phẩm', { full: true, loading: saving, disabled: !canSave })}</div>`;
  } else {
    const mark = (k, st) => (st === 'done' ? icon('check') : st === 'error' ? '!' : String(k + 1));
    const rows = titles.map((t, k) => {
      const [txt, st] = status[k];
      return `<li class="t2cm-row${st ? ` is-${st}` : ''}"><i class="t2cm-num">${mark(k, st)}</i><span class="t2cm-row__t"><b>${esc(t)}</b><small>${esc(txt)}</small></span><i class="t2cm-chev">${icon('chevronRight')}</i></li>`;
    }).join('');
    body = `<h2 class="t2cm-h">Các mục</h2><p class="t2cm-d">${CREATE_TIP}</p><ul class="t2cm-list">${rows}</ul>`;
    foot = `<div class="t2-stickyfoot"><div class="t2-btnrow16">${button('Huỷ', { variant: 'secondary', full: true, disabled: saving })}${button('Lưu sản phẩm', { full: true, loading: saving, disabled: !canSave })}</div></div>`;
  }
  const back = `<button type="button" class="t2-appbar__back" aria-label="Quay lại">${icon('arrowLeft')}</button>`;
  const save = `<button type="button" class="t2cm-save"${!canSave || saving ? ' disabled' : ''}>${saving ? '<span class="t2-spin t2-spin--btn"></span>' : 'Lưu'}</button>`;
  const page = `<div class="t2-page t2-page--create t2cm">
    <header class="t2cm-bar"><span class="t2cm-lead">${back}</span><h1>Tạo nhanh sản phẩm</h1>${save}</header>
    <div class="t2cm-progress"><div class="t2cm-segs" style="grid-template-columns:repeat(${n},1fr)">${segs}</div>${progress}</div>
    <div class="t2cm-scroll"${s.scrollEnd ? ' data-scroll-end' : ''}>${body}</div>
    ${foot}
  </div>`;
  const t = s.toast ? toast(s.toast[0], s.toast[0] === 'danger' ? 'Lỗi' : 'Thành công', s.toast[1], { bottom: 122 }) : '';
  return `<div class="t2-area">${page}${t}</div>`;
}

// ---------------------------------------------------------------- web (≥ 1024): mục lục trái + form một trang (chốt Live 2026-11-30)

const METHOD_LABEL = { storeRule: 'Giá cửa hàng', customAuto: 'Tự động riêng', manual: 'Thủ công' };

/** Trạng thái từng mục cho cột mục lục: [chữ phụ, 'done' | 'error' | '']. Suy từ dữ liệu đang nhập. */
function sectionStatus(s) {
  const filledCf = (g) => g.fields.filter((f) => (s.cf || {})[f.name] != null && (s.cf || {})[f.name] !== '').length;
  const cfErr = Object.keys(s.cfErrors || {}).length > 0;
  return [
    s.nameError || s.skuError || s.barcodeError ? ['Cần sửa', 'error'] : s.name.trim() ? [s.name, 'done'] : ['Bắt buộc: tên nội bộ', ''],
    s.images.length ? [`${s.images.length} ảnh`, 'done'] : ['Chưa nhập', ''],
    unitSet(s) ? [s.baseUnit, 'done'] : ['Chưa nhập', ''],
    !unitSet(s) ? ['Cần đơn vị cơ sở', ''] : s.baseCost ? [`${s.baseCost} đ`, 'done'] : ['Chưa nhập', ''],
    !unitSet(s) ? ['Cần đơn vị cơ sở', ''] : s.manualError ? ['Cần sửa', 'error'] : [METHOD_LABEL[s.method], ''],
    ...s.groups.map((g) => (cfErr ? ['Cần sửa', 'error'] : [`${filledCf(g)}/${g.fields.length} trường đã điền`, filledCf(g) ? 'done' : ''])),
    s.note.trim() ? ['Đã nhập', 'done'] : ['Chưa nhập', ''],
  ];
}

/**
 * SP-03 web: app bar như cũ; thân = cột mục lục 264 (số / ✓ / !, tên mục, trạng thái; mục đang làm tô Leaf Wash) + form một trang:
 * mọi mục mở sẵn trong thẻ (không gập, không Bỏ qua / Tiếp), rộng tối đa 760, cuộn riêng; chân dính "Huỷ" | "Lưu sản phẩm" canh phải.
 */
function createPageWeb(s, v) {
  const titles = stepTitles(s.groups).map((t) => t.replace(/^\d+\.\s*/, ''));
  const subs = ['Tên nội bộ, tên thương mại, SKU, barcode', 'Ảnh bìa và ảnh phụ', 'Chọn đơn vị gốc để tính giá', 'Thiết lập giá cơ sở ban đầu', 'Thiết lập cách tính giá bán',
    ...s.groups.map(() => 'Thông tin bổ sung theo nhóm'), 'Nhắc chính bạn: nguồn hàng, lưu ý riêng...'];
  const body = [(x) => stepIdentification(x, false), (x) => stepImages(x, false), (x) => stepBaseUnit(x, false), (x) => stepBaseCost(x, false), (x) => stepPriceBands(x, false),
    ...s.groups.map((g) => (x) => stepCustomFields(x, g, true, false)), (x) => stepNote(x, false)];
  const status = sectionStatus(s);
  const mark = (i, st) => (st === 'done' ? icon('check') : st === 'error' ? '!' : String(i + 1));
  const nav = titles.map((t, i) => {
    const [txt, st] = status[i];
    return `<a class="t2cw-nav__item${s.active === i ? ' is-on' : ''}${st ? ` is-${st}` : ''}" href="#t2cw-s${i}"${s.active === i ? ' aria-current="step"' : ''}><i>${mark(i, st)}</i><span><b>${esc(t)}</b><small>${esc(txt)}</small></span></a>`;
  }).join('');
  const secs = titles.map((t, i) => {
    const st = status[i][1];
    return `<section class="t2cw-sec${s.active === i && i > 0 ? ' t2-scrollhere' : ''}" id="t2cw-s${i}"><header><h2><i class="${st ? `is-${st}` : ''}">${mark(i, st)}</i>${esc(t)}</h2><p>${esc(subs[i])}</p></header><div class="t2cw-sec__body">${body[i](s)}</div></section>`;
  }).join('');
  const saving = s.submitting;
  const back = `<button type="button" class="t2-appbar__back" aria-label="Quay lại">${icon('arrowLeft')}</button>`;
  const t = s.toast ? toast(s.toast[0], s.toast[0] === 'danger' ? 'Lỗi' : 'Thành công', s.toast[1], { bottom: 76 }) : '';
  return `<div class="t2-area"><div class="t2-page t2-page--create">${appBar('Tạo nhanh sản phẩm', { leading: back })}
    <div class="t2-body t2cw">
      <div class="t2cw-grid">
        <nav class="t2cw-nav" aria-label="Các mục của sản phẩm"><p class="t2cw-nav__head">Các mục</p>${nav}<p class="t2cw-nav__tip">Chỉ cần tên nội bộ là lưu được. Các mục khác bổ sung sau cũng được.</p></nav>
        <div class="t2cw-main"${s.scrollEnd ? ' data-scroll-end' : ''}><div class="t2cw-form">${secs}</div></div>
      </div>
      <footer class="t2cw-foot">${button('Huỷ', { variant: 'secondary', disabled: saving })}${button('Lưu sản phẩm', { loading: saving, disabled: !hasAnyData(s) })}</footer>
    </div>
  </div>${t}</div>`;
}

/**
 * iPhone (chốt Live 2026-12-03): dùng action sheet gốc của iOS (UIAlertController .actionSheet) thay sheet tự vẽ:
 * khối lựa chọn bo 14 nền vật liệu mờ, tiêu đề nhỏ xám canh giữa, 3 nút chữ 20 màu tint (xanh thương hiệu) cao 57, vạch ngăn mảnh;
 * khối "Hủy" tách riêng, chữ đậm. Cách lề 8, đáy trên vùng an toàn. Trả cả lớp phủ (không qua adaptiveSheet).
 */
export function imageAddSheet(web = false) {
  if (web) return imageAddWeb();
  const opt = (t) => `<button type="button" class="t2-ios-as__btn">${esc(t)}</button>`;
  return `<div class="sh-scrim sh-scrim--sheet t2-ios-scrim"><section class="t2-ios-as" role="dialog" aria-modal="true" aria-label="Thêm ảnh sản phẩm">
    <div class="t2-ios-as__group"><p class="t2-ios-as__title">Thêm ảnh sản phẩm</p>${opt('Chụp ảnh')}${opt('Chọn từ thư viện')}${opt('Chọn tệp')}</div>
    <button type="button" class="t2-ios-as__cancel">Hủy</button>
  </section></div>`;
}

/**
 * Web (≥ 1024, chốt Live 2026-11-30): "Chọn từ thư viện" và "Chọn tệp" cùng mở hộp chọn tệp nên gộp thành một vùng kéo thả
 * (nét đứt, nút "Chọn ảnh từ máy", giới hạn 8 ảnh); "Chụp ảnh" thành link phụ; "Hủy" secondary canh phải ở chân.
 */
function imageAddWeb() {
  return `<div class="t2-imgadd t2ia">
    <label class="t2ia-drop"><span class="t2ia-drop__ic">${icon('cloudUpload')}</span><b>Kéo thả ảnh vào đây</b><span>hoặc</span>${button('Chọn ảnh từ máy')}<small>Tối đa 8 ảnh cho mỗi sản phẩm.</small></label>
    <div class="t2ia-alt"><span>Không có ảnh sẵn?</span><button type="button" class="t2ia-link">${icon('camera')}<span>Chụp ảnh bằng camera</span></button></div>
    <div class="t2ia-foot">${button('Hủy', { variant: 'secondary' })}</div>
  </div>`;
}

// ---------------------------------------------------------------- ca → trạng thái

const BLANK = {
  name: '', tradeName: '', sku: '', barcode: '', lot: false, expiry: false, nameError: false, skuError: null, barcodeError: null, dupName: '',
  images: [], baseUnit: '', unitFocus: false, baseCost: '', method: 'storeRule', ruleLoading: false, ruleUnavailable: '',
  ruleName: 'Khung giá mặc định', ruleList: 0.28, ruleFloor: 0.14, markup: '', floorMarkup: '', listPrice: '', floorPrice: '', manualError: null,
  groups: CF_GROUPS, cf: {}, cfErrors: {}, note: '', active: 0, submitting: false, toast: null, scrollEnd: false,
};
const FILLED = { ...BLANK, name: 'Amoxicillin 500mg', tradeName: 'Amoxi-Vet 500', sku: 'AMX500', barcode: '8936012345678', lot: true };
const WITH_UNIT = { ...FILLED, baseUnit: 'hộp', baseCost: '80.000' };
const IMGS = [{ hue: 32, cover: true }, { hue: 160 }, { hue: 280, uploading: true }, { hue: 200, failed: 'Lỗi tải' }];

export function createState(state) {
  switch (state) {
    case 'new': return { ...BLANK };
    case 'filled': return { ...FILLED };
    case 'name-error': return { ...BLANK, tradeName: 'Amoxi-Vet 500', nameError: true, toast: ['danger', 'Vui lòng nhập tên nội bộ sản phẩm.'] };
    case 'duplicate': return { ...FILLED, skuError: 'SKU "AMX500" đã được sử dụng', dupName: 'Amoxicillin 500mg (hộp 10 vỉ)' };
    case 'images-empty': return { ...FILLED, active: 1 };
    case 'images': return { ...FILLED, active: 1, images: IMGS };
    case 'images-max': return { ...FILLED, active: 1, images: [32, 160, 280, 200, 12, 50, 120, 300].map((hue, i) => ({ hue, cover: i === 0 })) };
    case 'unit': return { ...FILLED, active: 2 };
    case 'unit-dropdown': return { ...FILLED, active: 2, baseUnit: 'h', unitFocus: true };
    case 'cost-no-unit': return { ...FILLED, active: 3 };
    case 'cost': return { ...WITH_UNIT, active: 3 };
    case 'price-store': return { ...WITH_UNIT, active: 4 };
    case 'price-store-loading': return { ...WITH_UNIT, active: 4, ruleLoading: true };
    case 'price-store-missing': return { ...WITH_UNIT, active: 4, ruleUnavailable: 'Chưa cấu hình khung giá cửa hàng. Vui lòng thiết lập trong Cài đặt sản phẩm.' };
    case 'price-custom-empty': return { ...WITH_UNIT, active: 4, method: 'customAuto' };
    case 'price-custom': return { ...WITH_UNIT, active: 4, method: 'customAuto', markup: '35', floorMarkup: '12.5' };
    case 'price-manual': return { ...WITH_UNIT, active: 4, method: 'manual', listPrice: '120.000', floorPrice: '100.000' };
    case 'price-manual-error': return { ...WITH_UNIT, active: 4, method: 'manual', listPrice: '120.000', floorPrice: '150.000', manualError: 'Giá sàn phải ≤ giá niêm yết', toast: ['danger', 'Giá sàn không được lớn hơn giá niêm yết.'] };
    case 'price-no-unit': return { ...FILLED, active: 4 };
    case 'custom-fields': return { ...WITH_UNIT, active: 5, cf: { 'Dạng bào chế': 'Viên nén', 'Hàm lượng (mg)': '500' } };
    case 'custom-fields-error': return { ...WITH_UNIT, active: 5, cfErrors: { 'Dạng bào chế': 'Trường này là bắt buộc' }, toast: ['danger', 'Vui lòng điền đầy đủ các trường bắt buộc.'] };
    case 'note': return { ...WITH_UNIT, active: 6, note: 'Hàng nhập từ NCC Thú y Sài Gòn.', scrollEnd: true };
    case 'no-groups': return { ...WITH_UNIT, groups: [], active: 5, note: '', scrollEnd: true };
    case 'collapsed': return { ...WITH_UNIT, active: -1 };
    case 'submitting': return { ...WITH_UNIT, active: -1, submitting: true };
    case 'save-error': return { ...WITH_UNIT, active: -1, toast: ['danger', 'Lỗi hệ thống khi tạo sản phẩm.'] };
    default: return { ...BLANK };
  }
}
