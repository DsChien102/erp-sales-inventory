// Hàm thuần đối chiếu Dart + mọi ca vẽ được. Chạy: node --test (từ thư mục html/).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { render } from '../app/main.js';
import { CASES, SCREENS, GROUPS } from '../app/cases.js';
import { CUSTOMERS, LINES, customerSubtitle, draftTimestamp, money, moneyInput, orderTimeLabel, phoneLabel, totals } from '../app/data.js';
import { creatorLabel, draftSummary, phoneLine } from '../app/drafts.js';
import { stockWarning, unitPriceLabel } from '../app/compose.js';
import { previewApplied, unitSubtitle } from '../app/sheets.js';
import { checkoutVm, digitsDot, mixedDefault, percentIndex } from '../app/checkout.js';
import { methodText } from '../app/result.js';
import {
  DELIVERIES, allowsTapForIssuance, confirmLine1, confirmLine2, deliveryBadge, historyRows, isValidEmail, issuanceBadge, latestSummary,
  safeFailureMessage, suggestionSource, templateDisplay,
} from '../app/einvoice.js';

test('MoneyFormatter: "125.000đ"; VMoneyValidator: "125,000"', () => {
  assert.equal(money(125000), '125.000đ');
  assert.equal(money(0), '0đ');
  assert.equal(money(-12000), '-12.000đ');
  // Rà luồng 2026-12-06: ô nhập tiền dùng dấu chấm như mọi chỗ khác.
  assert.equal(moneyInput(16000), '16.000');
  assert.equal(moneyInput(1250000), '1.250.000');
});

test('Thẻ nháp: mốc giờ, SĐT, người tạo', () => {
  assert.equal(draftTimestamp({ day: '2026-11-22', time: '10:24' }), '10:24');
  assert.equal(draftTimestamp({ day: '2026-11-21', time: '17:40' }), 'Hôm qua');
  assert.equal(draftTimestamp({ day: '2026-11-18', time: '15:12' }), '18/11');
  assert.equal(phoneLabel(null), 'Không có số điện thoại');
  assert.equal(creatorLabel('0909123456'), '0909123456'); // rà luồng 2026-12-06: người tạo chỉ có SĐT vẫn hiện SĐT
  assert.equal(creatorLabel('7c9e6679-7425-40de-944b-e07fc1f90ae7'), null);
  assert.equal(creatorLabel(' Lê Quốc Bảo '), 'Lê Quốc Bảo');
  const d = { phone: '0905112233', creator: 'Lê Quốc Bảo' };
  assert.equal(phoneLine(d, false), '0905112233');
  assert.equal(phoneLine(d, true), '0905112233 · Tạo bởi: Lê Quốc Bảo');
  assert.equal(draftSummary({ lines: 3, total: 437000 }), '3 mặt hàng · 437.000đ');
});

test('Dòng hàng: cảnh báo tồn, nhãn giá, tổng', () => {
  assert.equal(stockWarning(null, 'Hộp'), null);
  assert.equal(stockWarning(3, 'Hộp'), null);
  assert.deepEqual(stockWarning(2, 'Chai'), { text: 'Chỉ còn 2 Chai', tone: 'warning' });
  assert.deepEqual(stockWarning(1, 'Chai'), { text: 'Chỉ còn 1 Chai', tone: 'danger' });
  assert.deepEqual(stockWarning(0, 'Chai'), { text: 'Hết hàng', tone: 'danger' });
  assert.equal(unitPriceLabel(LINES[1]), '16.000đ/Lon');
  assert.deepEqual(totals(LINES), { count: 3, merchandise: 453000, discount: 12000, net: 441000 });
});

test('SG-03 / SG-04 / SG-05: dòng phụ, giá xem trước', () => {
  assert.equal(unitSubtitle({ price: 18000, stock: 120 }), '18.000đ · Tồn 120');
  assert.equal(unitSubtitle({ price: 18000, stock: null }), '18.000đ');
  assert.equal(customerSubtitle(CUSTOMERS[0]), '0283 822 4567 · Khách hàng · MST 0312345678');
  assert.equal(customerSubtitle(CUSTOMERS[4]), '—');
  assert.equal(customerSubtitle(CUSTOMERS[5]), '0933445566 · Khách hàng · Không hoạt động');
  assert.equal(previewApplied('unit', 15000, 18000), 15000);
  assert.equal(previewApplied('amount', 3000, 18000), 15000);
  assert.equal(previewApplied('amount', 30000, 18000), 0);
  assert.equal(previewApplied('percent', 10, 18000), 16200);
  assert.equal(previewApplied('percent', 120, 18000), null);
  assert.equal(previewApplied('unit', null, 18000), null);
});

test('SG-06: tiền thừa, công nợ, điều kiện hoàn tất, kết hợp, %', () => {
  assert.equal(digitsDot(441000), '441.000');
  const full = checkoutVm({ total: 441000, cash: 441000 });
  assert.deepEqual([full.over, full.receivable, full.canFinalize], [false, 0, true]);
  const debt = checkoutVm({ total: 441000, cash: 220500 });
  assert.deepEqual([debt.receivable, debt.canFinalize], [220500, false]);
  assert.equal(checkoutVm({ total: 441000, cash: 220500, due: '30/11/2026' }).canFinalize, true);
  // Rà luồng 2026-12-06: không cho trả thừa — vượt tổng là lỗi, không hoàn tất.
  const over = checkoutVm({ total: 441000, cash: 500000 });
  assert.deepEqual([over.over, over.canFinalize, 'change' in over], [true, false, false]);
  assert.equal(checkoutVm({ total: 441000, cash: 500000, walkIn: true }).canFinalize, false);
  assert.equal(checkoutVm({ total: 441000, cash: 441000, walkIn: true }).canEditCash, false);
  assert.equal(checkoutVm({ total: 441000, bank: 441000, walkIn: true, mode: 'mixed' }).canEditBank, true);
  assert.deepEqual(mixedDefault(4850000), { cash: 2000000, bank: 2850000 });
  assert.deepEqual(mixedDefault(441000), { cash: 441000, bank: 0 });
  assert.deepEqual([percentIndex(100), percentIndex(75), percentIndex(50), percentIndex(24)], [2, 2, 1, 0]);
});

test('SG-07: phương thức trên dòng meta', () => {
  assert.equal(methodText({ cash: 1, bank: 1 }), 'Tiền mặt + chuyển khoản');
  assert.equal(methodText({ bank: 1 }), 'Chuyển khoản');
  assert.equal(methodText({ cash: 1 }), 'Tiền mặt');
  assert.equal(methodText({}), 'Chưa thanh toán');
});

test('Mọi màn thuộc một đợt; mọi ca vẽ được ở cả hai khổ', () => {
  const groups = new Set(GROUPS.map((g) => g.id));
  for (const s of SCREENS) assert.ok(groups.has(s.group), s.id);
  for (const [screen, states] of Object.entries(CASES)) {
    for (const state of states) {
      for (const device of ['iphone', 'web']) {
        const html = render(screen, state, device);
        assert.ok(html.length > 500, `${screen}/${state}/${device}`);
        assert.ok(!html.includes('undefined'), `undefined trong ${screen}/${state}/${device}`);
        assert.ok(!html.includes('NaN'), `NaN trong ${screen}/${state}/${device}`);
        assert.ok(!html.includes('[object'), `[object trong ${screen}/${state}/${device}`);
      }
    }
  }
});

test('Route /sales/* nằm ngoài khung (không thanh bên / thanh dưới)', () => {
  assert.match(render('drafts', 'loaded', 'web'), /data-layout="bare"/);
  assert.match(render('compose', 'filled', 'iphone'), /data-layout="bare"/);
});

test('Mọi class t5-* dùng trong ca đều có rule trong styles/t5.css', async () => {
  const fs = await import('node:fs');
  const css = fs.readFileSync(new URL('../styles/t5.css', import.meta.url), 'utf8');
  const used = new Set();
  for (const [screen, states] of Object.entries(CASES)) {
    for (const state of states) {
      for (const device of ['iphone', 'web']) {
        for (const m of render(screen, state, device).matchAll(/class="([^"]*)"/g)) {
          for (const c of m[1].split(/\s+/)) if (c.startsWith('t5-')) used.add(c);
        }
      }
    }
  }
  const missing = [...used].filter((c) => !new RegExp(`\\.${c.replace(/[-]/g, '\\-')}(?![\\w-])`).test(css)).sort();
  assert.deepEqual(missing, []);
});

// ---------------------------------------------------------------- đợt 3
import { orderMetaLine } from '../app/data.js';
import { activeFilterCount, listCustomerLabel, noResultDescription } from '../app/orders.js';
import { cancelImpact, cancelSubtitle, diffText, productIcon, DETAIL_ORDERS } from '../app/detail.js';
import { SETTLEMENT_LABEL, displayActorName, paidMethodRows, transactionLabel } from '../app/subpages.js';

test('SG-08: dòng phụ thẻ đơn, khách lẻ, đếm bộ lọc, câu không kết quả', () => {
  assert.equal(orderMetaLine('0912345678'), '0912345678 · Mosaic Retail Demo');
  assert.equal(orderMetaLine(null), 'Mosaic Retail Demo');
  assert.equal(orderMetaLine(null, ''), null);
  assert.equal(listCustomerLabel({ customer: null }), 'Khách Lẻ');
  assert.equal(activeFilterCount({}), 0);
  assert.equal(activeFilterCount({ preset: 1 }), 1);
  assert.equal(activeFilterCount({ time: 1, lifecycle: 1 }), 2);
  assert.equal(noResultDescription(' xyz '), 'Không có đơn phù hợp với “xyz”\ntrong phạm vi hiện tại.');
  assert.equal(noResultDescription(''), 'Không có đơn phù hợp trong phạm vi hiện tại.');
});

test('SG-09 / SG-10: icon dòng hàng, chênh lệch phiếu, tác động huỷ', () => {
  assert.equal(productIcon('Hộp'), 'box');
  assert.equal(productIcon('Chai'), 'tag');
  assert.equal(productIcon('Lon'), 'tag'); // "lon" chứa "lo"
  assert.equal(diffText(23000), 'Khách trả thêm 23.000đ');
  assert.equal(diffText(-95000), 'Hoàn lại 95.000đ');
  assert.equal(diffText(0), 'Không chênh lệch');
  assert.deepEqual(cancelImpact(DETAIL_ORDERS.o2), { stock: 'Hoàn lại 9 đơn vị · 3 mặt hàng', debt: 'Giảm 441.000đ', qty: 9, items: 3 });
  assert.equal(cancelSubtitle({ by: ' ', at: '21/11/2026 15:40' }), '21/11/2026 15:40');
});

test('SG-09b / SG-09c: dòng đã thanh toán, nhãn giao dịch, người thực hiện', () => {
  assert.equal(SETTLEMENT_LABEL.partiallyPaid, 'Còn phải thu');
  assert.deepEqual(paidMethodRows({ cash: 0, bank: 0, paid: 0 }), [['Đã thanh toán', 0, 'primary']]);
  assert.deepEqual(paidMethodRows({ cash: 1, bank: 2 }).map((r) => r[0]), ['Đã thanh toán (TM)', 'Đã thanh toán (CK)']);
  assert.equal(transactionLabel({ kind: 'collection', method: 'cash' }), 'Thu tiền · Tiền mặt');
  assert.equal(transactionLabel({ kind: 'refund', method: 'bank' }), 'Hoàn tiền · Chuyển khoản');
  assert.equal(transactionLabel({ kind: 'collection', method: 'offset', counterpart: 'DH-000118' }), 'Cấn trừ · từ DH-000118');
  assert.equal(transactionLabel({ kind: 'refund', method: 'offset', counterpart: 'DH-000118' }), 'Cấn trừ · sang DH-000118');
  assert.equal(displayActorName('Không rõ', 'Phạm Thu Hà'), 'Phạm Thu Hà');
  assert.equal(displayActorName('7c9e6679-7425-40de-944b-e07fc1f90ae7'), 'Nhân viên');
  assert.equal(displayActorName(' Lê Quốc Bảo '), 'Lê Quốc Bảo');
});

test('SG-08 /orders nằm TRONG khung; SG-09 và màn con ngoài khung', () => {
  assert.match(render('orders', 'loaded', 'web'), /data-layout="desktop"/);
  assert.match(render('orders', 'loaded', 'iphone'), /data-layout="mobile"/);
  assert.match(render('detail', 'paid', 'web'), /data-layout="bare"/);
  assert.match(render('payment-debt', 'paid', 'iphone'), /data-layout="bare"/);
  // Sheet lọc nằm trong vùng nội dung (t5-area), không phải overlay phủ thanh bên.
  const web = render('orders-filter', 'default', 'web');
  assert.ok(web.indexOf('sh-scrim') > web.indexOf('t5-area') && web.indexOf('sh-scrim') < web.lastIndexOf('</main>'));
});

// ---------------------------------------------------------------- đợt 4
import {
  confirmationMessage, entitledLines, expectedSummary, orderDueLabel, pickerStockLabel, planReturnSettlement, signedMoney, formatVnd,
} from '../app/returns.js';
import { SLIPS, STATUS, detailBanner, resultSettlementLines, settlementRows } from '../app/returnview.js';

test('SG-12: tóm tắt dự kiến, nhãn tồn sheet chọn hàng đổi', () => {
  assert.deepEqual(expectedSummary([{ price: 125000, qty: 1 }], [{ price: 148000, qty: 1 }]), { ret: 125000, exc: 148000, diff: 23000, tone: 'warning' });
  assert.equal(expectedSummary([{ price: 95000, qty: 1 }]).tone, 'success');
  assert.equal(expectedSummary([]).tone, 'neutral');
  assert.deepEqual(pickerStockLabel(3), { text: 'Còn 3', low: true });
  assert.deepEqual(pickerStockLabel(15), { text: '15', low: false });
  assert.deepEqual(pickerStockLabel(0), { text: '0', low: false });
  assert.deepEqual(pickerStockLabel(null), { text: '', low: false });
});

test('SG-13: chia tiền khách được hưởng, hạn nợ, câu xác nhận', () => {
  const cands = [{ id: 'a', code: 'DH-1', outstanding: 60000 }, { id: 'b', code: 'DH-2', outstanding: 120000 }];
  const one = planReturnSettlement({ distributable: 95000, candidates: cands, selected: ['a'] });
  assert.deepEqual([one.offsetTotal, one.refund, one.showOffsetBlock], [60000, 35000, true]);
  const both = planReturnSettlement({ distributable: 95000, candidates: cands, selected: ['b', 'a'] });
  assert.deepEqual(both.offsets.map((o) => o.amount), [60000, 35000]); // cũ trước, không theo thứ tự tick
  assert.equal(planReturnSettlement({ distributable: 0, candidates: cands }).showOffsetBlock, false);
  assert.deepEqual(entitledLines({ reduceOwnDebt: 0, offsets: one.offsets, refund: 35000 }), ['Cấn trừ 60.000 ₫ vào đơn DH-1', 'Hoàn 35.000 ₫ cho khách']);
  assert.equal(orderDueLabel({ overdueDays: 5 }).text, 'Quá hạn 5 ngày');
  assert.equal(orderDueLabel({ due: '2026-11-30' }).text, 'Hẹn 30/11');
  assert.equal(orderDueLabel({ due: '2026-11-26' }).kind, 'today');
  assert.equal(orderDueLabel({}).text, 'Không có hẹn');
  assert.equal(confirmationMessage({ collect: 23000 }), 'Thu thêm 23.000đ từ khách.');
  assert.equal(confirmationMessage({ collect: 23000, receivableCreate: 13000 }), 'Thu thêm 23.000đ từ khách và ghi nhận công nợ 13.000đ.');
  assert.equal(confirmationMessage({ refund: 1, receivableCreate: 2, receivableReverse: 3 }), 'Hoàn 1đ cho khách, ghi nhận công nợ 2đ và ghi giảm công nợ 3đ.');
  assert.equal(confirmationMessage({}), 'Xác nhận đổi/trả hàng không phát sinh chênh lệch.');
  assert.equal(signedMoney(23000), '+23.000đ');
  assert.equal(signedMoney(-95000), '-95.000đ');
  assert.equal(formatVnd(95000), '95.000 ₫');
});

test('SG-14 / 15 / 16: dòng quyết toán, khối đầu, dòng phiếu, trạng thái', () => {
  assert.deepEqual(resultSettlementLines(SLIPS.collect.plan), { offsets: [], pay: 'Thu thêm từ khách: 23.000đ', debt: 'Không phát sinh công nợ' });
  assert.deepEqual(resultSettlementLines(SLIPS.offset.plan).offsets, ['Cấn trừ vào DH-000118: 60.000đ', 'Cấn trừ vào DH-000122: 35.000đ']);
  assert.deepEqual(detailBanner(SLIPS.collect.plan), ['Khách trả thêm', 23000]);
  assert.deepEqual(detailBanner(SLIPS.offset.plan), ['Khách được hưởng', 95000]);
  assert.deepEqual(detailBanner({ net: 0, collect: 0, refund: 0 }), ['Không chênh lệch', 0]);
  assert.deepEqual(settlementRows(SLIPS.collect.plan), [['Phải thu thêm', '23.000đ'], ['Đã thu', '23.000đ'], ['Công nợ phát sinh', '0đ']]);
  assert.deepEqual(settlementRows(SLIPS.processing.plan)[2], ['Công nợ phát sinh', '23.000đ']);
  assert.deepEqual(settlementRows(SLIPS.offset.plan).map((r) => r[0]), ['Khách được hưởng', 'Cấn trừ sang đơn khác', 'Đã hoàn']);
  assert.deepEqual(settlementRows({ net: -95000, refund: 0, receivableReverse: 95000, processedRefund: 0, offset: 0 }).map((r) => r[0]), ['Cần hoàn tiền', 'Giảm nợ đơn', 'Đã hoàn']);
  assert.deepEqual(settlementRows({ net: 0 }), [['Không chênh lệch', '0đ']]);
  assert.equal(STATUS.processing.title, 'Đang xử lý đổi/trả');
  assert.deepEqual([STATUS.confirmed.label, STATUS.confirmed.tone], ['Đã xác nhận', 'info']);
});

test('SG-12…16 nằm ngoài khung', () => {
  for (const [s, st] of [['return-create', 'exchange'], ['return-settle', 'collect'], ['return-result', 'collect'], ['return-detail', 'collect'], ['return-slip', 'collect']]) {
    assert.match(render(s, st, 'web'), /data-layout="bare"/, s);
  }
});

// ---------------------------------------------------------------- HĐĐT trên đơn (chuyển từ Theme 8, 2026-12-03)

test('HD-06 / HD-09: nhãn badge, bấm được', () => {
  assert.deepEqual(issuanceBadge('processing'), ['Đang xử lý', 'primary']);
  assert.deepEqual(issuanceBadge('failed'), ['Phát hành lỗi', 'danger']);
  assert.equal(allowsTapForIssuance('processing'), false);
  assert.equal(allowsTapForIssuance('failed'), true);
  assert.deepEqual(deliveryBadge('unknown'), ['Không xác định kết quả', 'warning']);
});

test('HD-07 / HD-08: thông điệp lỗi, dòng xác nhận', () => {
  assert.equal(safeFailureMessage('COMMAND_INTEGRITY', 'x'), 'Dữ liệu đơn hàng hoặc cấu hình không khớp. Vui lòng kiểm tra lại.');
  assert.equal(safeFailureMessage('PROVIDER_REJECTED', '  MISA nói  '), 'MISA nói');
  assert.equal(safeFailureMessage('PROVIDER_REJECTED', ''), 'Nhà cung cấp từ chối phát hành hóa đơn điện tử.');
  assert.match(safeFailureMessage(null, null), /^Đã xảy ra lỗi/);
  const d = templateDisplay({ serial: 'C26TAA', symbol: '1C26TAA' }, 'hsm');
  assert.equal(confirmLine2(d), 'Mẫu C26TAA · Ký hiệu 1C26TAA · Có mã CQT');
  assert.equal(confirmLine2(templateDisplay({ serial: '', symbol: null }, null)), 'Mẫu — · Ký hiệu — · —');
  assert.equal(templateDisplay({ serial: 'C26TAA', symbol: ' ' }, 'mtt').symbol, 'C26TAA');
  assert.equal(confirmLine1('#DH-1', '10đ'), 'Đơn hàng #DH-1 · Tổng tiền 10đ');
});

test('HD-11 / HD-12 / HD-13: email, nguồn gợi ý, lần gửi', () => {
  assert.equal(isValidEmail(' a@b.vn '), true);
  assert.equal(isValidEmail('a@b'), false);
  assert.equal(isValidEmail(''), false);
  assert.equal(suggestionSource('userInput'), null);
  assert.equal(suggestionSource('buyerInvoiceSnapshot'), 'Thông tin người mua trên hóa đơn');
  assert.equal(latestSummary(DELIVERIES), 'Đã gửi gần nhất đến hung.nguyen@gmail.com · 22/11/2026, 10:41');
  assert.equal(latestSummary(DELIVERIES.filter((d) => d.status !== 'succeeded')), null);
  const rows = historyRows(DELIVERIES);
  assert.equal(rows[0].title, 'Không xác định kết quả · nvhung.shop@gmail.com');
  assert.equal(rows[0].meta, '23/11/2026 · 09:10 · Người dùng');
  assert.equal(rows[2].meta, '22/11/2026 · 10:41 · Tự động');
});

// ---------------------------------------------------------------- Rà luồng 2026-12-06 (người dùng chốt)
import { returnableLine, collectConfirmMessage, collectRecap, SETTLE as SETTLE_R } from '../app/returns.js';
import { slipMoneyLine, PAY } from '../app/subpages.js';
import { previewState } from '../app/einvoice.js';
import { cancelReasonUi, ORDER_RETURN_SLIPS, RETURN_NET, CURRENT_LINES, returnsSummary } from '../app/detail.js';
import { ORDERS } from '../app/data.js';

test('Rà luồng 2026-12-06: luật mới', () => {
  // SG-08: ngày trên dòng đơn
  assert.equal(orderTimeLabel(ORDERS[0]), '10:32');
  assert.equal(orderTimeLabel(ORDERS[2]), '17:40 21/11');
  // SG-12: còn trả / đã trả hết
  assert.deepEqual(returnableLine({ bought: 2 }, 1), { bought: 2, max: 1, done: false, sub: 'Mua 2 · Còn trả 1' });
  assert.equal(returnableLine({ bought: 1 }, 1).sub, 'Mua 1 · Đã trả hết');
  // SG-13: xác nhận theo số thu ngay + công nợ
  assert.equal(collectConfirmMessage(SETTLE_R['collect-dated']), 'Thu thêm 10.000đ từ khách và ghi nhận công nợ 13.000đ.');
  assert.equal(collectRecap(SETTLE_R['collect-dated']), 'Thu ngay 10.000đ (Tiền mặt) · Ghi nợ 13.000đ, hẹn 30/11/2026');
  assert.deepEqual(SETTLE_R['refund-offset'].selected, ['o18', 'o22']);
  // SG-09 / 09b: hai phiếu, đúng chiều tiền
  assert.equal(returnsSummary(ORDER_RETURN_SLIPS), '2 phiếu · Mới nhất 26/11');
  assert.equal(441000 + RETURN_NET, CURRENT_LINES.reduce((t, l) => t + l.total, 0));
  assert.deepEqual(slipMoneyLine(-95000), ['Hoàn cho khách', '−95.000đ']);
  assert.deepEqual(slipMoneyLine(23000), ['Khách trả thêm', '+23.000đ']);
  assert.equal(PAY.returned.status, 'fullyPaid');
  // SG-10: lý do chọn nhanh
  assert.deepEqual(cancelReasonUi(''), { sel: -1, other: false, text: '' });
  assert.deepEqual(cancelReasonUi('Tạo trùng đơn'), { sel: 1, other: false, text: '' });
  assert.deepEqual(cancelReasonUi('Khách đặt nhầm'), { sel: 2, other: true, text: 'Khách đặt nhầm' });
  // HD-07: xem trước tắt khi người mua thiếu / chưa kết nối
  const base = { previewEnabled: true, buyerNotReady: false, providerConnected: true };
  assert.equal(previewState(base).enabled, true);
  assert.equal(previewState({ ...base, buyerNotReady: true }).enabled, false);
  assert.equal(previewState({ ...base, providerConnected: false }).sub, 'Chưa kết nối MISA meInvoice');
  // Ca đã bỏ
  assert.ok(!CASES.checkout.includes('change') && !CASES.result.includes('change'));
  assert.ok(!CASES['hd-confirm'].includes('no-signing') && !CASES.compose.includes('toast-scan'));
});
