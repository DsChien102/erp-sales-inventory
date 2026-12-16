import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_rules.dart';

enum StockPolicyStatus {
  loading,
  ready,
  loadError,
  conflict,
}

enum ThresholdFilter {
  all,
  unset,
}

sealed class FailedSaveAction {
  const FailedSaveAction();
}

class FailedNearExpirySave extends FailedSaveAction {
  const FailedNearExpirySave();
}

class FailedExpiryDefaultSave extends FailedSaveAction {
  final int? days;

  const FailedExpiryDefaultSave(this.days);
}

class FailedExpiryOverrideSave extends FailedSaveAction {
  final String productId;
  final int? days;

  const FailedExpiryOverrideSave({
    required this.productId,
    required this.days,
  });
}

class FailedSingleSave extends FailedSaveAction {
  final String productId;
  final String threshold;
  final String target;

  const FailedSingleSave({
    required this.productId,
    required this.threshold,
    required this.target,
  });
}

class ExpiryDraft {
  final String defaultDays;

  const ExpiryDraft({
    this.defaultDays = '',
  });

  ExpiryDraft copyWith({
    String? defaultDays,
  }) {
    return ExpiryDraft(
      defaultDays: defaultDays ?? this.defaultDays,
    );
  }
}

class StockPolicyState {
  final StockPolicyStatus status;
  final StockPolicySnapshot? snapshot;
  final ExpiryDraft expiryDraft;
  final ThresholdFilter filter;
  final bool saving;
  final AppException? saveError;
  final int? savedRevision;
  final FailedSaveAction? lastFailedSave;

  const StockPolicyState({
    this.status = StockPolicyStatus.loading,
    this.snapshot,
    this.expiryDraft = const ExpiryDraft(),
    this.filter = ThresholdFilter.all,
    this.saving = false,
    this.saveError,
    this.savedRevision,
    this.lastFailedSave,
  });

  bool get expiryDirty {
    if (snapshot == null) return false;
    final savedDefaultDays = snapshot!.nearExpiryDays?.toString() ?? '';
    return expiryDraft.defaultDays.trim() != savedDefaultDays.trim();
  }

  bool get expiryHasError => defaultDaysError(expiryDraft.defaultDays) != null;

  bool get hasUnsavedChanges => expiryDirty;

  /// Q4: bỏ phân vai trò, chỉ chỉ-xem khi xung đột phiên bản.
  bool get readOnly => status == StockPolicyStatus.conflict;

  StockPolicyState copyWith({
    StockPolicyStatus? status,
    StockPolicySnapshot? snapshot,
    ExpiryDraft? expiryDraft,
    ThresholdFilter? filter,
    bool? saving,
    AppException? saveError,
    bool clearSaveError = false,
    int? savedRevision,
    bool clearSavedRevision = false,
    FailedSaveAction? lastFailedSave,
  }) {
    return StockPolicyState(
      status: status ?? this.status,
      snapshot: snapshot ?? this.snapshot,
      expiryDraft: expiryDraft ?? this.expiryDraft,
      filter: filter ?? this.filter,
      saving: saving ?? this.saving,
      saveError: clearSaveError ? null : (saveError ?? this.saveError),
      savedRevision: clearSavedRevision ? null : (savedRevision ?? this.savedRevision),
      lastFailedSave: clearSaveError ? null : (lastFailedSave ?? this.lastFailedSave),
    );
  }
}
