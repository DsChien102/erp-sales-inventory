import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/partner_create_cubit.dart';
import '../../logic/partner_create_form_validator.dart';
import '../../logic/partner_create_state.dart';
import 'form/partner_duplicate_dialog.dart';
import 'form/partner_form_fields.dart';
import 'form/partner_form_narrow.dart';
import 'form/partner_form_wide.dart';

/// Form tạo / sửa hồ sơ KH & NCC (PT-05): một trang, hai khung iPhone / Web.
class PartnerCreateForm extends StatefulWidget {
  const PartnerCreateForm({
    super.key,
    required this.title,
    required this.onCancel,
    required this.onOpenExisting,
  });

  final String title;
  final VoidCallback onCancel;
  final ValueChanged<String> onOpenExisting;

  @override
  State<PartnerCreateForm> createState() => _PartnerCreateFormState();
}

class _PartnerCreateFormState extends State<PartnerCreateForm> {
  final _scrollController = ScrollController();
  late final PartnerFormControllers _controllers;
  bool _duplicateSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _controllers = PartnerFormControllers(
      initial: context.read<PartnerCreateCubit>().state,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _controllers.dispose();
    super.dispose();
  }

  void _onSubmit() {
    final cubit = context.read<PartnerCreateCubit>();
    final errors = PartnerCreateFormValidator.validateAll(cubit.state);
    cubit.submit();
    if (errors.isNotEmpty) {
      final firstKey = PartnerCreateFormValidator.firstErrorField(errors);
      if (firstKey != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _controllers.scrollToAndFocus(firstKey);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<PartnerCreateCubit, PartnerCreateState>(
          listenWhen: (previous, current) =>
              previous.isLoading && !current.isLoading && current.isEditMode,
          listener: (context, state) => _controllers.hydrate(state),
        ),
        BlocListener<PartnerCreateCubit, PartnerCreateState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == PartnerCreateStatus.duplicate,
          listener: (context, state) => _showDuplicate(context, state),
        ),
      ],
      child: BlocBuilder<PartnerCreateCubit, PartnerCreateState>(
        builder: (context, state) {
          final cubit = context.read<PartnerCreateCubit>();
          final title = widget.title;

          if (isWideLayout(context)) {
            return PartnerFormWide(
              title: title,
              state: state,
              cubit: cubit,
              controllers: _controllers,
              scrollController: _scrollController,
              onCancel: widget.onCancel,
              onSubmit: _onSubmit,
            );
          }

          return PartnerFormNarrow(
            title: title,
            state: state,
            cubit: cubit,
            controllers: _controllers,
            scrollController: _scrollController,
            onCancel: widget.onCancel,
            onSubmit: _onSubmit,
          );
        },
      ),
    );
  }

  Future<void> _showDuplicate(
    BuildContext context,
    PartnerCreateState state,
  ) async {
    if (_duplicateSheetOpen) return;
    _duplicateSheetOpen = true;
    final cubit = context.read<PartnerCreateCubit>();
    final level = state.duplicateLevel;
    if (level == null || state.duplicateMatches.isEmpty) {
      _duplicateSheetOpen = false;
      return;
    }

    final isPerson = state.partnerType == PartnerType.person;
    final mine = PartnerDuplicateInput(
      isPerson: isPerson,
      name: isPerson ? state.fullName : state.organizationName,
      phone: state.phone,
      email: state.email,
    );

    await showPartnerDuplicate(
      context: context,
      level: level,
      matches: state.duplicateMatches,
      mine: mine,
      onBack: cubit.dismissDuplicate,
      onOpen: widget.onOpenExisting,
      onContinue: level == PartnerDuplicateMatchLevel.possible
          ? cubit.confirmPossibleDuplicate
          : null,
    );
    // Đóng bằng X / Esc / chạm nền (không qua nút nào): bỏ trạng thái trùng như
    // "Quay lại". "Tiếp tục tạo mới" đã chuyển sang submitting nên không bị đụng.
    if (!cubit.isClosed) cubit.dismissDuplicate();
    if (mounted) {
      _duplicateSheetOpen = false;
    }
  }
}
