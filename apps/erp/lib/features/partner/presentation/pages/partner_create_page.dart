import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/presentation.dart';

/// Shared create / edit page for partner profile (SG-02).
class PartnerCreatePage extends StatelessWidget {
  const PartnerCreatePage({
    super.key,
    required this.partnerType,
    required this.repository,
    required this.onCreated,
    required this.onOpenExisting,
    this.onExit,
  }) : partnerId = null,
       onUpdated = null;

  const PartnerCreatePage.edit({
    super.key,
    required this.partnerId,
    this.partnerType,
    required this.repository,
    required this.onUpdated,
    required this.onOpenExisting,
    this.onExit,
  }) : onCreated = null;

  final PartnerType? partnerType;
  final String? partnerId;
  final PartnerRepository repository;
  final ValueChanged<String>? onCreated;
  final ValueChanged<String>? onUpdated;
  final ValueChanged<String> onOpenExisting;

  /// Rời màn khi không còn trang nào bên dưới để `pop` (mở thẳng URL trên web):
  /// router đưa về danh sách / hồ sơ (R2).
  final VoidCallback? onExit;

  bool get _isEdit => partnerId != null;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        if (_isEdit) {
          return PartnerCreateCubit.edit(
            partnerId: partnerId!,
            repository: repository,
          )..loadForEdit();
        }
        return PartnerCreateCubit(
          partnerType: partnerType ?? PartnerType.person,
          repository: repository,
        );
      },
      child: _PartnerFormView(
        isEdit: _isEdit,
        fallbackPartnerType: partnerType,
        onCreated: onCreated,
        onUpdated: onUpdated,
        onOpenExisting: onOpenExisting,
        onExit: onExit,
      ),
    );
  }
}

class _PartnerFormView extends StatefulWidget {
  const _PartnerFormView({
    required this.isEdit,
    required this.fallbackPartnerType,
    required this.onCreated,
    required this.onUpdated,
    required this.onOpenExisting,
    required this.onExit,
  });

  final bool isEdit;
  final PartnerType? fallbackPartnerType;
  final ValueChanged<String>? onCreated;
  final ValueChanged<String>? onUpdated;
  final ValueChanged<String> onOpenExisting;
  final VoidCallback? onExit;

  @override
  State<_PartnerFormView> createState() => _PartnerFormViewState();
}

class _PartnerFormViewState extends State<_PartnerFormView> {
  bool _allowPop = false;
  bool _leaveDialogOpen = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PartnerCreateCubit>().state;
    final titleType = state.isLoading ? widget.fallbackPartnerType : state.partnerType;
    final title = widget.isEdit
        ? switch (titleType) {
            PartnerType.person => 'Chỉnh sửa cá nhân',
            PartnerType.organization => 'Chỉnh sửa tổ chức',
            null => 'Chỉnh sửa KH & NCC',
          }
        : (titleType == PartnerType.organization ? 'Tạo tổ chức' : 'Tạo cá nhân');

    return BlocListener<PartnerCreateCubit, PartnerCreateState>(
      listenWhen: (previous, current) =>
          previous.status != current.status && current.status == PartnerCreateStatus.success,
      listener: (context, state) {
        final partnerId = state.createdPartnerId;
        if (partnerId == null) return;
        if (widget.isEdit) {
          widget.onUpdated?.call(partnerId);
        } else {
          widget.onCreated?.call(partnerId);
        }
      },
      child: PopScope<Object?>(
        canPop: _allowPop || !state.isDirty,
        onPopInvokedWithResult: (didPop, _) {
          FocusManager.instance.primaryFocus?.unfocus();
          if (!didPop) _requestLeave();
        },
        child: Scaffold(
          key: Key(widget.isEdit ? 'wgt_e01_u03_fr01_01' : 'wgt_e01_u02_fr02_01'),
          body: PartnerCreateForm(
            title: title,
            onCancel: _requestLeave,
            onOpenExisting: widget.onOpenExisting,
          ),
        ),
      ),
    );
  }

  Future<void> _requestLeave() async {
    final state = context.read<PartnerCreateCubit>().state;
    if (!state.isDirty) {
      _exit();
      return;
    }
    if (_leaveDialogOpen) return;
    _leaveDialogOpen = true;
    await showPartnerLeaveFormDialog(
      context: context,
      onLeave: () {
        setState(() => _allowPop = true);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _exit();
        });
      },
    );
    if (mounted) _leaveDialogOpen = false;
  }

  void _exit() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      widget.onExit?.call();
    }
  }
}
