import 'package:flutter/material.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';

Future<void> showPartnerDuplicateSheet({
  required BuildContext context,
  required PartnerDuplicateMatchLevel level,
  required List<PartnerDuplicateMatchDto> matches,
  required VoidCallback onBack,
  required VoidCallback onOpenExisting,
  VoidCallback? onContinue,
  ValueChanged<String>? onOpen,
}) {
  return showVAdaptiveSheet<void>(
    context: context,
    child: PartnerDuplicateSheet(
      level: level,
      matches: matches,
      onBack: onBack,
      onOpenExisting: onOpenExisting,
      onContinue: onContinue,
      onOpen: onOpen,
    ),
  );
}

class PartnerDuplicateSheet extends StatelessWidget {
  const PartnerDuplicateSheet({
    super.key,
    required this.level,
    required this.matches,
    required this.onBack,
    required this.onOpenExisting,
    this.onContinue,
    this.onOpen,
  });

  final PartnerDuplicateMatchLevel level;
  final List<PartnerDuplicateMatchDto> matches;
  final VoidCallback onBack;
  final VoidCallback onOpenExisting;
  final VoidCallback? onContinue;
  final ValueChanged<String>? onOpen;

  bool get _isExact => level == PartnerDuplicateMatchLevel.exact;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      key: Key(_isExact ? 'duplicate_exact' : 'duplicate_possible'),
      padding: const EdgeInsets.all(VSpacing.space4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VIconBox(
            icon: VIcons.warning,
            backgroundColor: _isExact ? colors.dangerBg : colors.warningBg,
            iconColor: _isExact ? colors.danger : colors.warning,
            isCircular: true,
            size: 48,
            iconSize: 24,
          ),
          const SizedBox(height: VSpacing.space3),
          VText(
            _isExact ? 'Trùng khớp hoàn toàn' : 'Có thể là hồ sơ trùng',
            textAlign: TextAlign.center,
            variant: VTextVariant.headingH3,
            color: colors.textPrimary,
          ),
          const SizedBox(height: VSpacing.space2),
          VText(
            _isExact
                ? 'Đã tồn tại hồ sơ trùng khớp hoàn toàn. Không thể tạo mới.'
                : 'Tìm thấy các hồ sơ có thông tin tương tự. Vui lòng kiểm tra trước khi tạo mới.',
            textAlign: TextAlign.center,
            variant: VTextVariant.bodyDefault,
            color: colors.textSecondary,
          ),
          const SizedBox(height: VSpacing.space4),
          ...matches.map(
            (match) => Padding(
              padding: const EdgeInsets.only(bottom: VSpacing.space2),
              child: _DuplicateMatchCard(
                match: match,
                onTap: onOpen == null ? null : () => onOpen!(match.partnerId),
              ),
            ),
          ),
          const SizedBox(height: VSpacing.space2),
          if (_isExact) ...[
            VButton(
              key: const Key('btn_open_duplicate'),
              label: 'Đi đến hồ sơ',
              fullWidth: true,
              onPressed: onOpenExisting,
            ),
            const SizedBox(height: VSpacing.space2),
            VButton(
              key: const Key('btn_back_from_duplicate'),
              label: 'Quay lại',
              fullWidth: true,
              variant: VButtonVariant.secondary,
              onPressed: onBack,
            ),
          ] else ...[
            VButton(
              key: const Key('btn_continue_create'),
              label: 'Tiếp tục tạo mới',
              fullWidth: true,
              onPressed: onContinue,
            ),
            const SizedBox(height: VSpacing.space2),
            VButton(
              key: const Key('btn_view_duplicate_detail'),
              label: 'Xem chi tiết',
              fullWidth: true,
              variant: VButtonVariant.secondary,
              onPressed: onOpenExisting,
            ),
          ],
        ],
      ),
    );
  }
}

class _DuplicateMatchCard extends StatelessWidget {
  const _DuplicateMatchCard({required this.match, this.onTap});

  final PartnerDuplicateMatchDto match;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final subtitle = _formatMatchedValue(
      field: match.matchedField,
      value: match.matchedValue,
    );

    return VCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VRadius.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: VSpacing.space3,
            vertical: VSpacing.space3,
          ),
          child: Row(
            children: [
              VIconBox(
                icon: match.partnerType == PartnerType.person
                    ? VIcons.person
                    : VIcons.apartment,
                size: 40,
                backgroundColor: colors.surfaceBrand,
                iconColor: colors.primary,
              ),
              const SizedBox(width: VSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VText(
                      match.displayName,
                      variant: VTextVariant.bodyDefault,
                      color: colors.textPrimary,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: VSpacing.space1),
                      VText(
                        subtitle,
                        variant: VTextVariant.bodySmall,
                        color: colors.textSecondary,
                      ),
                    ],
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: VSpacing.space2),
                VIcon(
                  icon: VIcons.chevronRight,
                  size: 20,
                  color: colors.textMuted,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String? _formatMatchedValue({
    required PartnerDuplicateMatchField field,
    required String? value,
  }) {
    if (value == null || value.isEmpty) {
      return null;
    }

    final label = switch (field) {
      PartnerDuplicateMatchField.phone => 'SĐT',
      PartnerDuplicateMatchField.email => 'Email',
      PartnerDuplicateMatchField.taxCode => 'MST',
      PartnerDuplicateMatchField.name => 'Tên',
    };

    return '$label: $value';
  }
}
