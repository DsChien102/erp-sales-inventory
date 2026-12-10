import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models.dart';
import '../../../logic/custom_field_config_cubit.dart';
import '../../../logic/custom_field_config_state.dart';
import '../../../logic/product_settings_view.dart';
import '../../routing/product_leave_guard.dart';
import '../../routing/product_subroute_page.dart';
import '../../widgets/custom_field_deactivate_confirm_sheet.dart';
import '../../widgets/settings/upsert_field_bodies.dart';
import '../../widgets/unsaved_changes_confirm_sheet.dart';

/// SP-17 Tạo / Cấu hình trường thông tin (Q17, Q18, Q19, Q32).
class UpsertCustomFieldPage extends StatefulWidget {
  const UpsertCustomFieldPage({
    super.key,
    required this.groupId,
    this.cubit,
    this.initialFieldId,
  });

  final String groupId;
  final CustomFieldConfigCubit? cubit;
  final String? initialFieldId;

  @override
  State<UpsertCustomFieldPage> createState() => _UpsertCustomFieldPageState();
}

class _UpsertCustomFieldPageState extends State<UpsertCustomFieldPage> {
  final _nameController = TextEditingController();
  final _groupController = TextEditingController();
  CustomFieldType _fieldType = CustomFieldType.text;
  bool _isRequired = false;
  bool _displayOnList = false;
  bool _isSearchable = false;
  bool _isFilterable = false;
  bool _isActive = true;
  bool _hasProductValues = false;

  final List<OptionDraft> _options = [];
  final List<CustomFieldSelectOptionDto> _inactiveOptions = [];

  String _initialName = '';
  CustomFieldType _initialFieldType = CustomFieldType.text;
  bool _initialIsRequired = false;
  bool _initialDisplayOnList = false;
  bool _initialIsSearchable = false;
  bool _initialIsFilterable = false;
  bool _initialIsActive = true;
  List<({String? id, String label})> _initialOptions = const [];

  bool _seeded = false;
  bool _leaving = false;
  int _nextDraftKey = 0;

  bool get _isCreate => widget.initialFieldId == null;

  bool get _hasChanges {
    if (_nameController.text.trim() != _initialName) return true;
    if (_fieldType != _initialFieldType) return true;
    if (_isRequired != _initialIsRequired) return true;
    if (_displayOnList != _initialDisplayOnList) return true;
    if (_isSearchable != _initialIsSearchable) return true;
    if (_isFilterable != _initialIsFilterable) return true;
    if (_isActive != _initialIsActive) return true;
    if (_options.length != _initialOptions.length) return true;
    for (var i = 0; i < _options.length; i++) {
      final opt = _options[i];
      final initial = _initialOptions[i];
      if (opt.id != initial.id) return true;
      if (opt.controller.text.trim() != initial.label) return true;
    }
    return false;
  }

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
    final group = state.groups.where((g) => g.groupId == widget.groupId).firstOrNull;
    if (group != null) {
      _groupController.text = group.name;
    }
    if (!_isCreate && group != null) {
      final field = group.fields.where((f) => f.fieldId == widget.initialFieldId).firstOrNull;
      if (field != null) {
        _nameController.text = field.name;
        _fieldType = field.fieldType;
        _isRequired = field.isRequired;
        _displayOnList = field.displayOnList;
        _isSearchable = field.isSearchable && fieldSupportsSearch(field.fieldType);
        _isFilterable = field.isFilterable && fieldSupportsFilter(field.fieldType);
        _isActive = field.status == CustomFieldConfigStatus.active;
        _hasProductValues = field.hasProductValues;

        final sortedOpts = List<CustomFieldSelectOptionDto>.from(field.options)
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        for (final opt in sortedOpts) {
          if (!opt.isActive) {
            _inactiveOptions.add(opt);
            continue;
          }
          final c = TextEditingController(text: opt.label);
          c.addListener(_onFormChanged);
          _options.add(
            OptionDraft(
              keyId: 'opt-${_nextDraftKey++}',
              id: opt.optionId,
              controller: c,
              focusNode: FocusNode(),
            ),
          );
        }
      }
    }
    _initialName = _nameController.text.trim();
    _initialFieldType = _fieldType;
    _initialIsRequired = _isRequired;
    _initialDisplayOnList = _displayOnList;
    _initialIsSearchable = _isSearchable;
    _initialIsFilterable = _isFilterable;
    _initialIsActive = _isActive;
    _initialOptions = [
      for (final opt in _options) (id: opt.id, label: opt.controller.text.trim()),
    ];
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    ProductLeaveGuard.unregister(_confirmLeave);
    _nameController.removeListener(_onFormChanged);
    _nameController.dispose();
    _groupController.dispose();
    for (final opt in _options) {
      opt.controller.removeListener(_onFormChanged);
      opt.controller.dispose();
      opt.focusNode?.dispose();
    }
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

  void _handleFieldTypeChanged(CustomFieldType? nextType) {
    if (nextType == null || nextType == _fieldType) return;
    setState(() {
      _fieldType = nextType;
      if (!fieldSupportsSearch(nextType)) {
        _isSearchable = false;
      }
      if (!fieldSupportsFilter(nextType)) {
        _isFilterable = false;
      }
    });
  }

  Future<void> _handleRequiredChanged(bool value) async {
    if (value) {
      await showVConfirmDialog(
        context: context,
        title: 'Bật bắt buộc cho trường',
        message:
            'Sản phẩm chưa điền trường này sẽ chuyển sang "Thiếu dữ liệu". Dữ liệu hiện có không bị xoá.',
        cancelLabel: 'Hủy',
        actionLabel: 'Xác nhận',
        onAction: () => setState(() => _isRequired = true),
      );
    } else {
      setState(() => _isRequired = false);
    }
  }

  Future<void> _handleActiveChanged(bool value) async {
    if (!value) {
      final confirmed = await CustomFieldDeactivateConfirmSheet.show(context);
      if (confirmed == true && mounted) {
        setState(() => _isActive = false);
      }
    } else {
      setState(() => _isActive = true);
    }
  }

  void _addOption() {
    final c = TextEditingController();
    c.addListener(_onFormChanged);
    final fn = FocusNode();
    setState(() {
      _options.add(
        OptionDraft(
          keyId: 'new-${_nextDraftKey++}',
          id: null,
          controller: c,
          focusNode: fn,
        ),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && fn.canRequestFocus) {
        fn.requestFocus();
      }
    });
  }

  void _removeOption(int index) {
    final removed = _options.removeAt(index);
    removed.controller.removeListener(_onFormChanged);
    removed.controller.dispose();
    removed.focusNode?.dispose();
    setState(() {});
  }

  /// `newIndex` đã trừ dòng bị nhấc (onReorderItem).
  void _reorderOptions(int oldIndex, int newIndex) {
    if (newIndex == oldIndex) return;
    setState(() {
      final moved = _options.removeAt(oldIndex);
      _options.insert(newIndex, moved);
    });
  }

  Future<void> _handleSave() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      VToast.show(
        context,
        title: 'Lỗi',
        message: 'Tên trường không được để trống',
        type: VToastType.danger,
      );
      return;
    }

    final builtOptions = <CustomFieldSelectOptionDto>[];
    if (_fieldType == CustomFieldType.singleSelect) {
      if (_options.isEmpty) {
        VToast.show(
          context,
          title: 'Lỗi',
          message: 'Cần có ít nhất 1 tùy chọn',
          type: VToastType.danger,
        );
        return;
      }
      for (var i = 0; i < _options.length; i++) {
        final opt = _options[i];
        final label = opt.controller.text.trim();
        if (label.isEmpty) {
          VToast.show(
            context,
            title: 'Lỗi',
            message: 'Tên tùy chọn không được để trống',
            type: VToastType.danger,
          );
          return;
        }
        builtOptions.add(
          CustomFieldSelectOptionDto(
            optionId: opt.id ?? '',
            label: label,
            sortOrder: i,
            isActive: true,
          ),
        );
      }
      // Giữ các tuỳ chọn đã bị tắt ẩn trước đó để không bị xoá mất trên server (Q19).
      for (final inactive in _inactiveOptions) {
        builtOptions.add(inactive);
      }
    }

    final cubit = widget.cubit ?? context.read<CustomFieldConfigCubit>();
    final err = await cubit.upsertField(
      fieldId: widget.initialFieldId,
      groupId: widget.groupId,
      name: name,
      fieldType: _fieldType,
      options: builtOptions,
      isRequired: _isRequired,
      displayOnList: _displayOnList,
      isSearchable: _isSearchable && fieldSupportsSearch(_fieldType),
      isFilterable: _isFilterable && fieldSupportsFilter(_fieldType),
      isActive: _isActive,
    );

    if (!mounted) return;
    if (err == null) {
      _leaving = true;
      VToast.show(
        context,
        title: 'Thành công',
        message: _isCreate ? 'Đã tạo trường' : 'Đã cập nhật trường',
        type: VToastType.success,
      );
      context.pop();
    } else {
      VToast.show(context, title: 'Lỗi', message: err, type: VToastType.danger);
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
              height: 240,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final group = state.groups.where((g) => g.groupId == widget.groupId).firstOrNull;
          if (group == null) {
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
                ? UpsertFieldWebBody(
                    isCreate: _isCreate,
                    groupName: group.name,
                    groupController: _groupController,
                    nameController: _nameController,
                    fieldType: _fieldType,
                    hasProductValues: _hasProductValues,
                    onFieldTypeChanged: _handleFieldTypeChanged,
                    options: _options,
                    onAddOption: _addOption,
                    onRemoveOption: _removeOption,
                    onReorderOptions: _reorderOptions,
                    isRequired: _isRequired,
                    isSearchable: _isSearchable,
                    isFilterable: _isFilterable,
                    displayOnList: _displayOnList,
                    isActive: _isActive,
                    onRequiredChanged: _handleRequiredChanged,
                    onSearchableChanged: (v) => setState(() => _isSearchable = v),
                    onFilterableChanged: (v) => setState(() => _isFilterable = v),
                    onDisplayOnListChanged: (v) => setState(() => _displayOnList = v),
                    onActiveChanged: _handleActiveChanged,
                    saveEnabled: _hasChanges && !state.isSaving,
                    isSaving: state.isSaving,
                    onCancel: state.isSaving ? null : _handleLeave,
                    onSave: _handleSave,
                  )
                : UpsertFieldMobileBody(
                    isCreate: _isCreate,
                    groupName: group.name,
                    groupEmoji: group.iconKey,
                    nameController: _nameController,
                    fieldType: _fieldType,
                    hasProductValues: _hasProductValues,
                    onFieldTypeChanged: _handleFieldTypeChanged,
                    options: _options,
                    onAddOption: _addOption,
                    onRemoveOption: _removeOption,
                    onReorderOptions: _reorderOptions,
                    isRequired: _isRequired,
                    isSearchable: _isSearchable,
                    isFilterable: _isFilterable,
                    displayOnList: _displayOnList,
                    isActive: _isActive,
                    onRequiredChanged: _handleRequiredChanged,
                    onSearchableChanged: (v) => setState(() => _isSearchable = v),
                    onFilterableChanged: (v) => setState(() => _isFilterable = v),
                    onDisplayOnListChanged: (v) => setState(() => _displayOnList = v),
                    onActiveChanged: _handleActiveChanged,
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
