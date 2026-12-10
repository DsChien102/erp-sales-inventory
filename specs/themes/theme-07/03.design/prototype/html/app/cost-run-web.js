// SCR-074 Chốt kỳ / cập nhật giá vốn — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Dải 4 số + bảng sản phẩm"). iPhone giữ costing.js.
// Trang toàn màn "‹ Kho · Giá trị kho" (khung t7rn như luồng nhận hàng / kiểm kê), xong quay về tab Giá trị kho.
// Đầu: tiêu đề "Chốt kỳ 11/2026" + dòng "8 sản phẩm · Thời điểm chốt … · Bình quân liên hoàn" | badge tình trạng (bỏ cột phụ "Tóm tắt" và khối "Phương pháp").
// Sẵn sàng: dải 4 số (Giá trị tồn cuối · Giá vốn xuất | nền nhạt: Ghi khi công bố · giá vốn xuất / giá trị tồn); thẻ bảng — nhóm nút viên Có điều chỉnh · Tất cả |
//   (chốt lần 2, Live 2026-12-02 PA2 "Chi tiết tính ngay trong thẻ") nhóm nút viên Tóm tắt · Chi tiết tính đứng đầu; nút chữ "Đối chiếu Bình quân cuối kỳ" (mở hộp); bảng Sản phẩm · Giá vốn cũ ("Giá tạm" vàng) · Giá vốn mới · Tồn cuối · Chênh lệch
//   (dòng có điều chỉnh nền nhạt; còn lại badge "Không đổi"); chân thẻ "n sản phẩm còn lại giữ giá vốn".
// Chân trang: "Bỏ lần tính" chữ đỏ trái · câu nhắc · nút chính ("Công bố giá vốn" / "Tính lại" / "Tính giá vốn").
import { badge, button, esc, icon, skeleton, toast } from './ds.js';
import { seg } from './hub-web.js';
import { RUN_LINES, TOTALS, blockerView, moneyWithSpace, signedMoney, unitOrTemp } from './costing.js';

const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Giá trị kho</a>`;
const TITLE = 'Chốt kỳ 11/2026';
const SUB = `${RUN_LINES.length} sản phẩm · Thời điểm chốt 30/11/2026 · 23:59 · Bình quân liên hoàn`;
const changed = RUN_LINES.filter((l) => l.lineAdjust !== 0);
const discard = '<a class="t7hw-link t7ln-del t7cn-cancel">Bỏ lần tính</a>';
const flow = (tag, body, foot, sub = SUB) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap t7rn-wrap--wide"><header class="t7rn-head"><div>${crumb}<h1>${esc(TITLE)}</h1>${sub ? `<p class="t7cr-sub">${esc(sub)}</p>` : ''}</div>${tag}</header>${body}</div>${foot ? `<footer class="t7rn-foot">${foot}</footer>` : ''}</div>`;
const card = (inner, cls = '') => `<section class="t7hw-card${cls}">${inner}</section>`;
const center = (ic, tone, t, d, act = '') => card(`<div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b><p>${esc(d)}</p>${act}</div>`);
const adjCell = (l) => (l.lineAdjust !== 0 ? `<span class="t7-mono t7cr-adj">${esc(signedMoney(l.lineAdjust))}</span>` : badge('Không đổi', { small: true }));
const prodRows = (rows) => rows.map((l) => `<tr class="${l.lineAdjust !== 0 ? 'is-chg' : ''}"><td><b class="t7vl-b">${esc(l.name)}</b><small class="t7vl-s">${esc(l.code)}</small></td>
  <td class="is-num"><span class="t7-mono${l.oldOfficial == null ? ' t7cr-temp' : ''}">${esc(unitOrTemp(l.oldOfficial, l.uom))}</span></td><td class="is-num"><span class="t7-mono">${esc(`${moneyWithSpace(l.newUnitCost)}/${l.uom}`)}</span></td>
  <td class="is-num t7-mono">${l.closingQty} ${esc(l.uom)}</td><td class="is-num">${adjCell(l)}</td></tr>`).join('');

/** Thân ca Sẵn sàng (dùng lại làm nền cho hộp Công bố / Đối chiếu / Chi tiết tính). */
function readyBody(view = 'summary', published = false) {
  const w = published ? 'Đã ghi' : 'Ghi khi công bố';
  const strip = `<div class="t7cr1-strip"><div><span>Giá trị tồn cuối</span><b class="t7-mono">${esc(moneyWithSpace(TOTALS.closingValue))}</b></div><div><span>Giá vốn xuất</span><b class="t7-mono">${esc(moneyWithSpace(TOTALS.cogsValue))}</b></div>
    <div class="is-w"><span>${w} · giá vốn xuất</span><b class="t7-mono">${esc(signedMoney(TOTALS.cogsAdjust))}</b></div><div class="is-w"><span>${w} · giá trị tồn</span><b class="t7-mono">${esc(signedMoney(TOTALS.valueAdjust))}</b></div></div>`;
  const detail = view === 'detail';
  const views = seg([['Tóm tắt', null, !detail], ['Chi tiết tính', null, detail]]);
  const tool = `<div class="t7k-tool"><div class="t7sl-left">${views}${detail ? '' : seg([['Có điều chỉnh', changed.length, true], ['Tất cả', RUN_LINES.length]])}</div>${button('Đối chiếu Bình quân cuối kỳ', { variant: 'tertiary' })}</div>`;
  const body = detail
    ? `${detailTable()}<footer class="t7sw-foot t7cd-ff"><div class="t7cd-bal">${badge('Kiểm cân bằng: Khớp', { tone: 'success' })}<span>Tồn đầu + Nhập − Chiết khấu NCC = Giá vốn xuất + Hao hụt + Tồn cuối</span></div></footer>`
    : `<table class="t7sw-table t7vl-table t7cr-t"><thead><tr><th>Sản phẩm</th><th class="is-num">Giá vốn cũ</th><th class="is-num">Giá vốn mới</th><th class="is-num">Tồn cuối</th><th class="is-num">Chênh lệch</th></tr></thead><tbody>${prodRows(changed)}</tbody></table>
    <footer class="t7sw-foot">${RUN_LINES.length - changed.length} sản phẩm còn lại giữ giá vốn, không tạo điều chỉnh</footer>`;
  return `<div class="t7cr1">${strip}${card(`${tool}${body}`)}</div>`;
}

/** Bảng "Chi tiết tính" (chốt Live 2026-12-02 PA2 — thay hộp): 10 cột, nhóm tiêu đề Đầu vào (Tồn đầu · Nhập · CK NCC) | Đầu ra (Xuất bán · Hao hụt · Tồn cuối)
 *  | Đơn giá (Liên hoàn · Cuối kỳ) | Điều chỉnh; ô số lượng + tiền xám dưới; dòng Tổng đậm. Số lượng lẻ in dấu chấm như Flutter (toStringAsFixed). */
function detailTable() {
  const total = (f) => RUN_LINES.reduce((a, l) => a + f(l), 0);
  const m = (v) => esc(moneyWithSpace(v));
  const fq = (q) => (Number.isInteger(q) ? String(q) : q.toFixed(2));
  const sale = (l) => l.saleValueRecorded + l.cogsTrueUp; const loss = (l) => l.lossValueRecorded + l.lossTrueUp;
  const qm = (q, v) => `<span class="t7cd-qm"><span class="t7-mono">${fq(q)}</span><small class="t7-mono">${m(v)}</small></span>`;
  const rows = RUN_LINES.map((l) => `<tr><td><b>${esc(l.name)}</b><small>${esc(l.uom)}</small></td><td class="is-num">${qm(l.openingQty, l.openingValue)}</td><td class="is-num">${qm(l.inboundQty, l.inboundValue)}</td><td class="is-num t7-mono">${m(l.rebateValue)}</td>
    <td class="is-num">${qm(l.saleQty, sale(l))}</td><td class="is-num">${qm(l.lossQty, loss(l))}</td><td class="is-num">${qm(l.closingQty, l.closingValueAfter)}</td><td class="is-num t7-mono">${m(l.movingAvgEnd)}</td><td class="is-num t7-mono">${l.periodicAvg != null ? m(l.periodicAvg) : '—'}</td><td class="is-num t7-mono">${esc(signedMoney(l.lineAdjust))}</td></tr>`).join('');
  const tot = `<tr><td>Tổng</td><td class="is-num t7-mono">${m(total((l) => l.openingValue))}</td><td class="is-num t7-mono">${m(total((l) => l.inboundValue))}</td><td class="is-num t7-mono">${m(total((l) => l.rebateValue))}</td><td class="is-num t7-mono">${m(TOTALS.cogsValue)}</td><td class="is-num t7-mono">${m(total(loss))}</td><td class="is-num t7-mono">${m(TOTALS.closingValue)}</td><td>—</td><td>—</td><td class="is-num t7-mono">${esc(signedMoney(total((l) => l.lineAdjust)))}</td></tr>`;
  return `<div class="t7cd-scroll"><table class="t7cd-t"><thead><tr class="t7cd-grp"><th></th><th colspan="3">Đầu vào</th><th colspan="3">Đầu ra</th><th colspan="2">Đơn giá</th><th></th></tr>
    <tr><th>Sản phẩm</th><th class="is-num">Tồn đầu</th><th class="is-num">Nhập</th><th class="is-num">CK NCC</th><th class="is-num">Xuất bán</th><th class="is-num">Hao hụt</th><th class="is-num">Tồn cuối</th><th class="is-num">Liên hoàn</th><th class="is-num">Cuối kỳ</th><th class="is-num">Điều chỉnh</th></tr></thead>
    <tbody>${rows}</tbody><tfoot>${tot}</tfoot></table></div>`;
}

/** state: ready | detail (Chi tiết tính trong thẻ) | publish-error | published | draft | calculating | blocked | blocked-cleared | stale | superseded | error. Trả { page, overlay }. */
export function webCostRunPage(state) {
  const out = (page, overlay = '') => ({ page, overlay });
  if (state === 'error') return out(flow('', center('error', 'danger', 'Không tải được lần tính giá vốn', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' })), '', ''));
  if (state === 'draft') {
    // Lần tính mới (chốt Live 2026-12-02 PA1 "Thẻ khởi động giữa trang"): thẻ 560 — biểu tượng, "Tính giá vốn kỳ 11/2026" + câu; 3 ô Kỳ · Phạm vi · Thời điểm chốt;
    // dòng ⓘ phương pháp; nút chính "Tính giá vốn" trong thẻ; không chân trang.
    const body = `<section class="t7hw-card t7cd1"><span class="t7hw-ic">${icon('calendar')}</span><h2>Tính giá vốn kỳ 11/2026</h2><p>Hệ thống tính giá vốn cho ${RUN_LINES.length} sản phẩm đến thời điểm chốt. Bạn rà soát kết quả trước khi công bố.</p>
      <div class="t7cd1-facts"><div><span>Kỳ</span><b class="t7-mono">11/2026</b></div><div><span>Phạm vi</span><b>Toàn bộ sản phẩm</b></div><div><span>Thời điểm chốt</span><b class="t7-mono">30/11/2026 · 23:59</b></div></div>
      <p class="t7cd1-m">${icon('info')}<span><b>Bình quân liên hoàn</b> — giá vốn tính lại sau mỗi lần nhập. Theo chính sách của cửa hàng.</span></p>${button('Tính giá vốn', { full: true })}</section>`;
    return out(flow('', body, '', ''));
  }
  if (state === 'calculating') {
    const body = `<div class="t7cr1">${skeleton(84, { radius: 12 })}${card(`<div class="t7k-tool">${skeleton(36, { radius: 8, w: '280px' })}</div>${skeleton(56, { radius: 0 }).repeat(4)}`)}</div>`;
    return out(flow(badge('Đang tính', { tone: 'info' }), body, `<span></span><span>Có thể rời màn hình. Kết quả được lưu trong cùng lần tính.</span>${button('Công bố giá vốn', { disabled: true })}`));
  }
  if (state === 'blocked' || state === 'blocked-cleared') {
    // Bị chặn (chốt Live 2026-12-02 PA3 "Giữ khung ca Sẵn sàng"): dải cảnh báo vàng trên cùng — tiêu đề + việc chặn trên một hàng (link hành động / "Liên hệ hỗ trợ");
    // dải 4 số và thẻ bảng mờ "—" / "Chưa có kết quả" để thấy trang chờ gì. Đã gỡ chặn: dải xanh nhạt "Đã xử lý hết việc chặn — tính lại để có kết quả mới".
    const blockers = state === 'blocked' ? [{ code: 'STOCKTAKE_OPEN' }, { code: 'LEDGER_MISMATCH', productCount: 1 }].map(blockerView) : [];
    const warn = blockers.length
      ? `<div class="t7cb3-w"><span class="t7hw-ic t7hw-ic--warn">${icon('alert')}</span><div><b>Chưa công bố được — xử lý ${blockers.length} việc rồi tính lại</b><ul>${blockers.map((b) => `<li>${esc(b.title)}${b.action ? ` · <a class="t7hw-link">${esc(b.action)}</a>` : ' · <span>Liên hệ hỗ trợ</span>'}</li>`).join('')}</ul></div></div>`
      : `<div class="t7cb3-w is-ok"><span class="t7hw-ic">${icon('check')}</span><div><b>Đã xử lý hết việc chặn</b><ul><li>Tính lại để có kết quả mới.</li></ul></div></div>`;
    const strip = `<div class="t7cr1-strip t7cb3-dim">${['Giá trị tồn cuối', 'Giá vốn xuất', 'Ghi khi công bố · giá vốn xuất', 'Ghi khi công bố · giá trị tồn'].map((k, n) => `<div class="${n > 1 ? 'is-w' : ''}"><span>${k}</span><b class="t7-mono">—</b></div>`).join('')}</div>`;
    const empty = `<section class="t7hw-card t7cb3-dim"><div class="t7sd-center"><span class="t7hw-ic">${icon('coins')}</span><b>Chưa có kết quả</b><p>Kết quả theo sản phẩm hiện ở đây sau khi tính lại thành công.</p></div></section>`;
    return out(flow(badge(blockers.length ? 'Cần xử lý' : 'Chờ tính lại', { tone: blockers.length ? 'warning' : 'info' }), `<div class="t7cr1">${warn}${strip}${empty}</div>`, `${discard}<span>${blockers.length ? `Còn ${blockers.length} việc chặn` : ''}</span>${button('Tính lại')}`));
  }
  if (state === 'stale') return out(flow(badge('Cần tính lại', { tone: 'warning' }), center('refresh', 'warn', 'Dữ liệu đầu vào đã thay đổi', 'Kết quả cũ được giữ để truy vết nhưng không còn đủ điều kiện công bố.', button('Tạo lần tính kế tiếp')), ''));
  if (state === 'superseded') return out(flow(badge('Đã được thay', { tone: 'neutral' }), center('info', '', 'Lần tính đã được thay', 'Lần tính này đã bị bỏ hoặc thay bằng lần tính kế tiếp.', button('Về Giá trị kho', { variant: 'secondary' })), ''));
  // Đã công bố (rà luồng 2026-12-06): mở từ dòng "Đã công bố" của tab Giá trị kho / hộp Lịch sử giá vốn — chỉ đọc, cùng khung ca Sẵn sàng; dòng phụ có giờ công bố, không chân trang.
  if (state === 'published') return out(flow(badge('Đã công bố', { tone: 'success' }), readyBody('summary', true), '', `${SUB} · Công bố 01/12/2026 · 09:41`));
  const page = flow(badge('Sẵn sàng công bố', { tone: 'success' }), readyBody(state === 'detail' ? 'detail' : 'summary'), `${discard}<span>Chỉ ghi phần chênh lệch; chứng từ lịch sử không bị sửa.</span>${button('Công bố giá vốn')}`);
  const overlay = state === 'publish-error' ? toast('danger', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', '', { bottom: 88 }) : '';
  return out(page, overlay);
}

/** Hộp "Công bố giá vốn?" web (chốt Live 2026-12-02 PA2 "Hộp 560 có danh sách sản phẩm"): tiêu đề "Công bố giá vốn kỳ 11/2026?" + ×; câu; 2 ô số điều chỉnh
 *  (Giá vốn xuất · Giá trị tồn); "n sản phẩm đổi giá vốn · m giữ nguyên" + danh sách (tên, cũ → mới, chênh lệch) để kiểm lần cuối; chân Quay lại | Công bố giá vốn. */
export function webCostPublishDialog() {
  const list = `<ul class="t7cp-l">${changed.map((l) => `<li><span><b>${esc(l.name)}</b><small class="t7-mono">${esc(unitOrTemp(l.oldOfficial, l.uom))} → ${esc(`${moneyWithSpace(l.newUnitCost)}/${l.uom}`)}</small></span><b class="t7-mono">${esc(signedMoney(l.lineAdjust))}</b></li>`).join('')}</ul>`;
  const nums = `<div class="t7cp-n"><div><span>Giá vốn xuất</span><b class="t7-mono">${esc(signedMoney(TOTALS.cogsAdjust))}</b></div><div><span>Giá trị tồn</span><b class="t7-mono">${esc(signedMoney(TOTALS.valueAdjust))}</b></div></div>`;
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d" style="width:560px" role="dialog" aria-modal="true" aria-label="Công bố giá vốn kỳ 11/2026?">
    <header class="t7cp-h"><h2>Công bố giá vốn kỳ 11/2026?</h2><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t7cp-b"><p>Kết quả đã rà soát sẽ có hiệu lực. Hệ thống chỉ ghi phần chênh lệch, không sửa chứng từ lịch sử.</p>${nums}<span class="t7cp-cap">${changed.length} sản phẩm đổi giá vốn · ${RUN_LINES.length - changed.length} giữ nguyên</span>${list}</div>
    <footer>${button('Quay lại', { variant: 'secondary' })}${button('Công bố giá vốn')}</footer></section></div>`;
}

/** Hộp "Đối chiếu theo Bình quân cuối kỳ" web (chốt Live 2026-12-02 PA2, 720): câu ⓘ "Chỉ để đối chiếu…"; bảng tổng Giá trị tồn cuối · Giá vốn xuất ×
 *  Bình quân liên hoàn (Đang dùng) · Bình quân cuối kỳ · Chênh lệch; "Đơn giá theo sản phẩm" — 8 dòng Liên hoàn · Cuối kỳ · Chênh lệch/đvt; chân "Đóng". */
export function webCostCompareDialog() {
  const total = (f) => RUN_LINES.reduce((s, l) => s + f(l), 0);
  const alt = { closing: total((l) => l.closingQty * (l.periodicAvg ?? 0)), cogs: total((l) => l.saleQty * (l.periodicAvg ?? 0)) };
  const sums = [['Giá trị tồn cuối', TOTALS.closingValue, alt.closing], ['Giá vốn xuất', TOTALS.cogsValue, alt.cogs]];
  const sumTable = `<table class="t7cc-t"><thead><tr><th></th><th class="is-num">Bình quân liên hoàn ${badge('Đang dùng', { tone: 'success', small: true })}</th><th class="is-num">Bình quân cuối kỳ</th><th class="is-num">Chênh lệch</th></tr></thead>
    <tbody>${sums.map(([k, a, b]) => `<tr><td>${k}</td><td class="is-num t7-mono"><b>${esc(moneyWithSpace(a))}</b></td><td class="is-num t7-mono">${esc(moneyWithSpace(b))}</td><td class="is-num t7-mono">${esc(signedMoney(b - a))}</td></tr>`).join('')}</tbody></table>`;
  const rows = RUN_LINES.map((l) => { const d = l.periodicAvg != null ? l.periodicAvg - l.movingAvgEnd : null; return `<tr><td><b>${esc(l.name)}</b></td><td class="is-num t7-mono">${esc(moneyWithSpace(l.movingAvgEnd))}/${esc(l.uom)}</td><td class="is-num t7-mono">${l.periodicAvg != null ? `${esc(moneyWithSpace(l.periodicAvg))}/${esc(l.uom)}` : '—'}</td><td class="is-num t7-mono">${d == null ? '—' : esc(signedMoney(d))}</td></tr>`; }).join('');
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d" style="width:720px" role="dialog" aria-modal="true" aria-label="Đối chiếu theo Bình quân cuối kỳ">
    <header class="t7cp-h"><h2>Đối chiếu theo Bình quân cuối kỳ</h2><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t7cp-b t7cc-b"><p class="t7cc-note">${icon('info')}Chỉ để đối chiếu; không dùng để công bố. Giá vốn công bố theo chính sách của cửa hàng.</p>${sumTable}
      <span class="t7cp-cap">Đơn giá theo sản phẩm</span><table class="t7cc-t"><thead><tr><th>Sản phẩm</th><th class="is-num">Liên hoàn</th><th class="is-num">Cuối kỳ</th><th class="is-num">Chênh lệch</th></tr></thead><tbody>${rows}</tbody></table></div>
    <footer>${button('Đóng', { variant: 'secondary' })}</footer></section></div>`;
}
