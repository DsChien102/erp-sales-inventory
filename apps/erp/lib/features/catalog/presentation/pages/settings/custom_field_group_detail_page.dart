import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/config/wide_layout.dart';
import '../../../data/models.dart';
import '../../../logic/custom_field_config_cubit.dart';
import '../../../logic/custom_field_config_state.dart';
import '../../../logic/product_settings_view.dart';
import '../../widgets/settings/custom_field_group_detail_web_body.dart';
import '../../widgets/settings/settings_widgets.dart';

/// SP-16 Chi tiết nhóm trường thông tin (Q5, Q12, Q13).
class CustomFieldGroupDetailPage extends StatelessWidget {
  const CustomFieldGroupDetailPage({
    super.key,
    required this.groupId,
    this.cubit,
  });

  final String groupId;
  final CustomFieldConfigCubit? cubit;

  @override
  Widget build(BuildContext context) {
    if (isWideLayout(context)) {
      final body = CustomFieldGroupDetailWebBody(groupId: groupId);
      if (cubit != null) {
        return BlocProvider.value(value: cubit!, child: body);
      }
      return body;
    }

    final colors = context.vColors;
    final content = BlocBuilder<CustomFieldConfigCubit, CustomFieldConfigState>(
      builder: (context, state) {
        final group = state.groups.where((g) => g.groupId == groupId).firstOrNull;

        return VPageScaffold(
          title: group?.name ?? 'Trường thông tin',
          actions: [
            IconButton(
              key: const Key('btn_edit_group'),
              tooltip: 'Sửa nhóm',
              icon: VIcon(icon: VIcons.moreVert, color: colors.textPrimary),
              onPressed: group == null
                  ? null
                  : () => context.push(
                      '/more/product-settings/custom-fields/${group.groupId}/edit',
                    ),
            ),
          ],
          body: (!state.loaded && state.isLoading)
              ? const Center(child: CircularProgressIndicator())
              : (!state.loaded && state.loadError != null)
              ? SettingsStateBody.error(
                  message: state.loadError!,
                  canRetry: state.loadErrorRetryable,
                  onRetry: () => context.read<CustomFieldConfigCubit>().loadGroups(),
                )
              : group == null
              ? const Center(child: Text('Không tìm thấy nhóm'))
              : _MobileGroupDetailBody(group: group),
        );
      },
    );

    if (cubit != null) {
      return BlocProvider.value(value: cubit!, child: content);
    }
    return content;
  }
}

class _MobileGroupDetailBody extends StatelessWidget {
  const _MobileGroupDetailBody({required this.group});

  final CustomFieldGroupConfigDto group;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isGroupActive = group.status == CustomFieldConfigStatus.active;
    final fields = orderedForDisplay(
      group.fields,
      isActive: (f) => f.status == CustomFieldConfigStatus.active,
      sortOrder: (f) => f.sortOrder,
    );
    final active = fields
        .where((f) => f.status == CustomFieldConfigStatus.active)
        .toList(growable: false);
    final inactive = fields
        .where((f) => f.status != CustomFieldConfigStatus.active)
        .toList(growable: false);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), // t2.css:1415
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border.all(color: colors.borderDefault),
                    borderRadius: BorderRadius.circular(VRadius.card),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: VColors.neutral50,
                          borderRadius: BorderRadius.circular(10), // t2.css:1417
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          group.iconKey?.isNotEmpty == true ? group.iconKey! : '📋',
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.name,
                              style: TextStyle(
                                fontSize: 15, // t2.css:1410
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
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
                      const SizedBox(width: 8),
                      GroupStatusPill(isActive: isGroupActive, compact: true),
                    ],
                  ),
                ),
              ),
              if (fields.isEmpty)
                SliverToBoxAdapter(
                  child: Container(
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
                            size: 32,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Chưa có trường nào',
                          style: VTypography.headingH4.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Thêm trường đầu tiên cho nhóm này.',
                          textAlign: TextAlign.center,
                          style: VTypography.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        VButton(
                          key: const Key('btn_add_field'),
                          label: 'Thêm trường thông tin',
                          leading: VIcons.add,
                          onPressed: () => context.push(
                            '/more/product-settings/custom-fields/${group.groupId}/upsert-field',
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                'Trường thông tin (${fields.length})',
                                style: VTypography.bodySmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                          TextButton(
                            key: const Key('btn_add_field'),
                            onPressed: () => context.push(
                              '/more/product-settings/custom-fields/${group.groupId}/upsert-field',
                            ),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              foregroundColor: colors.textBrand,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                VIcon(
                                  icon: VIcons.add,
                                  size: 16,
                                  color: colors.textBrand,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Thêm trường',
                                  style: VTypography.bodySmall.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colors.textBrand,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (active.isNotEmpty) ...[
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
                          final reordered = List<CustomFieldDefinitionDto>.from(active);
                          final moved = reordered.removeAt(oldIndex);
                          reordered.insert(newIndex, moved);
                          context.read<CustomFieldConfigCubit>().reorderFields(
                            group.groupId,
                            reordered.map((f) => f.fieldId).toList(),
                          );
                        },
                        itemBuilder: (context, index) {
                          final field = active[index];
                          return _MobileFieldRow(
                            key: Key('field_row_${field.fieldId}'),
                            groupId: group.groupId,
                            field: field,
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
                            color: colors.textMuted,
                          ),
                          children: [
                            const TextSpan(text: 'Giữ '),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: VIcon(
                                icon: VIcons.gripVertical,
                                size: 14,
                                color: colors.textMuted,
                              ),
                            ),
                            const TextSpan(
                              text: ' và kéo để đổi thứ tự hiện trong hồ sơ sản phẩm.',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                if (inactive.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Container(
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
                            _MobileFieldRow(
                              key: Key('field_row_${inactive[i].fieldId}'),
                              groupId: group.groupId,
                              field: inactive[i],
                              index: i,
                              isActive: false,
                              showTopBorder: i > 0,
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MobileFieldRow extends StatelessWidget {
  const _MobileFieldRow({
    super.key,
    required this.groupId,
    required this.field,
    required this.index,
    required this.isActive,
    required this.showTopBorder,
  });

  final String groupId;
  final CustomFieldDefinitionDto field;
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
          '/more/product-settings/custom-fields/$groupId/upsert-field?fieldId=${field.fieldId}',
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
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: field.name,
                              style: TextStyle(
                                fontSize: 15, // t2.css:1431
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                            if (field.isRequired)
                              TextSpan(
                                text: ' *',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: colors.danger,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      customFieldMetaShort(field),
                      style: VTypography.caption.copyWith(
                        height: 17 / 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isActive) ...[
                const SizedBox(width: 8),
                Text(
                  'Tạm tắt',
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textMuted,
                  ),
                ),
              ],
              const SizedBox(width: 4),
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
