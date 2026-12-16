import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../bloc/shared/sales_customer_picker_state.dart';
import '../models/shared/sales_customer_selection.dart';
import 'sales_customer_picker_card.dart';

/// Danh sách / chờ / rỗng / không kết quả / lỗi cho SG-04 picker (gộp 4 file cũ, Q25).
class SalesCustomerPickerBody extends StatelessWidget {
  const SalesCustomerPickerBody({
    super.key,
    required this.state,
    required this.onTapCustomer,
    required this.onRetry,
    required this.wide,
    this.selectedPartnerId,
  });

  final SalesCustomerPickerState state;
  final ValueChanged<SalesCustomerListItemVm> onTapCustomer;
  final VoidCallback onRetry;
  final bool wide;
  final String? selectedPartnerId;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      SalesCustomerPickerLoading() => _buildLoading(context),
      SalesCustomerPickerEmpty() => _buildEmpty(
          context,
          media: VIcons.group,
          title: 'Chưa có khách hàng',
          description: 'Tiếp tục với Khách lẻ hoặc tạo nhanh.',
        ),
      SalesCustomerPickerNoResult(:final query) => _buildEmpty(
          context,
          media: VIcons.search,
          title: 'Không tìm thấy khách hàng',
          description: 'Không có kết quả cho “$query”.',
        ),
      SalesCustomerPickerError(:final title, :final description) => _buildEmpty(
          context,
          media: VIcons.warning,
          title: title,
          description: description,
          tone: VComponentTone.danger,
          action: VButton(
            key: const Key('btn_sg04_retry'),
            label: 'Thử lại',
            variant: VButtonVariant.tertiary,
            tone: VComponentTone.danger,
            onPressed: onRetry,
          ),
        ),
      SalesCustomerPickerLoaded(:final items, :final query) =>
        _buildLoaded(context, items, query),
    };
  }

  Widget _buildLoading(BuildContext context) {
    final colors = context.vColors;
    if (wide) {
      return Padding(
        key: const Key('wgt_sg04_loading'),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ), // t5.css:1060
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const VSkeleton(
              key: Key('skeleton_sg04_count'),
              width: 120,
              height: 18,
              borderRadius: 4,
            ),
            for (var i = 0; i < 5; i++) ...[
              const SizedBox(height: 8), // t5.css:1060
              VSkeleton(
                key: Key('skeleton_sg04_row_$i'),
                height: 52,
                borderRadius: 8,
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      key: const Key('wgt_sg04_loading'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 14, 4, 6), // t5.css:1682
          child: Align(
            alignment: Alignment.centerLeft,
            child: VSkeleton(
              key: Key('skeleton_sg04_count'),
              width: 120,
              height: 16,
              borderRadius: 4,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.card), // t5.css:1681
            border: Border.all(color: colors.borderDefault),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 5; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 62, // t5.css:1684
                    color: colors.borderDefault,
                  ),
                Padding(
                  key: Key('skeleton_sg04_row_$i'),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: const Row(
                    children: [
                      VSkeleton(width: 36, height: 36, borderRadius: 999),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            VSkeleton(width: 160, height: 14, borderRadius: 4),
                            SizedBox(height: 4),
                            VSkeleton(width: 200, height: 12, borderRadius: 4),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty(
    BuildContext context, {
    required VIcons media,
    required String title,
    required String description,
    VComponentTone tone = VComponentTone.neutral,
    Widget? action,
  }) {
    final content = VEmptyState(
      tone: tone,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VEmptyHeader(
            children: [
              VEmptyMedia(icon: media),
              VEmptyTitle(title),
              VEmptyDescription(description),
            ],
          ),
          if (action != null)
            VEmptyContent(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: action,
              ),
            ),
        ],
      ),
    );

    if (wide) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 32,
        ), // t5.css:1061
        child: Center(child: content),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: content,
      ),
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    List<SalesCustomerListItemVm> items,
    String query,
  ) {
    final colors = context.vColors;
    final countText = query.isEmpty
        ? '${items.length} khách hàng'
        : '${items.length} kết quả · “$query”';

    if (wide) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 4), // t5.css:1037
            child: Text(
              countText,
              key: const Key('txt_sg04_result_count'),
              style: VTypography.caption.copyWith(
                height: 18 / 12, // t5.css:1037
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ),
          for (final item in items)
            SalesCustomerPickerCard.fromItem(
              item: item,
              wide: true,
              selected: selectedPartnerId == item.partnerId,
              onTap: () => onTapCustomer(item),
            ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 6), // t5.css:1682
          child: Text(
            countText,
            key: const Key('txt_sg04_result_count'),
            style: VTypography.caption.copyWith(
              height: 16 / 12, // t5.css:1682
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.card), // t5.css:1681
            border: Border.all(color: colors.borderDefault),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(VRadius.card),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 62, // t5.css:1684
                      color: colors.borderDefault,
                    ),
                  SalesCustomerPickerCard.fromItem(
                    item: items[i],
                    wide: false,
                    selected: selectedPartnerId == items[i].partnerId,
                    onTap: () => onTapCustomer(items[i]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
