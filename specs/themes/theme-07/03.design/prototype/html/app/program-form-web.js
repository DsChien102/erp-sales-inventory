// P2 Tạo / sửa chương trình — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Thẻ 720 chia khối đánh số"). iPhone giữ supplier.js.
// Trang toàn màn "‹ Kho · Giá trị kho", thân 720, 4 khối: 1 Nhà cung cấp và loại ưu đãi (3 ô loại ngang, có ví dụ) · 2 Tên và sản phẩm (ô tìm thêm sản phẩm thả xuống,
// dòng sản phẩm đã chọn có ×) · 3 Tham số (bảng bậc Bậc · Mua từ · Giảm, "+ Thêm bậc"; Mua X tặng Y / Chiết khấu đạt mốc một hàng) · 4 Thời gian và ghi chú.
// Thanh đáy dính: Hủy | lý do khoá · "Lưu chương trình". Sửa: khối 1 chỉ đọc. Đã khoá: banner + tóm tắt chỉ đọc + "Kết thúc chương trình", không thanh đáy.
// Ca Chọn sản phẩm: trang như đã cuộn tới khối 2 (t7pf-at2) để thấy danh sách thả xuống. Ví dụ trên ô loại, ô tìm thả xuống thay sheet, bảng bậc, dòng lý do ở đáy là thêm cho web.
import { banner, button, checkbox, esc, icon, skeleton } from './ds.js';
import { byId } from './data.js';
import { FORMS, KIND_LONG, KIND_SHORT, SUPPLIERS, prog } from './supplier.js';

const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Giá trị kho</a>`;
const flow = (title, body, foot = '', cls = '') => `<div class="t7hw-page t7rn${cls}"><div class="t7rn-wrap t7rn-wrap--center"><header class="t7rn-head"><div>${crumb}<h1>${esc(title)}</h1></div></header>${body}</div>${foot ? `<footer class="t7rn-foot">${foot}</footer>` : ''}</div>`;
const inp = (v = '', ph = '', sfx = '', bad = false) => `<span class="t7-input${bad ? ' is-invalid' : ''}"><input type="text" value="${esc(v)}" placeholder="${esc(ph)}"${bad ? ' aria-invalid="true"' : ''}>${sfx ? `<span class="t7-input__suffix">${esc(sfx)}</span>` : ''}</span>`;
const err = (m) => (m ? `<p class="t7-error">${esc(m)}</p>` : '');
const fld = (label, ctl, { req = true, error = '', hint = '' } = {}) => `<div class="t7pf-f"><span class="t7-label">${esc(label)}${req ? '<i> *</i>' : ''}</span>${ctl}${hint ? `<small>${esc(hint)}</small>` : ''}${err(error)}</div>`;
const sec = (n, t, d, inner) => `<section class="t7hw-card t7pf-sec"><header>${n ? `<i class="t7-mono">${n}</i>` : ''}<div><h2>${esc(t)}</h2>${d ? `<small>${esc(d)}</small>` : ''}</div></header><div class="t7pf-b">${inner}</div></section>`;
const ro = (rows) => `<dl class="t7cs-dl t7pf-ro">${rows.map(([k, v]) => `<dt>${esc(k)}</dt><dd>${esc(v)}</dd>`).join('')}</dl>`;
const KINDS = [['TIER', 'badgePercent', 'Mua từ 100 hộp giảm 3%'], ['BXGY', 'box', 'Mua 10 tặng 1'], ['REBATE', 'coins', 'Đủ 500 hộp được 2,5%']];
const tiles = (on) => `<div class="t7pf-kinds" role="radiogroup">${KINDS.map(([k, ic, ex]) => `<div class="t7pf-kind${k === on ? ' is-on' : ''}" role="radio" aria-checked="${k === on}"><span class="t7hw-ic">${icon(ic)}</span><b>${KIND_SHORT[k]}</b><small>Ví dụ: ${ex}</small></div>`).join('')}</div>`;
const xBtn = (l) => `<button type="button" class="t7-icon-btn t7pf-x" aria-label="${esc(l)}">${icon('close')}</button>`;
const PICK = ['nob', 'amx', 'tylo', 'fro', 'rc', 'wk'];

/** state: new | from-compare | tier | bxgy | rebate | errors | overlap | mixed-uom | product-sheet | edit | locked | end-sheet | loading | error → { page, overlay } */
export function webProgramFormPage(state) {
  const isEdit = state === 'edit' || state === 'locked' || state === 'end-sheet';
  const title = isEdit ? 'Sửa chương trình' : 'Tạo chương trình';
  if (state === 'loading') return { page: flow(title, `<div class="t7pf1">${[1, 2, 3].map(() => `<section class="t7hw-card t7pf-sk">${skeleton(18, { radius: 4, w: '40%' })}${skeleton(40, { radius: 8 })}${skeleton(40, { radius: 8 })}</section>`).join('')}</div>`) };
  if (state === 'error') return { page: flow(title, `<section class="t7hw-card"><div class="t7sd-center"><span class="t7hw-ic t7hw-ic--danger">${icon('error')}</span><b>Không tải được chương trình</b><p>Kiểm tra kết nối rồi thử lại.</p>${button('Thử lại', { variant: 'secondary' })}</div></section>`) };
  if (state === 'locked' || state === 'end-sheet') {
    const p = prog('pn-bxgy');
    const body = `<div class="t7pf1">${banner('info', 'Chương trình đã có phiếu nhận gắn nên không sửa được tham số.')}
      ${sec('', p.name, SUPPLIERS[p.sup], ro([['Loại ưu đãi', KIND_LONG[p.kind]], ['Sản phẩm', p.products.map((id) => byId(id).name).join(', ')], ['Tham số', `Mua ${p.buy} tặng ${p.free} ${p.uom}`], ['Ngày bắt đầu', p.start]]))}
      <section class="t7hw-card t7pf-end"><div><b>Kết thúc chương trình</b><small>Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được.</small></div>${button('Kết thúc chương trình', { variant: 'secondary', tone: 'danger' })}</section></div>`;
    const overlay = state === 'end-sheet' ? `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d t7pf-endd" style="width:520px" role="alertdialog" aria-modal="true" aria-label="Kết thúc chương trình">
      <header class="t7cp-h"><div class="t7cs-t"><span class="t7hw-ic t7hw-ic--danger">${icon('alert')}</span><span><h2>Kết thúc chương trình "${esc(p.name)}"?</h2><small>Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được.</small></span></div></header>
      <footer><span class="t7-grow"></span>${button('Huỷ', { variant: 'secondary' })}${button('Kết thúc', { tone: 'danger' })}</footer></section></div>` : '';
    return { page: flow(title, body), overlay };
  }
  let f = FORMS[state === 'product-sheet' ? 'rebate' : state] || FORMS.new;
  if (f.edit) { const p = prog(f.edit); f = { sup: p.sup, kind: p.kind, name: p.name, products: p.products, tiers: p.tiers.map(([q, x]) => [String(q), String(x)]), note: p.note, edit: true }; }
  const sub = !!f.submitted;
  const uoms = [...new Set(f.products.map((id) => byId(id).uom))];
  const uom = uoms.length === 1 ? uoms[0] : '';

  // 1 · Nhà cung cấp và loại
  let s1;
  if (f.edit) s1 = ro([['Nhà cung cấp', SUPPLIERS[f.sup]], ['Loại ưu đãi', KIND_LONG[f.kind]]]);
  else {
    const supErr = sub && !f.sup ? 'Chọn nhà cung cấp' : '';
    const ov = f.overlap ? banner('warning', `NCC này đang có chương trình "${prog(f.overlap).name}".`, 'Kết thúc chương trình đó trước khi tạo chương trình mới.', { footer: button('Xem chương trình', { variant: 'secondary', size: 'small' }) }) : '';
    s1 = `${fld('Nhà cung cấp', `<button type="button" class="t7-select${supErr ? ' is-invalid' : ''}"><span${f.sup ? ' class="is-val"' : ''}>${esc(f.sup ? SUPPLIERS[f.sup] : 'Chọn nhà cung cấp')}</span>${icon('chevronDown')}</button>`, { error: supErr })}${ov}${fld('Loại ưu đãi', tiles(f.kind))}`;
  }
  // 2 · Tên và sản phẩm
  const nameErr = sub && !f.name ? 'Nhập tên chương trình' : '';
  const prodErr = !sub ? '' : !f.products.length ? 'Chọn ít nhất một sản phẩm' : uoms.length > 1 ? `Các sản phẩm phải cùng đơn vị tính cơ sở (${byId(f.products[0]).uom})` : '';
  const chosen = f.products.length ? `<ul class="t7pf-prods">${f.products.map((id) => { const p = byId(id); return `<li><span><b>${esc(p.name)}</b><small>${esc(p.code)} · ${esc(p.uom)}</small></span>${xBtn('Bỏ sản phẩm')}</li>`; }).join('')}</ul>` : '';
  const menu = state === 'product-sheet' ? `<ul class="t7ln4-dd t7pf-menu">${PICK.map((id) => { const p = byId(id); const on = f.products.includes(id); return `<li class="${on ? 'is-sel' : ''}">${checkbox('', on)}<span><b>${esc(p.name)}</b><small>${esc(p.code)} · ${esc(p.uom)}</small></span></li>`; }).join('')}<li class="t7pf-mf">${button('Xong', { size: 'small' })}</li></ul>` : '';
  const isBx = f.kind === 'BXGY';
  const search = `<span class="t7pg-ddw t7pf-psw"><label class="t7hw-search t7pf-ps${state === 'product-sheet' ? ' is-focus' : ''}">${icon('search')}<input type="search" placeholder="${isBx ? 'Chọn sản phẩm: tìm tên, mã' : 'Thêm sản phẩm: tìm tên, mã'}"></label>${menu}</span>`;
  const s2 = `${fld('Tên chương trình', inp(f.name || '', 'VD: Giảm theo bậc Amox · Minh Dũng', '', !!nameErr), { error: nameErr })}${fld('Sản phẩm', `${chosen}${search}`, { error: prodErr, hint: isBx ? 'Một sản phẩm' : '' })}`;
  // 3 · Tham số
  let s3;
  if (f.kind === 'TIER') {
    const tierErr = (i) => { if (!sub) return ''; const [q, p] = f.tiers[i]; if (!q || !p) return 'Nhập số lượng và mức giảm'; if (i > 0 && Number(q) <= Number(f.tiers[i - 1][0])) return 'Số lượng bậc sau phải lớn hơn bậc trước'; return ''; };
    const rows = f.tiers.map(([q, p], i) => { const e = tierErr(i); return `<tr><td class="t7-mono">${i + 1}</td><td>${inp(q, '0', uom, !!e)}</td><td>${inp(p, '0', '%', !!e)}</td><td>${f.tiers.length > 1 ? xBtn('Xoá bậc') : ''}</td></tr>${e ? `<tr class="t7pf-terr"><td></td><td colspan="3">${err(e)}</td></tr>` : ''}`; }).join('');
    s3 = `<table class="t7pf-tiers"><thead><tr><th>Bậc</th><th>Mua từ</th><th>Giảm</th><th></th></tr></thead><tbody>${rows}</tbody></table>${f.tiers.length < 5 ? `<button type="button" class="t7-btn t7-btn--tertiary t7pf-add">${icon('plus')}<span>Thêm bậc</span></button>` : ''}`;
  } else if (isBx) s3 = `<div class="t7pf-row"><span>Mua</span>${inp(f.buy || '', '0')}<span>tặng</span>${inp(f.free || '', '0', uom)}</div>`;
  else s3 = `<div class="t7pf-row"><span>Mốc</span>${inp(f.target || '', '0', uom)}<span>Chiết khấu</span>${inp(f.pct || '', '0', '%')}</div><small class="t7pf-note">Số lượng vượt mốc vẫn tính vào căn cứ chiết khấu.</small>`;
  // 4 · Thời gian và ghi chú
  const s4 = `<div class="t7pf-2">${fld('Ngày bắt đầu', `<span class="t7-input"><input type="text" class="t7-mono" value="${f.edit ? '15/11/2026' : '01/12/2026'}">${icon('calendar')}</span>`)}${fld('Ghi chú', inp(f.note || '', 'Không bắt buộc'), { req: false })}</div>`;

  const body = `<div class="t7pf1">${sec(1, 'Nhà cung cấp và loại ưu đãi', f.edit ? 'Không đổi được sau khi tạo' : '', s1)}${sec(2, 'Tên và sản phẩm áp dụng', 'Các sản phẩm phải cùng đơn vị tính', s2)}${sec(3, 'Tham số', KIND_LONG[f.kind], s3)}${sec(4, 'Thời gian và ghi chú', '', s4)}</div>`;
  const ready = f.sup && f.name && f.products.length && uoms.length === 1 && !f.overlap && !sub;
  const reason = f.overlap ? 'NCC đang có chương trình khác' : sub ? 'Sửa các mục báo đỏ' : ready ? '' : 'Điền các mục có dấu *';
  const foot = `<a class="t7hw-link">Hủy</a>${reason ? `<span class="t7pf-r">${esc(reason)}</span>` : '<span class="t7-grow"></span>'}${button(f.edit ? 'Lưu thay đổi' : 'Lưu chương trình', { disabled: !ready && !sub })}`;
  return { page: flow(title, body, foot, state === 'product-sheet' ? ' t7pf-at2' : '') };
}
