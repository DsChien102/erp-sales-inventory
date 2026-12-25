import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_cubit.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_view.dart';
import 'package:flutter/material.dart';
import '../patterns/inventory_meta_text.dart';

/// Sheet Thêm sản phẩm đặt số ngày cận hạn riêng trên iPhone `.t7apm` (Q26, `t7.css:2692-2710`).
/// Trả [StockPolicyProduct] khi chọn một dòng.
class NearExpiryAddSheet extends StatefulWidget {
  const NearExpiryAddSheet({
    super.key,
    required this.products,
  });

  final List<StockPolicyProduct> products;

  static Future<StockPolicyProduct?> show(
    BuildContext context,
    StockPolicyCubit cubit,
  ) {
    final products = (cubit.state.snapshot?.products ?? const [])
        .where((p) => p.isLotTracked && p.nearExpiryDaysOverride == null)
        .toList();

    return showModalBottomSheet<StockPolicyProduct>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.vColors.background, // t7.css:2692
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(VRadius.sheet)),
      ),
      builder: (_) => NearExpiryAddSheet(products: products),
    );
  }

  @override
  State<NearExpiryAddSheet> createState() => _NearExpiryAddSheetState();
}

class _NearExpiryAddSheetState extends State<NearExpiryAddSheet> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final q = normalizePolicySearch(_searchController.text);
    final filtered = widget.products.where((p) {
      if (q.isEmpty) return true;
      return normalizePolicySearch('${p.name} ${p.code}').contains(q);
    }).toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // components.css:879 (.sheet-handle)
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(top: 2, bottom: 14),
                decoration: BoxDecoration(
                  color: VColors.neutral300,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            // .t7apm-head
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Thêm sản phẩm',
                          style: VTypography.headingH3.copyWith(
                            fontSize: 20,
                            height: 26 / 20,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Chọn sản phẩm để đặt số ngày cận hạn riêng',
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            height: 18 / 13,
                            fontWeight: FontWeight.w400,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Transform.translate(
                    offset: const Offset(8, -4),
                    child: Tooltip(
                      message: 'Đóng',
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: VColors.neutral200,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: VIcon(
                              icon: VIcons.close,
                              size: 18,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // .t7apm-search (t7.css:2700-2701)
                    Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: VColors.neutral200,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          VIcon(
                            icon: VIcons.search,
                            size: 18,
                            color: c.textMuted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              key: const Key('add_product_search_field'),
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              style: VTypography.bodyDefault.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: c.textPrimary,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                hintText: 'Tìm sản phẩm theo tên hoặc mã',
                                hintStyle: VTypography.bodyDefault.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: c.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // .t7apm-group
                    Container(
                      decoration: BoxDecoration(
                        color: c.surface,
                        border: Border.all(color: c.borderDefault),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: widget.products.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              child: Text(
                                'Mọi sản phẩm theo lô đã có số ngày riêng.',
                                style: VTypography.bodySmall.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: c.textSecondary,
                                ),
                              ),
                            )
                          : filtered.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  child: Text(
                                    'Không có sản phẩm phù hợp.',
                                    style: VTypography.bodySmall.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                )
                              : Column(
                                  children: [
                                    for (var i = 0; i < filtered.length; i++) ...[
                                      if (i > 0)
                                        Container(
                                          height: 1,
                                          margin: const EdgeInsets.only(left: 16),
                                          color: c.borderDefault,
                                        ),
                                      _AddProductRow(
                                        product: filtered[i],
                                        onTap: () => Navigator.of(context)
                                            .pop(filtered[i]),
                                      ),
                                    ],
                                  ],
                                ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                      child: Text(
                        'Chỉ hiện sản phẩm quản lý theo lô và chưa có số ngày riêng.',
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w400,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddProductRow extends StatelessWidget {
  const _AddProductRow({
    required this.product,
    required this.onTap,
  });

  final StockPolicyProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final lots = product.lots;
    final near = lots.isNotEmpty ? lots.first : null;

    return InkWell(
      key: Key('add_product_row_${product.productId}'),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56), // t7.css:2704
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15, // t7.css:2707
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:2708
                          height: 16 / 12,
                          fontWeight: FontWeight.w400,
                          color: c.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text: joinMeta([product.code, '${lots.length} lô']),
                          ),
                          if (near != null && near.expiry != null) ...[
                            const TextSpan(text: ' · hạn gần nhất '),
                            TextSpan(
                              text: near.expiry!.format(),
                              style: TextStyle(
                                fontFamily: VTypography.monoFontFamily,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              VIcon(
                icon: VIcons.chevronRight,
                size: 18,
                color: c.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
