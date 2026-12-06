// SG-14 Kết quả đổi/trả (…/returns/:rid/result), SG-15 Chi tiết phiếu đổi/trả (…/returns/:rid/detail) + sheet "Phiếu đổi/trả",
// SG-16 xem trước phiếu đổi/trả (…/returns/:rid/preview). Mọi route NGOÀI khung.
// Nguồn Dart (apps/erp/lib/features/sales/presentation/):
//   pages/{sales_return_exchange_result_page, sales_return_exchange_detail_page, sales_return_exchange_slip_preview_page, sales_slip_preview_page}.dart,
//   widgets/{sales_return_exchange_result_body, sales_return_result_action_bar, sales_return_exchange_detail_body, sales_return_exchange_detail_header_card,
//   sales_return_exchange_source_order_card, sales_return_exchange_detail_lines_section, sales_return_exchange_detail_summary_card,
//   sales_order_return_slip_sheet}.dart, support/sales_slip_pdf_generator.dart; logic/sales_return_exchange_detail_cubit.dart.
// Key Dart: "sg13" cho cả ba màn (đánh số cũ); TH-05 / CHECKLIST: SG-14, SG-15, SG-16.
import { appBar, badge, button, buttonLg, esc, gap, icon, scaffold, toast } from './ds.js';
import { money } from './data.js';
import { EXCHANGE_PRODUCT } from './returns.js';

// ---------------------------------------------------------------- dữ liệu phiếu

/** Hai phiếu khớp SG-09b / 09d đợt 3: DT-000014 khách trả thêm 23.000; DT-000012 hoàn 95.000. Thêm DT-000015 hoàn có cấn trừ. */
export const SLIPS = {
  collect: {
    number: 'DT-000014', status: 'completed', at: '26/11/2026 14:02', atDot: '26/11/2026 · 14:02',
    returns: [{ name: 'Amoxicillin 500mg', unit: 'Hộp', qty: 1, price: 125000, total: 125000 }],
    exchanges: [{ ...EXCHANGE_PRODUCT, qty: 1, total: 148000 }],
    plan: { net: 23000, collect: 23000, processedCollect: 23000, refund: 0, offset: 0, receivableCreate: 0, receivableReverse: 0, offsets: [] },
  },
  refund: {
    number: 'DT-000012', status: 'completed', at: '24/11/2026 09:15', atDot: '24/11/2026 · 09:15',
    returns: [{ name: 'Dầu tắm trị ve rận cho chó mèo 250ml', unit: 'Chai', qty: 1, price: 95000, total: 95000 }], exchanges: [],
    plan: { net: -95000, collect: 0, refund: 95000, processedRefund: 95000, offset: 0, receivableCreate: 0, receivableReverse: 0, offsets: [] },
  },
  offset: {
    number: 'DT-000015', status: 'completed', at: '26/11/2026 16:20', atDot: '26/11/2026 · 16:20',
    returns: [{ name: 'Dầu tắm trị ve rận cho chó mèo 250ml', unit: 'Chai', qty: 1, price: 95000, total: 95000 }], exchanges: [],
    // Rà luồng 2026-12-06: khớp SG-13 mặc định (TH-06) — cấn hết 60.000 vào DH-000118 + 35.000 vào DH-000122, hoàn 0.
    plan: { net: -95000, collect: 0, refund: 0, processedRefund: 0, offset: 95000, receivableCreate: 0, receivableReverse: 0, offsets: [{ code: 'DH-000118', amount: 60000 }, { code: 'DH-000122', amount: 35000 }] },
  },
  processing: {
    number: 'DT-000014', status: 'processing', at: '26/11/2026 14:02', atDot: '26/11/2026 · 14:02',
    returns: [{ name: 'Amoxicillin 500mg', unit: 'Hộp', qty: 1, price: 125000, total: 125000 }], exchanges: [{ ...EXCHANGE_PRODUCT, qty: 1, total: 148000 }],
    plan: { net: 23000, collect: 23000, processedCollect: 0, refund: 0, offset: 0, receivableCreate: 0, receivableReverse: 0, offsets: [] },
  },
};
const valueOf = (s) => ({ ret: s.returns.reduce((a, l) => a + l.total, 0), exc: s.exchanges.reduce((a, l) => a + l.total, 0) });

/** _statusTitle / _statusIcon (SG-14); _statusLabel / _badgeTone (SG-15). */
export const STATUS = {
  completed: { title: 'Đã hoàn tất đổi/trả', icon: 'checkCircle', ok: true, label: 'Hoàn tất', tone: 'success' },
  processing: { title: 'Đang xử lý đổi/trả', icon: 'history', label: 'Đang xử lý', tone: 'primary' },
  confirmed: { title: 'Đã ghi nhận đổi/trả', icon: 'checkCircle', ok: true, label: 'Đã xác nhận', tone: 'info' },
  draft: { title: 'Phiếu nháp đổi/trả', icon: 'info', label: 'Nháp', tone: 'neutral' },
  cancelled: { title: 'Phiếu đổi/trả đã hủy', icon: 'alert', label: 'Đã hủy', tone: 'neutral' },
  blocked: { title: 'Phiếu đổi/trả bị chặn', icon: 'alert', label: 'Bị chặn', tone: 'danger' },
  failed: { title: 'Phiếu đổi/trả thất bại', icon: 'alert', label: 'Thất bại', tone: 'danger' },
};

/** _settlementCard: dòng cấn trừ (chữ đen) + dòng thu / hoàn (VÀNG) + dòng công nợ (VÀNG, kể cả "Không phát sinh công nợ"). */
export function resultSettlementLines(p) {
  const pay = p.refund > 0 ? `Hoàn cho khách: ${money(p.refund)}`
    : p.collect > 0 ? `Thu thêm từ khách: ${money(p.collect)}`
      : p.offset > 0 ? `Hoàn cho khách: ${money(0)}` : 'Không phát sinh thu hoặc hoàn tiền';
  const debt = p.receivableCreate > 0 ? `Ghi nợ khách: ${money(p.receivableCreate)}`
    : p.receivableReverse > 0 ? `Giảm nợ khách: ${money(p.receivableReverse)}` : 'Không phát sinh công nợ';
  return { offsets: p.offsets.filter((o) => o.amount > 0).map((o) => `Cấn trừ vào ${o.code}: ${money(o.amount)}`), pay, debt };
}

/** Header SG-15: thu thêm → "Khách trả thêm"; hoàn → "Hoàn trả khách" (số hoàn, không phải |chênh lệch|); 0 → "Không chênh lệch". */
export function detailBanner(p) {
  if (p.collect > 0 || p.net > 0) return ['Khách trả thêm', p.collect > 0 ? p.collect : p.net];
  if (p.refund <= 0 && p.offset > 0) return ['Khách được hưởng', Math.abs(p.net)]; // cấn trừ hết, không hoàn (rà luồng 2026-12-06)
  if (p.refund > 0 || p.net < 0) return ['Hoàn trả khách', p.refund > 0 ? p.refund : Math.abs(p.net)];
  return ['Không chênh lệch', 0];
}

/** SalesSlipPdfGenerator.settlementRows: dòng đầu là tiêu điểm (đậm, xanh). */
export function settlementRows(p) {
  if (p.net > 0) {
    const pending = p.receivableCreate > 0 ? p.receivableCreate : (p.pendingReceivableCreate || 0);
    const debt = pending > 0 ? pending : (p.processedCollect < p.net ? p.net - p.processedCollect : 0);
    return [['Phải thu thêm', money(p.net)], ['Đã thu', money(p.processedCollect)], ['Công nợ phát sinh', money(debt)]];
  }
  if (p.net < 0) {
    const debtReduction = p.receivableReverse > 0 ? p.receivableReverse : (p.pendingReceivableReverse || 0);
    const refunded = p.processedRefund > 0 ? p.processedRefund : p.refund;
    return [
      // Rà luồng 2026-12-06: cấn trừ hết (hoàn 0) → dòng tiêu điểm là số khách được hưởng, không phải "Cần hoàn tiền 0đ".
      p.refund > 0 || p.offset <= 0 ? ['Cần hoàn tiền', money(p.refund)] : ['Khách được hưởng', money(-p.net)],
      ...(debtReduction > 0 ? [['Giảm nợ đơn', money(debtReduction)]] : []),
      ...(p.offset > 0 ? [['Cấn trừ sang đơn khác', money(p.offset)]] : []),
      ['Đã hoàn', money(refunded)],
    ];
  }
  return [['Không chênh lệch', money(0)]];
}

// ---------------------------------------------------------------- SG-14

const RESULT = { collect: 'collect', refund: 'refund', offset: 'offset', processing: 'processing' };
export const RESULT_STATES = [...Object.keys(RESULT), 'loading', 'failure', 'not-found', 'pending'];

/** Thanh đáy iPhone: "Về trang chủ" (viền xanh) | "Xem chi tiết đơn" (xanh), 48, tỉ lệ 1 : 1.6 — như Kết quả bán hàng (.t5rs-foot). Không có ← (rà luồng 2026-12-06, như SG-07). */
const resultFoot = () => `<footer class="t5rs-foot">${button('Về trang chủ', { variant: 'secondary', full: true, cls: 't5-btn--sec-success' })}${button('Xem chi tiết đơn', { full: true })}</footer>`;

/**
 * SG-14 iPhone (chốt Impeccable Live 2026-12-04, "giống Kết quả bán hàng"): app bar ← "Kết quả đổi/trả"; dải trạng thái (✓ xanh "Đã hoàn tất đổi/trả" /
 * ⟲ vàng "Đang xử lý đổi/trả") + "DT-… · ngày · giờ"; khung biên lai: khách (chữ đầu + tên / SĐT), gạch đứt, Giá trị hàng trả / hàng đổi, "Chênh lệch" đậm,
 * gạch đứt, [Cấn trừ vào DH-…], "Thu thêm từ khách" / "Hoàn cho khách" / "Thu/hoàn tiền: Không phát sinh", "Công nợ" (Ghi nợ / Giảm nợ / Không phát sinh);
 * [cấn trừ: hàng "Công nợ của khách" ›]; "Phiếu đổi/trả" + "Xem phiếu", hai ô In phiếu / Gửi phiếu. Thanh đáy như Kết quả bán hàng.
 * Lỗi / không tìm thấy / đồng bộ: khối giữa + "Thử lại", thanh đáy vẫn có; đang tải: chỉ vòng quay, không nút.
 */
export function resultPage(state, v) {
  const page = (body, foot = true) => `<div class="t5-page t5rs">${appBar('Kết quả đổi/trả')}<div class="t5rs-body">${body}</div>${foot ? resultFoot() : ''}</div>`;
  // Không có ← nên đang tải vẫn giữ thanh đáy để thoát được.
  if (state === 'loading') return page('<div class="t5-center"><span class="t5-spin t5-spin--material"></span></div>');
  const MSG = {
    failure: ['Không tải được kết quả đổi/trả', 'Không tải được chi tiết phiếu.'],
    'not-found': ['Không tìm thấy phiếu đổi/trả', 'Phiếu không tồn tại.'],
    pending: ['Đang đồng bộ dữ liệu', 'Phiếu đang được cập nhật.'],
  };
  if (MSG[state]) {
    const [t, m] = MSG[state];
    return page(`<div class="t5rs-msg"><b>${esc(t)}</b><p>${esc(m)}</p>${state === 'not-found' ? '' : button('Thử lại', { variant: 'secondary' })}</div>`);
  }
  const s = SLIPS[RESULT[state] || 'collect'];
  const st = STATUS[s.status];
  const p = s.plan;
  const { ret, exc } = valueOf(s);
  const line = (l, val, cls = '') => `<div class="t5rs-l${cls}"><span>${esc(l)}</span><b>${esc(val)}</b></div>`;
  const pay = p.refund > 0 ? line('Hoàn cho khách', money(p.refund)) : p.collect > 0 ? line('Thu thêm từ khách', money(p.collect)) : line('Thu/hoàn tiền', 'Không phát sinh');
  const debt = p.receivableCreate > 0 ? line('Ghi nợ khách', money(p.receivableCreate), ' is-warn')
    : p.receivableReverse > 0 ? line('Giảm nợ khách', money(p.receivableReverse)) : line('Công nợ', 'Không phát sinh');
  const offsets = p.offsets.filter((o) => o.amount > 0).map((o) => line(`Cấn trừ vào ${o.code}`, money(o.amount))).join('');
  // Rà luồng 2026-12-06: phiếu đang xử lý → Xem phiếu / In phiếu / Gửi phiếu mờ (chưa có phiếu hoàn tất để in).
  const busy = s.status === 'processing';
  const dis = busy ? ' disabled' : '';
  const tile = (ic, t, sub) => `<button type="button" class="t5rs-tile"${dis}>${icon(ic)}<b>${t}</b><span>${sub}</span></button>`;
  const receivable = p.offset > 0 ? `<div class="t5rs-grp"><button type="button" class="t5rs-row"><i class="t5rs-ic">${icon('wallet')}</i><span class="t5rs-t"><b>Xem công nợ của khách</b><span>Các đơn còn nợ của Nguyễn Văn Hùng</span></span><i class="t5rs-chev">${icon('chevronRight')}</i></button></div>` : '';
  return page(`<div class="t5rs-scroll">
    <div class="t5rs-ok${st.ok ? '' : ' is-warn'}"><span class="t5rs-okic">${icon(st.ok ? 'check' : st.icon)}</span><span class="t5rs-t"><b>${esc(st.title)}</b><span>${esc(`${s.number} · ${s.atDot}`)}</span></span></div>
    <div class="t5rs-rcpt"><div class="t5rs-cust"><span class="t5rs-av">NH</span><span class="t5rs-t"><b>Nguyễn Văn Hùng</b><span>0912345678</span></span></div><hr>
      ${line('Giá trị hàng trả', money(ret))}${line('Giá trị hàng đổi', money(exc))}${line('Chênh lệch', p.net < 0 ? `−${money(-p.net)}` : money(p.net), ' is-total')}<hr>
      ${offsets}${pay}${debt}</div>
    ${receivable}
    <div class="t5rs-cap"><span>Phiếu đổi/trả</span><button type="button"${dis}>Xem phiếu</button></div>
    <div class="t5rs-tiles">${tile('printer', 'In phiếu', 'Phiếu đổi/trả')}${tile('share', 'Gửi phiếu', 'Qua ứng dụng khác')}</div>
  </div>`);
}

// ---------------------------------------------------------------- SG-15

const DETAIL = { collect: 'collect', refund: 'refund' };
export const RETURN_DETAIL_STATES = [...Object.keys(DETAIL), 'loading', 'error', 'toast-pdf'];

/**
 * SG-15 iPhone (chốt Impeccable Live 2026-12-04, "số tiền đi đầu"): app bar ← "Chi tiết phiếu đổi/trả"; khối giữa: nhãn trạng thái, "Khách trả thêm" (số 32 vàng) /
 * "Hoàn trả khách" (xanh) / "Không chênh lệch", "DT-… · ngày · giờ", hai ô Trả | Đổi (gạch đứt trên); "Hàng · N mặt hàng": một nhóm, nhãn Trả / Đổi trước tên;
 * nhóm hàng bấm được: khách ›, "Đơn hàng nguồn DH-…" ›. Thanh đáy (thay sheet Thao tác): "Xem phiếu" (viền xanh) | "Chia sẻ phiếu" 48.
 * Đang tải: vòng quay, không thanh đáy; lỗi: khối giữa + "Thử lại".
 */
const rvFoot = () => `<footer class="t5dt-foot t5rv-foot">${button('Xem phiếu', { variant: 'secondary', full: true, cls: 't5-btn--sec-success' })}${button('Chia sẻ phiếu', { full: true })}</footer>`;

export function returnDetailPage(state, v, { toastHtml = '' } = {}) {
  const page = (body, foot = true) => `<div class="t5-page t5dt">${appBar('Chi tiết phiếu đổi/trả', { back: true })}${body}${foot ? rvFoot() : ''}${toastHtml}</div>`;
  if (state === 'loading') return page('<div class="t5-center"><span class="t5-spin t5-spin--material"></span></div>', false);
  if (state === 'error') return page(`<div class="t5rv-msg"><b>Không tải được chi tiết phiếu.</b>${button('Thử lại', { variant: 'secondary' })}</div>`, false);
  const s = SLIPS[DETAIL[state] || 'collect'];
  const st = STATUS[s.status];
  const { ret, exc } = valueOf(s);
  const [bl, ba] = detailBanner(s.plan);
  const tone = bl === 'Khách trả thêm' ? ' is-warn' : bl === 'Hoàn trả khách' ? ' is-ok' : '';
  const chev = `<i class="t5dt-chev">${icon('chevronRight')}</i>`;
  const prod = (l, k) => `<div class="t5dt-prod"><span class="t5dt-pt"><b><i class="t5rv-k${k === 'Đổi' ? ' is-ex' : ''}">${k}</i>${esc(l.name)}</b><span>${esc(`${l.qty} ${l.unit} × ${money(l.price)}`)}</span></span><em>${esc(money(l.total))}</em></div>`;
  const lines = [...s.returns.map((l) => prod(l, 'Trả')), ...s.exchanges.map((l) => prod(l, 'Đổi'))];
  return page(`<div class="t5dt-scroll">
    <section class="t5rv-hero"><span class="t5dt-tag ${st.ok ? 'is-ok' : 'is-danger'}">${esc(st.label)}</span><span class="t5rv-l">${esc(bl)}</span><b class="t5rv-amt${tone}">${esc(money(ba))}</b>
      <span class="t5rv-m">${esc(`${s.number} · ${s.atDot}`)}</span><span class="t5rv-split"><span>Trả <b>${esc(money(ret))}</b></span><span>Đổi <b>${esc(money(exc))}</b></span></span></section>
    <p class="t5dt-cap">Hàng · ${lines.length} mặt hàng</p><div class="t5dt-grp t5rv-grp">${lines.join('')}</div>
    <div class="t5dt-grp t5rv-grp t5rv-gap"><button type="button" class="t5dt-row"><span class="t5dt-av t5rv-av">NH</span><span class="t5dt-t"><b>Nguyễn Văn Hùng</b><span>0912345678</span></span>${chev}</button>
      <button type="button" class="t5dt-row"><i class="t5dt-ic">${icon('receiptText')}</i><span class="t5dt-t"><b>Đơn hàng nguồn DH-000130</b><span>Đã trả một phần</span></span>${chev}</button></div>
  </div>`);
}
export const returnDetailToast = (v) => toast('danger', 'Xuất PDF thất bại', 'Không tạo được file PDF. Vui lòng thử lại.', { bottom: 14 + 69 + (v.device === 'iphone' ? 34 : 0) });

// ---------------------------------------------------------------- SG-16 phiếu đổi/trả

/** Trang A5 theo _buildReturnSlipBody: đầu "V45" + tên cửa hàng IN HOA; "PHIẾU ĐỔI/TRẢ"; "DT-…  ·  Đơn DH-…"; Ngày xác nhận / Khách / SĐT; Hàng trả; Hàng đổi; dòng quyết toán; "Cảm ơn quý khách!". */
export function returnSlipPaper(s) {
  const row = (l, val, head = false) => `<div class="t5-pdf__row${head ? ' is-bold is-head' : ''}"><span>${esc(l)}</span><b class="${/[0-9]/.test(val) ? 'is-mono' : ''}">${esc(val)}</b></div>`;
  const item = (l) => `<div class="t5-pdf__line"><div><b>${esc(l.name)}</b><span>${esc(`${l.qty} ${l.unit} × ${money(l.price)}`)}</span></div><em>${esc(money(l.total))}</em></div>`;
  const rows = settlementRows(s.plan);
  return `<div class="t5-pdf__page"><div class="t5-pdf__box">
    <div class="t5-pdf__head"><span class="t5-pdf__logo">V45</span><div><b>MOSAIC RETAIL DEMO</b><span>CH-01</span></div></div><i class="t5-pdf__g6"></i><hr class="t5-pdf__hr">
    <i class="t5-pdf__g6"></i><p class="t5-pdf__title">PHIẾU ĐỔI/TRẢ</p><p class="t5-pdf__no">${esc(s.number)}  ·  Đơn DH-000130</p><i class="t5-pdf__g8"></i>
    ${row('Ngày xác nhận', s.atDot)}${row('Khách hàng', 'Nguyễn Văn Hùng')}${row('Số điện thoại', '0912345678')}
    <i class="t5-pdf__g6"></i><hr class="t5-pdf__hr"><i class="t5-pdf__g6"></i><p class="t5-pdf__sec">Hàng trả</p><i class="t5-pdf__g6"></i>${s.returns.map(item).join('<i class="t5-pdf__g4"></i>')}
    ${s.exchanges.length ? `<i class="t5-pdf__g6"></i><p class="t5-pdf__sec">Hàng đổi</p><i class="t5-pdf__g6"></i>${s.exchanges.map(item).join('<i class="t5-pdf__g4"></i>')}` : ''}
    <i class="t5-pdf__g6"></i><hr class="t5-pdf__hr"><i class="t5-pdf__g6"></i>${rows.map(([l, val], i) => row(l, val, i === 0)).join('')}
    <i class="t5-pdf__g8"></i><hr class="t5-pdf__hr"><i class="t5-pdf__g6"></i><p class="t5-pdf__thanks">Cảm ơn quý khách!</p>
  </div></div>`;
}

const SLIP = { collect: 'collect', refund: 'refund', offset: 'offset' };
export const SLIP_STATES = [...Object.keys(SLIP), 'loading', 'pdf-loading', 'error'];

/**
 * SalesReturnExchangeSlipPreviewPage: đang tải → VPageScaffold + CircularProgressIndicator; thiếu dữ liệu → câu giữa màn + "Thử lại" xanh.
 * SalesSlipPreviewPage: app bar "Phiếu đổi/trả" + MỘT icon ⋮ (chạm = sinh PDF rồi CHIA SẺ; không có in); PdfPreview như SG-16 phiếu bán (lề 20 / 8 / 20 / 12, ≤ 700).
 */
/**
 * Rà luồng 2026-12-06 (người dùng chốt): iPhone dùng chung khuôn SG-16 phiếu bán hàng — đầu ← + "Phiếu đổi/trả" / "DT-… · Đơn DH-000130",
 * bỏ nút ⋮; thanh đáy "Chia sẻ" (viền) | "In phiếu" (xanh); đang tạo PDF → hai nút mờ; thiếu dữ liệu → câu + "Thử lại", không thanh đáy.
 */
export function slipPreviewPage(state, v) {
  const s = SLIPS[SLIP[state] || 'collect'];
  const bar = (sub) => `<header class="t5rp-bar"><button type="button" class="t5-appbar__back" aria-label="Quay lại">${icon('chevronLeft')}</button><span class="t5rp-t"><b>Phiếu đổi/trả</b>${sub ? `<span>${esc(sub)}</span>` : ''}</span></header>`;
  if (state === 'error') {
    return `<div class="t5-page t5rp">${bar('')}<div class="t5-center"><div class="t5-pad16 t5-tc"><p class="t5-bodyp">Không tải được phiếu đổi/trả để xem trước.</p>${gap(16)}${button('Thử lại')}</div></div></div>`;
  }
  const busy = state === 'loading' || state === 'pdf-loading';
  let body;
  if (state === 'loading') body = '<div class="t5-center"><span class="t5-spin t5-spin--material"></span></div>';
  else if (state === 'pdf-loading') body = `<div class="t5-center t5-center--col"><span class="t5-spin t5-spin--40"></span>${gap(8)}<p class="t5-small">Đang tạo bản xem trước PDF...</p></div>`;
  else {
    const pageW = Math.min(700, v.width - 40);
    const scale = pageW / 419.53;
    body = `<div class="t5rp-view"><div class="t5-pdfview__slot" style="width:${pageW}px;height:${Math.round(595.28 * scale)}px"><div class="t5-pdf" style="transform:scale(${scale.toFixed(4)})">${returnSlipPaper(s)}</div></div></div>`;
  }
  const dis = busy ? ' disabled' : '';
  return `<div class="t5-page t5rp">${bar(state === 'loading' ? '' : `${s.number} · Đơn DH-000130`)}${body}
    <footer class="t5rp-foot"><button type="button" class="t5-btn t5-btn--secondary"${dis}><span>${icon('share')} Chia sẻ</span></button><button type="button" class="t5-btn t5-btn--primary"${dis}><span>${icon('printer')} In phiếu</span></button></footer></div>`;
}
