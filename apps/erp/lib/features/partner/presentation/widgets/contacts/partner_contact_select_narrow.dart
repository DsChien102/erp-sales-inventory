import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/logic/partner_contact_select_state.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_list_group.dart';
import '../../shared/partner_load_error.dart';
import '../../shared/partner_narrow_bar.dart';
import '../../shared/partner_search_field.dart';
import 'partner_select_row.dart';

/// Màn PT-10 Chọn từ cá nhân khổ iPhone (Q9).
class PartnerContactSelectNarrow extends StatelessWidget {
  const PartnerContactSelectNarrow({
    super.key,
    required this.organizationName,
    required this.state,
    required this.onBack,
    required this.onSearch,
    required this.onRetry,
    required this.onToggle,
    required this.onSubmit,
  });

  final String? organizationName;
  final PartnerContactSelectState state;
  final VoidCallback onBack;
  final ValueChanged<String> onSearch;
  final VoidCallback onRetry;
  final ValueChanged<String> onToggle;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasError = state.errorMessage != null;
    final selectedCount = state.selectedIds.length;

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PartnerNarrowBar(
            title: 'Chọn từ cá nhân',
            subtitle: organizationName != null && organizationName!.isNotEmpty
                ? 'Thêm vào $organizationName'
                : null,
            onBack: onBack,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                VSpacing.space4,
                VSpacing.space3,
                VSpacing.space4,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Opacity(
                    opacity: hasError ? VOpacity.disabled : 1.0,
                    child: IgnorePointer(
                      ignoring: hasError,
                      child: PartnerSearchField(
                        fieldKey: const Key('input_contact_select_search'),
                        hint: 'Tìm kiếm tên, SĐT, email',
                        initial: state.query,
                        enabled: !hasError,
                        onChanged: onSearch,
                        height: 44,
                      ),
                    ),
                  ),
                  Expanded(child: _buildBody(context)),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.borderDefault)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  VSpacing.space4,
                  VSpacing.space3,
                  VSpacing.space4,
                  VSpacing.space3,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: VButton(
                        label: 'Hủy',
                        variant: VButtonVariant.secondary,
                        onPressed: onBack,
                      ),
                    ),
                    if (!hasError) ...[
                      const SizedBox(width: VSpacing.space3),
                      Expanded(
                        child: VButton(
                          key: const Key('btn_contact_select_submit'),
                          label: 'Chọn ($selectedCount)',
                          onPressed: selectedCount > 0 ? onSubmit : null,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final colors = context.vColors;

    if (state.isLoading && state.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null) {
      return PartnerLoadError(
        message: state.errorMessage!,
        onRetry: onRetry,
      );
    }

    if (state.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(VSpacing.space4),
          child: Text(
            'Không tìm thấy cá nhân nào.',
            textAlign: TextAlign.center,
            style: VTypography.bodyDefault.copyWith(color: colors.textSecondary),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: VSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, VSpacing.space4, 4, VSpacing.space2),
            child: Text(
              '${state.items.length} cá nhân · đã chọn ${state.selectedIds.length}',
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ),
          PartnerListGroup(
            dividerIndent: 0,
            children: [
              for (final item in state.items)
                PartnerSelectRow(
                  item: item,
                  selected: state.selectedIds.contains(item.partnerId),
                  checkboxOnRight: true,
                  onTap: () => onToggle(item.partnerId),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
