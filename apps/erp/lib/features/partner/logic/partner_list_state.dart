import 'package:equatable/equatable.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';

enum PartnerRoleFilter { customer, supplier, both }

enum PartnerUpdatedTimeFilter {
  last7Days(7),
  last30Days(30);

  const PartnerUpdatedTimeFilter(this.days);

  final int days;
}

enum PartnerSortOption {
  updatedAtDesc,
  updatedAtAsc,
  nameAsc,
  nameDesc,
}

sealed class PartnerListState extends Equatable {
  const PartnerListState({
    this.query,
    this.partnerType,
    this.roleFilter,
    this.status,
    this.updatedTimeFilter,
    this.sortOption = PartnerSortOption.updatedAtDesc,
  });

  final String? query;
  final PartnerType? partnerType;
  final PartnerRoleFilter? roleFilter;
  final PartnerStatus? status;
  final PartnerUpdatedTimeFilter? updatedTimeFilter;
  final PartnerSortOption sortOption;

  @override
  List<Object?> get props => [
    query,
    partnerType,
    roleFilter,
    status,
    updatedTimeFilter,
    sortOption,
  ];
}

final class PartnerListInitial extends PartnerListState {
  const PartnerListInitial();
}

final class PartnerListLoading extends PartnerListState {
  const PartnerListLoading({
    required this.items,
    this.isFirstLoad = true,
    super.query,
    super.partnerType,
    super.roleFilter,
    super.status,
    super.updatedTimeFilter,
    super.sortOption = PartnerSortOption.updatedAtDesc,
  });

  final List<PartnerListItemDto> items;
  final bool isFirstLoad;

  @override
  List<Object?> get props => [
    items,
    isFirstLoad,
    ...super.props,
  ];
}

final class PartnerListLoaded extends PartnerListState {
  const PartnerListLoaded({
    required this.items,
    required this.total,
    required this.hasReachedMax,
    this.loadMoreFailed = false,
    this.loadMoreMessage,
    super.query,
    super.partnerType,
    super.roleFilter,
    super.status,
    super.updatedTimeFilter,
    super.sortOption = PartnerSortOption.updatedAtDesc,
  });

  final List<PartnerListItemDto> items;
  final int total;
  final bool hasReachedMax;
  final bool loadMoreFailed;
  final String? loadMoreMessage;

  PartnerListLoaded copyWith({
    bool? loadMoreFailed,
    String? loadMoreMessage,
    bool clearLoadMoreMessage = false,
  }) {
    return PartnerListLoaded(
      items: items,
      total: total,
      hasReachedMax: hasReachedMax,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
      loadMoreMessage: clearLoadMoreMessage ? null : (loadMoreMessage ?? this.loadMoreMessage),
      query: query,
      partnerType: partnerType,
      roleFilter: roleFilter,
      status: status,
      updatedTimeFilter: updatedTimeFilter,
      sortOption: sortOption,
    );
  }

  @override
  List<Object?> get props => [
    items,
    total,
    hasReachedMax,
    loadMoreFailed,
    loadMoreMessage,
    ...super.props,
  ];
}

final class PartnerListError extends PartnerListState {
  const PartnerListError(
    this.message, {
    super.query,
    super.partnerType,
    super.roleFilter,
    super.status,
    super.updatedTimeFilter,
    super.sortOption = PartnerSortOption.updatedAtDesc,
  });

  final String message;

  @override
  List<Object?> get props => [
    message,
    ...super.props,
  ];
}

extension PartnerListStateX on PartnerListState {
  int get activeFilterCount =>
      (partnerType != null ? 1 : 0) +
      (roleFilter != null ? 1 : 0) +
      (status != null ? 1 : 0) +
      (updatedTimeFilter != null ? 1 : 0);

  bool get hasQuery => query != null && query!.isNotEmpty;

  bool get isFiltered => activeFilterCount > 0;
}

final class PartnerFilterSelection extends Equatable {
  const PartnerFilterSelection({
    this.role,
    this.partnerType,
    this.status,
    this.updatedTime,
  });

  factory PartnerFilterSelection.of(PartnerListState s) {
    return PartnerFilterSelection(
      role: s.roleFilter,
      partnerType: s.partnerType,
      status: s.status,
      updatedTime: s.updatedTimeFilter,
    );
  }

  final PartnerRoleFilter? role;
  final PartnerType? partnerType;
  final PartnerStatus? status;
  final PartnerUpdatedTimeFilter? updatedTime;

  int get count =>
      (role != null ? 1 : 0) +
      (partnerType != null ? 1 : 0) +
      (status != null ? 1 : 0) +
      (updatedTime != null ? 1 : 0);

  @override
  List<Object?> get props => [role, partnerType, status, updatedTime];
}
