import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/product_settings_view.dart';
import '../../widgets/pcc/product_form_dialog.dart';
import '../../widgets/product_form_bottom_bar.dart';

/// Một dòng tuỳ chọn đang soạn trên UI (Q17, Q19).
/// [id] là `null` cho tuỳ chọn mới thêm (chỉ gửi UUID thật lên RPC).
class OptionDraft {
  OptionDraft({
    required this.keyId,
    this.id,
    required this.controller,
    this.focusNode,
  });

  final String keyId;
  final String? id;
  final TextEditingController controller;
  final FocusNode? focusNode;
}

const _fieldTypeOrder = <CustomFieldType>[
  CustomFieldType.text,
  CustomFieldType.number,
  CustomFieldType.singleSelect,
  CustomFieldType.date,
  CustomFieldType.boolean,
];

/// Trình chỉnh sửa danh sách tuỳ chọn (kéo đổi thứ tự, thêm, xoá) dùng chung web & iPhone (Q19).
class FieldOptionsEditor extends StatelessWidget {
  const FieldOptionsEditor({
    super.key,
    required this.options,
    required this.onAdd,
    required this.onRemove,
    required this.onReorder,
    this.isMobile = false,
  });

  final List<OptionDraft> options;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final void Function(int oldIndex, int newIndex) onReorder;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tùy chọn',
              style: isMobile
                  ? VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textSecondary,
                    )
                  : VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
            ),
            TextButton.icon(
              key: const Key('btn_add_option'),
              onPressed: onAdd,
              icon: VIcon(icon: VIcons.add, size: 16, color: colors.textBrand),
              label: Text(
                'Thêm',
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textBrand,
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: colors.textBrand,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (options.isNotEmpty)
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: options.length,
            onReorderItem: onReorder,
            itemBuilder: (context, index) {
              final opt = options[index];
              return Padding(
                key: Key('option_row_$index'),
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    ReorderableDragStartListener(
                      index: index,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: VIcon(
                          icon: VIcons.gripVertical,
                          size: 16,
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: VTextField(
                        controller: opt.controller,
                        focusNode: opt.focusNode,
                        hintText: 'Nhập tên tùy chọn',
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Xoá',
                      icon: VIcon(
                        icon: VIcons.delete,
                        size: 18,
                        color: colors.danger,
                      ),
                      onPressed: () => onRemove(index),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Nhóm chip THUỘC TÍNH trên web (Q17, Q18).
class FieldPropertyChips extends StatelessWidget {
  const FieldPropertyChips({
    super.key,
    required this.fieldType,
    required this.isRequired,
    required this.isSearchable,
    required this.isFilterable,
    required this.displayOnList,
    required this.onRequiredChanged,
    required this.onSearchableChanged,
    required this.onFilterableChanged,
    required this.onDisplayOnListChanged,
  });

  final CustomFieldType fieldType;
  final bool isRequired;
  final bool isSearchable;
  final bool isFilterable;
  final bool displayOnList;
  final ValueChanged<bool> onRequiredChanged;
  final ValueChanged<bool> onSearchableChanged;
  final ValueChanged<bool> onFilterableChanged;
  final ValueChanged<bool> onDisplayOnListChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final items =
        <
          ({
            String key,
            String label,
            bool value,
            ValueChanged<bool> onChanged,
          })
        >[
          (
            key: 'required',
            label: 'Bắt buộc',
            value: isRequired,
            onChanged: onRequiredChanged,
          ),
          if (fieldSupportsSearch(fieldType))
            (
              key: 'searchable',
              label: 'Cho phép tìm kiếm',
              value: isSearchable,
              onChanged: onSearchableChanged,
            ),
          if (fieldSupportsFilter(fieldType))
            (
              key: 'filterable',
              label: 'Cho phép lọc',
              value: isFilterable,
              onChanged: onFilterableChanged,
            ),
          (
            key: 'displayOnList',
            label: 'Hiện ở danh sách',
            value: displayOnList,
            onChanged: onDisplayOnListChanged,
          ),
        ];

    final notes = items
        .where((it) => it.value)
        .map((it) => customFieldPropertyDescription(it.key))
        .where((s) => s.isNotEmpty)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'THUỘC TÍNH',
          style: VTypography.bodySmall.copyWith(
            height: 20 / 13,
            fontWeight: FontWeight.w700,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in items)
              _PropChip(
                chipKey: Key('prop_${item.key == 'displayOnList' ? 'list' : item.key}'),
                label: item.label,
                selected: item.value,
                onTap: () => item.onChanged(!item.value),
              ),
          ],
        ),
        if (notes.isNotEmpty) ...[
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final note in notes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      '• $note',
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PropChip extends StatelessWidget {
  const _PropChip({
    required this.chipKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key chipKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      toggled: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: chipKey,
          borderRadius: BorderRadius.circular(VRadius.pill),
          onTap: onTap,
          child: Container(
            height: 36,
            padding: const EdgeInsets.fromLTRB(10, 0, 14, 0),
            decoration: BoxDecoration(
              color: selected ? colors.surfaceBrand : colors.surface,
              border: Border.all(
                color: selected ? colors.borderBrand : colors.borderStrong,
              ),
              borderRadius: BorderRadius.circular(VRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                VIcon(
                  icon: selected ? VIcons.check : VIcons.add,
                  size: 16,
                  color: selected ? colors.textBrand : colors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: selected ? colors.textBrand : colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Thân hộp thoại Tạo / Sửa trường trên web (Q17, Q18, Q32).
class UpsertFieldWebBody extends StatelessWidget {
  const UpsertFieldWebBody({
    super.key,
    required this.isCreate,
    required this.groupName,
    required this.groupController,
    required this.nameController,
    required this.fieldType,
    required this.hasProductValues,
    required this.onFieldTypeChanged,
    required this.options,
    required this.onAddOption,
    required this.onRemoveOption,
    required this.onReorderOptions,
    required this.isRequired,
    required this.isSearchable,
    required this.isFilterable,
    required this.displayOnList,
    required this.isActive,
    required this.onRequiredChanged,
    required this.onSearchableChanged,
    required this.onFilterableChanged,
    required this.onDisplayOnListChanged,
    required this.onActiveChanged,
    required this.saveEnabled,
    required this.isSaving,
    required this.onCancel,
    required this.onSave,
  });

  final bool isCreate;
  final String groupName;
  final TextEditingController groupController;
  final TextEditingController nameController;
  final CustomFieldType fieldType;
  final bool hasProductValues;
  final ValueChanged<CustomFieldType?> onFieldTypeChanged;
  final List<OptionDraft> options;
  final VoidCallback onAddOption;
  final ValueChanged<int> onRemoveOption;
  final void Function(int oldIndex, int newIndex) onReorderOptions;
  final bool isRequired;
  final bool isSearchable;
  final bool isFilterable;
  final bool displayOnList;
  final bool isActive;
  final ValueChanged<bool> onRequiredChanged;
  final ValueChanged<bool> onSearchableChanged;
  final ValueChanged<bool> onFilterableChanged;
  final ValueChanged<bool> onDisplayOnListChanged;
  final ValueChanged<bool> onActiveChanged;
  final bool saveEnabled;
  final bool isSaving;
  final VoidCallback? onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return ProductFormDialog(
      title: isCreate ? 'Tạo trường thông tin' : 'Cấu hình trường',
      subtitle: groupName,
      groups: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            VField(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const VFieldLabel('Tên trường', isRequired: true),
                  const SizedBox(height: 6),
                  VTextField(
                    controller: nameController,
                    hintText: 'Nhập tên trường',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            VField(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const VFieldLabel('Kiểu dữ liệu', isRequired: true),
                  const SizedBox(height: 6),
                  VSelect<CustomFieldType>(
                    value: fieldType,
                    enabled: !hasProductValues,
                    items: _fieldTypeOrder
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(customFieldTypeLabel(t)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: onFieldTypeChanged,
                  ),
                ],
              ),
            ),
            if (hasProductValues || !isCreate) ...[
              const SizedBox(height: 8),
              Text(
                hasProductValues
                    ? 'Không đổi được kiểu dữ liệu do đã có dữ liệu.'
                    : 'Thay đổi kiểu dữ liệu có thể ảnh hưởng đến tương thích dữ liệu cũ.',
                style: VTypography.bodySmall.copyWith(color: colors.warning),
              ),
            ],
            const SizedBox(height: 16),
            VField(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const VFieldLabel('Nhóm'),
                  const SizedBox(height: 6),
                  VTextField(
                    controller: groupController,
                    enabled: false,
                  ),
                ],
              ),
            ),
            if (fieldType == CustomFieldType.singleSelect) ...[
              const SizedBox(height: 24),
              FieldOptionsEditor(
                options: options,
                onAdd: onAddOption,
                onRemove: onRemoveOption,
                onReorder: onReorderOptions,
              ),
            ],
            const SizedBox(height: 24),
            FieldPropertyChips(
              fieldType: fieldType,
              isRequired: isRequired,
              isSearchable: isSearchable,
              isFilterable: isFilterable,
              displayOnList: displayOnList,
              onRequiredChanged: onRequiredChanged,
              onSearchableChanged: onSearchableChanged,
              onFilterableChanged: onFilterableChanged,
              onDisplayOnListChanged: onDisplayOnListChanged,
            ),
            if (!isCreate) ...[
              const SizedBox(height: 24),
              Text(
                'TRẠNG THÁI',
                style: VTypography.bodySmall.copyWith(
                  height: 20 / 13,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(VRadius.card),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Đang dùng',
                      style: VTypography.bodyDefault.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    VSwitch(
                      value: isActive,
                      onChanged: onActiveChanged,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
      footer: ProductFormDialogFooter(
        onCancel: onCancel,
        onSave: onSave,
        saveEnabled: saveEnabled,
        isLoading: isSaving,
      ),
    );
  }
}

/// Trang Tạo / Sửa trường trên iPhone (Q17, Q18, Q32).
class UpsertFieldMobileBody extends StatelessWidget {
  const UpsertFieldMobileBody({
    super.key,
    required this.isCreate,
    required this.groupName,
    required this.groupEmoji,
    required this.nameController,
    required this.fieldType,
    required this.hasProductValues,
    required this.onFieldTypeChanged,
    required this.options,
    required this.onAddOption,
    required this.onRemoveOption,
    required this.onReorderOptions,
    required this.isRequired,
    required this.isSearchable,
    required this.isFilterable,
    required this.displayOnList,
    required this.isActive,
    required this.onRequiredChanged,
    required this.onSearchableChanged,
    required this.onFilterableChanged,
    required this.onDisplayOnListChanged,
    required this.onActiveChanged,
    required this.saveEnabled,
    required this.isSaving,
    required this.onCancel,
    required this.onSave,
  });

  final bool isCreate;
  final String groupName;
  final String? groupEmoji;
  final TextEditingController nameController;
  final CustomFieldType fieldType;
  final bool hasProductValues;
  final ValueChanged<CustomFieldType> onFieldTypeChanged;
  final List<OptionDraft> options;
  final VoidCallback onAddOption;
  final ValueChanged<int> onRemoveOption;
  final void Function(int oldIndex, int newIndex) onReorderOptions;
  final bool isRequired;
  final bool isSearchable;
  final bool isFilterable;
  final bool displayOnList;
  final bool isActive;
  final ValueChanged<bool> onRequiredChanged;
  final ValueChanged<bool> onSearchableChanged;
  final ValueChanged<bool> onFilterableChanged;
  final ValueChanged<bool> onDisplayOnListChanged;
  final ValueChanged<bool> onActiveChanged;
  final bool saveEnabled;
  final bool isSaving;
  final VoidCallback? onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final groupLabel = '${groupEmoji?.isNotEmpty == true ? '$groupEmoji ' : ''}$groupName';

    final propRows =
        <
          ({
            String key,
            String title,
            String subtitle,
            bool value,
            ValueChanged<bool> onChanged,
          })
        >[
          (
            key: 'required',
            title: 'Bắt buộc',
            subtitle: customFieldPropertyDescription('required'),
            value: isRequired,
            onChanged: onRequiredChanged,
          ),
          if (fieldSupportsSearch(fieldType))
            (
              key: 'searchable',
              title: 'Cho phép tìm kiếm',
              subtitle: customFieldPropertyDescription('searchable'),
              value: isSearchable,
              onChanged: onSearchableChanged,
            ),
          if (fieldSupportsFilter(fieldType))
            (
              key: 'filterable',
              title: 'Cho phép lọc',
              subtitle: customFieldPropertyDescription('filterable'),
              value: isFilterable,
              onChanged: onFilterableChanged,
            ),
          (
            key: 'list',
            title: 'Hiện ở danh sách',
            subtitle: customFieldPropertyDescription('displayOnList'),
            value: displayOnList,
            onChanged: onDisplayOnListChanged,
          ),
        ];

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: VPageScaffold(
        title: isCreate ? 'Tạo trường thông tin' : 'Cấu hình trường',
        showBackButton: false,
        leading: hidesBackButton(context) ? null : IconButton(
          icon: VIcon(icon: VIcons.arrowBack, color: colors.textPrimary),
          onPressed: onCancel,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: Text.rich(
                TextSpan(
                  style: VTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                  children: [
                    const TextSpan(text: 'Trong nhóm '),
                    TextSpan(
                      text: groupLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            VField(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const VFieldLabel('Tên trường', isRequired: true),
                  const SizedBox(height: 6),
                  VTextField(
                    controller: nameController,
                    hintText: 'Nhập tên trường',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _sectionLabel('Kiểu dữ liệu', colors),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 72,
              ),
              itemCount: _fieldTypeOrder.length,
              itemBuilder: (context, index) {
                final t = _fieldTypeOrder[index];
                final selected = t == fieldType;
                return _MobileTypeTile(
                  type: t,
                  selected: selected,
                  locked: hasProductValues,
                  onTap: hasProductValues ? null : () => onFieldTypeChanged(t),
                );
              },
            ),
            if (hasProductValues || !isCreate) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VIcon(
                      icon: hasProductValues ? VIcons.lock : VIcons.info,
                      size: 15,
                      color: colors.warning,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        hasProductValues
                            ? 'Không đổi được kiểu dữ liệu do đã có dữ liệu.'
                            : 'Đổi kiểu dữ liệu có thể ảnh hưởng dữ liệu đã nhập.',
                        style: VTypography.caption.copyWith(
                          height: 17 / 12,
                          color: colors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (fieldType == CustomFieldType.singleSelect) ...[
              const SizedBox(height: 20),
              FieldOptionsEditor(
                options: options,
                onAdd: onAddOption,
                onRemove: onRemoveOption,
                onReorder: onReorderOptions,
                isMobile: true,
              ),
            ],
            const SizedBox(height: 20),
            _sectionLabel('Thuộc tính', colors),
            const SizedBox(height: 8),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(VRadius.card),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < propRows.length; i++)
                    Container(
                      constraints: const BoxConstraints(minHeight: 56),
                      decoration: BoxDecoration(
                        border: i > 0
                            ? Border(
                                top: BorderSide(color: colors.borderDefault),
                              )
                            : null,
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  propRows[i].title,
                                  style: TextStyle(
                                    fontSize: 15, // t2.css:1474
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  propRows[i].subtitle,
                                  style: VTypography.caption.copyWith(
                                    height: 17 / 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          VSwitch(
                            key: Key('prop_${propRows[i].key}'),
                            value: propRows[i].value,
                            onChanged: propRows[i].onChanged,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (!isCreate) ...[
              const SizedBox(height: 20),
              _sectionLabel('Trạng thái', colors),
              const SizedBox(height: 8),
              Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(VRadius.card),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Đang dùng',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    VSwitch(
                      value: isActive,
                      onChanged: onActiveChanged,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
        bottomBar: ProductFormBottomBar(
          onCancel: onCancel,
          isLoading: isSaving,
          saveEnabled: saveEnabled,
          onSave: onSave,
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, VColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        text,
        style: VTypography.bodySmall.copyWith(
          fontWeight: FontWeight.w700,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

class _MobileTypeTile extends StatelessWidget {
  const _MobileTypeTile({
    required this.type,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  final CustomFieldType type;
  final bool selected;
  final bool locked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final Color bg;
    final Color borderColor;
    final double borderWidth;
    final Color textColor;
    final Color symbolColor;

    if (locked) {
      bg = selected ? VColors.neutral50 : colors.surface;
      borderColor = selected ? colors.borderStrong : colors.borderDefault;
      borderWidth = 1;
      textColor = colors.textPrimary;
      symbolColor = colors.textSecondary;
    } else if (selected) {
      bg = colors.surfaceBrand;
      borderColor = colors.primary;
      borderWidth = 2;
      textColor = colors.textBrand;
      symbolColor = colors.textBrand;
    } else {
      bg = colors.surface;
      borderColor = colors.borderDefault;
      borderWidth = 1;
      textColor = colors.textPrimary;
      symbolColor = colors.textSecondary;
    }

    return Opacity(
      opacity: (locked && !selected) ? 0.5 : 1.0,
      child: InkWell(
        key: Key('field_type_${type.name}'),
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: borderColor, width: borderWidth),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                customFieldTypeSymbol(type),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: symbolColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                customFieldTypeLabel(type),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
