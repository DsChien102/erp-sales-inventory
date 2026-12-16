import '../data/models.dart';

/// Các mục của khu thiết lập HĐĐT (HD-02 / HD-04 / HD-05).
enum EInvoiceSettingsSection {
  connection,
  issuance,
  automation,
}

/// Tông màu phụ đề mục thiết lập.
enum EInvoiceSubtitleTone {
  normal,
  warn,
  danger,
}

const _providerName = 'MISA meInvoice';
const _authorityWithTaxCode = 'Có mã của cơ quan thuế';

/// Trả về mục đang mở theo `uri.path`; `/more/einvoice` hoặc đường khác → `null`.
EInvoiceSettingsSection? einvoiceSectionOfPath(String path) => switch (path) {
      '/more/einvoice/connection' => EInvoiceSettingsSection.connection,
      '/more/einvoice/issuance' => EInvoiceSettingsSection.issuance,
      '/more/einvoice/automation' => EInvoiceSettingsSection.automation,
      _ => null,
    };

String connectionSubtitle(ProviderConnectionStatus status) => switch (status) {
      ProviderConnectionStatus.disconnected => 'Chưa kết nối $_providerName',
      ProviderConnectionStatus.connected => '$_providerName · Đã kết nối',
      ProviderConnectionStatus.checkRequired => '$_providerName · Chờ kết nối',
      ProviderConnectionStatus.reconnectRequired => '$_providerName · Lỗi kết nối',
    };

EInvoiceSubtitleTone connectionTone(ProviderConnectionStatus status) =>
    switch (status) {
      ProviderConnectionStatus.reconnectRequired => EInvoiceSubtitleTone.danger,
      ProviderConnectionStatus.disconnected ||
      ProviderConnectionStatus.checkRequired =>
        EInvoiceSubtitleTone.warn,
      ProviderConnectionStatus.connected => EInvoiceSubtitleTone.normal,
    };

/// Ký hiệu hiển thị của mẫu (phụ đề, nhóm "Thông tin mẫu", dòng web).
String templateSymbol(ProviderTemplateDto template) =>
    template.symbol ?? template.serial ?? template.templateId;

/// Nhãn trong ô chọn mẫu: ưu tiên ký hiệu đã trim, rơi về tên mẫu.
String templateOptionLabel(ProviderTemplateDto template) {
  final symbol = template.symbol?.trim();
  if (symbol != null && symbol.isNotEmpty) {
    return symbol;
  }
  return template.name;
}

/// Phụ đề mục "Cấu hình phát hành". Không bao giờ in GUID mẫu thô (KI-28 A1).
String issuanceSubtitle({
  required String? templateId,
  required List<ProviderTemplateDto> templates,
  required ProviderConnectionStatus connection,
}) {
  if (templateId == null || templateId.isEmpty) {
    return 'Chưa chọn mẫu hóa đơn mặc định';
  }
  if (connection == ProviderConnectionStatus.checkRequired) {
    return 'Đã chọn mẫu · Chờ kết nối để kiểm tra';
  }
  if (connection != ProviderConnectionStatus.connected) {
    return 'Đã chọn mẫu · Kết nối lại để kiểm tra';
  }
  ProviderTemplateDto? match;
  for (final item in templates) {
    if (item.templateId == templateId) {
      match = item;
      break;
    }
  }
  if (match == null) {
    return 'Mẫu không còn trên MISA · Chọn lại';
  }
  return '${templateSymbol(match)} · $_authorityWithTaxCode';
}

/// Đã kết nối, đã lưu mẫu nhưng MISA không còn trả mẫu đó.
bool templateMissingOf({
  required ProviderConnectionStatus connection,
  required String? templateId,
  required List<ProviderTemplateDto> templates,
}) {
  if (connection != ProviderConnectionStatus.connected) {
    return false;
  }
  if (templateId == null || templateId.isEmpty) {
    return false;
  }
  return !templates.any((item) => item.templateId == templateId);
}

/// Phụ đề mục "Tự động hóa": luôn hiển thị chính sách thật (KI-28 B5).
String automationSubtitle(AutomationPolicyDto policy) {
  final issue =
      policy.autoIssueEnabled ? 'Phát hành tự động' : 'Phát hành thủ công';
  final send =
      policy.autoSendEnabled ? 'Gửi email tự động' : 'Gửi email thủ công';
  return '$issue · $send';
}

/// Mục cần hoàn tất tiếp theo khi chưa sẵn sàng.
EInvoiceSettingsSection? completeTargetOf({
  required ProviderConnectionStatus connection,
  required String? templateId,
  required bool isReady,
}) {
  if (isReady) {
    return null;
  }
  if (connection != ProviderConnectionStatus.connected) {
    return EInvoiceSettingsSection.connection;
  }
  if (templateId == null || templateId.isEmpty) {
    return EInvoiceSettingsSection.issuance;
  }
  return EInvoiceSettingsSection.automation;
}

/// Mục cần mở theo blocker đầu tiên của `getConfigurationReadiness`.
EInvoiceSettingsSection readinessTargetOf(List<ReadinessBlockerDto> blockers) {
  if (blockers.isEmpty) {
    return EInvoiceSettingsSection.connection;
  }
  return switch (blockers.first.code) {
    'provider_not_connected' => EInvoiceSettingsSection.connection,
    'template_unavailable' => EInvoiceSettingsSection.issuance,
    _ => EInvoiceSettingsSection.connection,
  };
}

/// Nhãn nút giữ ở hộp xác nhận ngắt kết nối (HD-03, KI-28 N2).
String keepConnectionLabel(ProviderConnectionStatus status) =>
    status == ProviderConnectionStatus.connected ? 'Giữ kết nối' : 'Hủy';

/// Dòng phụ dưới tiêu đề trang web.
String readinessHeadline(bool isReady) => isReady
    ? '$_providerName · Sẵn sàng phát hành'
    : '$_providerName · Chưa sẵn sàng phát hành';

String notReadyDescription(int blockerCount) =>
    'Còn $blockerCount điều kiện cần hoàn tất trước khi có thể phát hành hóa đơn điện tử.';
