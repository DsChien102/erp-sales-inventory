import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/einvoice_settings_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/t8f1_samples.dart';

void main() {
  test('connection subtitle per status', () {
    expect(
      connectionSubtitle(ProviderConnectionStatus.disconnected),
      'Chưa kết nối MISA meInvoice',
    );
    expect(
      connectionSubtitle(ProviderConnectionStatus.connected),
      'MISA meInvoice · Đã kết nối',
    );
    expect(
      connectionSubtitle(ProviderConnectionStatus.checkRequired),
      'MISA meInvoice · Chờ kết nối',
    );
    expect(
      connectionSubtitle(ProviderConnectionStatus.reconnectRequired),
      'MISA meInvoice · Lỗi kết nối',
    );
  });

  test('connection tone', () {
    expect(
      connectionTone(ProviderConnectionStatus.reconnectRequired),
      EInvoiceSubtitleTone.danger,
    );
    expect(
      connectionTone(ProviderConnectionStatus.disconnected),
      EInvoiceSubtitleTone.warn,
    );
    expect(
      connectionTone(ProviderConnectionStatus.checkRequired),
      EInvoiceSubtitleTone.warn,
    );
    expect(
      connectionTone(ProviderConnectionStatus.connected),
      EInvoiceSubtitleTone.normal,
    );
  });

  test('issuance subtitle never shows guid', () {
    final t0 = t8Templates[0];
    final noSymbol = ProviderTemplateDto(
      templateId: 'guid-serial-only-1234',
      name: 'Hóa đơn bán hàng',
      serial: 'C26TAA',
      symbol: null,
    );

    final cases = <({String? id, List<ProviderTemplateDto> templates, ProviderConnectionStatus conn, String expected})>[
      (
        id: null,
        templates: t8Templates,
        conn: ProviderConnectionStatus.connected,
        expected: 'Chưa chọn mẫu hóa đơn mặc định',
      ),
      (
        id: '',
        templates: t8Templates,
        conn: ProviderConnectionStatus.connected,
        expected: 'Chưa chọn mẫu hóa đơn mặc định',
      ),
      (
        id: t0.templateId,
        templates: const [],
        conn: ProviderConnectionStatus.checkRequired,
        expected: 'Đã chọn mẫu · Chờ kết nối để kiểm tra',
      ),
      (
        id: t0.templateId,
        templates: const [],
        conn: ProviderConnectionStatus.reconnectRequired,
        expected: 'Đã chọn mẫu · Kết nối lại để kiểm tra',
      ),
      (
        id: t0.templateId,
        templates: const [],
        conn: ProviderConnectionStatus.disconnected,
        expected: 'Đã chọn mẫu · Kết nối lại để kiểm tra',
      ),
      (
        id: t8UnknownTemplateId,
        templates: t8Templates,
        conn: ProviderConnectionStatus.connected,
        expected: 'Mẫu không còn trên MISA · Chọn lại',
      ),
      (
        id: t0.templateId,
        templates: t8Templates,
        conn: ProviderConnectionStatus.connected,
        expected: '1C26TAA · Có mã của cơ quan thuế',
      ),
      (
        id: noSymbol.templateId,
        templates: [noSymbol],
        conn: ProviderConnectionStatus.connected,
        expected: 'C26TAA · Có mã của cơ quan thuế',
      ),
    ];

    for (final c in cases) {
      final result = issuanceSubtitle(
        templateId: c.id,
        templates: c.templates,
        connection: c.conn,
      );
      expect(result, c.expected);
      if (c.id != null && c.id!.isNotEmpty) {
        expect(result, isNot(contains(c.id!)));
      }
    }
  });

  test('option label falls back to name', () {
    expect(templateOptionLabel(t8Templates[0]), '1C26TAA');
    expect(
      templateOptionLabel(
        const ProviderTemplateDto(
          templateId: 'id-1',
          name: 'Hóa đơn GTGT',
          serial: 'C26TAA',
          symbol: '   ',
        ),
      ),
      'Hóa đơn GTGT',
    );
    expect(
      templateOptionLabel(
        const ProviderTemplateDto(
          templateId: 'id-2',
          name: 'Hóa đơn bán hàng',
          serial: 'C26TBB',
          symbol: null,
        ),
      ),
      'Hóa đơn bán hàng',
    );
  });

  test('template symbol prefers symbol then serial then templateId', () {
    expect(templateSymbol(t8Templates[0]), '1C26TAA');
    expect(
      templateSymbol(
        const ProviderTemplateDto(
          templateId: 'id-1',
          name: 'Hóa đơn GTGT',
          serial: 'C26TAA',
          symbol: null,
        ),
      ),
      'C26TAA',
    );
    expect(
      templateSymbol(
        const ProviderTemplateDto(
          templateId: 'id-2',
          name: 'Hóa đơn GTGT',
          serial: null,
          symbol: null,
        ),
      ),
      'id-2',
    );
  });

  test('templateMissingOf only true when connected with unknown template', () {
    expect(
      templateMissingOf(
        connection: ProviderConnectionStatus.connected,
        templateId: t8UnknownTemplateId,
        templates: t8Templates,
      ),
      isTrue,
    );
    expect(
      templateMissingOf(
        connection: ProviderConnectionStatus.connected,
        templateId: t8Templates[0].templateId,
        templates: t8Templates,
      ),
      isFalse,
    );
    expect(
      templateMissingOf(
        connection: ProviderConnectionStatus.checkRequired,
        templateId: t8UnknownTemplateId,
        templates: const [],
      ),
      isFalse,
    );
    expect(
      templateMissingOf(
        connection: ProviderConnectionStatus.connected,
        templateId: null,
        templates: t8Templates,
      ),
      isFalse,
    );
  });

  test('automation subtitle always real policy', () {
    expect(
      automationSubtitle(t8AutomationPolicy(autoIssueEnabled: false, autoSendEnabled: false)),
      'Phát hành thủ công · Gửi email thủ công',
    );
    expect(
      automationSubtitle(t8AutomationPolicy(autoIssueEnabled: true, autoSendEnabled: false)),
      'Phát hành tự động · Gửi email thủ công',
    );
    expect(
      automationSubtitle(t8AutomationPolicy(autoIssueEnabled: false, autoSendEnabled: true)),
      'Phát hành thủ công · Gửi email tự động',
    );
    expect(
      automationSubtitle(t8AutomationPolicy(autoIssueEnabled: true, autoSendEnabled: true)),
      'Phát hành tự động · Gửi email tự động',
    );
  });

  test('complete target order', () {
    expect(
      completeTargetOf(
        connection: ProviderConnectionStatus.disconnected,
        templateId: null,
        isReady: true,
      ),
      isNull,
    );
    expect(
      completeTargetOf(
        connection: ProviderConnectionStatus.disconnected,
        templateId: null,
        isReady: false,
      ),
      EInvoiceSettingsSection.connection,
    );
    expect(
      completeTargetOf(
        connection: ProviderConnectionStatus.checkRequired,
        templateId: t8Templates[0].templateId,
        isReady: false,
      ),
      EInvoiceSettingsSection.connection,
    );
    expect(
      completeTargetOf(
        connection: ProviderConnectionStatus.connected,
        templateId: null,
        isReady: false,
      ),
      EInvoiceSettingsSection.issuance,
    );
    expect(
      completeTargetOf(
        connection: ProviderConnectionStatus.connected,
        templateId: t8Templates[0].templateId,
        isReady: false,
      ),
      EInvoiceSettingsSection.automation,
    );
  });

  test('readiness target from blocker code', () {
    expect(
      readinessTargetOf(const [
        ReadinessBlockerDto(code: 'provider_not_connected', message: ''),
      ]),
      EInvoiceSettingsSection.connection,
    );
    expect(
      readinessTargetOf(const [
        ReadinessBlockerDto(code: 'template_unavailable', message: ''),
      ]),
      EInvoiceSettingsSection.issuance,
    );
    expect(
      readinessTargetOf(const [
        ReadinessBlockerDto(code: 'other_code', message: ''),
      ]),
      EInvoiceSettingsSection.connection,
    );
    expect(
      readinessTargetOf(const []),
      EInvoiceSettingsSection.connection,
    );
  });

  test('keep label', () {
    expect(keepConnectionLabel(ProviderConnectionStatus.connected), 'Giữ kết nối');
    expect(keepConnectionLabel(ProviderConnectionStatus.checkRequired), 'Hủy');
    expect(keepConnectionLabel(ProviderConnectionStatus.reconnectRequired), 'Hủy');
    expect(keepConnectionLabel(ProviderConnectionStatus.disconnected), 'Hủy');
  });

  test('readinessHeadline and notReadyDescription', () {
    expect(readinessHeadline(true), 'MISA meInvoice · Sẵn sàng phát hành');
    expect(readinessHeadline(false), 'MISA meInvoice · Chưa sẵn sàng phát hành');
    expect(
      notReadyDescription(1),
      'Còn 1 điều kiện cần hoàn tất trước khi có thể phát hành hóa đơn điện tử.',
    );
  });

  test('section of path', () {
    expect(einvoiceSectionOfPath('/more/einvoice'), isNull);
    expect(
      einvoiceSectionOfPath('/more/einvoice/connection'),
      EInvoiceSettingsSection.connection,
    );
    expect(
      einvoiceSectionOfPath('/more/einvoice/issuance'),
      EInvoiceSettingsSection.issuance,
    );
    expect(
      einvoiceSectionOfPath('/more/einvoice/automation'),
      EInvoiceSettingsSection.automation,
    );
    expect(einvoiceSectionOfPath('/more/einvoice/issuance?x=1'), isNull);
  });
}
