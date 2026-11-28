import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/logic/partner_permissions.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../widgets/list/partner_create_type_sheet.dart';
import '../widgets/list/partner_filter_sheet.dart';
import '../widgets/list/partner_list_narrow.dart';
import '../widgets/list/partner_list_wide.dart';
import '../widgets/partner_no_permission_view.dart';

class PartnerListPage extends StatefulWidget {
  const PartnerListPage({super.key, this.cubit});

  /// Cubit do [PartnerAreaShell] cấp. Có thì trang dùng nó và không đóng;
  /// không có thì trang tự tạo và tự đóng.
  final PartnerListCubit? cubit;

  @override
  State<PartnerListPage> createState() => _PartnerListPageState();
}

class _PartnerListPageState extends State<PartnerListPage> {
  final ScrollController _scrollController = ScrollController();
  late final PartnerListCubit _cubit;
  late final bool _ownsCubit;
  int? _lastTotal;
  bool _loadMoreArmed = true;

  @override
  void initState() {
    super.initState();
    _ownsCubit = widget.cubit == null;
    _cubit =
        widget.cubit ??
        (PartnerListCubit(
          repository: GetIt.instance<PartnerRepository>(),
        )..fetchPartners());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    if (_ownsCubit) _cubit.close();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final nearEnd = pos.pixels >= pos.maxScrollExtent - 200;
    if (!nearEnd) {
      _loadMoreArmed = true;
      return;
    }
    if (_loadMoreArmed) {
      _loadMoreArmed = false;
      _cubit.fetchPartners();
    }
  }

  bool get _canCreate =>
      GetIt.instance<SessionController>().hasPermission(PartnerPermissions.create);

  Future<void> _openCreateFlow() async {
    final partnerType = await showPartnerCreateType(context);
    if (!mounted || partnerType == null) return;

    final createdPartnerId = await context.push<String>(
      '/partner/new',
      extra: partnerType,
    );
    if (!mounted) return;

    // Always refresh when returning from create (success or cancel).
    await _cubit.fetchPartners(isRefresh: true);
    if (!mounted) return;

    if (createdPartnerId != null) {
      if (isWideLayout(context)) {
        context.go('/partner/$createdPartnerId?created=1');
        return;
      }
      await context.push('/partner/$createdPartnerId?created=1');
      if (mounted) {
        await _cubit.fetchPartners(isRefresh: true);
      }
    }
  }

  Future<void> _openPartnerDetail(String partnerId) async {
    if (isWideLayout(context)) {
      context.go('/partner/$partnerId');
      return;
    }
    await context.push<void>('/partner/$partnerId');
  }

  Future<void> _openFilterSheet(PartnerListState state) async {
    final result = await showPartnerFilter(
      context,
      PartnerFilterSelection.of(state),
    );
    if (result != null) {
      _cubit.applySelection(result);
    }
  }

  Future<void> _openSortSheet(PartnerListState state) async {
    final result = await PartnerSortBottomSheet.show(
      context,
      initialSort: state.sortOption,
    );
    if (result != null && result != state.sortOption) {
      _cubit.applyFilters(sortOption: result);
    }
  }

  void _onRoleSelected(PartnerRoleFilter? role) {
    if (role == null) {
      _cubit.applyFilters(clearRole: true);
    } else {
      _cubit.applyFilters(roleFilter: role);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canView = GetIt.instance<SessionController>().hasPermission(PartnerPermissions.view);
    if (!canView) return const PartnerNoPermissionView();

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<PartnerListCubit, PartnerListState>(
        listener: (context, state) {
          if (state is PartnerListLoaded && state.loadMoreFailed) {
            final detail = state.loadMoreMessage;
            VToast.show(
              context,
              title: 'Không tải thêm được',
              // VToast chỉ hiện `message` (title dùng cho trình đọc màn hình) nên câu
              // hiển thị phải tự mang ý "Không tải thêm được".
              message: detail != null && detail.isNotEmpty
                  ? 'Không tải thêm được: $detail'
                  : 'Không tải thêm được',
              type: VToastType.danger,
            );
            _cubit.clearLoadMoreFailure();
          }
        },
        builder: (context, state) {
          if (state is PartnerListLoaded) {
            _lastTotal = state.total;
          }
          final total = state is PartnerListLoaded ? state.total : (_lastTotal ?? 0);
          final wide = isWideLayout(context);

          return Scaffold(
            key: const Key('wgt_e01_u02_fr01_02'),
            resizeToAvoidBottomInset: false,
            body: wide
                ? PartnerListWide(
                    state: state,
                    total: total,
                    canCreate: _canCreate,
                    scrollController: _scrollController,
                    onSearch: _cubit.searchByKeyword,
                    onOpenFilter: () => _openFilterSheet(state),
                    onRole: _onRoleSelected,
                    onSort: (option) {
                      if (option != state.sortOption) {
                        _cubit.applyFilters(sortOption: option);
                      }
                    },
                    onRemoveFilter: _cubit.removeFilter,
                    onOpen: _openPartnerDetail,
                    onCreate: _openCreateFlow,
                    onRetry: () => _cubit.fetchPartners(isRefresh: true),
                    onClearQuery: () => _cubit.searchByKeyword(''),
                    onClearFilters: _cubit.clearFilters,
                  )
                : PartnerListNarrow(
                    state: state,
                    total: total,
                    canCreate: _canCreate,
                    scrollController: _scrollController,
                    onSearch: _cubit.searchByKeyword,
                    onOpenFilter: () => _openFilterSheet(state),
                    onRole: _onRoleSelected,
                    onOpenSort: () => _openSortSheet(state),
                    onOpen: _openPartnerDetail,
                    onCreate: _openCreateFlow,
                    onRetry: () => _cubit.fetchPartners(isRefresh: true),
                    onClearQuery: () => _cubit.searchByKeyword(''),
                    onClearFilters: _cubit.clearFilters,
                    onRefresh: () => _cubit.fetchPartners(isRefresh: true),
                  ),
          );
        },
      ),
    );
  }
}
