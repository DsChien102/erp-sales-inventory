import 'package:equatable/equatable.dart';

import '../data/models/partner_models.dart';

final class PartnerContactSelectState extends Equatable {
  const PartnerContactSelectState({
    this.items = const [],
    this.selectedIds = const {},
    this.isLoading = false,
    this.errorMessage,
    this.query = '',
  });

  final List<PartnerListItemDto> items;
  final Set<String> selectedIds;
  final bool isLoading;
  final String? errorMessage;
  final String query;

  PartnerContactSelectState copyWith({
    List<PartnerListItemDto>? items,
    Set<String>? selectedIds,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? query,
  }) {
    return PartnerContactSelectState(
      items: items ?? this.items,
      selectedIds: selectedIds ?? this.selectedIds,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      query: query ?? this.query,
    );
  }

  @override
  List<Object?> get props => [items, selectedIds, isLoading, errorMessage, query];
}
