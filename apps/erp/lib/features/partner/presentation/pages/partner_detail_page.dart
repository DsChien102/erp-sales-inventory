import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/core/router/shell_navigation.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/logic/partner_rules.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../shared/partner_narrow_bar.dart';
import '../shared/partner_web_crumb_header.dart';
import '../widgets/partner_detail_add_contact_flow.dart';
import '../widgets/partner_detail_soft_delete_flow.dart';

class PartnerDetailPage extends StatefulWidget {
  const PartnerDetailPage({
    super.key,
    required this.partnerId,
    required this.repository,
    this.showCreateSuccessToast = false,
    this.showTransformSuccessToast = false,
    this.onMutated,
    this.customerSection,
    this.supplierSections,
  });

  final String partnerId;
  final PartnerRepository repository;
  final bool showCreateSuccessToast;
  final bool showTransformSuccessToast;

  /// Gọi sau mỗi thao tác đổi dữ liệu đang hiện ở danh sách (sửa, chuyển đổi,
  /// ngừng / kích hoạt, xoá).
  final VoidCallback? onMutated;

  /// Khối Công nợ cho khách hàng (Theme 6, gắn qua router).
  final Widget Function(BuildContext context, PartnerDetailDto dto, ProfileBlockLayout layout)?
  customerSection;

  /// Các khối bổ sung cho nhà cung cấp (Theme 7, gắn qua router).
  final List<Widget> Function(
    BuildContext context,
    PartnerDetailDto dto,
    ProfileBlockLayout layout,
  )?
  supplierSections;

  @override
  State<PartnerDetailPage> createState() => _PartnerDetailPageState();
}

class _PartnerDetailPageState extends State<PartnerDetailPage> {
  late final PartnerDetailCubit _cubit;
  late final PartnerStatusCubit _statusCubit;
  final GlobalKey<ScaffoldMessengerState> _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final GlobalKey _scaffoldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _cubit = PartnerDetailCubit(repository: widget.repository)..loadDetail(widget.partnerId);
    _statusCubit = PartnerStatusCubit(repository: widget.repository);

    if (widget.showCreateSuccessToast || widget.showTransformSuccessToast) {
      _scheduleEntryToast(transform: widget.showTransformSuccessToast);
    }
  }

  @override
  void didUpdateWidget(covariant PartnerDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.showTransformSuccessToast && widget.showTransformSuccessToast) {
      _scheduleEntryToast(transform: true);
    } else if (!oldWidget.showCreateSuccessToast && widget.showCreateSuccessToast) {
      _scheduleEntryToast(transform: false);
    }
  }

  void _scheduleEntryToast({required bool transform}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (transform) {
        showPartnerTransformSuccessToast(
          context,
          messenger: _messengerKey.currentState,
          areaKey: _scaffoldKey,
        );
      } else {
        showPartnerCreateSuccessToast(
          context,
          messenger: _messengerKey.currentState,
          areaKey: _scaffoldKey,
        );
      }
    });
  }

  @override
  void dispose() {
    _cubit.close();
    _statusCubit.close();
    super.dispose();
  }

  void _goBackToList() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/partner');
    }
  }

  Future<void> _openEdit(String partnerId) async {
    final detailState = _cubit.state;
    final partnerType = detailState is PartnerDetailLoaded ? detailState.dto.partnerType : null;
    final updated = await context.push<bool>(
      '/partner/$partnerId/edit',
      extra: partnerType,
    );
    if (updated != true || !mounted) return;
    widget.onMutated?.call();
    await _cubit.refresh(widget.partnerId);
    if (!mounted) return;
    showPartnerUpdateSuccessToast(
      context,
      messenger: _messengerKey.currentState,
      areaKey: _scaffoldKey,
    );
  }

  Future<void> _openContacts(String partnerId) async {
    await context.push('/partner/$partnerId/contacts');
    if (!mounted) return;
    widget.onMutated?.call();
    await _cubit.refresh(widget.partnerId);
  }

  Future<void> _openHistory(PartnerDetailDto dto) async {
    await context.push('/partner/${dto.partnerId}/history', extra: dto.displayName);
  }

  Future<void> _showActionSheet(BuildContext pageContext, PartnerDetailDto dto) async {
    final action = await showPartnerActionsSheet(pageContext, dto);
    if (action == null || !pageContext.mounted) return;
    await _handleAction(pageContext, dto, action);
  }

  void _showAddMethodSheet(
    BuildContext context, {
    List<String> excludePersonPartnerIds = const [],
    AddContactMethod? method,
  }) {
    runPartnerDetailAddContactFlow(
      context: context,
      partnerId: widget.partnerId,
      repository: widget.repository,
      excludePersonPartnerIds: excludePersonPartnerIds,
      organizationName: switch (_cubit.state) {
        PartnerDetailLoaded(:final dto) => dto.displayName,
        _ => null,
      },
      method: method,
      messenger: _messengerKey.currentState,
      areaKey: _scaffoldKey,
      onReload: () {
        widget.onMutated?.call();
        return _cubit.refresh(widget.partnerId);
      },
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    PartnerDetailDto dto,
    PartnerDetailAction action,
  ) async {
    final wide = isWideLayout(context);
    switch (action) {
      case PartnerDetailAction.transform:
        await _handleTransform(context, dto);
      case PartnerDetailAction.toggleStatus:
        if (dto.status == PartnerStatus.active) {
          final reason = wide
              ? await showPartnerDeactivateDialog(
                  context,
                  primaryOf: dto.primaryContactOrganizationName,
                )
              : await showPartnerStatusConfirmSheet(
                  context,
                  kind: PartnerStatusConfirmKind.deactivate,
                  primaryOf: dto.primaryContactOrganizationName,
                );
          if (reason == null || !context.mounted) return;
          await _statusCubit.deactivate(
            partnerId: dto.partnerId,
            expectedVersion: dto.expectedVersion,
            reason: reason.isEmpty ? null : reason,
          );
        } else {
          final confirmed = wide
              ? await showPartnerReactivateDialog(context)
              : (await showPartnerStatusConfirmSheet(
                      context,
                      kind: PartnerStatusConfirmKind.reactivate,
                    )) !=
                    null;
          if (!confirmed || !context.mounted) return;
          await _statusCubit.reactivate(
            partnerId: dto.partnerId,
            expectedVersion: dto.expectedVersion,
          );
        }
      case PartnerDetailAction.delete:
        if (await _handlePrimaryContactDeleteBlock(context, dto)) return;
        if (!context.mounted) return;
        final result = await runPartnerDetailSoftDeleteFlow(
          context: context,
          repository: widget.repository,
          statusCubit: _statusCubit,
          dto: dto,
          messenger: _messengerKey.currentState,
          areaKey: _scaffoldKey,
        );
        if (result == PartnerSoftDeleteFlowResult.openDeactivate && context.mounted) {
          await _handleAction(context, dto, PartnerDetailAction.toggleStatus);
        }
    }
  }

  Future<void> _handleTransform(BuildContext context, PartnerDetailDto dto) async {
    if (dto.primaryContactOrganizationId != null) {
      final orgName = dto.primaryContactOrganizationName ?? 'một tổ chức';
      final action = isWideLayout(context)
          ? await showPartnerTransformPrimaryBlockedDialog(context, organizationName: orgName)
          : await showPartnerTransformPrimaryContactBlockedSheet(
              context,
              organizationName: orgName,
            );
      if (context.mounted &&
          action == PartnerTransformPrimaryContactBlockedAction.viewOrganization) {
        await _openOrganization(context, dto.primaryContactOrganizationId!);
      }
      return;
    }

    final result = await context.push<Object?>(
      '/partner/${dto.partnerId}/transform',
      extra: dto,
    );
    if (!context.mounted) return;
    if (result == true) {
      widget.onMutated?.call();
      await _cubit.refresh(widget.partnerId);
      if (!mounted) return;
      showPartnerTransformSuccessToast(
        this.context,
        messenger: _messengerKey.currentState,
        areaKey: _scaffoldKey,
      );
    }
  }

  Future<void> _openOrganization(BuildContext context, String organizationId) async {
    if (isWideLayout(context)) {
      context.go('/partner/$organizationId');
      return;
    }
    await openShellLocation(context, '/partner/$organizationId');
  }

  Future<bool> _handlePrimaryContactDeleteBlock(
    BuildContext context,
    PartnerDetailDto dto,
  ) async {
    final organizationId = dto.primaryContactOrganizationId;
    if (organizationId == null) return false;

    final orgName = dto.primaryContactOrganizationName ?? 'một tổ chức';
    final action = isWideLayout(context)
        ? await showPartnerDeletePrimaryBlockedDialog(context, organizationName: orgName)
        : await showPartnerDeletePrimaryContactBlockedSheet(
            context,
            organizationName: orgName,
          );
    if (context.mounted && action == PartnerDeletePrimaryContactBlockedAction.viewOrganization) {
      await _openOrganization(context, organizationId);
    }
    return true;
  }

  void _onStatusSubmitChanged(BuildContext context, PartnerStatusSubmitState state) {
    if (state.status == PartnerStatusSubmitStatus.success) {
      if (state.successMessage == PartnerStatusCubit.softDeleteSuccessMessage) {
        _statusCubit.clearFeedback();
        final outerMessenger = ScaffoldMessenger.maybeOf(context);
        widget.onMutated?.call();
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/partner');
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (outerMessenger != null && outerMessenger.mounted) {
            showPartnerSoftDeleteSuccessToast(
              outerMessenger.context,
              messenger: outerMessenger,
            );
          }
        });
        return;
      }
      if (state.successMessage == PartnerStatusCubit.deactivateSuccessMessage) {
        showPartnerDeactivateSuccessToast(
          context,
          messenger: _messengerKey.currentState,
          areaKey: _scaffoldKey,
        );
      } else if (state.successMessage == PartnerStatusCubit.reactivateSuccessMessage) {
        showPartnerReactivateSuccessToast(
          context,
          messenger: _messengerKey.currentState,
          areaKey: _scaffoldKey,
        );
      }
      _statusCubit.clearFeedback();
      widget.onMutated?.call();
      _cubit.refresh(widget.partnerId);
      return;
    }
    if (state.status == PartnerStatusSubmitStatus.failure && state.generalError != null) {
      showPartnerToast(
        context,
        title: 'Không thành công',
        message: state.generalError!,
        type: VToastType.danger,
        messenger: _messengerKey.currentState,
        areaKey: _scaffoldKey,
      );
      _statusCubit.clearFeedback();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final wide = isWideLayout(context);
    final layout = wide ? ProfileBlockLayout.wide : ProfileBlockLayout.narrow;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _cubit),
        BlocProvider.value(value: _statusCubit),
      ],
      child: BlocListener<PartnerStatusCubit, PartnerStatusSubmitState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusSubmitChanged,
        child: ScaffoldMessenger(
          key: _messengerKey,
          child: BlocBuilder<PartnerDetailCubit, PartnerDetailState>(
            builder: (context, state) {
              final loaded = state is PartnerDetailLoaded ? state.dto : null;
              final showFooter = !wide && loaded != null && !loaded.isSystem;

              return Scaffold(
                key: _scaffoldKey,
                backgroundColor: colors.background,
                appBar: wide
                    ? null
                    : PartnerNarrowBar(title: 'Hồ sơ KH & NCC', onBack: _goBackToList),
                bottomNavigationBar: showFooter
                    ? PartnerDetailFooter(
                        canEdit: loaded.availableActions.contains(
                          PartnerAvailableAction.update,
                        ),
                        showActions: partnerDetailActionsFor(loaded).isNotEmpty,
                        onEdit: () => _openEdit(loaded.partnerId),
                        onActions: () => _showActionSheet(context, loaded),
                      )
                    : null,
                body: KeyedSubtree(
                  key: const Key('wgt_e01_u04_fr01_01'),
                  child: _buildBody(context, state, layout, wide),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    PartnerDetailState state,
    ProfileBlockLayout layout,
    bool wide,
  ) {
    if (state is PartnerDetailLoading || state is PartnerDetailInitial) {
      return PartnerDetailSkeleton(layout: layout, onBack: _goBackToList);
    }

    if (state is PartnerDetailError) {
      final errorWidget = Center(child: _buildErrorState(state));
      if (!wide) return errorWidget;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PartnerWebCrumbHeader(
            crumb: 'KH & NCC',
            current: 'Hồ sơ KH & NCC',
            onCrumb: _goBackToList,
            title: const SizedBox.shrink(),
          ),
          Expanded(child: errorWidget),
        ],
      );
    }

    if (state is PartnerDetailLoaded) {
      final dto = state.dto;
      if (wide) {
        return PartnerDetailWide(
          dto: dto,
          onBack: _goBackToList,
          onOpenHistory: () => _openHistory(dto),
          onEdit: () => _openEdit(dto.partnerId),
          onOpenContacts: () => _openContacts(dto.partnerId),
          onAddContact: (method) => _showAddMethodSheet(
            context,
            excludePersonPartnerIds: dto.contacts.map((c) => c.personPartnerId).toList(),
            method: method,
          ),
          actionsMenuBuilder: (ctx) => PartnerActionsMenu(
            dto: dto,
            onSelected: (action) => _handleAction(ctx, dto, action),
          ),
          customerSection: widget.customerSection,
          supplierSections: widget.supplierSections,
        );
      }

      return PartnerDetailNarrow(
        dto: dto,
        onRefresh: () => _cubit.refresh(widget.partnerId),
        onEdit: () => _openEdit(dto.partnerId),
        onOpenContacts: () => _openContacts(dto.partnerId),
        onOpenHistory: () => _openHistory(dto),
        onAddContact: (method) => _showAddMethodSheet(
          context,
          excludePersonPartnerIds: dto.contacts.map((c) => c.personPartnerId).toList(),
          method: method,
        ),
        customerSection: widget.customerSection,
        supplierSections: widget.supplierSections,
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildErrorState(PartnerDetailError state) {
    if (state.isNoPermission) {
      return PartnerDetailErrorState(
        icon: VIcons.lock,
        title: 'Không có quyền xem hồ sơ',
        description: 'Bạn không có quyền truy cập hồ sơ\nKhách hàng & Nhà cung cấp.',
        actionLabel: 'Quay lại',
        onActionPressed: _goBackToList,
      );
    }
    if (state.isNotFound) {
      return PartnerDetailErrorState(
        icon: VIcons.search,
        title: state.isContactOnly ? 'Không phải hồ sơ đối tác' : 'Không tìm thấy hồ sơ',
        description: state.isContactOnly
            ? 'Người liên hệ chỉ quản lý trong hồ sơ tổ chức.\nKhông mở như hồ sơ cá nhân độc lập.'
            : 'Hồ sơ có thể đã bị xóa hoặc không tồn tại\nhoặc bạn không có quyền xem.',
        actionLabel: 'Quay lại',
        onActionPressed: _goBackToList,
      );
    }
    return PartnerDetailErrorState(
      icon: VIcons.cloudOff,
      title: 'Không tải được hồ sơ',
      description: 'Vui lòng kiểm tra kết nối internet hoặc thử lại sau.',
      actionLabel: 'Thử lại',
      onActionPressed: () => _cubit.loadDetail(widget.partnerId),
    );
  }
}
