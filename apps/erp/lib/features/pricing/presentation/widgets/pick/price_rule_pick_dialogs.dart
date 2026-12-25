import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_customer_pick_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_pick_state.dart';
import 'package:erp/features/pricing/logic/price_rule_pick_view.dart';
import 'package:erp/features/pricing/logic/price_rule_product_pick_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'price_rule_pick_dialog_frame.dart';

/// PR-05 Web — Hộp chọn khách hàng (T4-F4 Q13, Q15, Q17, Q19, Q22).
class PriceRuleCustomerPickDialog extends StatefulWidget {
  const PriceRuleCustomerPickDialog({super.key, this.selectedId});

  final String? selectedId;

  @override
  State<PriceRuleCustomerPickDialog> createState() => _PriceRuleCustomerPickDialogState();
}

class _PriceRuleCustomerPickDialogState extends State<PriceRuleCustomerPickDialog> {
  final TextEditingController _searchController = TextEditingController();
  bool _done = false;

  static const _columns = [
    PriceRulePickColumn(width: 32),
    PriceRulePickColumn(label: 'Khách hàng', flex: 14),
    PriceRulePickColumn(label: 'Liên hệ', flex: 10),
    PriceRulePickColumn(label: 'Vai trò', width: 110),
    PriceRulePickColumn(width: 20),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _pick(PartnerListItemDto customer) {
    if (_done) return;
    _done = true;
    Navigator.of(context).pop(customer);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PriceRuleCustomerPickCubit>();

    return BlocBuilder<PriceRuleCustomerPickCubit, PriceRulePickState<PartnerListItemDto>>(
      builder: (context, state) {
        final Widget? replaceTableWith;
        if (state.status == PriceRulePickStatus.failed) {
          replaceTableWith = PriceRulePickDialogCenterState(
            icon: VIcons.error,
            title: 'Đã xảy ra lỗi',
            description: 'Không tải được danh sách khách hàng.',
            onRetry: cubit.retry,
          );
        } else if (state.status == PriceRulePickStatus.loaded && state.items.isEmpty) {
          replaceTableWith = const PriceRulePickDialogCenterState(
            icon: VIcons.person,
            title: 'Không tìm thấy khách hàng',
            description: 'Thử từ khóa khác hoặc kiểm tra chính tả.',
          );
        } else {
          replaceTableWith = null;
        }

        final tableBody = state.status == PriceRulePickStatus.loading && state.items.isEmpty
            ? const PriceRulePickDialogSkeleton(columns: _columns, rowCount: 5)
            : ListView.builder(
                shrinkWrap: true,
                itemCount: state.items.length,
                itemBuilder: (context, index) => _CustomerRow(
                  customer: state.items[index],
                  selected: state.items[index].partnerId == widget.selectedId,
                  showBottomBorder: index < state.items.length - 1,
                  onTap: () => _pick(state.items[index]),
                ),
              );

        return PriceRulePickDialogFrame(
          dialogKey: const Key('price_rule_customer_pick_dialog'),
          title: 'Chọn khách hàng',
          searchHint: 'Tìm tên hoặc số điện thoại khách hàng...',
          searchController: _searchController,
          onSearch: cubit.search,
          onClear: () {
            _searchController.clear();
            cubit.search('');
          },
          columns: _columns,
          replaceTableWith: replaceTableWith,
          tableBody: tableBody,
        );
      },
    );
  }
}

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({
    required this.customer,
    required this.selected,
    required this.showBottomBorder,
    required this.onTap,
  });

  final PartnerListItemDto customer;
  final bool selected;
  final bool showBottomBorder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final contact = _nonEmpty(customer.email) ?? _nonEmpty(customer.phone);

    return PriceRulePickDialogRow(
      key: ValueKey('price_rule_pick_customer_${customer.partnerId}'),
      columns: _PriceRuleCustomerPickDialogState._columns,
      selected: selected,
      showBottomBorder: showBottomBorder,
      label: customer.displayName,
      onTap: onTap,
      cells: [
        VAvatar(
          name: customer.displayName,
          size: 32, // t4.css:655
          textSize: 12, // t4.css:655
          backgroundColor: colors.successBg,
        ),
        Text(
          customer.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: VTypography.bodyDefault.copyWith(
            height: 22 / 14, // t4.css:651
            fontWeight: FontWeight.w600,
            color: selected ? colors.textBrand : colors.textPrimary,
          ),
        ),
        Text(
          contact ?? '—',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: VTypography.bodySmall.copyWith(
            height: 20 / 13, // t4.css:652
            fontWeight: FontWeight.w500,
            color: colors.textSecondary,
          ),
        ),
        _RolePill(label: priceRuleCustomerRoleLabel(customer.roles)),
        selected
            ? VIcon(
                icon: VIcons.check,
                size: 18, // t4.css:659
                color: colors.primary,
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}

/// PR-06 Web — Hộp chọn sản phẩm (T4-F4 Q13, Q15, Q17, Q19, Q22).
class PriceRuleProductPickDialog extends StatefulWidget {
  const PriceRuleProductPickDialog({super.key, this.selectedId});

  final String? selectedId;

  @override
  State<PriceRuleProductPickDialog> createState() => _PriceRuleProductPickDialogState();
}

class _PriceRuleProductPickDialogState extends State<PriceRuleProductPickDialog> {
  final TextEditingController _searchController = TextEditingController();
  bool _done = false;

  static const _columns = [
    PriceRulePickColumn(width: 32),
    PriceRulePickColumn(label: 'Sản phẩm', flex: 16),
    PriceRulePickColumn(label: 'Giá hiện tại', width: 120, numeric: true),
    PriceRulePickColumn(label: 'Đơn vị cơ bản', width: 120),
    PriceRulePickColumn(width: 20),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _pick(PriceRuleProductOption product) {
    if (_done) return;
    _done = true;
    Navigator.of(context).pop(product);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PriceRuleProductPickCubit>();

    return BlocBuilder<PriceRuleProductPickCubit, PriceRulePickState<PriceRuleProductOption>>(
      builder: (context, state) {
        final Widget? replaceTableWith;
        if (state.status == PriceRulePickStatus.failed) {
          replaceTableWith = PriceRulePickDialogCenterState(
            icon: VIcons.error,
            title: 'Đã xảy ra lỗi',
            description: 'Không tải được danh sách sản phẩm.',
            onRetry: cubit.retry,
          );
        } else if (state.status == PriceRulePickStatus.loaded && state.items.isEmpty) {
          replaceTableWith = const PriceRulePickDialogCenterState(
            icon: VIcons.inventory,
            title: 'Không tìm thấy sản phẩm',
            description: 'Thử từ khóa khác hoặc kiểm tra chính tả.',
          );
        } else {
          replaceTableWith = null;
        }

        final tableBody = state.status == PriceRulePickStatus.loading && state.items.isEmpty
            ? const PriceRulePickDialogSkeleton(columns: _columns, rowCount: 5)
            : ListView.builder(
                shrinkWrap: true,
                itemCount: state.items.length,
                itemBuilder: (context, index) => _ProductRow(
                  product: state.items[index],
                  selected: state.items[index].productId == widget.selectedId,
                  showBottomBorder: index < state.items.length - 1,
                  onTap: () => _pick(state.items[index]),
                ),
              );

        return PriceRulePickDialogFrame(
          dialogKey: const Key('price_rule_product_pick_dialog'),
          title: 'Chọn sản phẩm',
          searchHint: 'Tìm tên sản phẩm...',
          searchController: _searchController,
          onSearch: cubit.search,
          onClear: () {
            _searchController.clear();
            cubit.search('');
          },
          columns: _columns,
          replaceTableWith: replaceTableWith,
          tableBody: tableBody,
        );
      },
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.selected,
    required this.showBottomBorder,
    required this.onTap,
  });

  final PriceRuleProductOption product;
  final bool selected;
  final bool showBottomBorder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final base = product.baseUnit;

    return PriceRulePickDialogRow(
      key: ValueKey('price_rule_pick_product_${product.productId}'),
      columns: _PriceRuleProductPickDialogState._columns,
      selected: selected,
      showBottomBorder: showBottomBorder,
      label: product.productName,
      onTap: onTap,
      cells: [
        Container(
          width: 32, // t4.css:655
          height: 32, // t4.css:655
          decoration: BoxDecoration(
            color: VColors.neutral100,
            borderRadius: BorderRadius.circular(8), // t4.css:656
          ),
          child: Center(
            child: VIcon(
              icon: VIcons.inventory,
              size: 16, // t4.css:656
              color: colors.textSecondary,
            ),
          ),
        ),
        Text(
          product.productName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: VTypography.bodyDefault.copyWith(
            height: 22 / 14, // t4.css:651
            fontWeight: FontWeight.w600,
            color: selected ? colors.textBrand : colors.textPrimary,
          ),
        ),
        _MonoPriceCell(
          amountMinor: base?.listPriceMinor,
          currencyCode: product.currencyCode,
        ),
        Text(
          base?.unitName ?? '—',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: VTypography.bodySmall.copyWith(
            height: 20 / 13, // t4.css:652
            fontWeight: FontWeight.w500,
            color: colors.textSecondary,
          ),
        ),
        selected
            ? VIcon(
                icon: VIcons.check,
                size: 18, // t4.css:659
                color: colors.primary,
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}

/// PR-07 Web — Hộp chọn đơn vị bán (T4-F4 Q13, Q15, Q16, Q17, Q22).
class PriceRuleUnitPickDialog extends StatefulWidget {
  const PriceRuleUnitPickDialog({
    super.key,
    required this.productName,
    this.selectedId,
  });

  final String productName;
  final String? selectedId;

  @override
  State<PriceRuleUnitPickDialog> createState() => _PriceRuleUnitPickDialogState();
}

class _PriceRuleUnitPickDialogState extends State<PriceRuleUnitPickDialog> {
  bool _done = false;

  static const _columns = [
    PriceRulePickColumn(label: 'Đơn vị bán', flex: 10),
    PriceRulePickColumn(label: 'Giá hiện tại', width: 120, numeric: true),
    PriceRulePickColumn(label: 'Giá sàn', width: 120, numeric: true),
    PriceRulePickColumn(width: 120),
    PriceRulePickColumn(width: 20),
  ];

  void _pick(PriceRuleUnitOption unit) {
    if (_done) return;
    _done = true;
    Navigator.of(context).pop(unit);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PriceRuleProductPickCubit>();

    return BlocBuilder<PriceRuleProductPickCubit, PriceRulePickState<PriceRuleProductOption>>(
      builder: (context, state) {
        final product = state.items.isNotEmpty ? state.items.first : null;
        final units = product?.units ?? const <PriceRuleUnitOption>[];
        final currencyCode = product?.currencyCode ?? 'VND';

        final Widget? replaceTableWith;
        if (state.status == PriceRulePickStatus.failed) {
          replaceTableWith = PriceRulePickDialogCenterState(
            icon: VIcons.error,
            title: 'Đã xảy ra lỗi',
            description: 'Không tải được danh sách đơn vị bán.',
            onRetry: cubit.retry,
          );
        } else if (state.status == PriceRulePickStatus.loaded && units.isEmpty) {
          replaceTableWith = const PriceRulePickDialogCenterState(
            icon: VIcons.straighten,
            title: 'Chưa có đơn vị bán',
            description: 'Sản phẩm này chưa được cấu hình đơn vị bán.',
          );
        } else {
          replaceTableWith = null;
        }

        final tableBody = state.status == PriceRulePickStatus.loading && state.items.isEmpty
            ? const PriceRulePickDialogSkeleton(
                columns: _columns,
                rowCount: 4,
                includeLeadingCircle: false,
              )
            : ListView.builder(
                shrinkWrap: true,
                itemCount: units.length,
                itemBuilder: (context, index) => _UnitRow(
                  unit: units[index],
                  currencyCode: currencyCode,
                  selected: units[index].productUnitId == widget.selectedId,
                  showBottomBorder: index < units.length - 1,
                  onTap: units[index].hasPriceBand
                      ? () => _pick(units[index])
                      : null,
                ),
              );

        return PriceRulePickDialogFrame(
          dialogKey: const Key('price_rule_unit_pick_dialog'),
          title: 'Chọn đơn vị bán',
          subtitle: widget.productName,
          columns: _columns,
          replaceTableWith: replaceTableWith,
          tableBody: tableBody,
        );
      },
    );
  }
}

class _UnitRow extends StatelessWidget {
  const _UnitRow({
    required this.unit,
    required this.currencyCode,
    required this.selected,
    required this.showBottomBorder,
    required this.onTap,
  });

  final PriceRuleUnitOption unit;
  final String currencyCode;
  final bool selected;
  final bool showBottomBorder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return PriceRulePickDialogRow(
      key: ValueKey('price_rule_pick_unit_${unit.productUnitId}'),
      columns: _PriceRuleUnitPickDialogState._columns,
      selected: selected,
      showBottomBorder: showBottomBorder,
      label: unit.unitName,
      onTap: onTap,
      cells: [
        Text(
          unit.unitName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: VTypography.bodyDefault.copyWith(
            height: 22 / 14, // t4.css:651
            fontWeight: FontWeight.w600,
            color: selected ? colors.textBrand : colors.textPrimary,
          ),
        ),
        _MonoPriceCell(
          amountMinor: unit.listPriceMinor,
          currencyCode: currencyCode,
        ),
        _MonoPriceCell(
          amountMinor: unit.floorPriceHidden ? null : unit.floorPriceMinor,
          currencyCode: currencyCode,
        ),
        unit.isBase ? const _RolePill(label: 'Đơn vị cơ bản') : const SizedBox.shrink(),
        selected
            ? VIcon(
                icon: VIcons.check,
                size: 18, // t4.css:659
                color: colors.primary,
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}

class _MonoPriceCell extends StatelessWidget {
  const _MonoPriceCell({required this.amountMinor, required this.currencyCode});

  final int? amountMinor;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    if (amountMinor == null) {
      return Text(
        '—',
        textAlign: TextAlign.right,
        style: VTypography.bodyDefault.copyWith(color: colors.textMuted),
      );
    }
    return Text(
      MoneyFormatter.format(
        amountMinor: amountMinor!,
        currencyCode: currencyCode,
      ),
      textAlign: TextAlign.right,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: VTypography.monoNumeric.copyWith(
        fontWeight: FontWeight.w500,
        color: colors.textPrimary,
      ),
    );
  }
}

class _RolePill extends StatelessWidget {
  const _RolePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 1,
        ), // t4.css:657
        decoration: BoxDecoration(
          color: VColors.neutral150,
          borderRadius: BorderRadius.circular(VRadius.pill),
        ),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: VTypography.caption.copyWith(
            height: 18 / 12, // t4.css:657
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

String? _nonEmpty(String? s) {
  if (s == null) return null;
  final trimmed = s.trim();
  return trimmed.isEmpty ? null : trimmed;
}
