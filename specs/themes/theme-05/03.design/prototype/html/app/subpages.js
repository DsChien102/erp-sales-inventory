// Màn con của SG-09 (Navigator.push MaterialPageRoute — URL không đổi, vẫn NGOÀI khung):
//   SG-09b Thanh toán & công nợ, SG-09c Lịch sử, SG-09d Phiếu đổi/trả của đơn.
// Nguồn Dart (apps/erp/lib/features/sales/presentation/):
//   widgets/{sales_order_payment_debt_page, sales_order_history_page, sales_order_return_list_page, sales_label_highlight_row, sales_amount_highlight_row}.dart,
//   support/sales_order_detail_mapper.dart (nhãn giao dịch, tiêu đề mốc lịch sử, chênh lệch phiếu), models/sales_order_settlement/sales_order_payment_vm.dart (settlementLabel).
import { appBar, esc, icon } from './ds.js';
import { money } from './data.js';
import { ORDER_RETURN_SLIPS, RETURN_SLIPS } from './detail.js';

/** SalesOrderPaymentVm.settlementLabel. */
export const SETTLEMENT_LABEL = { unpaid: 'Chưa thu', partiallyPaid: 'Còn phải thu', fullyPaid: 'Đã thanh toán', partiallyRefunded: 'Hoàn một phần', refunded: 'Đã hoàn', noBalance: 'Đã tất toán' };

/** _paidMethodRows: TM / CK > 0 → từng dòng neutral; cả hai = 0 → một dòng "Đã thanh toán" tone PRIMARY (nền xanh như "Tổng đơn"). */
export function paidMethodRows({ cash = 0, bank = 0, paid = 0 }) {
  const rows = [];
  if (cash > 0) rows.push(['Đã thanh toán (TM)', cash, 'neutral']);
  if (bank > 0) rows.push(['Đã thanh toán (CK)', bank, 'neutral']);
  if (cash <= 0 && bank <= 0) rows.push(['Đã thanh toán', paid, 'primary']);
  return rows;
}

/** _transactionRow: "<loại> · <phương thức>"; cấn trừ → "Cấn trừ · từ|sang <mã đơn>" (không có loại) + › sang đơn đối ứng. Không có thời gian. */
export function transactionLabel(tx) {
  if (tx.method === 'offset') return `Cấn trừ · ${tx.kind === 'refund' ? 'sang' : 'từ'} ${tx.counterpart}`;
  const kind = { collection: 'Thu tiền', refund: 'Hoàn tiền' }[tx.kind] || null;
  const method = { cash: 'Tiền mặt', bank: 'Chuyển khoản' }[tx.method];
  return kind ? `${kind} · ${method}` : method;
}


/** Dòng tiền của phiếu đổi/trả trên SG-09b: diff > 0 → "Khách trả thêm +x"; < 0 → "Hoàn cho khách −x"; = 0 → "Không chênh lệch 0đ". */
export function slipMoneyLine(diff) {
  if (diff > 0) return ['Khách trả thêm', `+${money(diff)}`];
  if (diff < 0) return ['Hoàn cho khách', `−${money(-diff)}`];
  return ['Không chênh lệch', money(0)];
}

export const PAY = {
  paid: { order: 'DH-000130', customer: 'Nguyễn Văn Hùng', status: 'fullyPaid', total: 441000, cash: 441000, bank: 0, paid: 441000, outstanding: 0, tx: [{ kind: 'collection', method: 'cash', amount: 441000 }] },
  debt: { order: 'DH-000129', customer: 'Trần Thị Mai', status: 'unpaid', total: 441000, cash: 0, bank: 0, paid: 0, outstanding: 441000, due: '05/12/2026', tx: [] },
  partial: {
    order: 'DH-000128', customer: 'Công ty TNHH Thú y An Phát', status: 'partiallyPaid', total: 2350000, cash: 1000000, bank: 500000, paid: 1500000, outstanding: 850000, due: '30/11/2026',
    tx: [{ kind: 'collection', method: 'cash', amount: 1000000 }, { kind: 'collection', method: 'bank', amount: 500000 }],
  },
  returned: {
    // Rà luồng 2026-12-06 (người dùng chốt): đơn sau trả vẫn thu đủ → "Đã thanh toán"; dòng phiếu ghi đúng chiều tiền "Hoàn cho khách −95.000đ"
    // (trước: "Hoàn một phần" + "Khách trả thêm 0đ").
    // Hai phiếu như chi tiết đơn: DT-000014 khách trả thêm +23.000 (tiền mặt), DT-000012 hoàn −95.000 → tổng sau đổi/trả 369.000, đã thu đủ.
    order: 'DH-000130', customer: 'Nguyễn Văn Hùng', status: 'fullyPaid', total: 369000, cash: 369000, bank: 0, paid: 369000, outstanding: 0,
    original: { total: 441000, cash: 441000, bank: 0, outstanding: 0 }, slips: [{ number: 'DT-000014', diff: 23000 }, { number: 'DT-000012', diff: -95000 }],
    tx: [{ kind: 'collection', method: 'cash', amount: 441000 }, { kind: 'refund', method: 'cash', amount: 95000 }, { kind: 'collection', method: 'cash', amount: 23000 }],
  },
  offset: {
    order: 'DH-000129', customer: 'Trần Thị Mai', status: 'partiallyPaid', total: 441000, cash: 0, bank: 0, paid: 0, offset: 120000, outstanding: 321000, due: '05/12/2026',
    tx: [{ kind: 'collection', method: 'offset', counterpart: 'DH-000118', amount: 120000 }],
  },
};
export const PAYMENT_STATES = Object.keys(PAY);

/** Tone nhãn trạng thái thanh toán (iPhone). */
const STATUS_TONE = { unpaid: 'warning', partiallyPaid: 'warning', fullyPaid: 'ok', noBalance: 'ok', partiallyRefunded: 'neutral', refunded: 'neutral' };

/**
 * SG-09b iPhone (chốt Impeccable Live 2026-12-04, "số còn nợ làm điểm nhấn", bản gọn): app bar ← "Thanh toán & công nợ";
 * dòng "DH-… · khách" (số đơn đậm, bỏ "#" + mono) | nhãn trạng thái (xanh đã đủ / vàng còn nợ / xám hoàn);
 * thẻ đầu: "Còn phải thu" + số 26 w700 (> 0 → vàng) + thanh tiến độ đã thu / tổng + "Đã thu … · Tổng đơn …" + [Hẹn thanh toán];
 * khối Tiền mặt / Chuyển khoản (luôn cả hai) / [Đã cấn trừ]; [Từ đơn hàng gốc]; [Từ phiếu đổi/trả DT-…: Khách trả thêm];
 * "Giao dịch · N": hàng icon (đồng xu / QR / cấn trừ) + "Thu tiền|Hoàn tiền" / phương thức + số (+ xanh / − xám); cấn trừ có › sang đơn đối ứng.
 */
export function paymentDebtPage(state, v) {
  const p = PAY[state] || PAY.paid;
  const got = p.paid + (p.offset || 0);
  const pct = p.total > 0 ? Math.min(100, Math.round(got * 100 / p.total)) : 100;
  const kv = (l, val) => `<div class="t5py-kv"><span>${esc(l)}</span><b>${esc(typeof val === 'number' ? money(val) : val)}</b></div>`;
  const grp = (cap, rows) => `<p class="t5py-cap">${cap}</p><div class="t5py-grp">${rows}</div>`;
  const hero = `<div class="t5py-hero"><span class="t5py-lab">Còn phải thu</span><b class="t5py-amt${p.outstanding > 0 ? ' is-warn' : ''}">${esc(money(p.outstanding))}</b>
    <div class="t5py-bar"><i style="width:${pct}%"></i></div><div class="t5py-meta"><span>Đã thu <b>${esc(money(got))}</b></span><span>Tổng đơn <b>${esc(money(p.total))}</b></span></div>
    ${p.due ? `<div class="t5py-due">${icon('calendar')}<span>Hẹn thanh toán <b>${esc(p.due)}</b></span></div>` : ''}</div>`;
  const methods = `<div class="t5py-grp">${kv('Tiền mặt', p.cash)}${kv('Chuyển khoản', p.bank)}${p.offset ? kv('Đã cấn trừ', p.offset) : ''}</div>`;
  const original = p.original ? grp('Từ đơn hàng gốc', `${kv('Tổng đơn', p.original.total)}${p.original.cash > 0 ? kv('Đã thanh toán (TM)', p.original.cash) : ''}${p.original.bank > 0 ? kv('Đã thanh toán (CK)', p.original.bank) : ''}${kv('Còn phải thu', p.original.outstanding)}`) : '';
  const slips = (p.slips || []).map((sl) => grp(`Từ phiếu đổi/trả ${esc(sl.number)}`, kv(...slipMoneyLine(sl.diff)))).join('');
  const txRow = (t) => {
    const off = t.method === 'offset';
    const ic = off ? 'history' : t.method === 'bank' ? 'qrCode' : 'coins';
    const [title, sub] = off ? ['Cấn trừ', `${t.kind === 'refund' ? 'Sang' : 'Từ'} ${t.counterpart}`] : [{ collection: 'Thu tiền', refund: 'Hoàn tiền' }[t.kind] || 'Giao dịch', { cash: 'Tiền mặt', bank: 'Chuyển khoản' }[t.method]];
    const sign = t.kind === 'refund' ? '−' : '+';
    const tag = off ? 'button type="button"' : 'div';
    return `<${tag} class="t5py-tx${t.kind === 'refund' ? ' is-out' : ''}"><i class="t5py-ic">${icon(ic)}</i><span class="t5py-t"><b>${title}</b><span>${esc(sub)}</span></span><em>${sign}${esc(money(t.amount))}</em>${off ? `<i class="t5py-chev">${icon('chevronRight')}</i>` : ''}</${off ? 'button' : 'div'}>`;
  };
  const tx = p.tx.length ? grp(`Giao dịch · ${p.tx.length}`, p.tx.map(txRow).join('')) : '';
  const body = `<div class="t5py-scroll"><div class="t5py-ctx"><span><b>${esc(p.order)}</b> · ${esc(p.customer)}</span><span class="t5py-tag is-${STATUS_TONE[p.status] || 'neutral'}">${esc(SETTLEMENT_LABEL[p.status])}</span></div>
    ${hero}${methods}${original}${slips}${tx}</div>`;
  return `<div class="t5-page t5py">${appBar('Thanh toán & công nợ', { back: true })}${body}</div>`;
}

// ---------------------------------------------------------------- SG-09c

/**
 * Mốc theo RPC get_sales_order_timeline: mọi sales.outbox_messages của đơn, xếp occurredAt TĂNG (cũ → mới). Tiêu đề = description hoặc event_type
 * qua bảng dịch (_timelineTitle). Sự kiện hiện có: sales_order_finalized.v1, sales_payment_recorded.v1 (amountMinor), sales_refund_recorded.v1,
 * return_exchange_completed.v1, sales_order_cancellation_confirmed.v1 + sales_order_cancelled.v1 (cả hai → "Hủy đơn hàng"),
 * sales_reporting_cancellation_recorded.v1 (không có trong bảng dịch → hiện mã thô). Không có sự kiện tạo / in / chia sẻ phiếu.
 */
export const HISTORY = {
  default: [
    ['Hoàn tất đơn hàng', null, 'Phạm Thu Hà', '22/11/2026 10:32'],
    ['Ghi nhận thanh toán', 441000, 'Phạm Thu Hà', '22/11/2026 10:32'],
  ],
  returned: [
    ['Hoàn tất đơn hàng', null, 'Phạm Thu Hà', '22/11/2026 10:32'],
    ['Ghi nhận thanh toán', 441000, 'Phạm Thu Hà', '22/11/2026 10:32'],
    ['Hoàn tất đổi/trả', null, 'Lê Quốc Bảo', '24/11/2026 09:15'],
    ['Ghi nhận hoàn tiền', 95000, 'Lê Quốc Bảo', '24/11/2026 09:15'],
    ['Hoàn tất đổi/trả', null, 'Phạm Thu Hà', '26/11/2026 14:02'],
    ['Ghi nhận thanh toán', 23000, 'Phạm Thu Hà', '26/11/2026 14:02'],
  ],
  cancelled: [
    ['Hoàn tất đơn hàng', null, 'Phạm Thu Hà', '21/11/2026 11:20'],
    ['Hủy đơn hàng', null, 'Phạm Thu Hà', '21/11/2026 15:40'],
    ['Hủy đơn hàng', null, 'Phạm Thu Hà', '21/11/2026 15:40'],
    ['sales_reporting_cancellation_recorded.v1', null, 'Phạm Thu Hà', '21/11/2026 15:40'],
  ],
};
export const HISTORY_STATES = Object.keys(HISTORY);
export const HISTORY_CTX = { default: 'DH-000130 · Nguyễn Văn Hùng', returned: 'DH-000130 · Nguyễn Văn Hùng', cancelled: 'DH-000126 · Đại lý Thuốc thú y Minh Tâm' };

/** _SalesTimelineText.displayActorName: rỗng / UUID / "Không rõ" / "unknown" → tên người bán của đơn, không có → "Nhân viên". */
export function displayActorName(name, fallback = null) {
  const t = String(name || '').trim();
  const unknown = !t || /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(t) || t === 'Không rõ' || t.toLowerCase() === 'unknown';
  if (unknown) return fallback && fallback.trim() ? fallback.trim() : 'Nhân viên';
  return t;
}

/** Icon theo loại mốc (iPhone); mốc huỷ tone đỏ. */
const HY_ICON = { 'Hoàn tất đơn hàng': 'check', 'Ghi nhận thanh toán': 'coins', 'Hoàn tất đổi/trả': 'history', 'Ghi nhận hoàn tiền': 'banknoteArrowDown', 'Hủy đơn hàng': 'circleX' };

/**
 * SG-09c iPhone (chốt Impeccable Live 2026-12-04, "dòng thời gian", bản gọn): app bar ← "Lịch sử" (bỏ tiêu đề lặp); "DH-… · khách" (số đơn đậm);
 * khối trắng: mốc **mới nhất trước**, chấm tròn 28 icon theo loại (huỷ: đỏ) nối vạch dọc 2; tiêu đề 13 w600 | số tiền bên phải; "<người> · <thời gian>" 12 xám.
 * Như web: gộp mốc trùng (cùng tiêu đề + tiền + thời gian), ẩn mã thô chưa dịch ("…v1"). Chú thích "Mới nhất ở trên."
 */
export function historyPage(state, v) {
  const seen = new Set();
  const items = (HISTORY[state] || HISTORY.default)
    .filter(([t, amt, , at]) => { const k = `${t}|${amt}|${at}`; if (/^[a-z_]+\.v\d+$/.test(t) || seen.has(k)) return false; seen.add(k); return true; })
    .reverse();
  const [no, ...rest] = (HISTORY_CTX[state] || HISTORY_CTX.default).split(' · ');
  const rows = items.map(([title, amount, actor, at, desc], i) => {
    const last = i === items.length - 1;
    return `<div class="t5hy-ev${last ? ' is-last' : ''}${title === 'Hủy đơn hàng' ? ' is-danger' : ''}"><div class="t5hy-rail"><i class="t5hy-dot">${icon(HY_ICON[title] || 'history')}</i>${last ? '' : '<i class="t5hy-line"></i>'}</div>
      <div class="t5hy-t"><div class="t5hy-top"><b>${esc(title)}</b>${amount != null ? `<em>${esc(money(amount))}</em>` : ''}</div><span>${esc(`${displayActorName(actor)} · ${at}`)}</span>${desc ? `<span class="t5hy-desc">${esc(desc)}</span>` : ''}</div></div>`;
  }).join('');
  const body = `<div class="t5hy-scroll"><div class="t5hy-ctx"><b>${esc(no)}</b> · ${esc(rest.join(' · '))}</div><div class="t5hy-card">${rows}</div><p class="t5hy-note">Mới nhất ở trên.</p></div>`;
  return `<div class="t5-page t5hy">${appBar('Lịch sử', { back: true })}${body}</div>`;
}

// ---------------------------------------------------------------- SG-09d

export const SLIPS_TWO = ORDER_RETURN_SLIPS;
export const RETURN_LIST_STATES = ['list', 'single', 'no-identity'];

/**
 * SG-09d iPhone (chốt Impeccable Live 2026-12-04, "tóm tắt trên đầu", bản gọn): app bar ← "Phiếu đổi/trả"; "**DH-000130** · khách";
 * 2 ô tóm tắt "Số lần đổi/trả N" | "Chênh lệch cộng dồn ±…" (MỚI: tổng chênh lệch các phiếu; + xanh = khách trả thêm, − vàng = hoàn lại);
 * khối phiếu: hàng 2 dòng "DT-…" w700 | ±số màu / "dd/MM/yyyy · HH:mm" | "Khách trả thêm|Hoàn lại khách|Không chênh lệch" + ›. Bỏ "· Đổi/trả" thừa.
 * Phiếu thiếu mã: mờ, không ›, không bấm được (như web).
 */
export function returnListPage(state, v) {
  let slips = state === 'single' ? RETURN_SLIPS : SLIPS_TWO;
  if (state === 'no-identity') slips = [{ ...SLIPS_TWO[0], id: '' }, SLIPS_TWO[1]];
  const signed = (d) => (d > 0 ? `+${money(d)}` : d < 0 ? `−${money(-d)}` : money(0));
  const cls = (d) => (d > 0 ? 'is-in' : d < 0 ? 'is-out' : '');
  const sub = (d) => (d > 0 ? 'Khách trả thêm' : d < 0 ? 'Hoàn lại khách' : 'Không chênh lệch');
  const net = slips.reduce((t, sl) => t + sl.diff, 0);
  const rows = slips.map((sl) => {
    const tag = sl.id ? 'button type="button"' : 'div aria-disabled="true"';
    return `<${tag} class="t5rq-row${sl.id ? '' : ' is-off'}"><span class="t5rq-t"><span class="t5rq-l1"><b>${esc(sl.number)}</b><em class="${cls(sl.diff)}">${esc(signed(sl.diff))}</em></span>
      <span class="t5rq-l2"><span>${esc(sl.at.replace(' ', ' · '))}</span><span>${sub(sl.diff)}</span></span></span>${sl.id ? `<i class="t5rq-chev">${icon('chevronRight')}</i>` : ''}</${sl.id ? 'button' : 'div'}>`;
  }).join('');
  const body = `<div class="t5rq-scroll"><div class="t5rq-ctx"><b>DH-000130</b> · Nguyễn Văn Hùng</div>
    <div class="t5rq-sum"><div><span>Số lần đổi/trả</span><b>${slips.length}</b></div><div><span>Chênh lệch cộng dồn</span><b class="${cls(net)}">${esc(signed(net))}</b></div></div>
    <div class="t5rq-grp">${rows}</div></div>`;
  return `<div class="t5-page t5rq">${appBar('Phiếu đổi/trả', { back: true })}${body}</div>`;
}
