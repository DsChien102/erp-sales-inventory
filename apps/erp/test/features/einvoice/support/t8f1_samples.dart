import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/einvoice/data/models.dart';

import 'fake_einvoice_configuration_repository.dart';

/// Dữ liệu mẫu T8-F1 khớp `specs/themes/theme-08/03.design/prototype/html/app/data.js`.
/// Chỉ dùng trong `test/`.
const t8LegalTaxCode = '0312345678';
const t8MaskedAccount = 'ke***@anphat.vn';
const t8UnknownTemplateId = 'e5b27c90-6d14-4a3f-b8e2-91c0f4a7d356';
const t8ConnectionId = 'conn-t8f1-001';

final DateTime t8LastChecked = DateTime(2026, 10, 7, 9, 12);
final DateTime t8LastSynced = DateTime(2026, 10, 7, 9, 15);

const List<ProviderTemplateDto> t8Templates = [
  ProviderTemplateDto(
    templateId: '7f3c9a2e-41b8-4d0e-9c55-2a6e1f0b8d13',
    symbol: '1C26TAA',
    serial: 'C26TAA',
    name: 'Hóa đơn giá trị gia tăng',
  ),
  ProviderTemplateDto(
    templateId: 'c1d84b07-93fa-4e2c-8b61-5f0a7d2e9c44',
    symbol: '2C26TBB',
    serial: 'C26TBB',
    name: 'Hóa đơn bán hàng',
  ),
  ProviderTemplateDto(
    templateId: '0a9e6d35-2b7c-48f1-a3d2-6c8b4e1f7a90',
    symbol: '1C26TVE',
    serial: 'C26TVE',
    name: 'Hóa đơn giá trị gia tăng (máy tính tiền)',
  ),
];

const t8LegalProfile = LegalProfileSummaryDto(
  legalName: 'Công ty TNHH An Phát',
  taxCode: t8LegalTaxCode,
  address: '123 Nguyễn Huệ, Q.1, TP.HCM',
);

ProviderConnectionScreenDto t8ConnectionScreen({
  ProviderConnectionStatus status = ProviderConnectionStatus.connected,
  String? maskedAccount = t8MaskedAccount,
  DateTime? lastCheckedAt,
  bool omitLastCheckedAt = false,
  String connectionId = t8ConnectionId,
  int connectionVersion = 1,
}) =>
    ProviderConnectionScreenDto(
      legalProfile: t8LegalProfile,
      connection: ProviderConnectionSummaryDto(
        connectionId: status == ProviderConnectionStatus.disconnected &&
                maskedAccount == null
            ? null
            : connectionId,
        status: status,
        lastCheckedAt: omitLastCheckedAt ? null : (lastCheckedAt ?? t8LastChecked),
        maskedAccount: maskedAccount,
        connectionVersion: connectionVersion,
      ),
    );

IssuanceProfileDto t8IssuanceProfile({
  String? templateId,
  int profileVersion = 1,
  String signingConfigId = 'sign-hsm',
  SigningMethod signingMethod = SigningMethod.hsm,
  List<String> compatibilityWarnings = const [],
}) =>
    IssuanceProfileDto(
      profileVersion: profileVersion,
      templateId: templateId,
      signingConfigId: signingConfigId,
      signingMethod: signingMethod,
      compatibilityWarnings: compatibilityWarnings,
    );

AutomationPolicyDto t8AutomationPolicy({
  bool autoIssueEnabled = false,
  bool autoSendEnabled = false,
  int policyVersion = 1,
  List<String> blockers = const [],
}) =>
    AutomationPolicyDto(
      autoIssueEnabled: autoIssueEnabled,
      autoSendEnabled: autoSendEnabled,
      policyVersion: policyVersion,
      blockers: blockers,
    );

ConfigurationReadinessDto t8ReadinessReady() => const ConfigurationReadinessDto(
      level: ConfigurationReadinessLevel.ready,
      blockers: [],
      warnings: [],
    );

ConfigurationReadinessDto t8ReadinessProviderNotConnected() =>
    const ConfigurationReadinessDto(
      level: ConfigurationReadinessLevel.notReady,
      blockers: [
        ReadinessBlockerDto(
          code: 'provider_not_connected',
          message: 'Chưa kết nối nhà cung cấp',
        ),
      ],
      warnings: [],
    );

ConfigurationReadinessDto t8ReadinessTemplateUnavailable() =>
    const ConfigurationReadinessDto(
      level: ConfigurationReadinessLevel.notReady,
      blockers: [
        ReadinessBlockerDto(
          code: 'template_unavailable',
          message: 'Chưa chọn mẫu hóa đơn mặc định',
        ),
      ],
      warnings: [],
    );

/// Repository fake cấu hình được từng DTO trả về, dùng cho test hành vi + golden T8-F1.
class T8F1FakeRepository extends FakeEInvoiceConfigurationRepository {
  T8F1FakeRepository({
    ProviderConnectionScreenDto? connectionScreen,
    List<ProviderTemplateDto>? templates,
    IssuanceProfileDto? issuanceProfile,
    AutomationPolicyDto? automationPolicy,
    ConfigurationReadinessDto? readiness,
    this.queryError,
    this.connectError,
    this.disconnectError,
    this.setDefaultError,
    this.updatePolicyError,
    this.connectResult,
    this.disconnectResult,
    this.onAfterDisconnect,
    this.onAfterSaveIssuance,
  })  : _connectionScreen = connectionScreen ?? t8ConnectionScreen(),
        _templates = templates ?? t8Templates,
        _issuanceProfile =
            issuanceProfile ?? t8IssuanceProfile(templateId: t8Templates.first.templateId),
        _automationPolicy = automationPolicy ?? t8AutomationPolicy(),
        _readiness = readiness ?? t8ReadinessReady();

  ProviderConnectionScreenDto _connectionScreen;
  List<ProviderTemplateDto> _templates;
  IssuanceProfileDto _issuanceProfile;
  AutomationPolicyDto _automationPolicy;
  ConfigurationReadinessDto _readiness;

  AppException? queryError;
  AppException? connectError;
  AppException? disconnectError;
  AppException? setDefaultError;
  AppException? updatePolicyError;
  ProviderConnectionResultDto? connectResult;
  ProviderConnectionResultDto? disconnectResult;
  void Function()? onAfterDisconnect;
  void Function()? onAfterSaveIssuance;

  final List<String> writes = [];

  set connectionScreen(ProviderConnectionScreenDto v) => _connectionScreen = v;
  set templates(List<ProviderTemplateDto> v) => _templates = v;
  set issuanceProfile(IssuanceProfileDto v) => _issuanceProfile = v;
  set automationPolicy(AutomationPolicyDto v) => _automationPolicy = v;
  set readiness(ConfigurationReadinessDto v) => _readiness = v;

  void _throwIfQueryError() {
    if (queryError != null) throw queryError!;
  }

  @override
  Future<ProviderConnectionScreenDto> getConnectionScreen() async {
    calls.add('getConnectionScreen');
    _throwIfQueryError();
    return _connectionScreen;
  }

  @override
  Future<ProviderConnectionResultDto> connect({
    required String username,
    required String password,
    int? expectedConnectionVersion,
  }) async {
    calls.add('connect');
    writes.add('connect');
    if (connectError != null) throw connectError!;
    return connectResult ??
        const ProviderConnectionResultDto(
          connectionId: t8ConnectionId,
          status: ProviderConnectionStatus.checkRequired,
        );
  }

  @override
  Future<ProviderConnectionResultDto> reconnect({
    required String connectionId,
    required String username,
    required String password,
    int? expectedConnectionVersion,
  }) async {
    calls.add('reconnect');
    writes.add('reconnect');
    if (connectError != null) throw connectError!;
    return connectResult ??
        const ProviderConnectionResultDto(
          connectionId: t8ConnectionId,
          status: ProviderConnectionStatus.checkRequired,
        );
  }

  @override
  Future<ProviderConnectionResultDto> disconnect({
    required String connectionId,
    required bool confirm,
  }) async {
    calls.add('disconnect');
    writes.add('disconnect');
    if (disconnectError != null) throw disconnectError!;
    onAfterDisconnect?.call();
    return disconnectResult ??
        const ProviderConnectionResultDto(
          connectionId: t8ConnectionId,
          status: ProviderConnectionStatus.disconnected,
        );
  }

  @override
  Future<List<ProviderTemplateDto>> listTemplates({
    bool? invoiceWithCode,
    int? year,
  }) async {
    calls.add('listTemplates');
    _throwIfQueryError();
    return _templates;
  }

  @override
  Future<IssuanceProfileDto> getIssuanceProfile() async {
    calls.add('getIssuanceProfile');
    _throwIfQueryError();
    return _issuanceProfile;
  }

  @override
  Future<IssuanceProfileDto> setDefaultConfiguration({
    required String templateId,
    required String signingConfigId,
    int? expectedProfileVersion,
  }) async {
    calls.add('setDefaultConfiguration');
    writes.add('setDefaultConfiguration');
    if (setDefaultError != null) throw setDefaultError!;
    final updated = t8IssuanceProfile(
      templateId: templateId,
      profileVersion: _issuanceProfile.profileVersion + 1,
      signingConfigId: signingConfigId,
    );
    _issuanceProfile = updated;
    onAfterSaveIssuance?.call();
    return updated;
  }

  @override
  Future<AutomationPolicyDto> getAutomationPolicy() async {
    calls.add('getAutomationPolicy');
    _throwIfQueryError();
    return _automationPolicy;
  }

  @override
  Future<AutomationPolicyDto> updateAutomationPolicy({
    required int expectedPolicyVersion,
    bool? autoIssueEnabled,
    bool? autoSendEnabled,
  }) async {
    calls.add('updateAutomationPolicy');
    writes.add('updateAutomationPolicy');
    if (updatePolicyError != null) throw updatePolicyError!;
    final updated = t8AutomationPolicy(
      autoIssueEnabled: autoIssueEnabled ?? _automationPolicy.autoIssueEnabled,
      autoSendEnabled: autoSendEnabled ?? _automationPolicy.autoSendEnabled,
      policyVersion: _automationPolicy.policyVersion + 1,
    );
    _automationPolicy = updated;
    return updated;
  }

  @override
  Future<ConfigurationReadinessDto> getConfigurationReadiness({
    IssuancePurpose? purpose,
  }) async {
    calls.add('getConfigurationReadiness');
    _throwIfQueryError();
    return _readiness;
  }
}
