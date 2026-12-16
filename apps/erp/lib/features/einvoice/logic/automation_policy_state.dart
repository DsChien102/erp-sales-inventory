import 'package:equatable/equatable.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/configuration_query_failure.dart';
import 'package:erp/features/einvoice/logic/einvoice_settings_view.dart';

sealed class AutomationPolicyState extends Equatable {
  const AutomationPolicyState();

  @override
  List<Object?> get props => [];
}

final class AutomationPolicyInitial extends AutomationPolicyState {
  const AutomationPolicyInitial();
}

final class AutomationPolicyLoading extends AutomationPolicyState {
  const AutomationPolicyLoading();
}

final class AutomationPolicyLoaded extends AutomationPolicyState {
  const AutomationPolicyLoaded({
    required this.policy,
    required this.autoIssueEnabled,
    required this.autoSendEnabled,
    this.isSubmitting = false,
    this.isReady = true,
    this.completeSection = EInvoiceSettingsSection.connection,
  });

  final AutomationPolicyDto policy;
  final bool autoIssueEnabled;
  final bool autoSendEnabled;
  final bool isSubmitting;
  final bool isReady;
  final EInvoiceSettingsSection completeSection;

  bool get isDirty =>
      autoIssueEnabled != policy.autoIssueEnabled ||
      autoSendEnabled != policy.autoSendEnabled;

  /// Khoá bật mới "Tự động phát hành" khi chưa sẵn sàng và cờ đã lưu đang tắt (FR-04).
  bool get issueLocked => !isReady && !policy.autoIssueEnabled;

  AutomationPolicyLoaded copyWith({
    AutomationPolicyDto? policy,
    bool? autoIssueEnabled,
    bool? autoSendEnabled,
    bool? isSubmitting,
    bool? isReady,
    EInvoiceSettingsSection? completeSection,
  }) {
    return AutomationPolicyLoaded(
      policy: policy ?? this.policy,
      autoIssueEnabled: autoIssueEnabled ?? this.autoIssueEnabled,
      autoSendEnabled: autoSendEnabled ?? this.autoSendEnabled,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isReady: isReady ?? this.isReady,
      completeSection: completeSection ?? this.completeSection,
    );
  }

  @override
  List<Object?> get props => [
        policy.policyVersion,
        policy.autoIssueEnabled,
        policy.autoSendEnabled,
        autoIssueEnabled,
        autoSendEnabled,
        isSubmitting,
        isReady,
        completeSection,
      ];
}

final class AutomationPolicyError extends AutomationPolicyState {
  const AutomationPolicyError(this.failure);

  final ConfigurationQueryFailure failure;

  @override
  List<Object?> get props => [failure];
}
