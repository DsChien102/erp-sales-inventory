import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/logic/partner_contact_select_cubit.dart';
import 'package:erp/features/partner/logic/partner_contact_select_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../shared/partner_dialog.dart';
import '../../shared/partner_search_field.dart';
import 'partner_contact_select_args.dart';
import 'partner_select_row.dart';

/// Mở chọn cá nhân có sẵn (PT-10): web dùng hộp thoại 560, iPhone đẩy route `/contacts/select` (Q10).
Future<List<String>?> showPartnerContactSelect(
  BuildContext context, {
  required String organizationId,
  required PartnerRepository repository,
  String? organizationName,
  List<String> excludePersonPartnerIds = const [],
}) async {
  if (isWideLayout(context)) {
    return showPartnerDialog<List<String>>(
      context: context,
      maxWidth: 560,
      builder: (_) => PartnerContactSelectDialog(
        repository: repository,
        organizationName: organizationName,
        excludePersonPartnerIds: excludePersonPartnerIds,
      ),
    );
  }

  final result = await context.push<Object?>(
    '/partner/$organizationId/contacts/select',
    extra: PartnerContactSelectArgs(
      excludePersonPartnerIds: excludePersonPartnerIds,
      organizationName: organizationName,
    ),
  );
  if (result == null || result is! List) return null;
  return result
      .map((e) {
        if (e is String) return e;
        final map = e as Map;
        return map['personPartnerId'] as String;
      })
      .toList(growable: false);
}

/// Hộp thoại chọn từ cá nhân trên web (`.wsl-*`, Q10).
class PartnerContactSelectDialog extends StatefulWidget {
  const PartnerContactSelectDialog({
    super.key,
    required this.repository,
    this.organizationName,
    this.excludePersonPartnerIds = const [],
  });

  final PartnerRepository repository;
  final String? organizationName;
  final List<String> excludePersonPartnerIds;

  @override
  State<PartnerContactSelectDialog> createState() =>
      _PartnerContactSelectDialogState();
}

class _PartnerContactSelectDialogState
    extends State<PartnerContactSelectDialog> {
  late final PartnerContactSelectCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = PartnerContactSelectCubit(
      repository: widget.repository,
      excludePersonPartnerIds: widget.excludePersonPartnerIds,
    )..load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return BlocBuilder<PartnerContactSelectCubit, PartnerContactSelectState>(
      bloc: _cubit,
      builder: (context, state) {
        final selectedCount = state.selectedIds.length;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 12, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Chọn từ cá nhân',
                          style: VTypography.headingH3.copyWith(
                            fontSize: 18,
                            height: 26 / 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                            color: colors.textPrimary,
                          ),
                        ),
                        if (widget.organizationName != null &&
                            widget.organizationName!.isNotEmpty)
                          Text(
                            widget.organizationName!,
                            style: VTypography.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const PartnerDialogCloseButton(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
              child: PartnerSearchField(
                fieldKey: const Key('input_contact_select_search'),
                hint: 'Tìm kiếm tên, SĐT, email',
                initial: state.query,
                onChanged: _cubit.load,
                height: 40,
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 220, maxHeight: 420),
              child: _buildList(context, state),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.borderDefault)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: VTypography.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                          children: [
                            TextSpan(
                              text: '$selectedCount',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            const TextSpan(text: ' đã chọn'),
                          ],
                        ),
                      ),
                    ),
                    VButton(
                      label: 'Hủy',
                      variant: VButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    VButton(
                      key: const Key('btn_contact_select_submit'),
                      label: 'Chọn ($selectedCount)',
                      onPressed: selectedCount > 0
                          ? () => Navigator.of(context).pop(
                              state.selectedIds.toList(growable: false),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildList(BuildContext context, PartnerContactSelectState state) {
    final colors = context.vColors;

    if (state.isLoading && state.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            state.errorMessage!,
            textAlign: TextAlign.center,
            style: VTypography.bodyDefault.copyWith(color: colors.danger),
          ),
        ),
      );
    }

    if (state.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Không tìm thấy cá nhân nào.',
            textAlign: TextAlign.center,
            style: VTypography.bodyDefault.copyWith(color: colors.textSecondary),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      itemCount: state.items.length,
      itemBuilder: (context, index) {
        final item = state.items[index];
        return PartnerSelectRow(
          item: item,
          selected: state.selectedIds.contains(item.partnerId),
          checkboxOnRight: false,
          avatarSize: 32,
          rounded: true,
          onTap: () => _cubit.toggle(item.partnerId),
        );
      },
    );
  }
}
