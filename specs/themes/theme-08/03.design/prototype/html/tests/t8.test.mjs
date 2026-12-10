// Hàm thuần đối chiếu Dart + mọi ca vẽ được. Chạy: node --test (từ thư mục html/).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { render } from '../app/main.js';
import { CASES, SCREENS, GROUPS } from '../app/cases.js';
import { checkedAt, syncedAt, updatedAt } from '../app/common.js';
import {
  automationDirty, automationState, automationSubtitle, completeTarget, connectionSubtitle, infoKind, issuanceCanSave, issuanceState,
  issuanceSubtitle, issueLocked, keepLabel, maskAccount, notReadyDescription, overviewState, showsForm, statusValue, templateMissing,
  templateOptionLabel, templateSymbolValue,
} from '../app/setup.js';
import { TEMPLATES } from '../app/data.js';

test('EInvoiceDateTimeCopy: "HH:mm, dd/MM/yyyy"', () => {
  const d = new Date(2026, 0, 5, 7, 3);
  assert.equal(checkedAt(d), 'Kiểm tra gần nhất: 07:03, 05/01/2026');
  assert.equal(syncedAt(d), 'Đồng bộ gần nhất: 07:03, 05/01/2026');
  assert.equal(updatedAt(d), 'Cập nhật gần nhất: 07:03, 05/01/2026');
});

test('HD-01: phụ đề ba mục (rà luồng 2026-12-06: không in GUID, chính sách thật, chữ trạng thái như HD-02)', () => {
  assert.equal(connectionSubtitle('disconnected'), 'Chưa kết nối MISA meInvoice');
  assert.equal(connectionSubtitle('connected'), 'MISA meInvoice · Đã kết nối');
  assert.equal(connectionSubtitle('checkRequired'), `MISA meInvoice · ${statusValue('checkRequired')}`);
  assert.equal(connectionSubtitle('reconnectRequired'), `MISA meInvoice · ${statusValue('reconnectRequired')}`);
  const T0 = TEMPLATES[0].templateId;
  assert.equal(issuanceSubtitle(null, TEMPLATES), 'Chưa chọn mẫu hóa đơn mặc định');
  assert.equal(issuanceSubtitle('', TEMPLATES), 'Chưa chọn mẫu hóa đơn mặc định');
  assert.equal(issuanceSubtitle(T0, TEMPLATES), '1C26TAA · Có mã của cơ quan thuế');
  assert.equal(issuanceSubtitle(T0, [], 'checkRequired'), 'Đã chọn mẫu · Chờ kết nối để kiểm tra');
  assert.equal(issuanceSubtitle(T0, [], 'reconnectRequired'), 'Đã chọn mẫu · Kết nối lại để kiểm tra');
  assert.equal(issuanceSubtitle('e5b27c90-x', TEMPLATES), 'Mẫu không còn trên MISA · Chọn lại');
  assert.equal(templateMissing(overviewState('template-unknown')), true);
  assert.equal(templateMissing(overviewState('ready-manual')), false);
  assert.equal(automationSubtitle({ autoIssue: true, autoSend: false }), 'Phát hành tự động · Gửi email thủ công');
  assert.equal(automationSubtitle({ autoIssue: false, autoSend: true }), 'Phát hành thủ công · Gửi email tự động');
  assert.equal(notReadyDescription(1), 'Còn 1 điều kiện cần hoàn tất trước khi có thể phát hành hóa đơn điện tử.');
});

test('Không ca nào in GUID mẫu hóa đơn thô', () => {
  const guids = [...TEMPLATES.map((t) => t.templateId), 'e5b27c90-6d14-4a3f-b8e2-91c0f4a7d356'];
  for (const [screen, states] of Object.entries(CASES)) for (const state of states) for (const device of ['iphone', 'web']) {
    const html = render(screen, state, device);
    for (const g of guids) assert.ok(!html.includes(g), `${screen}/${state}/${device}`);
  }
});

test('HD-03: nút giữ theo trạng thái; HD-04 / HD-05: Lưu mờ khi chưa đổi, khoá bật mới khi chưa sẵn sàng', () => {
  assert.equal(keepLabel('connected'), 'Giữ kết nối');
  assert.equal(keepLabel('reconnectRequired'), 'Hủy');
  assert.equal(keepLabel('checkRequired'), 'Hủy');
  assert.equal(issuanceCanSave(issuanceState('selected')), false);
  assert.equal(issuanceCanSave(issuanceState('selected-other')), true);
  assert.equal(issuanceCanSave(issuanceState('empty')), true);
  assert.equal(issuanceCanSave(issuanceState('no-templates')), false);
  assert.equal(automationDirty(automationState('off')), false);
  assert.equal(automationDirty(automationState('issue-on')), true);
  assert.equal(issueLocked(automationState('not-ready')), true);
  assert.equal(issueLocked(automationState('not-ready-on')), false);
  assert.equal(automationState('toast-not-ready').autoIssue, false);
  // iPhone lưu xong quay về tổng quan.
  assert.ok(render('issuance', 'toast-saved', 'iphone').includes('Sẵn sàng phát hành'));
  assert.ok(render('automation', 'toast-saved', 'iphone').includes('Phát hành tự động · Gửi email tự động'));
  // Web: cột trái / đầu trang theo giá trị đã lưu.
  assert.ok(render('automation', 'toast-not-ready', 'web').includes('Chưa sẵn sàng phát hành'));
  assert.ok(render('issuance', 'toast-not-connected', 'web').includes('MISA meInvoice · Lỗi kết nối'));
  assert.ok(!render('issuance', 'selected-other', 'web').includes('1C26TVE · Có mã'));
});

test('HD-01: "Xem và hoàn tất" mở mục cần làm đầu tiên; mẫu chỉ có khi đã kết nối', () => {
  assert.equal(completeTarget({ isReady: true, connection: 'connected', templateId: 'x' }), null);
  assert.equal(completeTarget({ isReady: false, connection: 'checkRequired', templateId: 'x' }), 'connection');
  assert.equal(completeTarget({ isReady: false, connection: 'connected', templateId: null }), 'issuance');
  assert.equal(completeTarget({ isReady: false, connection: 'connected', templateId: 'x' }), 'automation');
  assert.equal(overviewState('check-required').templates.length, 0); // chưa kết nối → không tải mẫu (phụ đề không in GUID, xem test trên)
  assert.equal(overviewState('ready-manual').isReady, true);
  assert.equal(overviewState('not-ready').blockerCount, 1);
});

test('HD-02: trạng thái, che tài khoản, form / thẻ', () => {
  assert.equal(statusValue('connected'), 'Đã kết nối');
  assert.equal(statusValue('checkRequired'), 'Chờ kết nối');
  assert.equal(statusValue('reconnectRequired'), 'Lỗi kết nối');
  assert.equal(maskAccount('ketoan@anphat.vn'), 'ke***@anphat.vn');
  assert.equal(maskAccount('a@b.vn'), 'a@***'); // @ ở vị trí 1 → không giữ tên miền
  assert.equal(maskAccount('  admin '), 'ad***');
  assert.equal(maskAccount('ab'), '***');
  assert.equal(showsForm('disconnected'), true);
  assert.equal(showsForm('reconnectRequired', true), true);
  assert.equal(infoKind('connected'), 'connected');
  assert.equal(infoKind('checkRequired'), 'pending');
  assert.equal(infoKind('reconnectRequired'), 'error');
  assert.equal(infoKind('reconnectRequired', true), null);
});

test('HD-02 / HD-03: ca "error" là thẻ lỗi kết nối, không phải lỗi tải', () => {
  for (const [screen, state] of [['connection', 'error'], ['disconnect', 'from-error']]) {
    const html = render(screen, state, 'iphone');
    assert.ok(html.includes('Lỗi kết nối'), `${screen}/${state}`);
    assert.ok(!html.includes('Không thể tải dữ liệu'), `${screen}/${state}`);
  }
});

test('HD-04: nhãn lựa chọn và ký hiệu', () => {
  assert.equal(templateOptionLabel(TEMPLATES[0]), '1C26TAA');
  assert.equal(templateOptionLabel({ symbol: '  ', name: 'Hóa đơn bán hàng' }), 'Hóa đơn bán hàng');
  assert.equal(templateSymbolValue({ symbol: null, serial: 'C26TAA', templateId: 'g' }), 'C26TAA');
  assert.equal(templateSymbolValue({ symbol: null, serial: null, templateId: 'g' }), 'g');
});

// HD-06…13 (HĐĐT trên đơn) và test hàm thuần của chúng đã chuyển sang Theme 5 (tests/t5.test.mjs) ngày 2026-12-03.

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
        assert.ok(!html.includes('null'), `null trong ${screen}/${state}/${device}`);
      }
    }
  }
});
