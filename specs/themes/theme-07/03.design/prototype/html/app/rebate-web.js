// P4 Ghi nhận chiết khấu — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA2 "Một cột 960 có dải số"). iPhone giữ supplier.js.
// Trang toàn màn "‹ Kho · Chương trình nhà cung cấp": tiêu đề + dòng phụ chương trình · NCC. Dải 4 số căn cứ (Đã mua · Tổng tiền mua · Mức chiết khấu · Đề xuất — tô xanh);
// thẻ "Chứng từ chiết khấu" một hàng 3 ô (Số chứng từ * | Ngày chứng từ * | Số tiền ghi nhận * + "✓ Bằng đề xuất" / "Khác đề xuất …"), khác đề xuất thì thêm Lý do *;
// thẻ "Phân bổ (xem trước)" bảng có dòng Tổng; ghi chú. Thanh đáy dính Hủy · "Ghi nhận <số tiền>". Xác nhận = hộp 520. Dòng bằng đề xuất, số trên nút, dòng Tổng thêm cho web.
import { banner, button, esc, icon, skeleton } from './ds.js';
import { groupPlain } from './costing.js';
import { REBATE as R, SUPPLIERS, formatPercent, formatProgramQuantity, parseMoneyInput, prog } from './supplier.js';

const AV = prog('av-rebate');
const vnd = (v) => `${groupPlain(v)} đ`;
const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Chương trình nhà cung cấp</a>`;
const SUB = `${AV.name} · ${SUPPLIERS[AV.sup]}`;
const flow = (body, foot = '') => `<div class="t7hw-page t7rn"><div class="t7rn-wrap t7rn-wrap--center t7rb-960"><header class="t7rn-head"><div>${crumb}<h1>Ghi nhận chiết khấu</h1><p class="t7cr-sub">${esc(SUB)}</p></div></header>${body}</div>${foot ? `<footer class="t7rn-foot">${foot}</footer>` : ''}</div>`;
const card = (t, inner) => `<section class="t7hw-card t7pd-c"><header><h2>${esc(t)}</h2></header><div class="t7pd-cb">${inner}</div></section>`;
const fld = (l, c, { hint = '', error = '' } = {}) => `<label class="t7pd-f"><span class="t7-label">${esc(l)}<i class="t7rb-req"> *</i></span>${c}${error ? `<p class="t7-error">${esc(error)}</p>` : hint}</label>`;
const inp = (v, { ph = '', sfx = '', bad = false } = {}) => `<span class="t7-input${bad ? ' is-invalid' : ''}"><input type="text" value="${esc(v)}" placeholder="${esc(ph)}"${sfx ? ' class="t7-mono"' : ''}${bad ? ' aria-invalid="true"' : ''}>${sfx ? `<span class="t7-input__suffix">${sfx}</span>` : ''}</span>`;
const center = (ic, tone, t, d, a) => `<section class="t7hw-card"><div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b>${d ? `<p>${esc(d)}</p>` : ''}${a}</div></section>`;

/** state: default | amount-changed | errors | confirm-sheet | submit-error | not-owner | not-reached | stale | loading | error → { page, overlay } */
export function webRebatePage(state) {
  if (state === 'loading') return { page: flow(`<div class="t7pf1"><section class="t7hw-card t7pf-sk">${skeleton(48, { radius: 8 })}</section><section class="t7hw-card t7pf-sk">${skeleton(18, { radius: 4, w: '30%' })}${skeleton(40, { radius: 8 })}</section><section class="t7hw-card t7pf-sk">${skeleton(140, { radius: 8 })}</section></div>`) };
  if (state === 'error') return { page: flow(center('error', 'danger', 'Không tải được chương trình', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' }))) };
  if (state === 'not-reached') return { page: flow(center('lock', 'warn', 'Chương trình chưa đạt mốc hoặc đã ghi nhận.', '', button('Về chương trình', { variant: 'secondary' }))) };
  if (state === 'stale') return { page: flow(center('alert', 'warn', 'Chương trình đã được ghi nhận chiết khấu', 'Có người vừa ghi nhận chiết khấu cho chương trình này.', button('Xem chương trình', { variant: 'secondary' }))) };

  const sub = state === 'errors';
  const amount = state === 'amount-changed' ? '1.400.000' : groupPlain(R.proposed);
  const amt = parseMoneyInput(amount);
  const diffVal = amt - R.proposed;
  const diff = diffVal !== 0;
  const alloc = R.alloc.map((a) => {
    const part = Math.round(amt * a.part / R.proposed);
    const inv = Math.round(part * Math.min(a.onHand, a.paid) / a.paid);
    return { ...a, part, inv, cogs: part - inv, after: Math.round((a.onHand * a.before - inv) / a.onHand) };
  });
  const tInv = alloc.reduce((t, a) => t + a.inv, 0);
  const tCogs = alloc.reduce((t, a) => t + a.cogs, 0);
  const strip = `<section class="t7hw-card"><div class="t7cr1-strip t7rb2-n">${[['Đã mua', `${formatProgramQuantity(AV.progress)} / ${formatProgramQuantity(AV.target)} ${AV.uom}`], ['Tổng tiền mua', vnd(R.base)], ['Mức chiết khấu', `${formatPercent(AV.pct)}%`], ['Đề xuất', vnd(R.proposed)]].map(([k, v], i) => `<div${i === 3 ? ' class="is-key"' : ''}><span>${k}</span><b class="t7-mono">${v}</b></div>`).join('')}</div></section>`;
  const amtHint = diff ? `<small class="t7rb-diff">Khác đề xuất ${diffVal < 0 ? '−' : '+'}${vnd(Math.abs(diffVal))}</small>` : `<small class="t7rb-eq">${icon('check')}Bằng đề xuất</small>`;
  const doc = card('Chứng từ chiết khấu', `<div class="t7rb2-3">${fld('Số chứng từ', inp(sub ? '' : 'CK-AV-2611', { ph: 'VD: CK-2026-11', bad: sub }), { error: sub ? 'Nhập số chứng từ' : '' })}
    ${fld('Ngày chứng từ', `<span class="t7-input"><input type="text" class="t7-mono" value="01/12/2026">${icon('calendar')}</span>`)}${fld('Số tiền ghi nhận', inp(amount, { sfx: 'đ' }), { hint: amtHint })}</div>
    ${diff ? fld('Lý do khác đề xuất', `<span class="t7-input t7rb-ta"><textarea rows="2" placeholder="VD: NCC trừ phần hàng trả lại"></textarea></span>`) : ''}`);
  const avg = (a) => `${groupPlain(a.before)} → ${groupPlain(a.after)}`;
  const table = `<table class="t7sw-table t7pd-rt t7rb-t"><thead><tr><th>Sản phẩm</th><th class="is-num">Tồn / mua</th><th class="is-num">Chiết khấu (đ)</th><th class="is-num">Giảm giá trị tồn (đ)</th><th class="is-num">Giảm giá vốn (đ)</th><th class="is-num">Bình quân (đ/${AV.uom})</th></tr></thead><tbody>${alloc.map((a) => `<tr><td><b class="t7vl-b">${esc(a.name)}</b></td><td class="is-num t7-mono">${formatProgramQuantity(a.onHand)} / ${formatProgramQuantity(a.paid)} ${a.uom}</td><td class="is-num t7-mono">${groupPlain(a.part)}</td><td class="is-num t7-mono">${groupPlain(a.inv)}</td><td class="is-num t7-mono">${groupPlain(a.cogs)}</td><td class="is-num t7-mono">${avg(a)}</td></tr>`).join('')}</tbody><tfoot><tr><td>Tổng</td><td></td><td class="is-num t7-mono">${groupPlain(amt)}</td><td class="is-num t7-mono">${groupPlain(tInv)}</td><td class="is-num t7-mono">${groupPlain(tCogs)}</td><td></td></tr></tfoot></table>`;
  const note = `<p class="t7rb-note">${icon('alert')}Hàng đang tồn được coi là thuộc các lần nhập của chương trình (tối đa số đã mua). Ghi nhận xong không sửa được.</p>`;
  const err = state === 'submit-error' ? `<div class="t7rb-ferr">${banner('error', 'Không ghi nhận được chiết khấu. Thử lại.')}</div>` : '';
  const foot = `${err}<a class="t7hw-link">Hủy</a><span class="t7-grow"></span>${button(`Ghi nhận ${amount} đ`)}`;
  const page = flow(`<div class="t7pf1">${strip}${doc}${card('Phân bổ (xem trước)', table)}${note}</div>`, foot);
  const overlay = state === 'confirm-sheet' ? `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d t7pf-endd" style="width:520px" role="alertdialog" aria-modal="true" aria-label="Ghi nhận chiết khấu">
    <header class="t7cp-h"><div class="t7cs-t"><span class="t7hw-ic t7hw-ic--warn">${icon('alert')}</span><span><h2>Ghi nhận chiết khấu ${amount} đ?</h2><small>Giá trị tồn và bình quân của ${alloc.filter((a) => a.inv > 0).length} sản phẩm sẽ giảm. Không hoàn tác được.</small></span></div></header>
    <footer><span class="t7-grow"></span>${button('Huỷ', { variant: 'secondary' })}${button('Ghi nhận')}</footer></section></div>` : '';
  return { page, overlay };
}
