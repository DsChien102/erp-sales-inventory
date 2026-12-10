// Luồng Nhận hàng iPhone (chốt Impeccable Live 2026-12-04/05, PA2 "Từng bước"): SCR-008 → 009 → 084 → 010 → 012.
// Thanh 3 bước Nhà cung cấp · Hàng nhận · Rà soát dưới app bar; nút chính luôn ở thanh đáy (kèm câu lý do / tổng tiền).
// Bước 1 chọn NCC ngay trong danh sách (không sheet) + số chứng từ cùng trang. Bước 2 nhóm dòng hàng (thiếu thông tin = chữ vàng).
// Chi tiết dòng là trang riêng: lô dạng thẻ (Mã lô | Hạn dùng, SL), Giá & ưu đãi, gợi ý ưu đãi NCC, Thành tiền. Bước 3: dải số,
// Chi phí / Chiết khấu, giá gốc từng mặt hàng đã phân bổ, đáy "Tổng giá gốc" + "Ghi nhận và tăng tồn". Xong: biểu tượng, số phiếu, tồn trước → sau.
// Web giữ các tệp *-web.js; CSS .t7rf cuối styles/t7.css.
import { appBar, banner, button, esc, icon, invEmpty, invLoading, skeleton } from './ds.js';
import { DETAIL_COST, DETAIL_LINES, EDITOR_CASES, LINE_SETS, SUPPLIERS, costBreakdown, invalidReason, offerText, purchaseOf } from './receipt.js';

const vnd = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
const plain = (n) => Math.round(n).toLocaleString('de-DE');
const tq = (l) => l.lots.reduce((s, x) => s + x.qty, 0);
const paid = (l) => tq(l) - l.free;
const offerOf = offerText;
const S = SUPPLIERS[0];
const DOC = 'HĐ 0001523';
const SUB = `${S.name} · ${DOC}`;

// ---------------------------------------------------------------- khung
const backBtn = (ic = 'arrowLeft', label = 'Quay lại') => `<button type="button" class="t7-appbar__back" aria-label="${label}">${icon(ic)}</button>`;
const STEPS = ['Nhà cung cấp', 'Hàng nhận', 'Rà soát'];
const stepper = (n) => `<div class="t7rf-steps" role="list">${STEPS.map((t, i) => `<span role="listitem" class="${i < n ? 'is-done' : i === n ? 'is-on' : ''}"${i === n ? ' aria-current="step"' : ''}><i>${i < n ? icon('check') : i + 1}</i>${t}</span>`).join('')}</div>`;
function page({ title, sub = '', lead = backBtn(), step = null, body, bottom = '' }) {
  return `<div class="t7-page t7rf">${appBar(title, { subtitle: sub, leading: lead })}${step == null ? '' : stepper(step)}
    <div class="t7-scroll t7rf-scroll">${body}</div>${bottom ? `<div class="t7rf-bottom">${bottom}</div>` : ''}</div>`;
}
const sec = (t, trail = '') => `<h3 class="t7rf-sec">${t}${trail ? `<span>${trail}</span>` : ''}</h3>`;
const search = (hint, value = '') => `<label class="t7rf-search">${icon('search')}<input type="search" value="${esc(value)}" placeholder="${esc(hint)}"></label>`;
const chev = `<i class="t7rf-chev">${icon('chevronRight')}</i>`;
const why = (t) => (t ? `<p class="t7rf-why">${esc(t)}</p>` : '');
const total = (label, n) => `<div class="t7rf-tot"><span>${label}</span><b class="t7-mono">${vnd(n)}</b></div>`;
function field(label, value, { suffix = '', req = false, hint = '', mono = false, error = '', desc = '' } = {}) {
  return `<label class="t7rf-field${error ? ' is-invalid' : ''}"><span class="t7rf-lbl">${esc(label)}${req ? '<i> *</i>' : ''}</span>
    <span class="t7rf-input${mono ? ' t7-mono' : ''}"><input type="text" value="${esc(String(value ?? ''))}" placeholder="${esc(hint)}">${suffix ? `<em>${esc(suffix)}</em>` : ''}</span>
    ${error ? `<small class="t7rf-err">${esc(error)}</small>` : desc ? `<small class="t7rf-desc">${esc(desc)}</small>` : ''}</label>`;
}

// ---------------------------------------------------------------- bước 1 · SCR-008
/** state: empty | supplier-error | filled | supplier-sheet (đang tìm NCC) | discard | loading | load-failed */
export function mReceiptHeader(state) {
  if (state === 'loading') return `<div class="t7-page">${appBar('Nhận hàng', { leading: backBtn('close', 'Đóng') })}<div class="t7-scroll t7-vcenter t7-pad16">${invLoading()}</div></div>`;
  if (state === 'load-failed') return `<div class="t7-page">${appBar('Nhận hàng', { leading: backBtn('close', 'Đóng') })}<div class="t7-scroll t7-vcenter">${invEmpty({ title: 'Không thể tải dữ liệu', desc: 'Vui lòng kiểm tra lại kết nối và thử lại.', action: 'Thử lại', fill: false })}</div></div>`;
  const filled = state === 'filled' || state === 'discard';
  const err = state === 'supplier-error';
  const list = SUPPLIERS.map((s, i) => {
    const on = filled && i === 0;
    return `<li role="button"${on ? ' class="is-sel" aria-selected="true"' : ''}><div class="t7rf-gl"><b>${esc(s.name)}</b><span>${s.code ? `Mã ${s.code}` : 'Không gắn nhà cung cấp'}</span></div>${on ? `<i class="t7rf-check">${icon('check')}</i>` : ''}</li>`;
  }).join('');
  const body = `${search('Tìm nhà cung cấp', state === 'supplier-sheet' ? 'An' : '')}
    ${sec(state === 'supplier-sheet' ? 'Kết quả' : 'Gần đây')}${err ? '<p class="t7rf-errline">Chọn nhà cung cấp trong danh sách.</p>' : ''}
    <ul class="t7rf-group${err ? ' is-invalid' : ''}">${list}</ul>
    ${sec('Chứng từ')}${field('Số hoá đơn / phiếu giao', filled ? DOC : '', { hint: 'VD: HĐ 0001523', desc: 'Số hoá đơn hoặc phiếu giao hàng từ nhà cung cấp (nếu có).' })}`;
  return page({ title: 'Nhận hàng', lead: backBtn('close', 'Đóng'), step: 0, body, bottom: button('Tiếp tục', { full: true }) });
}

// ---------------------------------------------------------------- bước 2 · SCR-009
function lineRow(l) {
  const r = invalidReason(l);
  const meta = [l.lotTracked ? `${l.lots.length} lô` : 'Không theo lô', `${tq(l)} ${l.unit}`, offerOf(l)].filter(Boolean).join(' · ');
  return `<li role="button"${r ? ' class="is-todo"' : ''}><div class="t7rf-gl"><b>${esc(l.name)}</b><span>${esc(meta)}</span>${r ? `<span class="t7rf-warn">${icon('alert')}${esc(r)}</span>` : ''}</div>
    <b class="t7-mono">${l.price ? vnd(purchaseOf(l)) : '—'}</b>${chev}</li>`;
}
/** state: first | several | done | empty */
export function mReceiptLines(state) {
  const lines = LINE_SETS[state] || LINE_SETS.several;
  const todo = lines.filter((l) => invalidReason(l)).length;
  const reason = !lines.length ? 'Thêm ít nhất một mặt hàng' : todo ? `Còn ${todo} mặt hàng chưa xử lý` : '';
  const sum = lines.reduce((s, l) => s + (l.price ? purchaseOf(l) : 0), 0);
  const body = `${search('Thêm sản phẩm: tên, mã, mã vạch')}
    ${lines.length ? `${sec(`${lines.length} mặt hàng`, todo ? `${todo} cần bổ sung` : 'Đủ thông tin')}<ul class="t7rf-group">${lines.map(lineRow).join('')}</ul>`
      : `<div class="t7rf-empty">${icon('package')}<b>Chưa có mặt hàng nào</b><span>Tìm sản phẩm ở trên để thêm.</span></div>`}`;
  return page({ title: 'Nhận hàng', sub: SUB, step: 1, body, bottom: `${why(reason)}${total('Giá mua', sum)}${button('Tiếp tục', { full: true, disabled: !!reason })}` });
}

// ---------------------------------------------------------------- bước 2a · SCR-084 chi tiết dòng
function lotCard(l, x, i) {
  const many = l.lots.length > 1;
  return `<div class="t7rf-lot"><div class="t7rf-lot__h"><b>Lô ${i + 1}</b>${many ? `<button type="button" class="t7rf-lotx" aria-label="Xoá lô">${icon('trash')}</button>` : ''}</div>
    <div class="t7rf-grid2">${field('Mã lô', x.code, { req: true, hint: 'Mã trên bao bì' })}${field('Hạn dùng', x.exp, { req: !!l.expiryRequired, hint: 'dd/mm/yyyy' })}</div>
    <button type="button" class="t7rf-link">${icon('plus')} Ngày sản xuất</button>
    ${field('Số lượng nhận', x.qty || '', { suffix: l.unit, req: true, mono: true })}</div>`;
}
/** state: lots | untracked | offer-loading | free-error | incomplete */
export function mReceiptEditor(state) {
  // Ca giảm bậc / tặng vẽ bằng NCC khác An Việt (rà luồng 2026-12-06 — EDITOR_CASES).
  const l = state === 'incomplete' ? LINE_SETS.first[0] : (EDITOR_CASES[state] || EDITOR_CASES.lots).line;
  const freeErr = state === 'free-error';
  const reason = invalidReason(l);
  const qtyBlock = l.lotTracked
    ? `${sec('Lô thực nhận', `${l.lots.length} lô`)}<div class="t7rf-lots">${l.lots.map((x, i) => lotCard(l, x, i)).join('')}<button type="button" class="t7rf-add">${icon('plus')} Thêm lô khác</button></div>`
    : `${sec('Số lượng')}${field('Số lượng nhận', tq(l), { suffix: l.unit, req: true, mono: true })}`;
  const hint = state === 'offer-loading' ? skeleton(56, { radius: 10 })
    : l.hint ? `<p class="t7rf-hint">${icon('info')}<span><b>${esc(l.hint.name)}</b>${l.hint.lines.map((t) => `<br>${esc(t)}`).join('')}</span></p>` : '';
  const body = `<button type="button" class="t7rf-cmp">${icon('coins')}<span>So sánh giá nhà cung cấp</span>${chev}</button>
    ${qtyBlock}
    ${sec('Giá &amp; ưu đãi')}
    <div class="t7rf-grid2">${field(`Giá mua / ${l.unit}`, l.price ? plain(l.price) : '', { suffix: 'đ', req: true, mono: true, desc: 'Theo hoá đơn, đã gồm VAT.' })}
      ${field('SL tặng', freeErr ? tq(l) : l.free, { suffix: l.unit, mono: true, error: freeErr ? 'SL tặng phải nhỏ hơn số lượng nhận' : '', desc: freeErr ? '' : 'Gồm trong số lượng nhận.' })}</div>
    ${l.hint?.kind === 'tier' ? field('% giảm theo bậc', l.tier ?? '', { suffix: '%', mono: true }) : ''}
    ${hint}
    <div class="t7rf-sum"><div><span>Tổng nhận</span><b class="t7-mono">${tq(l)} ${esc(l.unit)}</b></div><div><span>Thành tiền</span><b class="t7-mono">${l.price ? vnd(purchaseOf(l)) : '—'}</b></div></div>
    <button type="button" class="t7rf-del">Xoá khỏi lần nhận</button>`;
  return page({ title: l.name, sub: `${l.code} · ${l.unit}`, body, bottom: `${why(reason)}${button('Xong', { full: true, disabled: !!reason })}` });
}

// ---------------------------------------------------------------- bước 3 · SCR-010
/** state: default | attention | network-error | discount-too-large | submitting */
export function mReceiptReview(state) {
  const freight = 300000; const discount = state === 'discount-too-large' ? 99000000 : 150000;
  const b = costBreakdown(LINE_SETS.done, freight, discount);
  const top = [
    state === 'attention' ? banner('info', 'Ưu đãi đã cập nhật', 'Nobivac DHPPi giờ được tính vào "Chiết khấu đạt mốc · An Việt 2026" (không đổi giá mua).') : '',
    state === 'network-error' ? banner('error', 'Chưa ghi nhận được do mất kết nối.', '', { footer: button('Thử lại', { size: 'small' }) }) : '',
  ].filter(Boolean).map((x) => `<div class="t7rf-block">${x}</div>`).join('');
  const strip = `<div class="t7rf-strip">${[['Giá mua', b.purchaseTotal], ['Chi phí (+)', freight], ['Chiết khấu (−)', discount]].map(([k, n]) => `<div><small>${k}</small><b class="t7-mono">${vnd(n)}</b></div>`).join('')}</div>`;
  const rows = b.rows.map((r) => `<li role="button"><div class="t7rf-gl"><b>${esc(r.l.name)}</b><span>${tq(r.l)} ${esc(r.l.unit)} · ${vnd(r.unit)}/${esc(r.l.unit)}${offerOf(r.l) ? ` · ${esc(offerOf(r.l))}` : ''}</span></div><b class="t7-mono">${vnd(r.landed)}</b>${chev}</li>`).join('');
  const body = `${top}${strip}
    <div class="t7rf-grid2 t7rf-mt">${field('Chi phí thu mua', plain(freight), { suffix: 'đ', mono: true })}${field('Chiết khấu thương mại', plain(discount), { suffix: 'đ', mono: true, error: b.tooLarge ? 'Lớn hơn tổng giá mua và chi phí' : '' })}</div>
    ${sec('Giá gốc từng mặt hàng', 'đã phân bổ')}<ul class="t7rf-group">${rows}</ul>`;
  const bottom = `${b.tooLarge ? why('Chiết khấu không được lớn hơn tổng giá mua và chi phí') : ''}${total('Tổng giá gốc', b.tooLarge ? 0 : b.landedTotal)}${button(state === 'submitting' ? 'Đang ghi nhận' : 'Ghi nhận và tăng tồn', { full: true, loading: state === 'submitting', disabled: b.tooLarge })}`;
  return page({ title: 'Nhận hàng', sub: SUB, step: 2, body, bottom });
}

// ---------------------------------------------------------------- xong · SCR-012
/** state: success | reached */
export function mReceiptResult(state) {
  const b = costBreakdown(LINE_SETS.done, 300000, 150000);
  const facts = [['Số chứng từ', DOC], ['Người nhận', 'Phạm Thu Hà'], ['Ngày nhập', '01/12/2026'], ['Số dòng hàng', '3 dòng (3 lô)']];
  const stock = [['Nobivac DHPPi', '120 → 180 hộp'], ['Amox 500', '41 → 65 hộp'], ['Tylosin 20%', '14 → 26 lọ']];
  const reached = state === 'reached' ? `<div class="t7rf-reach"><span class="t7-badge t7-badge--sm t7-badge--warning">Đạt mốc</span><b>Chiết khấu đạt mốc · An Việt 2026</b><button type="button" class="t7-linkbtn">Xem chương trình</button></div>` : '';
  const body = `<div class="t7rf-res"><i class="t7rf-okic">${icon('checkCircle')}</i><h2>Đã ghi nhận <span class="t7-mono">PN-261201-02</span></h2><p>${esc(S.name)} · giá gốc ${vnd(b.landedTotal)}</p></div>
    ${reached}
    ${sec('Tồn kho đã tăng')}<ul class="t7rf-group">${stock.map(([a, c]) => `<li><div class="t7rf-gl"><b>${a}</b></div><b class="t7-mono">${c}</b></li>`).join('')}</ul>
    ${sec('Phiếu')}<ul class="t7rf-group">${facts.map(([k, val]) => `<li class="t7rf-kv"><span>${k}</span><b>${esc(val)}</b></li>`).join('')}<li role="button"><div class="t7rf-gl"><b class="t7rf-linkt">Xem phiếu PN-261201-02</b></div>${chev}</li></ul>`;
  return page({ title: 'Đã nhận hàng', lead: backBtn('close', 'Đóng'), body, bottom: `<div class="t7rf-row2">${button('Xem tồn kho', { variant: 'secondary', full: true })}${button('Nhận tiếp', { full: true })}</div>` });
}

// ---------------------------------------------------------------- phiếu đã ghi · SCR-011 (chốt Live 2026-12-05, PA1 "Tóm tắt trước")
/**
 * state: loaded (PN-261201-01, mở từ danh sách) | saved (PN-261201-02, mở từ "Xem phiếu" ở kết quả — rà luồng 2026-12-06) | loading | not-found | error.
 * Hàng không theo lô không tính là lô.
 */
export function mReceiptDetail(state) {
  if (state !== 'loaded' && state !== 'saved') {
    const msg = { loading: '<span class="t7-spin t7-spin--material"></span>', 'not-found': invEmpty({ title: 'Không tìm thấy phiếu nhận hàng.', desc: 'Phiếu có thể đã bị xoá hoặc đường dẫn không đúng.', fill: false }), error: invEmpty({ title: 'Đã có lỗi xảy ra khi tải phiếu nhận.', desc: 'Vui lòng kiểm tra lại kết nối và thử lại.', action: 'Thử lại', fill: false }) }[state];
    return `<div class="t7-page t7rf">${appBar('PN-261201-01', { leading: backBtn() })}<div class="t7-scroll t7-vcenter">${msg}</div></div>`;
  }
  const saved = state === 'saved';
  const F = saved ? 300000 : DETAIL_COST.freight; const D = saved ? 150000 : DETAIL_COST.discount;
  const b = costBreakdown(saved ? LINE_SETS.done : DETAIL_LINES, F, D);
  const lots = b.rows.reduce((s, r) => s + (r.l.lotTracked ? r.l.lots.length : 0), 0);
  const hero = `<div class="t7rf-hero"><span class="t7-badge t7-badge--sm t7-badge--success">Đã ghi nhận · tồn đã tăng</span>
    <small>Tổng giá gốc</small><b class="t7-mono">${vnd(b.landedTotal)}</b><span>${b.rows.length} mặt hàng · ${lots} lô · Kho chính</span></div>`;
  const strip = `<div class="t7rf-strip">${[['Giá mua', b.purchaseTotal], ['Chi phí (+)', F], ['Chiết khấu (−)', D]].map(([k, n]) => `<div><small>${k}</small><b class="t7-mono">${vnd(n)}</b></div>`).join('')}</div>`;
  const rows = b.rows.map((r) => `<li role="button"><div class="t7rf-gl"><b>${esc(r.l.name)}</b><span>${tq(r.l)} ${esc(r.l.unit)} · ${r.l.lotTracked ? `${r.l.lots.length} lô` : 'Không theo lô'} · ${vnd(r.unit)}/${esc(r.l.unit)}</span>${offerOf(r.l) ? `<span class="t7rf-off">${esc(offerOf(r.l))}</span>` : ''}</div><b class="t7-mono">${vnd(r.landed)}</b>${chev}</li>`).join('');
  const facts = [['Số chứng từ NCC', saved ? DOC : 'HĐ 0001498'], ['Ngày nhập', '01/12/2026'], ['Người nhận', 'Phạm Thu Hà'], ['Kho nhập', 'Kho chính']];
  const body = `${hero}${sec('Chi phí')}${strip}${sec('Hàng nhận', `${b.rows.length} mặt hàng`)}<ul class="t7rf-group">${rows}</ul>
    ${sec('Thông tin phiếu')}<ul class="t7rf-group">${facts.map(([k, val]) => `<li class="t7rf-kv"><span>${k}</span><b>${esc(val)}</b></li>`).join('')}</ul>`;
  return page({ title: saved ? 'PN-261201-02' : 'PN-261201-01', sub: S.name, body, bottom: `<div class="t7rf-row2">${button('In phiếu', { variant: 'secondary', full: true })}${button('Chia sẻ', { variant: 'secondary', full: true })}</div>` });
}
