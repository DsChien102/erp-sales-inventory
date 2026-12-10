import 'package:equatable/equatable.dart';
import 'package:erp/features/catalog/data/models.dart';

class CustomFieldConfigState extends Equatable {
  final bool loaded;
  final bool isLoading;
  final List<CustomFieldGroupConfigDto> groups;
  final String? loadError;
  final bool loadErrorRetryable;
  final String? actionError;
  final bool isSaving;

  const CustomFieldConfigState({
    this.loaded = false,
    this.isLoading = false,
    this.groups = const [],
    this.loadError,
    this.loadErrorRetryable = true,
    this.actionError,
    this.isSaving = false,
  });

  CustomFieldConfigState copyWith({
    bool? loaded,
    bool? isLoading,
    List<CustomFieldGroupConfigDto>? groups,
    String? loadError,
    bool clearLoadError = false,
    bool? loadErrorRetryable,
    String? actionError,
    bool clearActionError = false,
    bool? isSaving,
  }) {
    return CustomFieldConfigState(
      loaded: loaded ?? this.loaded,
      isLoading: isLoading ?? this.isLoading,
      groups: groups ?? this.groups,
      loadError: clearLoadError ? null : (loadError ?? this.loadError),
      loadErrorRetryable: loadErrorRetryable ?? this.loadErrorRetryable,
      actionError: clearActionError ? null : (actionError ?? this.actionError),
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [
    loaded,
    isLoading,
    groups,
    loadError,
    loadErrorRetryable,
    actionError,
    isSaving,
  ];
}
