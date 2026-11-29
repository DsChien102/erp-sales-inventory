import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/partner_models.dart';
import '../data/partner_repository.dart';
import 'partner_contact_select_state.dart';
import 'partner_error_messages.dart';

/// Cubit chọn nhiều cá nhân có sẵn để thêm làm người liên hệ (PT-10, Q16).
final class PartnerContactSelectCubit extends Cubit<PartnerContactSelectState> {
  PartnerContactSelectCubit({
    required PartnerRepository repository,
    List<String> excludePersonPartnerIds = const [],
  }) : _repository = repository,
       _excludeIds = excludePersonPartnerIds.toSet(),
       super(const PartnerContactSelectState());

  final PartnerRepository _repository;
  final Set<String> _excludeIds;

  /// Số thứ tự lần tải gần nhất: kết quả của lần tìm cũ về muộn thì bỏ qua.
  int _requestSeq = 0;

  static const _loadFallback = 'Không tải được danh sách cá nhân. Vui lòng thử lại.';

  Future<void> load([String? query]) async {
    final normalized = (query ?? state.query).trim();
    final seq = ++_requestSeq;
    emit(
      state.copyWith(
        isLoading: true,
        clearError: true,
        query: normalized,
      ),
    );

    try {
      final result = await _repository.search(
        query: normalized.isNotEmpty ? normalized : null,
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        limit: 30,
        page: 1,
      );
      if (isClosed || seq != _requestSeq) return;
      final filtered = result.items
          .where((item) => !_excludeIds.contains(item.partnerId))
          .toList(growable: false);
      final visibleIds = filtered.map((e) => e.partnerId).toSet();
      final nextSelected = state.selectedIds.where(visibleIds.contains).toSet();

      emit(
        state.copyWith(
          items: filtered,
          selectedIds: nextSelected,
          isLoading: false,
        ),
      );
    } catch (e) {
      if (isClosed || seq != _requestSeq) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: partnerErrorMessage(e, fallback: _loadFallback),
        ),
      );
    }
  }

  Future<void> retry() => load(state.query);

  void toggle(String partnerId) {
    final next = Set<String>.from(state.selectedIds);
    if (!next.add(partnerId)) {
      next.remove(partnerId);
    }
    emit(state.copyWith(selectedIds: next));
  }
}
