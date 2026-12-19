import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/partner_list_view.dart';

/// Khối trống của danh sách: chưa có đối tác / không thấy theo từ khoá / không khớp bộ lọc (Q4).
class PartnerListEmpty extends StatelessWidget {
  const PartnerListEmpty({
    super.key,
    required this.kind,
    this.framed = true,
    required this.query,
    required this.canCreate,
    required this.onClearFilters,
    required this.onClearQuery,
    required this.onCreate,
  });

  /// `false`: nằm trong thẻ danh sách web, không tự vẽ khung.
  final bool framed;
  final PartnerListEmptyKind kind;
  final String? query;
  final bool canCreate;
  final VoidCallback onClearFilters;
  final VoidCallback onClearQuery;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final (icon, title, desc, action) = switch (kind) {
      PartnerListEmptyKind.filtered => (
        VIcons.search,
        'Không tìm thấy kết quả',
        'Không có KH & NCC khớp bộ lọc đang chọn.',
        VButton(
          label: 'Xóa lọc',
          variant: VButtonVariant.tertiary,
          onPressed: onClearFilters,
        ),
      ),
      PartnerListEmptyKind.noResult => (
        VIcons.search,
        'Không tìm thấy kết quả',
        'Thử kiểm tra lại từ khóa "${query ?? ''}"\nhoặc bộ lọc.',
        VButton(
          label: 'Xóa từ khóa',
          variant: VButtonVariant.tertiary,
          onPressed: onClearQuery,
        ),
      ),
      PartnerListEmptyKind.empty => (
        VIcons.people,
        'Chưa có KH & NCC',
        'Thêm đối tác để bắt đầu bán hàng,\nnhập hàng và quản lý công nợ.',
        canCreate
            ? VButton(
                label: 'Thêm KH & NCC',
                variant: VButtonVariant.tertiary,
                onPressed: onCreate,
              )
            : null,
      ),
    };

    final state = VEmptyState(
      backgroundColor: colors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VEmptyHeader(
            children: [
              VEmptyMedia(icon: icon),
              VEmptyTitle(title),
              const VGap(VSpacing.space2),
              VEmptyDescription(desc),
            ],
          ),
          if (action != null) ...[
            const VGap(VSpacing.space2),
            VEmptyContent(child: action),
          ],
        ],
      ),
    );

    if (!framed) return Center(child: state);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderStrong),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: state,
    );
  }
}
