import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/price_rule_detail_cubit.dart';
import '../../routing/pricing_subroute_page.dart';
import 'price_rule_disable_prompt.dart';
import 'price_rule_reenable_prompt.dart';

/// Kết quả đóng lời nhắc tắt / bật lại giá riêng (T4-F5 Q18).
enum PriceRulePromptOutcome { cancelled, done, failed, edit }

/// Mở lời nhắc tắt giá riêng theo khổ màn (sheet iPhone / hộp 480 web, T4-F5 Q18).
Future<PriceRulePromptOutcome> promptPriceRuleDisable(
  BuildContext context, {
  required CustomerPriceRuleDetailDto rule,
  required PriceRuleDetailCubit cubit,
}) async {
  final isDialog = PricingSubrouteScope.maybeOf(context)?.isDialog ?? false;
  final prompt = PriceRuleDisablePrompt(
    key: const Key('wgt_e02_u07_fr01_01'),
    rule: rule,
    cubit: cubit,
    dialog: isDialog,
  );
  final PriceRulePromptOutcome? result;
  if (isDialog) {
    result = await showDialog<PriceRulePromptOutcome>(
      context: context,
      useRootNavigator: true,
      barrierColor: VColors.neutral900.withValues(alpha: 0.48),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: prompt,
        ),
      ),
    );
  } else {
    result = await showVBottomSheet<PriceRulePromptOutcome>(
      context: context,
      title: 'Tắt giá riêng',
      semanticLabel: 'Xác nhận tắt giá riêng',
      child: prompt,
    );
  }
  return result ?? PriceRulePromptOutcome.cancelled;
}

/// Mở lời nhắc bật lại giá riêng theo khổ màn (sheet iPhone / hộp 480 web, T4-F5 Q18).
Future<PriceRulePromptOutcome> promptPriceRuleReenable(
  BuildContext context, {
  required CustomerPriceRuleDetailDto rule,
  required PriceRuleDetailCubit cubit,
}) async {
  final isDialog = PricingSubrouteScope.maybeOf(context)?.isDialog ?? false;
  final prompt = PriceRuleReenablePrompt(
    key: const Key('wgt_e02_u08_fr01_01'),
    rule: rule,
    cubit: cubit,
    dialog: isDialog,
  );
  final PriceRulePromptOutcome? result;
  if (isDialog) {
    result = await showDialog<PriceRulePromptOutcome>(
      context: context,
      useRootNavigator: true,
      barrierColor: VColors.neutral900.withValues(alpha: 0.48),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: prompt,
        ),
      ),
    );
  } else {
    result = await showVBottomSheet<PriceRulePromptOutcome>(
      context: context,
      title: 'Bật lại giá riêng',
      semanticLabel: 'Xác nhận bật lại giá riêng',
      child: prompt,
    );
  }
  return result ?? PriceRulePromptOutcome.cancelled;
}
