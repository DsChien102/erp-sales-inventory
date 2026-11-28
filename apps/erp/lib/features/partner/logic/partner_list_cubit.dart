import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../data/models/partner_enums.dart';
import '../data/models/partner_list_item.dart';
import '../data/partner_repository.dart';
import 'partner_list_state.dart';

final class PartnerListCubit extends Cubit<PartnerListState> {
  PartnerListCubit({required PartnerRepository repository})
    : _repository = repository,
      super(const PartnerListInitial());

  final PartnerRepository _repository;

  static const int pageSize = 20;

  int? _nextPage;
  String? _query;
  PartnerListLoaded? _lastLoaded;

  /// Tăng mỗi lần tải lại từ đầu (tìm, lọc, sắp xếp, làm mới). Kết quả của lời gọi
  /// thuộc phiên cũ (vd. nạp thêm trang 2 còn đang chạy khi người dùng gõ tìm) bị bỏ.
  int _generation = 0;

  Future<void> fetchPartners({bool isRefresh = false, String? query}) async {
    if (isClosed) return;
    final currentState = state;
    if (!isRefresh && currentState is PartnerListLoading) {
      return;
    }
    if (!isRefresh && currentState is PartnerListLoaded && currentState.hasReachedMax) {
      return;
    }

    final generation = isRefresh ? ++_generation : _generation;

    if (currentState is PartnerListLoaded && !isRefresh) {
      _lastLoaded = currentState;
    } else if (isRefresh) {
      _lastLoaded = null;
    }

    try {
      if (query != null) {
        _query = query.trim().isEmpty ? null : query.trim();
      }
      if (isRefresh) {
        _nextPage = 1;
      }

      final currentItems = switch (currentState) {
        PartnerListLoaded(:final items) when !isRefresh => items,
        PartnerListLoading(:final items) when !isRefresh => items,
        _ => <PartnerListItemDto>[],
      };

      emit(
        PartnerListLoading(
          items: isRefresh ? const [] : currentItems,
          isFirstLoad: isRefresh || currentItems.isEmpty,
          query: _query,
          partnerType: currentState.partnerType,
          roleFilter: currentState.roleFilter,
          status: currentState.status,
          updatedTimeFilter: currentState.updatedTimeFilter,
          sortOption: currentState.sortOption,
        ),
      );

      final page = _nextPage ?? 1;

      // Map Role Filter to query param
      PartnerRoleType? apiRole;
      if (currentState.roleFilter == PartnerRoleFilter.customer) {
        apiRole = PartnerRoleType.customer;
      } else if (currentState.roleFilter == PartnerRoleFilter.supplier) {
        apiRole = PartnerRoleType.supplier;
      }

      // Map Sort Option
      String sortParam = 'updated_at_desc';
      switch (currentState.sortOption) {
        case PartnerSortOption.updatedAtDesc:
          sortParam = 'updated_at_desc';
          break;
        case PartnerSortOption.updatedAtAsc:
          sortParam = 'updated_at_asc';
          break;
        case PartnerSortOption.nameAsc:
          sortParam = 'display_name_asc';
          break;
        case PartnerSortOption.nameDesc:
          sortParam = 'display_name_desc';
          break;
      }

      final result = await _repository.search(
        query: _query,
        partnerType: currentState.partnerType,
        role: apiRole,
        requireBothRoles: currentState.roleFilter == PartnerRoleFilter.both,
        requireAnyRole: true,
        status: currentState.status,
        updatedWithinDays: currentState.updatedTimeFilter?.days,
        page: page,
        limit: pageSize,
        sort: sortParam,
      );
      if (isClosed || generation != _generation) return;

      final pageItems = result.items.where((item) => item.roles.isNotEmpty).toList(growable: false);
      final newItems = isRefresh ? pageItems : [...currentItems, ...pageItems];
      final hasReachedMax = result.items.length < pageSize || result.items.isEmpty;
      _nextPage = hasReachedMax ? null : page + 1;

      final loaded = PartnerListLoaded(
        items: newItems,
        total: result.total,
        hasReachedMax: hasReachedMax,
        query: _query,
        partnerType: currentState.partnerType,
        roleFilter: currentState.roleFilter,
        status: currentState.status,
        updatedTimeFilter: currentState.updatedTimeFilter,
        sortOption: currentState.sortOption,
      );
      _lastLoaded = loaded;
      emit(loaded);
    } catch (error) {
      if (isClosed || generation != _generation) return;
      final userMessage = AppException.from(error).userMessage();
      final last = _lastLoaded;
      if (!isRefresh && last != null && last.items.isNotEmpty) {
        emit(last.copyWith(loadMoreFailed: true, loadMoreMessage: userMessage));
        return;
      }
      emit(
        PartnerListError(
          userMessage,
          query: state.query,
          partnerType: state.partnerType,
          roleFilter: state.roleFilter,
          status: state.status,
          updatedTimeFilter: state.updatedTimeFilter,
          sortOption: state.sortOption,
        ),
      );
    }
  }

  void clearLoadMoreFailure() {
    final current = state;
    if (current is PartnerListLoaded && current.loadMoreFailed) {
      final cleared = current.copyWith(loadMoreFailed: false, clearLoadMoreMessage: true);
      _lastLoaded = cleared;
      emit(cleared);
    }
  }

  void searchByKeyword(String keyword) {
    fetchPartners(isRefresh: true, query: keyword);
  }

  void applySelection(PartnerFilterSelection sel) {
    applyFilters(
      roleFilter: sel.role,
      partnerType: sel.partnerType,
      status: sel.status,
      updatedTimeFilter: sel.updatedTime,
      clearRole: sel.role == null,
      clearType: sel.partnerType == null,
      clearStatus: sel.status == null,
      clearUpdatedTime: sel.updatedTime == null,
    );
  }

  void applyFilters({
    PartnerType? partnerType,
    PartnerRoleFilter? roleFilter,
    PartnerStatus? status,
    PartnerUpdatedTimeFilter? updatedTimeFilter,
    PartnerSortOption? sortOption,
    bool clearType = false,
    bool clearRole = false,
    bool clearStatus = false,
    bool clearUpdatedTime = false,
  }) {
    _lastLoaded = null;
    emit(
      PartnerListLoading(
        items: const [],
        isFirstLoad: true,
        query: _query,
        partnerType: clearType ? null : (partnerType ?? state.partnerType),
        roleFilter: clearRole ? null : (roleFilter ?? state.roleFilter),
        status: clearStatus ? null : (status ?? state.status),
        updatedTimeFilter: clearUpdatedTime ? null : (updatedTimeFilter ?? state.updatedTimeFilter),
        sortOption: sortOption ?? state.sortOption,
      ),
    );
    fetchPartners(isRefresh: true);
  }

  void clearFilters() {
    _lastLoaded = null;
    emit(
      PartnerListLoading(
        items: const [],
        isFirstLoad: true,
        query: _query,
        partnerType: null,
        roleFilter: null,
        status: null,
        updatedTimeFilter: null,
        sortOption: state.sortOption,
      ),
    );
    fetchPartners(isRefresh: true);
  }

  void removeFilter(String filterType) {
    bool clearType = filterType == 'partnerType';
    bool clearRole = filterType == 'roleFilter';
    bool clearStatus = filterType == 'status';
    bool clearUpdatedTime = filterType == 'updatedTime';

    applyFilters(
      partnerType: clearType ? null : state.partnerType,
      roleFilter: clearRole ? null : state.roleFilter,
      status: clearStatus ? null : state.status,
      updatedTimeFilter: clearUpdatedTime ? null : state.updatedTimeFilter,
      sortOption: state.sortOption,
      clearType: clearType,
      clearRole: clearRole,
      clearStatus: clearStatus,
      clearUpdatedTime: clearUpdatedTime,
    );
  }
}
