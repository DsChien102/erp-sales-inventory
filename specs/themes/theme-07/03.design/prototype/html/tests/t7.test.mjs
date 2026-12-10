// Hàm thuần đối chiếu Dart + mọi ca vẽ được. Chạy: node --test (từ thư mục html/).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { render } from '../app/main.js';
import { SCREENS, iphoneOnly } from '../app/cases.js';
import { PRODUCTS, byId, formatQuantity, hubProblems, indicatorsOf, primaryIndicator, qty, urgencyRank, visibleProducts } from '../app/data.js';
import { thresholdRowError } from '../app/policy.js';

test('formatQuantity / formatStockQuantity (logic/inventory_format.dart)', () => {
  assert.equal(formatQuantity(41), '41');
  assert.equal(formatQuantity(1.5), '1,5');
  assert.equal(formatQuantity(0.125), '0,125');
  assert.equal(qty(120, 'hộp'), '120 hộp');
});

test('Chỉ báo tồn (stock_indicator_rules.dart)', () => {
  assert.deepEqual(indicatorsOf(byId('enro')), ['out']);
  assert.deepEqual(indicatorsOf(byId('tylo')), ['expired', 'low']);
  assert.deepEqual(indicatorsOf(byId('oxy')), ['notConfigured']);
  assert.equal(primaryIndicator(['expired', 'low']), 'expired');
  assert.equal(primaryIndicator(['expired', 'low'], 'low'), 'low');
  assert.equal(primaryIndicator(['notConfigured'], 'low'), 'notConfigured');
  assert.equal(urgencyRank([]), 4);
  assert.equal(urgencyRank(['notConfigured']), 5);
});

test('Danh sách: "Tất cả" sắp theo mức gấp, giữ thứ tự gốc khi bằng nhau', () => {
  assert.deepEqual(visibleProducts(PRODUCTS, null).map((p) => p.id), ['enro', 'tylo', 'amx', 'nob', 'fro', 'rc', 'wk', 'oxy']);
  assert.deepEqual(visibleProducts(PRODUCTS, 'low').map((p) => p.id), ['amx', 'tylo']);
  assert.deepEqual(visibleProducts(PRODUCTS, null, 'amox').map((p) => p.id), ['amx']);
});

test('Hub: dòng "Tồn kho cần chú ý"', () => {
  assert.deepEqual(hubProblems(), { count: 4, text: '1 hết hàng · 2 tồn thấp · 1 có lô hết hạn · 1 có lô cận hạn' });
});

test('thresholdRowError (stock_policy_rules.dart)', () => {
  const E = 'Mục tiêu phải lớn hơn hoặc bằng ngưỡng.';
  assert.equal(thresholdRowError('', '', false), null);
  assert.equal(thresholdRowError('', '', true), E);
  assert.equal(thresholdRowError('5', '', false), E);
  assert.equal(thresholdRowError('20', '10', true), E);
  assert.equal(thresholdRowError('20', '20', true), null);
});

test('Mọi ca vẽ được ở cả hai khổ (ca chỉ iPhone: chỉ khổ iPhone)', () => {
  for (const s of SCREENS) for (const [state] of s.states) for (const d of iphoneOnly(s.id, state) ? ['iphone'] : ['iphone', 'web']) {
    const html = render(s.id, state, d);
    assert.ok(html.length > 500, `${s.id}/${state}/${d}`);
    assert.ok(!/undefined|NaN|\[object Object\]/.test(html), `${s.id}/${state}/${d} có undefined/NaN`);
  }
});

// ---------------------------------------------------------------- đợt 4
import { RUN_LINES, TOTALS, blockerView, groupPlain, methodCopy, moneyWithSpace, periodLabel, runStatus, runTitle, signedMoney } from '../app/costing.js';
import { LAST_MONTH, THIS_MONTH, movementLabel, reportPeriodLabel, reportPeriodRange, signedQty, stockCard, stockReportRows } from '../app/report.js';

test('Tiền giá vốn (costing_rules.dart: signedMoney / moneyWithSpace, MoneyFormatter.formatMinorPlain)', () => {
  assert.equal(groupPlain(1234567), '1.234.567');
  assert.equal(groupPlain(-990000), '-990.000');
  assert.equal(signedMoney(0), '0 đ');
  assert.equal(signedMoney(31000), '+31.000 đ');
  assert.equal(signedMoney(-30000), '−30.000 đ');
  assert.equal(moneyWithSpace(-1500), '−1.500 đ');
  assert.equal(moneyWithSpace(185000), '185.000 đ');
});

test('Nhãn lần tính, trạng thái, việc chặn (costing_rules.dart)', () => {
  assert.equal(periodLabel([2026, 11]), '11/2026');
  assert.equal(runTitle('PERIOD_CLOSE', [2026, 11]), 'Chốt kỳ 11/2026');
  assert.equal(runTitle('MID_PERIOD', [2026, 12]), 'Cập nhật giá vốn 12/2026');
  assert.deepEqual(runStatus({ status: 'READY_FOR_REVIEW', productCount: 8 }), { label: 'Sẵn sàng công bố', tone: 'success', subtitle: '8 sản phẩm · đã tính, chờ công bố' });
  assert.equal(runStatus({ status: 'SUPERSEDED', blockerCount: 0 }).label, 'Cần xử lý');
  assert.equal(blockerView({ code: 'PREVIOUS_PERIOD_OPEN', period: [2026, 10] }).action, 'Chốt kỳ 10/2026');
  assert.equal(blockerView({ code: 'LEDGER_MISMATCH', productCount: 1 }).action, undefined);
  assert.equal(blockerView({ code: 'XYZ' }).title, 'Không có biến động mới từ lần công bố trước');
  assert.equal(methodCopy('MOVING')[0], 'Bình quân liên hoàn');
});

test('Lần tính mẫu cân bằng: Tồn đầu + Nhập − Chiết khấu = Xuất + Hao hụt + Tồn cuối', () => {
  for (const l of RUN_LINES) {
    assert.equal(l.openingValue + l.inboundValue - l.rebateValue, l.saleValueRecorded + l.cogsTrueUp + l.lossValueRecorded + l.lossTrueUp + l.closingValueAfter, l.id);
    assert.equal(l.openingQty + l.inboundQty - l.saleQty - l.lossQty, l.closingQty, l.id);
  }
  assert.equal(TOTALS.cogsAdjust, RUN_LINES.reduce((s, l) => s + l.lineAdjust, 0));
});

test('Kỳ báo cáo và nhãn biến động (report_period.dart, reports_rules.dart)', () => {
  assert.equal(reportPeriodLabel(THIS_MONTH), 'Tháng 12/2026');
  assert.equal(reportPeriodRange(THIS_MONTH), '01/12 – 01/12/2026');
  assert.equal(reportPeriodRange(LAST_MONTH), '01/11 – 30/11/2026');
  assert.equal(reportPeriodLabel({ from: [2026, 11, 5], to: [2026, 11, 20] }), '05/11 – 20/11/2026');
  assert.equal(reportPeriodRange({ from: [2025, 12, 1], to: [2026, 1, 31] }), '01/12/2025 – 31/01/2026');
  assert.equal(movementLabel('SALE', 'RETURN_EXCHANGE'), 'Đổi hàng');
  assert.equal(movementLabel('SALE_REVERSAL', 'SALES_CANCELLATION'), 'Huỷ đơn');
  assert.equal(movementLabel('WRITE_OFF', '', 'EXPIRED'), 'Hết hạn');
  assert.equal(movementLabel('COUNT_LOSS', ''), 'Kiểm kê thiếu');
  assert.equal(signedQty(20), '+20');
  assert.equal(signedQty(-2), '−2');
  assert.equal(signedQty(0), '0');
});

test('NXT và thẻ kho mẫu khớp tồn hiện có', () => {
  for (const r of stockReportRows('last')) assert.equal(r.opening + r.in - r.out, r.closing, r.id);
  const now = stockReportRows('this');
  for (const r of now) assert.equal(r.closing, PRODUCTS.find((p) => p.id === r.id).physical, r.id);
  const c = stockCard('nob');
  // Rà luồng 2026-12-07: Minh Dũng 28/11 nhận 30 hộp; PN-261201-01 (+35 DH2507) thuộc tháng 12 → cuối tháng 11 là 85.
  assert.deepEqual([c.opening, c.in, c.out, c.closing], [85, 31, 31, 85]);
  assert.equal(stockCard('nob', 'DH2509').closing, 50);
  assert.equal(stockCard('nob', 'DH2507').closing, 35);
  assert.equal(stockCard('amx').closing, 41);
});

// ---------------------------------------------------------------- đợt 5
import { PROGRAMS, REBATE, formatPercent, formatProgramQuantity, parseMoneyInput, programSummary } from '../app/supplier.js';
import { GP_ROWS, GP_TOTALS, PURCHASES, marginText, rebateText, unitCostText } from '../app/profit.js';

test('Chương trình NCC (supplier_program_rules.dart)', () => {
  assert.equal(formatProgramQuantity(1000), '1.000');
  assert.equal(formatProgramQuantity(1.5), '1,5');
  assert.equal(formatProgramQuantity(2.125), '2,125');
  assert.equal(formatPercent(5), '5');
  assert.equal(formatPercent(2.5), '2,5');
  assert.equal(programSummary({ kind: 'TIER', uom: 'hộp', tiers: [[100, 3], [300, 5]] }), 'Từ 100 hộp giảm 3% · từ 300 giảm 5%');
  assert.equal(programSummary({ kind: 'BXGY', uom: 'hộp', buy: 10, free: 1 }), 'Mua 10 tặng 1 hộp');
  assert.equal(programSummary({ kind: 'REBATE', uom: 'hộp', target: 1000, pct: 5 }), 'Đạt 1.000 hộp giảm 5% tổng tiền mua');
  assert.equal(programSummary({ kind: 'REBATE', uom: null, target: 1000, pct: 5 }), 'Đạt 1.000 giảm 5% tổng tiền mua');
  assert.equal(parseMoneyInput('1.547.700 đ'), 1547700);
  assert.equal(parseMoneyInput('12a'), null);
});

test('Mẫu chương trình: mỗi NCC tối đa một chương trình đang chạy / đạt mốc; tiến độ = tổng phiếu', () => {
  const live = PROGRAMS.filter((p) => p.status === 'ACTIVE' || p.status === 'REACHED').map((p) => p.sup);
  assert.equal(new Set(live).size, live.length);
  for (const p of PROGRAMS.filter((x) => x.receipts)) assert.equal(p.receipts.reduce((s, r) => s + r[1], 0), p.progress, p.id);
  assert.equal(REBATE.alloc.reduce((s, a) => s + a.part, 0), REBATE.proposed);
  for (const a of REBATE.alloc) assert.equal(a.inv + a.cogs, a.part, a.id);
});

test('Lãi gộp / nhập theo NCC (reports_rules.dart)', () => {
  assert.equal(marginText(null), '—');
  assert.equal(marginText(35.2), '35,2%');
  assert.equal(unitCostText(103000), '103.000 đ');
  assert.equal(unitCostText(93.64), '93,64 đ');
  assert.equal(unitCostText(93.6), '93,6 đ');
  assert.equal(rebateText(0), '—');
  assert.equal(rebateText(120000), '−120.000 đ');
  for (const r of GP_ROWS) assert.equal(r.net - r.cogsAfter, r.gp, r.id);
  assert.equal(GP_TOTALS.after, GP_TOTALS.gp - GP_TOTALS.loss);
  for (const s of PURCHASES) assert.equal(s.products.reduce((t, p) => t + p.landed, 0), s.landed, s.name);
});
