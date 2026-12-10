import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models.dart';
import '../../../logic/custom_field_config_cubit.dart';
import '../../../logic/custom_field_config_state.dart';
import '../../routing/product_leave_guard.dart';
import '../../routing/product_subroute_page.dart';
import '../../widgets/custom_field_group_deactivate_confirm_sheet.dart';
import '../../widgets/settings/upsert_group_bodies.dart';
import '../../widgets/unsaved_changes_confirm_sheet.dart';

/// SP-16 Tạo / Sửa nhóm thông tin (Q15, Q16, Q32).
class UpsertCustomFieldGroupPage extends StatefulWidget {
  const UpsertCustomFieldGroupPage({
    super.key,
    this.cubit,
    this.initialGroupId,
  });

  final CustomFieldConfigCubit? cubit;
  final String? initialGroupId;

  @override
  State<UpsertCustomFieldGroupPage> createState() => _UpsertCustomFieldGroupPageState();
}

class _UpsertCustomFieldGroupPageState extends State<UpsertCustomFieldGroupPage> {
  final _nameController = TextEditingController();
  String _selectedEmoji = '💊';
  bool _isActive = true;

  String _initialName = '';
  String _initialEmoji = '💊';
  bool _initialIsActive = true;
  bool _seeded = false;
  bool _leaving = false;

  bool get _isCreate => widget.initialGroupId == null;

  bool get _hasChanges =>
      _nameController.text.trim() != _initialName ||
      _selectedEmoji != _initialEmoji ||
      _isActive != _initialIsActive;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onFormChanged);
    final cubit = widget.cubit ?? context.read<CustomFieldConfigCubit>();
    if (cubit.state.loaded) {
      _seedFromState(cubit.state);
    }
    ProductLeaveGuard.register(_confirmLeave);
  }

  void _seedFromState(CustomFieldConfigState state) {
    if (_seeded) return;
    _seeded = true;
    if (!_isCreate) {
      final group = state.groups.where((g) => g.groupId == widget.initialGroupId).firstOrNull;
      if (group != null) {
        _nameController.text = group.name;
        _selectedEmoji = group.iconKey?.isNotEmpty == true ? group.iconKey! : '💊';
        _isActive = group.status == CustomFieldConfigStatus.active;
      }
    }
    _initialName = _nameController.text.trim();
    _initialEmoji = _selectedEmoji;
    _initialIsActive = _isActive;
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    ProductLeaveGuard.unregister(_confirmLeave);
    _nameController.removeListener(_onFormChanged);
    _nameController.dispose();
    super.dispose();
  }

  Future<bool> _confirmLeave() async {
    if (!_hasChanges || _leaving) return true;
    final leave = await UnsavedChangesConfirmSheet.show(context);
    return leave == true;
  }

  Future<void> _handleLeave() async {
    if (await _confirmLeave() && mounted) {
      _leaving = true;
      context.pop();
    }
  }

  Future<void> _handleSave() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      VToast.show(
        context,
        title: 'Lỗi',
        message: 'Tên nhóm không được để trống',
        type: VToastType.danger,
      );
      return;
    }

    final cubit = widget.cubit ?? context.read<CustomFieldConfigCubit>();
    final err = await cubit.upsertGroup(
      groupId: widget.initialGroupId,
      name: name,
      iconKey: _selectedEmoji,
      isActive: _isActive,
    );
    if (!mounted) return;
    if (err == null) {
      _leaving = true;
      VToast.show(
        context,
        title: 'Thành công',
        message: _isCreate ? 'Đã tạo nhóm' : 'Đã cập nhật nhóm',
        type: VToastType.success,
      );
      context.pop();
    } else {
      VToast.show(context, title: 'Lỗi', message: err, type: VToastType.danger);
    }
  }

  Future<void> _handleActiveChanged(
    bool value,
    CustomFieldGroupConfigDto? group,
  ) async {
    if (!value && group != null) {
      final confirmed = await CustomFieldGroupDeactivateConfirmSheet.show(
        context,
        fieldCount: group.fieldCount,
        requiredFieldCount: group.requiredFieldCount,
      );
      if (confirmed == true && mounted) {
        setState(() => _isActive = false);
      }
    } else {
      setState(() => _isActive = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = widget.cubit ?? context.read<CustomFieldConfigCubit>();
    final isDialog = ProductSubrouteScope.maybeOf(context)?.isDialog ?? false;

    return BlocProvider.value(
      value: cubit,
      child: BlocConsumer<CustomFieldConfigCubit, CustomFieldConfigState>(
        listenWhen: (_, cur) => !_seeded && cur.loaded,
        listener: (context, state) {
          setState(() => _seedFromState(state));
        },
        builder: (context, state) {
          if (!state.loaded) {
            return const SizedBox(
              height: 220,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final group = _isCreate
              ? null
              : state.groups.where((g) => g.groupId == widget.initialGroupId).firstOrNull;

          if (!_isCreate && group == null) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Không tìm thấy nhóm'),
                  const SizedBox(height: 16),
                  VButton(
                    label: 'Đóng',
                    variant: VButtonVariant.secondary,
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            );
          }

          return PopScope(
            canPop: !_hasChanges || _leaving,
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop) return;
              await _handleLeave();
            },
            child: isDialog
                ? UpsertGroupWebBody(
                    isCreate: _isCreate,
                    nameController: _nameController,
                    selectedEmoji: _selectedEmoji,
                    onEmojiSelected: (e) => setState(() => _selectedEmoji = e),
                    isActive: _isActive,
                    onActiveChanged: (v) => _handleActiveChanged(v, group),
                    saveEnabled: _hasChanges && !state.isSaving,
                    isSaving: state.isSaving,
                    onCancel: state.isSaving ? null : _handleLeave,
                    onSave: _handleSave,
                  )
                : UpsertGroupMobileBody(
                    isCreate: _isCreate,
                    nameController: _nameController,
                    selectedEmoji: _selectedEmoji,
                    onEmojiSelected: (e) => setState(() => _selectedEmoji = e),
                    isActive: _isActive,
                    onActiveChanged: (v) => _handleActiveChanged(v, group),
                    fieldCount: group?.fieldCount ?? 0,
                    requiredFieldCount: group?.requiredFieldCount ?? 0,
                    saveEnabled: _hasChanges && !state.isSaving,
                    isSaving: state.isSaving,
                    onCancel: state.isSaving ? null : _handleLeave,
                    onSave: _handleSave,
                  ),
          );
        },
      ),
    );
  }
}
