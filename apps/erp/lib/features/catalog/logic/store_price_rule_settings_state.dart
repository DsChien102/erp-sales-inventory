import 'package:equatable/equatable.dart';
import 'package:erp/features/catalog/data/models.dart';

enum StoreRuleLoadStatus { initial, loading, loaded, failure }

class StorePriceRuleSettingsState extends Equatable {
  const StorePriceRuleSettingsState({
    this.status = StoreRuleLoadStatus.initial,
    this.rule,
    this.loadError,
    this.loadErrorRetryable = true,
    this.isSaving = false,
  });

  final StoreRuleLoadStatus status;
  final StorePriceRuleDto? rule;
  final String? loadError;
  final bool loadErrorRetryable;
  final bool isSaving;

  StorePriceRuleSettingsState copyWith({
    StoreRuleLoadStatus? status,
    StorePriceRuleDto? rule,
    bool clearRule = false,
    String? loadError,
    bool clearLoadError = false,
    bool? loadErrorRetryable,
    bool? isSaving,
  }) {
    return StorePriceRuleSettingsState(
      status: status ?? this.status,
      rule: clearRule ? null : (rule ?? this.rule),
      loadError: clearLoadError ? null : (loadError ?? this.loadError),
      loadErrorRetryable: loadErrorRetryable ?? this.loadErrorRetryable,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [
    status,
    rule,
    loadError,
    loadErrorRetryable,
    isSaving,
  ];
}
