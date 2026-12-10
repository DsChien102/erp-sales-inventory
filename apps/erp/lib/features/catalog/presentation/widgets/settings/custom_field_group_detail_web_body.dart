import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models.dart';
import '../../../logic/custom_field_config_cubit.dart';
import '../../../logic/custom_field_config_state.dart';
import '../../../logic/product_settings_view.dart';
import '../../pages/settings/product_settings_area_shell.dart';
import 'settings_widgets.dart';

/// SP-16 Chi tiết nhóm trường thông tin trên web (Q12).
class CustomFieldGroupDetailWebBody extends StatelessWidget {
  const CustomFieldGroupDetailWebBody({
    super.key,
    required this.groupId,
  });

  final String groupId;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final compact = ProductSettingsLayout.isCompact(context);
    final horizontalPad = compact ? 24.0 : 32.0;

    return BlocBuilder<CustomFieldConfigCubit, CustomFieldConfigState>(
      builder: (context, state) {
        if (!state.loaded && state.isLoading) {
          return SettingsStateBody.loading();
        }
        if (!state.loaded && state.loadError != null) {
          return SettingsStateBody.error(
            message: state.loadError!,
            canRetry: state.loadErrorRetryable,
            onRetry: () => context.read<CustomFieldConfigCubit>().loadGroups(),
          );
        }

        final group = state.groups.where((g) => g.groupId == groupId).firstOrNull;

        if (group == null) {
          return ListView(
            padding: EdgeInsets.fromLTRB(horizontalPad, 24, horizontalPad, 32),
            children: [
              _Breadcrumb(
                onTap: () => context.go('/more/product-settings/custom-fields'),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'Không tìm thấy nhóm',
                  style: VTypography.bodyDefault.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          );
        }

        final isGroupActive = group.status == CustomFieldConfigStatus.active;
        final fields = orderedForDisplay(
          group.fields,
          isActive: (f) => f.status == CustomFieldConfigStatus.active,
          sortOrder: (f) => f.sortOrder,
        );

        return ListView(
          // Lề trên 24 − 8 (`.t2gd-crumb { margin: -8px 0 8px -8px }`, t2.css:1006).
          padding: EdgeInsets.fromLTRB(horizontalPad, 16, horizontalPad, 32),
          children: [
            _Breadcrumb(
              onTap: () => context.go('/more/product-settings/custom-fields'),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colors.surfaceBrand,
                      borderRadius: BorderRadius.circular(VRadius.r12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      group.iconKey?.isNotEmpty == true ? group.iconKey! : '📋',
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 22, // t2.css:1011
                            height: 32 / 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            GroupStatusPill(isActive: isGroupActive),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                groupCountText(group, sep: ' • '),
                                style: VTypography.bodySmall.copyWith(
                                  height: 20 / 13,
                                  fontWeight: FontWeight.w500,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 40,
                    child: VButton(
                      key: const Key('btn_edit_group'),
                      label: 'Sửa nhóm',
                      leading: VIcons.edit,
                      variant: VButtonVariant.secondary,
                      onPressed: () => context.push(
                        '/more/product-settings/custom-fields/${group.groupId}/edit',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 40,
                    child: VButton(
                      key: const Key('btn_add_field'),
                      label: 'Thêm trường',
                      leading: VIcons.add,
                      variant: VButtonVariant.secondary,
                      onPressed: () => context.push(
                        '/more/product-settings/custom-fields/${group.groupId}/upsert-field',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (fields.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(VRadius.card),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: colors.successBg,
                        borderRadius: BorderRadius.circular(VRadius.r12),
                      ),
                      alignment: Alignment.center,
                      child: VIcon(
                        icon: VIcons.checkList,
                        size: 28,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Chưa có trường nào',
                      style: VTypography.bodyDefault.copyWith(
                        height: 20 / 14,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Thêm trường đầu tiên cho nhóm này.',
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'TRƯỜNG THÔNG TIN',
                  style: VTypography.bodySmall.copyWith(
                    height: 20 / 13,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              _FieldsWebTable(
                groupId: group.groupId,
                fields: fields,
                compact: compact,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Align(
      alignment: Alignment.centerLeft,
      child: Transform.translate(
        offset: const Offset(-8, 0),
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.fromLTRB(4, 0, 8, 0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(VRadius.button),
            ),
            foregroundColor: colors.textBrand,
            overlayColor: colors.successBg,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              VIcon(
                icon: VIcons.chevronLeft,
                size: 16,
                color: colors.textBrand,
              ),
              const SizedBox(width: 4),
              Text(
                'Nhóm & trường thông tin',
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textBrand,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldsWebTable extends StatelessWidget {
  const _FieldsWebTable({
    required this.groupId,
    required this.fields,
    required this.compact,
  });

  final String groupId;
  final List<CustomFieldDefinitionDto> fields;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final activeCount = fields.where((f) => f.status == CustomFieldConfigStatus.active).length;
    final typeColWidth = compact ? 104.0 : 120.0; // t2.css:1017, 1591
    final statusColWidth = compact ? 88.0 : 96.0;

    return SettingsTable(
      header: SizedBox(
        height: 36,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              const SizedBox(width: 28),
              const SizedBox(width: 12),
              Expanded(flex: 10, child: _headerText('Tên trường', colors)),
              const SizedBox(width: 12),
              SizedBox(width: typeColWidth, child: _headerText('Kiểu', colors)),
              if (!compact) ...[
                const SizedBox(width: 12),
                Expanded(flex: 13, child: _headerText('Thuộc tính', colors)),
              ],
              const SizedBox(width: 12),
              SizedBox(width: statusColWidth),
              const SizedBox(width: 12),
              const SizedBox(width: 24),
            ],
          ),
        ),
      ),
      body: ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        itemCount: fields.length,
        onReorderItem: (oldIndex, newIndex) {
          if (oldIndex >= activeCount || activeCount == 0) return;
          final clamped = newIndex.clamp(0, activeCount - 1);
          if (clamped == oldIndex) return;
          final active = fields.sublist(0, activeCount).toList();
          final moved = active.removeAt(oldIndex);
          active.insert(clamped, moved);
          context.read<CustomFieldConfigCubit>().reorderFields(
            groupId,
            active.map((f) => f.fieldId).toList(),
          );
        },
        itemBuilder: (context, index) {
          final field = fields[index];
          final isActive = field.status == CustomFieldConfigStatus.active;
          final flags = customFieldFlags(field);

          return Material(
            key: Key('field_row_${field.fieldId}'),
            color: Colors.transparent,
            child: InkWell(
              hoverColor: VColors.neutral50,
              onTap: () => context.push(
                '/more/product-settings/custom-fields/$groupId/upsert-field?fieldId=${field.fieldId}',
              ),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: colors.borderDefault),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: Center(
                        child: isActive
                            ? ReorderableDragStartListener(
                                index: index,
                                child: VIcon(
                                  icon: VIcons.gripVertical,
                                  size: 18,
                                  color: colors.textMuted,
                                ),
                              )
                            : VIcon(
                                icon: VIcons.gripVertical,
                                size: 18,
                                color: colors.textMuted,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 10,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: field.name,
                              style: VTypography.bodyDefault.copyWith(
                                height: 22 / 14,
                                fontWeight: FontWeight.w600,
                                color: isActive ? colors.textPrimary : colors.textSecondary,
                              ),
                            ),
                            if (field.isRequired)
                              TextSpan(
                                text: ' *',
                                style: VTypography.bodyDefault.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colors.danger,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: typeColWidth,
                      child: Text(
                        customFieldTypeLabel(field.fieldType),
                        style: VTypography.bodySmall.copyWith(
                          height: 20 / 13,
                          fontWeight: FontWeight.w500,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 13,
                        child: flags.isEmpty
                            ? Text(
                                '—',
                                style: VTypography.bodySmall.copyWith(
                                  color: colors.textMuted,
                                ),
                              )
                            : Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                children: [
                                  for (final flag in flags) FieldFlagChip(label: flag),
                                ],
                              ),
                      ),
                    ],
                    const SizedBox(width: 12),
                    SizedBox(
                      width: statusColWidth,
                      child: isActive
                          ? const SizedBox.shrink()
                          : const Align(
                              alignment: Alignment.centerLeft,
                              child: VBadge(
                                label: 'Tạm tắt',
                                tone: VComponentTone.neutral,
                                isSmall: true,
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 24,
                      child: VIcon(
                        icon: VIcons.chevronRight,
                        size: 18,
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _headerText(String label, VColorScheme colors) {
    return Text(
      label,
      style: VTypography.caption.copyWith(
        height: 18 / 12,
        fontWeight: FontWeight.w600,
        color: colors.textSecondary,
      ),
    );
  }
}
