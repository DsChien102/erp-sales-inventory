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

/// SP-15 Nhóm & trường thông tin trên web (Q7, Q9, Q10).
class CustomFieldGroupsWebBody extends StatelessWidget {
  const CustomFieldGroupsWebBody({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final compact = ProductSettingsLayout.isCompact(context);
    final horizontalPad = compact ? 24.0 : 32.0; // t2.css:980, 1589

    return BlocBuilder<CustomFieldConfigCubit, CustomFieldConfigState>(
      builder: (context, state) {
        final showAddButton = state.loaded && state.groups.isNotEmpty;

        return ListView(
          padding: EdgeInsets.fromLTRB(horizontalPad, 24, horizontalPad, 32),
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Nhóm & trường thông tin',
                      style: TextStyle(
                        fontSize: 22, // t2.css:981
                        height: 32 / 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  if (showAddButton)
                    SizedBox(
                      height: 40,
                      child: VButton(
                        key: const Key('btn_add_group'),
                        label: 'Thêm nhóm',
                        leading: VIcons.add,
                        variant: VButtonVariant.secondary,
                        onPressed: () => context.push(
                          '/more/product-settings/custom-fields/upsert-group',
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            if (!state.loaded && state.isLoading)
              SettingsStateBody.loading()
            else if (!state.loaded && state.loadError != null)
              SettingsStateBody.error(
                message: state.loadError!,
                canRetry: state.loadErrorRetryable,
                onRetry: () => context.read<CustomFieldConfigCubit>().loadGroups(),
              )
            else if (state.groups.isEmpty)
              SettingsStateBody.empty(
                icon: VIcons.inbox,
                message: 'Chưa có nhóm thông tin nào',
                action: VButton(
                  key: const Key('btn_init_template'),
                  label: 'Tạo mẫu mặc định',
                  isLoading: state.isSaving,
                  onPressed: () => context.read<CustomFieldConfigCubit>().initializeTemplate(),
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    VIcon(
                      icon: VIcons.info,
                      size: 16,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: VTypography.bodySmall.copyWith(
                            height: 20 / 13,
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  'Thứ tự nhóm và trường sẽ hiển thị tương ứng trong màn hình sản phẩm. Kéo ',
                            ),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: VIcon(
                                icon: VIcons.gripVertical,
                                size: 14,
                                color: colors.textMuted,
                              ),
                            ),
                            const TextSpan(text: ' để sắp xếp.'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _GroupsWebTable(
                groups: orderedForDisplay(
                  state.groups,
                  isActive: (g) => g.status == CustomFieldConfigStatus.active,
                  sortOrder: (g) => g.sortOrder,
                ),
                compact: compact,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _GroupsWebTable extends StatelessWidget {
  const _GroupsWebTable({
    required this.groups,
    required this.compact,
  });

  final List<CustomFieldGroupConfigDto> groups;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final activeCount = groups.where((g) => g.status == CustomFieldConfigStatus.active).length;
    final countColWidth = compact ? 150.0 : 200.0; // t2.css:996, 1590
    final statusColWidth = compact ? 104.0 : 120.0;

    return SettingsTable(
      header: SizedBox(
        height: 36,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              const SizedBox(width: 28),
              const SizedBox(width: 12),
              Expanded(child: _headerText('Nhóm', colors)),
              const SizedBox(width: 12),
              SizedBox(
                width: countColWidth,
                child: _headerText('Trường', colors),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: statusColWidth,
                child: _headerText('Trạng thái', colors),
              ),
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
        itemCount: groups.length,
        onReorderItem: (oldIndex, newIndex) {
          if (oldIndex >= activeCount || activeCount == 0) return;
          final clamped = newIndex.clamp(0, activeCount - 1);
          if (clamped == oldIndex) return;
          final active = groups.sublist(0, activeCount).toList();
          final moved = active.removeAt(oldIndex);
          active.insert(clamped, moved);
          context.read<CustomFieldConfigCubit>().reorderGroups(
            active.map((g) => g.groupId).toList(),
          );
        },
        itemBuilder: (context, index) {
          final group = groups[index];
          final isActive = group.status == CustomFieldConfigStatus.active;

          return Material(
            key: Key('group_row_${group.groupId}'),
            color: Colors.transparent,
            child: InkWell(
              hoverColor: VColors.neutral50,
              onTap: () => context.go(
                '/more/product-settings/custom-fields/${group.groupId}',
              ),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: colors.borderDefault),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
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
                      child: Row(
                        children: [
                          if (group.iconKey != null && group.iconKey!.isNotEmpty) ...[
                            Text(
                              group.iconKey!,
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: Text(
                              group.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.bodyDefault.copyWith(
                                height: 22 / 14,
                                fontWeight: FontWeight.w600,
                                color: isActive ? colors.textPrimary : colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: countColWidth,
                      child: Text(
                        groupCountText(group, sep: ' • '),
                        style: VTypography.bodySmall.copyWith(
                          height: 20 / 13,
                          fontWeight: FontWeight.w500,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: statusColWidth,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: VBadge(
                          label: isActive ? 'Đang dùng' : 'Tạm tắt',
                          tone: isActive ? VComponentTone.success : VComponentTone.neutral,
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
