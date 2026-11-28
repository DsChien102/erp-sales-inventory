import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_dialog.dart';
import '../partner_duplicate_sheet.dart';

class PartnerDuplicateInput {
  const PartnerDuplicateInput({
    required this.isPerson,
    required this.name,
    required this.phone,
    required this.email,
  });

  final bool isPerson;
  final String name;
  final String phone;
  final String email;
}

/// Hiển thị cảnh báo trùng hồ sơ (PT-04): hộp thoại so sánh trên web, sheet trên iPhone (Q10).
Future<void> showPartnerDuplicate({
  required BuildContext context,
  required PartnerDuplicateMatchLevel level,
  required List<PartnerDuplicateMatchDto> matches,
  required PartnerDuplicateInput mine,
  required VoidCallback onBack,
  required ValueChanged<String> onOpen,
  VoidCallback? onContinue,
}) {
  if (isWideLayout(context)) {
    return showPartnerDialog<void>(
      context: context,
      maxWidth: 600,
      builder: (dialogContext) => PartnerDuplicateDialog(
        level: level,
        matches: matches,
        mine: mine,
        onBack: () {
          Navigator.of(dialogContext).pop();
          onBack();
        },
        onOpen: (id) {
          Navigator.of(dialogContext).pop();
          onOpen(id);
        },
        onContinue: onContinue == null
            ? null
            : () {
                Navigator.of(dialogContext).pop();
                onContinue();
              },
      ),
    );
  }

  return showPartnerDuplicateSheet(
    context: context,
    level: level,
    matches: matches,
    onBack: () {
      Navigator.of(context).pop();
      onBack();
    },
    onOpenExisting: () {
      Navigator.of(context).pop();
      if (matches.isNotEmpty) onOpen(matches.first.partnerId);
    },
    onOpen: (id) {
      Navigator.of(context).pop();
      onOpen(id);
    },
    onContinue: onContinue == null
        ? null
        : () {
            Navigator.of(context).pop();
            onContinue();
          },
  );
}

/// Hộp thoại so sánh trùng hồ sơ trên web (`.wdp-*`).
class PartnerDuplicateDialog extends StatelessWidget {
  const PartnerDuplicateDialog({
    super.key,
    required this.level,
    required this.matches,
    required this.mine,
    required this.onBack,
    required this.onOpen,
    this.onContinue,
  });

  final PartnerDuplicateMatchLevel level;
  final List<PartnerDuplicateMatchDto> matches;
  final PartnerDuplicateInput mine;
  final VoidCallback onBack;
  final ValueChanged<String> onOpen;
  final VoidCallback? onContinue;

  bool get _isExact => level == PartnerDuplicateMatchLevel.exact;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final title = _isExact ? 'Trùng khớp hoàn toàn' : 'Có thể là hồ sơ trùng';
    final subtitle = _isExact
        ? 'Đã tồn tại hồ sơ trùng khớp hoàn toàn. Không thể tạo mới.'
        : 'Tìm thấy các hồ sơ có thông tin tương tự. Vui lòng kiểm tra trước khi tạo mới.';
    final hitFields = matches.map((m) => m.matchedField).toSet();

    return SingleChildScrollView(
      key: Key(_isExact ? 'duplicate_exact' : 'duplicate_possible'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 12, 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _isExact ? colors.dangerBg : colors.warningBg,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: VIcon(
                    icon: VIcons.warning,
                    size: 20,
                    color: _isExact ? colors.danger : colors.warning,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: VTypography.headingH3.copyWith(
                          fontSize: 18,
                          height: 26 / 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: VTypography.bodyDefault.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -8),
                  child: const PartnerDialogCloseButton(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(VRadius.card),
                      border: Border.all(color: colors.borderStrong),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bạn đang nhập',
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 18 / 12,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _KvRow(
                            label: mine.isPerson ? 'Họ và tên' : 'Tên tổ chức',
                            value: mine.name,
                            hit: hitFields.contains(
                              PartnerDuplicateMatchField.name,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _KvRow(
                            label: 'SĐT chính',
                            value: mine.phone,
                            hit: hitFields.contains(
                              PartnerDuplicateMatchField.phone,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _KvRow(
                            label: 'Email',
                            value: mine.email,
                            hit: hitFields.contains(
                              PartnerDuplicateMatchField.email,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: VColors.neutral50,
                      borderRadius: BorderRadius.circular(VRadius.card),
                      border: Border.all(color: colors.borderStrong),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            matches.length > 1
                                ? 'Hồ sơ đã có (${matches.length})'
                                : 'Hồ sơ đã có',
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 18 / 12,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          for (var i = 0; i < matches.length; i++) ...[
                            if (i > 0) ...[
                              const SizedBox(height: 12),
                              Divider(height: 1, color: colors.borderDefault),
                              const SizedBox(height: 12),
                            ],
                            _ExistingMatchBlock(
                              match: matches[i],
                              onTap: () => onOpen(matches[i].partnerId),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: _isExact
                    ? [
                        VButton(
                          key: const Key('btn_back_from_duplicate'),
                          label: 'Quay lại',
                          variant: VButtonVariant.secondary,
                          onPressed: onBack,
                        ),
                        VButton(
                          key: const Key('btn_open_duplicate'),
                          label: 'Đi đến hồ sơ',
                          onPressed: matches.isNotEmpty
                              ? () => onOpen(matches.first.partnerId)
                              : null,
                        ),
                      ]
                    : [
                        VButton(
                          key: const Key('btn_view_duplicate_detail'),
                          label: 'Xem chi tiết',
                          variant: VButtonVariant.secondary,
                          onPressed: matches.isNotEmpty
                              ? () => onOpen(matches.first.partnerId)
                              : null,
                        ),
                        VButton(
                          key: const Key('btn_continue_create'),
                          label: 'Tiếp tục tạo mới',
                          onPressed: onContinue,
                        ),
                      ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExistingMatchBlock extends StatelessWidget {
  const _ExistingMatchBlock({required this.match, required this.onTap});

  final PartnerDuplicateMatchDto match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final fieldLabel = switch (match.matchedField) {
      PartnerDuplicateMatchField.phone => 'SĐT chính',
      PartnerDuplicateMatchField.email => 'Email',
      PartnerDuplicateMatchField.taxCode => 'MST',
      PartnerDuplicateMatchField.name =>
        match.partnerType == PartnerType.person ? 'Họ và tên' : 'Tên tổ chức',
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VRadius.button),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VIcon(
                icon: match.partnerType == PartnerType.person
                    ? VIcons.person
                    : VIcons.apartment,
                size: 16,
                color: colors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  match.displayName,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              VIcon(
                icon: VIcons.chevronRight,
                size: 20,
                color: colors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 6),
          _KvRow(
            label: fieldLabel,
            value: match.matchedValue ?? '',
            hit: true,
          ),
        ],
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  const _KvRow({
    required this.label,
    required this.value,
    required this.hit,
  });

  final String label;
  final String value;
  final bool hit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: VTypography.caption.copyWith(
            fontSize: 12,
            height: 18 / 12,
            color: colors.textSecondary,
          ),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(
              value.trim().isEmpty ? '—' : value,
              style: VTypography.bodyDefault.copyWith(
                fontWeight: value.trim().isEmpty
                    ? FontWeight.w500
                    : FontWeight.w600,
                color: hit
                    ? colors.danger
                    : (value.trim().isEmpty
                          ? colors.textMuted
                          : colors.textPrimary),
              ),
            ),
            if (hit)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: colors.dangerBg,
                  borderRadius: BorderRadius.circular(VRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VIcon(
                      icon: VIcons.warning,
                      size: 11,
                      color: colors.danger,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Trùng',
                      style: VTypography.caption.copyWith(
                        fontSize: 11,
                        height: 18 / 11,
                        fontWeight: FontWeight.w600,
                        color: colors.danger,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
