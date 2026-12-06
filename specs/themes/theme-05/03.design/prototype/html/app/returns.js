// SG-12 Lập phiếu đổi/trả (/sales/orders/:id/returns/new) + sheet chọn hàng đổi, sheet "Bỏ thay đổi?";
// SG-13 Quyết toán đổi/trả (/sales/orders/:id/returns/:rid/settle) + sheet "Xác nhận đổi/trả?", hộp "Công nợ của khách vừa thay đổi".
// Mọi route là GoRoute cấp gốc → NGOÀI khung. Sheet showVBottomSheet (web sheet đáy 640).
// Nguồn Dart (apps/erp/lib/features/sales/presentation/):
//   pages/{sales_return_exchange_create_page, sales_return_exchange_settlement_page}.dart,
//   widgets/{sales_return_exchange_session_body, sales_return_exchange_session_line_rows, sales_order_line_quantity, sales_exchange_product_picker_sheet,
//   sales_return_discard_dialog, sales_return_exchange_settlement_body, sales_return_entitled_settlement, sales_return_confirm_settlement_sheet,
//   sales_receivable_changed_dialog}.dart, support/sales_return_exchange_pricing_copy.dart;
//   logic/{sales_return_exchange_session_cubit, sales_return_exchange_settlement_cubit, sales_return_exchange_settlement_state, return_settlement_preview}.dart;
//   features/receivable/{logic/receivable_format, presentation/widgets/receivable_parts}.dart (khối cấn trừ).
// Nhánh "khách được hưởng" dựng theo prototype Theme 6 `app/sg13.js` (thiết kế TH-06); ở đây vẽ theo Flutter.
// Key Dart: "sg11" = lập phiếu, "sg12" = quyết toán (đánh số cũ); TH-05 / CHECKLIST: SG-12, SG-13.
import {
  appBar, banner, bottomSheet, button, buttonLg, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, icon, scaffold, segmented, skeleton,
} from './ds.js';
import { money } from './data.js';
import { qrCard } from './checkout.js';

// ---------------------------------------------------------------- dữ liệu

/** Dòng trả được của DH-000130 (RPC: originalUnitPrice = giá SAU giảm / đơn vị → pate 16.000). bought = số đã mua. */
export const RETURNABLE = [
  { id: 'l1', name: 'Amoxicillin 500mg', unit: 'Hộp', price: 125000, bought: 2 },
  { id: 'l2', name: 'Pate cho mèo vị cá ngừ 85g', unit: 'Lon', price: 16000, bought: 6 },
  { id: 'l3', name: 'Dầu tắm trị ve rận cho chó mèo 250ml', unit: 'Chai', price: 95000, bought: 1 },
];

/**
 * Rà luồng 2026-12-06 (người dùng chốt): mỗi dòng ghi "Mua <đã mua> · Còn trả <còn trả được>"; + chặn ở số còn trả;
 * dòng đã trả hết → mờ, "Mua <n> · Đã trả hết", không bấm được (TH-05 SG-12 "còn trả").
 */
export function returnableLine(line, prior = 0) {
  const remain = Math.max(0, line.bought - prior);
  return { ...line, max: remain, done: remain === 0, sub: remain === 0 ? `Mua ${line.bought} · Đã trả hết` : `Mua ${line.bought} · Còn trả ${remain}` };
}
export const EXCHANGE_PRODUCT = { name: 'Frontline Plus cho chó 10–20kg', unit: 'Tuýp', price: 148000 };

/** _ExpectedSummaryCard: hàng trả = giá × SL; đổi; chênh lệch = đổi − trả. > 0 vàng (nền vàng 10%), < 0 xanh (nền xanh 10%), 0 đen (nền surfaceAlt). */
export function expectedSummary(returns, exchanges = []) {
  const ret = returns.reduce((s, r) => s + r.price * r.qty, 0);
  const exc = exchanges.reduce((s, e) => s + e.price * e.qty, 0);
  const diff = exc - ret;
  return { ret, exc, diff, tone: diff > 0 ? 'warning' : diff < 0 ? 'success' : 'neutral' };
}

/** Picker: tồn 1…5 → "Còn N" (vàng đậm); khác → số trần; không có → rỗng. */
export function pickerStockLabel(stock) {
  if (stock == null) return { text: '', low: false };
  if (stock > 0 && stock <= 5) return { text: `Còn ${stock}`, low: true };
  return { text: String(stock), low: false };
}

/** _signedMoney (khối "Tóm tắt đổi/trả" SG-13): "+23.000đ" / "-95.000đ" (gạch nối, không phải dấu trừ). */
export const signedMoney = (n) => `${n > 0 ? '+' : n < 0 ? '-' : ''}${money(Math.abs(n))}`;

/** formatVnd (receivable_format.dart): "95.000 ₫" có dấu cách — khác MoneyFormatter "95.000đ". */
export const formatVnd = (n) => `${money(n).replace('đ', '')} ₫`;
export const formatVndBare = (n) => money(n).replace('đ', '');

/** planReturnSettlement: chia cho đơn đang tick theo thứ tự server (cũ trước), mỗi đơn ≤ còn nợ; dư = hoàn. */
export function planReturnSettlement({ reduceOwnDebt = 0, distributable, candidates = [], selected = [] }) {
  let remaining = distributable;
  const offsets = candidates.map((c) => {
    let amount = 0;
    if (selected.includes(c.id) && remaining > 0) {
      amount = Math.min(remaining, c.outstanding);
      remaining -= amount;
    }
    return { id: c.id, code: c.code, amount };
  });
  return { reduceOwnDebt, offsets, offsetTotal: distributable - remaining, refund: remaining, showOffsetBlock: candidates.length > 0 && distributable > 0 };
}

/** orderDueLabel: quá hạn → "Quá hạn N ngày" (đỏ + ⚠); không hẹn → "Không có hẹn"; ≤ hôm nay → "Đến hạn hôm nay" (vàng); còn lại "Hẹn dd/MM" (xám). */
export function orderDueLabel({ overdueDays = 0, due = null, today = '2026-11-26' }) {
  if (overdueDays > 0) return { kind: 'overdue', text: `Quá hạn ${overdueDays} ngày` };
  if (!due) return { kind: 'none', text: 'Không có hẹn' };
  if (due <= today) return { kind: 'today', text: 'Đến hạn hôm nay' };
  const [, m, d] = due.split('-');
  return { kind: 'upcoming', text: `Hẹn ${d}/${m}` };
}

/** buildReturnConfirmationMessage: từ KẾ HOẠCH server (không theo số khách trả ngay vừa nhập). Nối "a, b và c." */
export function confirmationMessage({ refund = 0, collect = 0, receivableCreate = 0, receivableReverse = 0 }) {
  if (refund <= 0 && collect <= 0 && receivableCreate <= 0 && receivableReverse <= 0) return 'Xác nhận đổi/trả hàng không phát sinh chênh lệch.';
  const parts = [];
  if (collect > 0) parts.push(`Thu thêm ${money(collect)} từ khách`);
  if (refund > 0) parts.push(`Hoàn ${money(refund)} cho khách`);
  if (receivableCreate > 0) parts.push(`ghi nhận công nợ ${money(receivableCreate)}`);
  if (receivableReverse > 0) parts.push(`ghi giảm công nợ ${money(receivableReverse)}`);
  if (parts.length === 1) return `${parts[0]}.`;
  return `${parts.slice(0, -1).join(', ')} và ${parts[parts.length - 1]}.`;
}

/**
 * Câu + tóm tắt xác nhận nhánh thu thêm (rà luồng 2026-12-06, người dùng chốt): theo số khách trả NGAY + công nợ, không theo kế hoạch server —
 * trả 10.000 / 23.000 → "Thu thêm 10.000đ từ khách và ghi nhận công nợ 13.000đ." + "Thu ngay 10.000đ (Tiền mặt) · Ghi nợ 13.000đ, hẹn 30/11/2026".
 */
export function collectConfirmMessage(c) {
  const debt = Math.max(0, c.collect - c.settled);
  return confirmationMessage({ collect: c.settled, receivableCreate: debt });
}
export function collectRecap(c) {
  const debt = Math.max(0, c.collect - c.settled);
  const head = `Thu ngay ${money(c.settled)} (${c.method === 'bank' ? 'Chuyển khoản' : 'Tiền mặt'})`;
  return debt > 0 ? `${head} · Ghi nợ ${money(debt)}, hẹn ${c.due}` : head;
}

/** buildEntitledSettlementLines (nhánh khách được hưởng): gạch đầu dòng, tiền formatVnd. */
export function entitledLines(plan) {
  return [
    ...(plan.reduceOwnDebt > 0 ? [`Giảm nợ đơn này ${formatVnd(plan.reduceOwnDebt)}`] : []),
    ...plan.offsets.filter((o) => o.amount > 0).map((o) => `Cấn trừ ${formatVnd(o.amount)} vào đơn ${o.code}`),
    ...(plan.refund > 0 ? [`Hoàn ${formatVnd(plan.refund)} cho khách`] : []),
  ];
}

// ---------------------------------------------------------------- SG-12


export const CREATE = {
  empty: { qty: {} },
  'return-only': { qty: { l3: 1 } },
  max: { qty: { l3: 1, l2: 6 } },
  exchange: { qty: { l1: 1 }, exchange: 1 },
  saving: { qty: { l1: 1 }, exchange: 1, saving: true },
  'stale-price': { qty: { l1: 1 }, exchange: 1, banner: 'Giá món đổi đã thay đổi. Đã cập nhật giá mới, vui lòng kiểm tra lại.' },
  // Lần đổi/trả thứ ba của DH-000130 (sau DT-000012 trả 1 chai dầu tắm, DT-000014 trả 1 hộp Amoxicillin): Amoxicillin còn trả 1, dầu tắm đã trả hết.
  'after-returns': { qty: { l2: 2 }, prior: { l1: 1, l3: 1 } },
};
/** Dòng trả của một ca SG-12 (dùng chung iPhone + web). */
export const createReturns = (c) => RETURNABLE.map((l) => ({ ...returnableLine(l, (c.prior || {})[l.id] || 0), qty: c.qty[l.id] || 0 }));
export const CREATE_STATES = ['loading', ...Object.keys(CREATE), 'blocked', 'error'];

/** Thông báo chặn / lỗi (2026-12-04 soát iPhone: theo VEmptyState giữa màn như các màn khác — icon ô màu, tiêu đề, mô tả, nút viền). */
const messagePanel = (title, messages, { retry = 'Tải lại', tone = 'warning' } = {}) => emptyState({
  tone, cls: tone === 'warning' ? 't5-empty--twarning' : '',
  header: [emptyMedia(tone === 'warning' ? 'lock' : 'alert'), emptyTitle(title), emptyDesc(messages.join(' '))],
  content: retry ? `${gap(8)}${button(retry, { variant: 'secondary' })}` : '',
});

/**
 * SG-12 iPhone (chốt Impeccable Live 2026-12-04, phương án 1 "thanh tóm tắt ở đáy", bản gọn): app bar ← "Đổi/trả hàng"; "**DH-000130** · khách";
 * "Hàng trả · chọn số lượng trả": khối trắng, hàng = tên 13 w600 / "<giá>/<ĐVT> · Mua <tối đa>" + bước ± tròn 32 (− mờ ở 0, + mờ ở tối đa); dòng đang trả nền xanh nhạt.
 * "Hàng đổi · không bắt buộc": dòng đổi (bước ±) + "+ Chọn hàng đổi" (mờ khi chưa có dòng trả). Giá đổi đã cập nhật: banner thông tin (không tô lỗi) + "Thử lại".
 * Thanh đáy: "Trả … · Đổi …" | "Chênh lệch" ±số 18 (+ vàng = khách trả thêm, − xanh = hoàn lại) + "Tiếp tục" 44 (đang lưu → "Đang lưu...", mọi điều khiển mờ).
 */
export function createPage(state, v) {
  const page = (body) => scaffold({ appbar: appBar('Đổi/trả hàng', { back: true }), body, placeWidth: v.width, windowWidth: v.width });
  if (state === 'loading') return page('<div class="t5-center"><span class="t5-spin t5-spin--material"></span></div>');
  if (state === 'blocked') return page(messagePanel('Không thể đổi/trả đơn DH-000130', ['Đơn đang có phiếu đổi/trả chưa hoàn tất.']));
  if (state === 'error') return page(messagePanel('Không thể tải phiên đổi/trả', ['Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.'], { retry: 'Thử lại', tone: 'danger' }));
  const c = CREATE[state] || CREATE.empty;
  const off = !!c.saving;
  const returns = createReturns(c);
  const exchanges = c.exchange ? [{ ...EXCHANGE_PRODUCT, qty: c.exchange }] : [];
  const sum = expectedSummary(returns, exchanges);
  const has = returns.some((r) => r.qty > 0);
  const signed = (d) => (d > 0 ? `+${money(d)}` : d < 0 ? `−${money(-d)}` : money(0));
  const tone = sum.diff > 0 ? 'is-warn' : sum.diff < 0 ? 'is-ok' : '';
  const step = (q, max, dead = false) => `<span class="t5rk-step"><button type="button" aria-label="Bớt"${!q || off || dead ? ' disabled' : ''}>−</button><b>${q}</b><button type="button" aria-label="Thêm"${(max != null && q >= max) || off || dead ? ' disabled' : ''}>${icon('plus')}</button></span>`;
  const row = (name, sub, q, max, on, dead = false) => `<div class="t5rk-row${on ? ' is-on' : ''}${dead ? ' is-done' : ''}"${dead ? ' aria-disabled="true"' : ''}><span class="t5rk-t"><b>${esc(name)}</b><span>${esc(sub)}</span></span>${step(q, max, dead)}</div>`;
  const retRows = returns.map((r) => row(r.name, `${money(r.price)}/${r.unit} · ${r.sub}`, r.qty, r.max, r.qty > 0, r.done)).join('');
  const excRows = exchanges.map((e) => row(e.name, `${money(e.price)}/${e.unit}`, e.qty, null, false)).join('');
  return `<div class="t5-page t5rk">${appBar('Đổi/trả hàng', { back: true })}<div class="t5rk-scroll"><div class="t5rk-ctx"><b>DH-000130</b> · Nguyễn Văn Hùng</div>
    ${c.banner ? `<div class="t5rk-banner">${banner('info', c.banner, '', { trailing: button('Thử lại', { variant: 'secondary', size: 'small' }) })}</div>` : ''}
    <p class="t5rk-cap">Hàng trả <small>· chọn số lượng trả</small></p><div class="t5rk-grp">${retRows}</div>
    <p class="t5rk-cap">Hàng đổi <small>· không bắt buộc</small></p><div class="t5rk-grp">${excRows}<button type="button" class="t5rk-add"${has && !off ? '' : ' disabled'}>${icon('plus')}<span>Chọn hàng đổi</span></button></div></div>
    <footer class="t5rk-foot"><div class="t5rk-sum"><span>Trả ${money(sum.ret)} · Đổi ${money(sum.exc)}</span><span class="t5rk-diff"><small>Chênh lệch</small><b class="${tone}">${signed(sum.diff)}</b></span></div>
      <button type="button" class="t5-btn t5-btn--primary t5rk-go"${has && !off ? '' : ' disabled'}><span>${off ? 'Đang lưu...' : 'Tiếp tục'}</span></button></footer></div>`;
}

// ---------------------------------------------------------------- sheet SG-12

export const PICKER_ITEMS = [
  { name: 'Frontline Plus cho chó 10–20kg', unit: 'Tuýp', price: 148000, stock: 3 },
  { name: 'Thức ăn hạt cho chó con 1,5kg', unit: 'Túi', price: 289000, stock: 15 },
  { name: 'Pate cho mèo vị cá ngừ 85g', unit: 'Lon', price: 18000, stock: 120 },
  { name: 'Pate cho mèo vị cá ngừ 85g', unit: 'Lốc 6 lon', price: 102000, stock: 20 },
];

/**
 * SG-12 sheet Chọn hàng đổi iPhone (chốt Impeccable Live 2026-12-04, phương án 1 "danh sách hàng", bản gọn); sheet giữ cao 480, tự vẽ đầu:
 * "Chọn hàng đổi" 17 w700 + ✕ tròn 30; ô tìm nền xám 40 "Tìm tên, SKU hoặc barcode"; "Chạm sản phẩm để thêm vào phiếu" 12 xám;
 * khối trắng: hàng = tên 13 w600 / "<ĐVT> · Tồn N" (≤ 5: "Còn N" vàng) + giá đậm + nút + tròn xanh nhạt. Bỏ ô ảnh trống, bỏ dòng lặp tên.
 * Đang tải: 3 hàng khung; không có: "Không tìm thấy sản phẩm"; lỗi: câu dễ hiểu (không chuỗi lỗi thô) + "Thử lại".
 */
export function pickerSheet(kind = 'ready') {
  let results;
  if (kind === 'loading') {
    const sk = `<div class="t5pq-row"><span class="t5pq-t">${skeleton(14, { radius: 4, w: '160px' })}${skeleton(12, { radius: 4, w: '90px' })}</span>${skeleton(14, { radius: 4, w: '64px' })}</div>`;
    results = `<div class="t5pq-grp">${sk}${sk}${sk}</div>`;
  } else if (kind === 'empty') {
    results = `<div class="t5pq-msg"><i>${icon('search')}</i><b>Không tìm thấy sản phẩm</b><span>Thử tìm kiếm với từ khóa khác.</span></div>`;
  } else if (kind === 'error') {
    results = `<div class="t5pq-msg"><i class="is-warn">${icon('alert')}</i><b>Không thể tải sản phẩm</b><span>Kiểm tra kết nối mạng rồi thử lại.</span>${button('Thử lại', { variant: 'secondary', size: 'small' })}</div>`;
  } else {
    results = `<div class="t5pq-grp">${PICKER_ITEMS.map((it) => {
      const st = pickerStockLabel(it.stock);
      return `<button type="button" class="t5pq-row"><span class="t5pq-t"><b>${esc(it.name)}</b><span>${esc(it.unit)} · <span class="${st.low ? 'is-low' : ''}">${esc(st.low ? st.text : `Tồn ${st.text}`)}</span></span></span><em>${esc(money(it.price))}</em><span class="t5pq-add" aria-hidden="true">${icon('plus')}</span></button>`;
    }).join('')}</div>`;
  }
  return `<div class="t5pq"><div class="t5pq-head"><h2>Chọn hàng đổi</h2><button type="button" class="t5pq-x" aria-label="Đóng">${icon('close')}</button></div>
    <label class="t5pq-search">${icon('search')}<input placeholder="Tìm tên, SKU hoặc barcode"></label>
    ${kind === 'ready' || kind === 'loading' ? '<p class="t5pq-cap">Chạm sản phẩm để thêm vào phiếu</p>' : ''}<div class="t5pq-res">${results}</div></div>`;
}

/** showSalesReturnDiscardDialog: sheet không tiêu đề, VPagePadding (không đệm dọc): "Bỏ thay đổi?" H3 đỏ; khe 4; câu; khe 24; "Tiếp tục đổi/trả" (secondary) TRÊN "Bỏ thay đổi" (viền đỏ). */
export const discardSheet = () => `<div class="t5-pad"><h2 class="t5-h3b t5-text-danger">Bỏ thay đổi?</h2>${gap(4)}<p class="t5-body2">Hàng trả và hàng đổi vừa chọn chưa được lưu.</p>${gap(24)}
  ${buttonLg('Tiếp tục đổi/trả', { variant: 'secondary', full: true })}${gap(8)}${buttonLg('Bỏ thay đổi', { variant: 'secondary', tone: 'danger', full: true, cls: 't5-btn--sec-danger' })}</div>`;

// ---------------------------------------------------------------- SG-13

// Rà luồng 2026-12-06 (người dùng chốt, theo TH-06): mặc định tick mọi đơn còn nợ → 60.000 + 35.000 = 95.000 cấn hết, hoàn 0, ẩn phương thức hoàn.
const CANDIDATES = [
  { id: 'o18', code: 'DH-000118', outstanding: 60000, overdueDays: 5 },
  { id: 'o22', code: 'DH-000122', outstanding: 35000, due: '2026-11-30' },
];

export const SETTLE = {
  collect: { kind: 'collect', collect: 23000, settled: 23000, ret: 125000, exc: 148000 },
  'collect-partial': { kind: 'collect', collect: 23000, settled: 10000, ret: 125000, exc: 148000 },
  'collect-dated': { kind: 'collect', collect: 23000, settled: 10000, due: '30/11/2026', ret: 125000, exc: 148000, expanded: true },
  'collect-bank': { kind: 'collect', collect: 23000, settled: 23000, ret: 125000, exc: 148000, method: 'bank' },
  'walk-in': { kind: 'collect', collect: 23000, settled: 23000, ret: 125000, exc: 148000, walkIn: true },
  zero: { kind: 'zero', ret: 125000, exc: 125000, expanded: true },
  refund: { kind: 'entitled', entitled: 95000, ret: 95000, exc: 0, reduceOwnDebt: 0, candidates: [] },
  'refund-debt': { kind: 'entitled', entitled: 95000, ret: 95000, exc: 0, reduceOwnDebt: 95000, distributable: 0, candidates: [], order: 'DH-000129 · Trần Thị Mai' },
  'refund-offset': { kind: 'entitled', entitled: 95000, ret: 95000, exc: 0, reduceOwnDebt: 0, candidates: CANDIDATES, selected: ['o18', 'o22'] },
  'refund-offset-deselect': { kind: 'entitled', entitled: 95000, ret: 95000, exc: 0, reduceOwnDebt: 0, candidates: CANDIDATES, selected: ['o18'] },
  // Rà luồng 2026-12-06: nút trên banner là "Quay lại đổi/trả" (khớp câu), "Xác nhận đổi/trả" mờ cho tới khi cập nhật giá.
  'confirm-price': { kind: 'collect', collect: 23000, settled: 23000, ret: 125000, exc: 148000, banner: 'Giá món đổi đã thay đổi. Vui lòng quay lại màn đổi/trả để cập nhật giá.', stale: true },
  confirming: { kind: 'collect', collect: 23000, settled: 23000, ret: 125000, exc: 148000, confirming: true },
};
export const SETTLE_STATES = [...Object.keys(SETTLE), 'loading', 'blocked', 'error'];

export function settlePlan(c) {
  if (c.kind !== 'entitled') return null;
  return planReturnSettlement({ reduceOwnDebt: c.reduceOwnDebt, distributable: c.distributable ?? c.entitled - c.reduceOwnDebt, candidates: c.candidates, selected: c.selected || [] });
}

/** SalesReturnEntitledSettlement (TH-06 EP-03): dòng phụ labelDefault w600 (đệm 16/12), "Khách được hưởng" + số 28 xanh + meta; khối chia (thanh 8 + dòng chấm); [CẤN TRỪ VÀO ĐƠN KHÁC]. */
export function entitledBody(c, plan) {
  const segs = [['own', plan.reduceOwnDebt], ['offset', plan.offsetTotal], ['refund', plan.refund]].filter(([, val]) => val > 0);
  const flowRow = (k, label, value, note = '') => `<div class="t5-flow__row"><span class="t5-flow__dot t5-flow__dot--${k}"></span><span class="t5-grow"><span class="t5-flow__l">${esc(label)}</span>${note ? `<span class="t5-flow__n">${esc(note)}</span>` : ''}</span><b class="t5-flow__v">${esc(value)}</b></div>`;
  const offsetRow = (cd) => {
    const share = plan.offsets.find((o) => o.id === cd.id).amount;
    const on = (c.selected || []).includes(cd.id);
    const due = orderDueLabel(cd);
    return `<div class="t5-offrow" role="checkbox" aria-checked="${on}"><span class="t5-offrow__chk"><span class="t5-check__box${on ? ' is-on' : ''}">${on ? icon('check') : ''}</span></span><i class="t5-gap-h8"></i>
      <span class="t5-offrow__t"><b>${esc(`${cd.code} · còn nợ ${formatVnd(cd.outstanding)}`)}</b><span class="t5-row"><span class="t5-grow t5-due t5-due--${due.kind}">${due.kind === 'overdue' ? icon('alert') : ''}${esc(due.text)}</span><b class="t5-offrow__amt${share === 0 ? ' is-zero' : ''}">Trừ ${esc(formatVndBare(share))}</b></span></span></div>`;
  };
  return `<p class="t5-entsub">${esc(c.order || 'DH-000130 · Nguyễn Văn Hùng')}</p>
    <div class="t5-enthero"><span class="t5-enthero__l">Khách được hưởng</span><b class="t5-enthero__amt">${esc(formatVnd(c.entitled))}</b><span class="t5-enthero__m">Chênh lệch −${esc(formatVnd(c.entitled))} · Hàng trả ${esc(formatVndBare(c.ret))} · Hàng đổi ${esc(formatVndBare(c.exc))}</span></div>
    <div class="t5-flow">${segs.length ? `<div class="t5-flow__bar">${segs.map(([k, val]) => `<span class="t5-flow__seg t5-flow__seg--${k}" style="flex:${Math.max(1, Math.floor(val / 1000))}"></span>`).join('')}</div>` : ''}
      ${plan.reduceOwnDebt > 0 ? `${gap(8)}${flowRow('own', 'Giảm nợ đơn này', formatVnd(plan.reduceOwnDebt), 'Trừ vào nợ của chính đơn này')}` : ''}
      ${plan.showOffsetBlock ? `${gap(8)}${flowRow('offset', 'Cấn trừ vào đơn khác', formatVnd(plan.offsetTotal))}` : ''}
      ${gap(8)}${flowRow('refund', 'Hoàn cho khách', formatVnd(plan.refund))}
      ${plan.refund > 0 ? `${gap(8)}<p class="t5-flow__method">Phương thức hoàn</p>${gap(8)}${segmented(['Tiền mặt', 'CK'], 0)}` : ''}</div>
    ${plan.showOffsetBlock ? `<h4 class="t5-rcsec">CẤN TRỪ VÀO ĐƠN KHÁC</h4><p class="t5-small t5-pad">Trừ vào nợ đơn khác của khách thay vì hoàn tiền.</p>${gap(8)}${c.candidates.map(offsetRow).join('')}` : ''}${gap(24)}`;
}

/**
 * Nhánh "Khách được hưởng" iPhone (chốt Impeccable Live 2026-12-04, "nối tiếp kết quả đi đầu"): khối giữa icon ví xanh + "Khách được hưởng" + số 32 xanh;
 * 2 dòng Giá trị hàng đổi / hàng trả (−); thẻ "Hoàn tiền" (chỉ hoàn) hoặc "Phân bổ" (có giảm nợ / cấn trừ): dòng từng phần (chấm màu khi > 1 phần),
 * hoàn > 0 thì "Phương thức hoàn" + nút gạt Tiền mặt | Chuyển khoản; [CẤN TRỪ VÀO ĐƠN KHÁC: thẻ trắng các đơn]. Web vẫn dùng entitledBody.
 */
export function entitledMobile(c, plan) {
  const kv = (l, val, cls = '', dot = '') => `<div class="t5sq-kv ${cls}"><span>${dot ? `<i class="t5-flow__dot t5-flow__dot--${dot}"></i>` : ''}${esc(l)}</span><b>${esc(val)}</b></div>`;
  const parts = [['own', 'Giảm nợ đơn này', plan.reduceOwnDebt], ['offset', 'Cấn trừ vào đơn khác', plan.showOffsetBlock ? plan.offsetTotal : 0], ['refund', 'Hoàn cho khách', plan.refund]]
    .filter(([k, , val]) => val > 0 || (k === 'offset' && plan.showOffsetBlock) || (k === 'refund' && plan.reduceOwnDebt === 0 && !plan.showOffsetBlock));
  const multi = parts.length > 1;
  const rows = parts.map(([k, l, val]) => kv(l, money(val), 't5sq-part', multi ? k : '')).join('');
  const method = plan.refund > 0 ? `<div class="t5sq-f"><span class="t5sq-l">Phương thức hoàn</span><div class="t5sq-seg" role="radiogroup"><span class="is-on">Tiền mặt</span><span>Chuyển khoản</span></div></div>` : '';
  const offsetRow = (cd) => {
    const share = plan.offsets.find((o) => o.id === cd.id).amount;
    const on = (c.selected || []).includes(cd.id);
    const due = orderDueLabel(cd);
    return `<div class="t5-offrow" role="checkbox" aria-checked="${on}"><span class="t5-offrow__chk"><span class="t5-check__box${on ? ' is-on' : ''}">${on ? icon('check') : ''}</span></span><i class="t5-gap-h8"></i>
      <span class="t5-offrow__t"><b>${esc(`${cd.code} · còn nợ ${money(cd.outstanding)}`)}</b><span class="t5-row"><span class="t5-grow t5-due t5-due--${due.kind}">${due.kind === 'overdue' ? icon('alert') : ''}${esc(due.text)}</span><b class="t5-offrow__amt${share === 0 ? ' is-zero' : ''}">Trừ ${esc(formatVndBare(share))}</b></span></span></div>`;
  };
  return `<section class="t5sq-hero is-ok"><span class="t5sq-hero__ic">${icon('wallet')}</span><p class="t5sq-hero__l">Khách được hưởng</p><b class="t5sq-hero__amt">${esc(money(c.entitled))}</b></section>
    <div class="t5sq-rows">${kv('Giá trị hàng đổi', money(c.exc))}${kv('Giá trị hàng trả', `−${money(c.ret)}`)}</div>
    <p class="t5sq-cap">${parts.length === 1 && parts[0][0] === 'refund' ? 'Hoàn tiền' : 'Phân bổ'}</p><div class="t5sq-form">${rows}${method}</div>
    ${plan.showOffsetBlock ? `<p class="t5sq-cap">Cấn trừ vào đơn khác</p><p class="t5sq-hint">Trừ vào nợ đơn khác của khách thay vì hoàn tiền.</p><div class="t5sq-offs">${c.candidates.map(offsetRow).join('')}</div>` : ''}`;
}

/**
 * SG-13 iPhone (chốt Impeccable Live 2026-12-04, lần 2 "kết quả đi đầu"): app bar ← "Quyết toán đổi/trả" (mờ khi đang xử lý); "**DH-…** · khách";
 * [banner giá đổi vàng + "Tải lại"]; khối kết quả giữa: icon tròn 44 + nhãn + số 32 ("Phải thu thêm" vàng, icon tiền; không chênh lệch: ✓ xanh "Chênh lệch 0đ" + câu);
 * dưới khối: hai dòng Giá trị hàng đổi / Giá trị hàng trả (−);
 * "Thu tiền": thẻ = nút gạt Tiền mặt | Chuyển khoản, ô "Khách thanh toán ngay" 48 (khách lẻ: mờ + "Thu đủ, không phát sinh công nợ."),
 * [CK: khung QR như SG-06], "Công nợ phát sinh" (> 0 vàng) + [ô "Ngày hẹn thanh toán *" 44]. Thanh đáy: chỉ nút "Xác nhận đổi/trả" 48 rộng hết (số đã ở khối kết quả).
 * Nhánh "Khách được hưởng" (TH-06): entitledMobile.
 */
export function settlePage(state, v) {
  const appbar = (off) => appBar('Quyết toán đổi/trả', { leading: `<button type="button" class="t5-appbar__back"${off ? ' disabled' : ''} aria-label="Quay lại">${icon('chevronLeft')}</button>` });
  const page = (body) => scaffold({ appbar: appbar(false), body, placeWidth: v.width, windowWidth: v.width });
  if (state === 'loading') return page('<div class="t5-center"><span class="t5-spin t5-spin--material"></span></div>');
  if (state === 'blocked') return page(messagePanel('Không thể quyết toán', ['Đơn đang có phiếu đổi/trả chưa hoàn tất.'], { retry: '' }));
  if (state === 'error') return page(messagePanel('Không tải được quyết toán', ['Không quyết toán được phiếu đổi/trả. Vui lòng thử lại.'], { retry: 'Thử lại', tone: 'danger' }));
  const c = SETTLE[state] || SETTLE.collect;
  const plan = settlePlan(c);
  const kv = (l, val, cls = '') => `<div class="t5sq-kv ${cls}"><span>${esc(l)}</span><b>${esc(val)}</b></div>`;
  let body;
  if (plan) body = entitledMobile(c, plan);
  else {
    const zero = c.kind === 'zero';
    const hero = `<section class="t5sq-hero${zero ? '' : ' is-warn'}"><span class="t5sq-hero__ic">${icon(zero ? 'check' : 'banknoteArrowDown')}</span>
      <p class="t5sq-hero__l">${zero ? 'Chênh lệch' : 'Phải thu thêm'}</p><b class="t5sq-hero__amt">${esc(money(zero ? 0 : c.collect))}</b>
      ${zero ? '<p class="t5sq-hero__n">Không cần thu thêm, hoàn tiền hoặc ghi nhận công nợ.</p>' : ''}</section>
      <div class="t5sq-rows">${kv('Giá trị hàng đổi', money(c.exc))}${kv('Giá trị hàng trả', `−${money(c.ret)}`)}</div>`;
    let form = '';
    if (!zero) {
      const outstanding = Math.max(0, c.collect - c.settled);
      const bank = c.method === 'bank';
      const due = outstanding > 0 ? `<label class="t5sq-f"><span class="t5sq-l">Ngày hẹn thanh toán <i>*</i></span><button type="button" class="t5sq-date${c.due ? ' has-value' : ''}">${icon('calendar')}<span>${esc(c.due || 'Chọn ngày hẹn')}</span></button></label>` : '';
      form = `<p class="t5sq-cap">Thu tiền</p><div class="t5sq-form">
        <div class="t5sq-seg" role="radiogroup"><span class="${bank ? '' : 'is-on'}">Tiền mặt</span><span class="${bank ? 'is-on' : ''}">Chuyển khoản</span></div>
        <label class="t5sq-f"><span class="t5sq-l">Khách thanh toán ngay</span><span class="t5sq-box${c.walkIn ? ' is-off' : ''}"><input type="text" readonly value="${esc(money(c.settled).replace('đ', ''))}"${c.walkIn ? ' disabled' : ''}><em>đ</em></span>${c.walkIn ? '<small>Thu đủ, không phát sinh công nợ.</small>' : ''}</label>
        ${bank ? `<div class="t5sq-qr">${qrCard({ bank: c.settled, customer: { phone: '0912345678' } })}</div>` : ''}
        ${kv('Công nợ phát sinh', money(outstanding), outstanding > 0 ? 'is-warn' : '')}${due}</div>`;
    }
    body = `${c.banner ? `<div class="t5sq-banner">${banner('warning', c.banner, '', { footer: button('Quay lại đổi/trả', { variant: 'secondary', size: 'small' }) })}</div>` : ''}${hero}${form}`;
  }
  const outstanding = c.kind === 'collect' ? Math.max(0, c.collect - c.settled) : 0;
  const canConfirm = !(outstanding > 0 && !c.due) && !c.confirming && !c.stale;
  const [code, who] = (c.walkIn ? 'DH-000127 · Khách lẻ' : c.order || 'DH-000130 · Nguyễn Văn Hùng').split(' · ');
  const ctx = `<b>${esc(code)}</b> · ${esc(who)}`;
  return `<div class="t5-page t5sq">${appbar(!!c.confirming)}<div class="t5sq-scroll">${ctx ? `<div class="t5sq-ctx">${ctx}</div>` : ''}${body}</div>
    <footer class="t5sq-foot"><button type="button" class="t5-btn t5-btn--primary t5sq-go"${canConfirm ? '' : ' disabled'}><span>${c.confirming ? 'Đang xử lý...' : 'Xác nhận đổi/trả'}</span></button></footer></div>`;
}

/** Thanh dưới SG-13 = 16 + [22 + 8] + 52 + 16 + 1 (+ 34 iPhone); dùng đặt toast nếu cần. */

/**
 * showSalesReturnConfirmSettlementSheet: sheet không tiêu đề, VPagePadding: "Xác nhận đổi/trả?" H3 bold; khe 4; câu tóm tắt xám (hoặc gạch đầu dòng ở nhánh hưởng);
 * khe 24; "Xác nhận đổi/trả" xanh large TRÊN "Quay lại" (ngược thứ tự SG-10 / sheet bỏ thay đổi).
 */
export function confirmSheet(kind = 'collect') {
  let text;
  if (kind === 'offset') {
    const plan = settlePlan(SETTLE['refund-offset']);
    text = `<ul class="t5-bullets">${entitledLines(plan).map((l) => `<li>${esc(l.replace(/ ₫/g, 'đ'))}</li>`).join('')}</ul>`; // iPhone: "60.000đ" như mọi chỗ khác
  } else {
    const c = SETTLE['collect-dated'];
    text = `<p class="t5-body2">${esc(collectConfirmMessage(c))}</p><p class="t5cf-sum">${esc(collectRecap(c))}</p>`;
  }
  return `<div class="t5-pad"><h2 class="t5-h3b">Xác nhận đổi/trả?</h2>${gap(4)}${text}${gap(24)}
    ${buttonLg('Xác nhận đổi/trả', { full: true })}${gap(8)}${buttonLg('Quay lại', { variant: 'secondary', full: true })}</div>`;
}

/** SalesReceivableChangedDialog (showDialog root, không đóng bằng chạm ngoài): Dialog M3 (lề 40 / 24, rộng ≤ 480) bo 16, đệm 20: câu làm tiêu đề H3 w700; khe 16; "Tải lại" canh phải. */
export const receivableChangedDialog = () => `<div class="sh-scrim sh-scrim--dialog t5-m3dialog-scrim"><section class="t5-m3dialog" role="alertdialog" aria-modal="true" aria-label="Công nợ thay đổi">
  <h2 class="t5-h3b">Công nợ của khách vừa thay đổi. Hãy tải lại quyết toán.</h2>${gap(16)}<div class="t5-m3dialog__actions">${button('Tải lại')}</div></section></div>`;

export const sheetOf = (body, opts) => bottomSheet(body, opts);
