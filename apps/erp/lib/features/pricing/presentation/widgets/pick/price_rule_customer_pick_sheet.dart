import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/pricing/logic/price_rule_customer_pick_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_pick_state.dart';
import 'package:erp/features/pricing/logic/price_rule_pick_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'price_rule_pick_sheet_frame.dart';

/// PR-05 iPhone — Sheet chọn khách hàng (T4-F4 Q13, Q14, Q17, Q19, Q22).
class PriceRuleCustomerPickSheet extends StatefulWidget {
  const PriceRuleCustomerPickSheet({
    super.key,
    this.selectedId,
    this.safeBottom = 0,
  });

  final String? selectedId;

  /// Đệm an toàn đáy, xem [PriceRulePickSheetFrame.safeBottom].
  final double safeBottom;

  @override
  State<PriceRuleCustomerPickSheet> createState() => _PriceRuleCustomerPickSheetState();
}

class _PriceRuleCustomerPickSheetState extends State<PriceRuleCustomerPickSheet> {
  final TextEditingController _searchController = TextEditingController();
  bool _done = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _pick(PartnerListItemDto partner) {
    if (_done) return;
    _done = true;
    Navigator.of(context).pop(partner);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PriceRuleCustomerPickCubit>();

    return BlocBuilder<PriceRuleCustomerPickCubit, PriceRulePickState<PartnerListItemDto>>(
      builder: (context, state) {
        return PriceRulePickSheetFrame(
          safeBottom: widget.safeBottom,
          key: const Key('price_rule_customer_pick_sheet'),
          title: 'Chọn khách hàng',
          searchHint: 'Tìm tên hoặc số điện thoại',
          search: _searchController,
          onSearch: cubit.search,
          onClear: () {
            _searchController.clear();
            cubit.search('');
          },
          body: _buildBody(context, state, cubit),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    PriceRulePickState<PartnerListItemDto> state,
    PriceRuleCustomerPickCubit cubit,
  ) {
    if (state.status == PriceRulePickStatus.loading && state.items.isEmpty) {
      return const PriceRulePickSheetSkeleton();
    }
    if (state.status == PriceRulePickStatus.failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: VEmptyState(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const VEmptyHeader(
                  children: [
                    VEmptyMedia(icon: VIcons.error),
                    VEmptyTitle('Đã xảy ra lỗi'),
                    VEmptyDescription('Không tải được danh sách khách hàng.'),
                  ],
                ),
                VEmptyContent(
                  child: VButton(
                    key: const Key('btn_price_rule_pick_retry'),
                    label: 'Thử lại',
                    onPressed: cubit.retry,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (state.status == PriceRulePickStatus.loaded && state.items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: VEmptyState(
            child: VEmptyHeader(
              children: [
                VEmptyMedia(icon: VIcons.person),
                VEmptyTitle('Không tìm thấy khách hàng'),
                VEmptyDescription('Thử từ khóa khác hoặc kiểm tra chính tả.'),
              ],
            ),
          ),
        ),
      );
    }

    final colors = context.vColors;
    return ListView.separated(
      // t4.css:952 đệm 34 — SafeArea của showVBottomSheet đã đệm đáy.
      padding: EdgeInsets.zero,
      itemCount: state.items.length,
      separatorBuilder: (_, _) => Divider(indent: 68, height: 1, color: colors.borderDefault),
      itemBuilder: (context, index) {
        final customer = state.items[index];
        final selected = customer.partnerId == widget.selectedId;
        final subline = priceRuleCustomerSubline(customer);

        return Semantics(
          button: true,
          selected: selected,
          label: customer.displayName,
          child: Material(
            key: ValueKey('price_rule_pick_customer_${customer.partnerId}'),
            color: selected ? colors.surfaceBrand : Colors.transparent,
            child: InkWell(
              onTap: () => _pick(customer),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64), // t4.css:955
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ), // t4.css:955
                  child: Row(
                    children: [
                      VAvatar(
                        name: customer.displayName,
                        size: 40,
                        textSize: 14,
                        backgroundColor: selected ? colors.surface : colors.successBg,
                      ),
                      const SizedBox(width: 12), // t4.css:955
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              customer.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.bodyDefault.copyWith(
                                fontSize: 15, // t4.css:959
                                height: 20 / 15, // t4.css:959
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                            if (subline != null) ...[
                              const SizedBox(height: 2), // t4.css:958
                              Text(
                                subline,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: VTypography.bodySmall.copyWith(
                                  height: 18 / 13, // t4.css:960
                                  color: colors.textSecondary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (selected) ...[
                        const SizedBox(width: 12), // t4.css:955
                        VIcon(
                          icon: VIcons.check,
                          size: 20, // t4.css:961
                          color: colors.textBrand,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
