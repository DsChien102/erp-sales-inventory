import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/config/wide_layout.dart';
import '../../../data/models.dart';
import '../../../logic/custom_field_config_cubit.dart';
import '../../../logic/custom_field_config_state.dart';
import '../../../logic/product_settings_view.dart';
import '../../widgets/settings/custom_field_groups_web_body.dart';
import '../../widgets/settings/settings_widgets.dart';

/// SP-15 Nhóm & trường thông tin (Q5, Q8, Q9, Q10).
class CustomFieldGroupsPage extends StatelessWidget {
  const CustomFieldGroupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (isWideLayout(context)) {
      return const CustomFieldGroupsWebBody();
    }

    final colors = context.vColors;
    return VPageScaffold(
      title: 'Nhóm & trường thông tin',
      actions: [
        IconButton(
          key: const Key('btn_add_group'),
          tooltip: 'Thêm nhóm',
          icon: VIcon(icon: VIcons.add, color: colors.primary),
          onPressed: () => context.push('/more/product-settings/custom-fields/upsert-group'),
        ),
      ],
      body: BlocBuilder<CustomFieldConfigCubit, CustomFieldConfigState>(
        builder: (context, state) {
          if (!state.loaded && state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!state.loaded && state.loadError != null) {
            return SettingsStateBody.error(
              message: state.loadError!,
              canRetry: state.loadErrorRetryable,
              onRetry: () => context.read<CustomFieldConfigCubit>().loadGroups(),
            );
          }
          if (state.groups.isEmpty) {
            return SettingsStateBody.empty(
              icon: VIcons.inbox,
              message: 'Chưa có nhóm thông tin nào',
              action: VButton(
                key: const Key('btn_init_template'),
                label: 'Tạo mẫu mặc định',
                isLoading: state.isSaving,
                onPressed: () => context.read<CustomFieldConfigCubit>().initializeTemplate(),
              ),
            );
          }

          final ordered = orderedForDisplay(
            state.groups,
            isActive: (g) => g.status == CustomFieldConfigStatus.active,
            sortOrder: (g) => g.sortOrder,
          );
          final active = ordered
              .where((g) => g.status == CustomFieldConfigStatus.active)
              .toList(growable: false);
          final inactive = ordered
              .where((g) => g.status != CustomFieldConfigStatus.active)
              .toList(growable: false);

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    if (active.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: _sectionHeader(
                          'Đang dùng (${active.length})',
                          colors,
                        ),
                      ),
                      // Q9: SliverReorderableList để kéo tự cuộn danh sách dài.
                      DecoratedSliver(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border.all(color: colors.borderDefault),
                          borderRadius: BorderRadius.circular(VRadius.card),
                        ),
                        sliver: SliverPadding(
                          padding: const EdgeInsets.all(1),
                          sliver: SliverReorderableList(
                            itemCount: active.length,
                            proxyDecorator: settingsDragProxyDecorator,
                            onReorderItem: (oldIndex, newIndex) {
                              if (newIndex == oldIndex) return;
                              final reordered = List<CustomFieldGroupConfigDto>.from(active);
                              final moved = reordered.removeAt(oldIndex);
                              reordered.insert(newIndex, moved);
                              context.read<CustomFieldConfigCubit>().reorderGroups(
                                reordered.map((g) => g.groupId).toList(),
                              );
                            },
                            itemBuilder: (context, index) {
                              final group = active[index];
                              return _MobileGroupRow(
                                key: Key('group_row_${group.groupId}'),
                                group: group,
                                index: index,
                                isActive: true,
                                showTopBorder: index > 0,
                              );
                            },
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(4, 8, 4, 20),
                          child: Text.rich(
                            TextSpan(
                              style: VTypography.caption.copyWith(
                                height: 17 / 12,
                                color: colors.textMuted,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Thứ tự ở đây là thứ tự hiện trong hồ sơ sản phẩm. Giữ ',
                                ),
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: VIcon(
                                    icon: VIcons.gripVertical,
                                    size: 14,
                                    color: colors.textMuted,
                                  ),
                                ),
                                const TextSpan(text: ' và kéo để sắp xếp.'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (inactive.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _sectionHeader(
                              'Tạm tắt (${inactive.length})',
                              colors,
                            ),
                            Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: VColors.neutral50,
                                border: Border.all(color: colors.borderDefault),
                                borderRadius: BorderRadius.circular(VRadius.card),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < inactive.length; i++)
                                    _MobileGroupRow(
                                      key: Key(
                                        'group_row_${inactive[i].groupId}',
                                      ),
                                      group: inactive[i],
                                      index: i,
                                      isActive: false,
                                      showTopBorder: i > 0,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionHeader(String title, VColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        title,
        style: VTypography.bodySmall.copyWith(
          fontWeight: FontWeight.w700,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

class _MobileGroupRow extends StatelessWidget {
  const _MobileGroupRow({
    super.key,
    required this.group,
    required this.index,
    required this.isActive,
    required this.showTopBorder,
  });

  final CustomFieldGroupConfigDto group;
  final int index;
  final bool isActive;
  final bool showTopBorder;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(
          '/more/product-settings/custom-fields/${group.groupId}',
        ),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          decoration: BoxDecoration(
            border: showTopBorder ? Border(top: BorderSide(color: colors.borderDefault)) : null,
          ),
          padding: EdgeInsets.fromLTRB(isActive ? 14 : 16, 10, 8, 10),
          child: Row(
            children: [
              if (isActive) ...[
                ReorderableDragStartListener(
                  index: index,
                  child: VIcon(
                    icon: VIcons.gripVertical,
                    size: 18,
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Opacity(
                      opacity: isActive ? 1.0 : 0.6,
                      child: Text(
                        group.name,
                        style: TextStyle(
                          fontSize: 15, // t2.css:1410
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      groupCountText(group, sep: ' · '),
                      style: VTypography.caption.copyWith(
                        height: 17 / 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              VIcon(
                icon: VIcons.chevronRight,
                size: 18,
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
