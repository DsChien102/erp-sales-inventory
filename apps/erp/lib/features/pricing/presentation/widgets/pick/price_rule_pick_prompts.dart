import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_customer_pick_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_product_pick_cubit.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'price_rule_customer_pick_sheet.dart';
import 'price_rule_pick_dialogs.dart';
import 'price_rule_product_unit_pick_sheet.dart';

bool _useDialog(BuildContext context) => PricingSubrouteScope.maybeOf(context)?.isDialog ?? false;

Color _barrierColor() => VColors.neutral900.withValues(alpha: 0.48);

/// Mở sheet (iPhone) hoặc hộp (web) chọn khách hàng (T4-F4 Q11).
Future<PartnerListItemDto?> pickPriceRuleCustomer(
  BuildContext context, {
  String? selectedId,
  required PriceRuleCustomerPickCubit Function() createCubit,
}) {
  if (_useDialog(context)) {
    return showDialog<PartnerListItemDto>(
      context: context,
      useRootNavigator: true,
      barrierColor: _barrierColor(),
      builder: (_) => BlocProvider<PriceRuleCustomerPickCubit>(
        create: (_) => createCubit(),
        child: PriceRuleCustomerPickDialog(selectedId: selectedId),
      ),
    );
  }
  return showVBottomSheet<PartnerListItemDto>(
    context: context,
    semanticLabel: 'Chọn khách hàng',
    child: BlocProvider<PriceRuleCustomerPickCubit>(
      create: (_) => createCubit(),
      child: PriceRuleCustomerPickSheet(
        selectedId: selectedId,
        safeBottom: MediaQuery.viewPaddingOf(context).bottom,
      ),
    ),
  );
}

/// Mở sheet gộp (iPhone) chọn sản phẩm & đơn vị (T4-F4 Q11).
Future<PriceRuleProductUnitPickResult?> pickPriceRuleProductUnit(
  BuildContext context, {
  String? selectedUnitId,
  required PriceRuleProductPickCubit Function() createCubit,
}) {
  return showVBottomSheet<PriceRuleProductUnitPickResult>(
    context: context,
    semanticLabel: 'Chọn sản phẩm & đơn vị',
    child: BlocProvider<PriceRuleProductPickCubit>(
      create: (_) => createCubit(),
      child: PriceRuleProductUnitPickSheet(
        selectedUnitId: selectedUnitId,
        safeBottom: MediaQuery.viewPaddingOf(context).bottom,
      ),
    ),
  );
}

/// Mở hộp (web) chọn sản phẩm (T4-F4 Q11).
Future<PriceRuleProductOption?> pickPriceRuleProduct(
  BuildContext context, {
  String? selectedId,
  required PriceRuleProductPickCubit Function() createCubit,
}) {
  return showDialog<PriceRuleProductOption>(
    context: context,
    useRootNavigator: true,
    barrierColor: _barrierColor(),
    builder: (_) => BlocProvider<PriceRuleProductPickCubit>(
      create: (_) => createCubit(),
      child: PriceRuleProductPickDialog(selectedId: selectedId),
    ),
  );
}

/// Mở hộp (web) chọn đơn vị bán (T4-F4 Q11).
Future<PriceRuleUnitOption?> pickPriceRuleUnit(
  BuildContext context, {
  required String productName,
  String? selectedId,
  required PriceRuleProductPickCubit Function() createCubit,
}) {
  return showDialog<PriceRuleUnitOption>(
    context: context,
    useRootNavigator: true,
    barrierColor: _barrierColor(),
    builder: (_) => BlocProvider<PriceRuleProductPickCubit>(
      create: (_) => createCubit(),
      child: PriceRuleUnitPickDialog(
        productName: productName,
        selectedId: selectedId,
      ),
    ),
  );
}
