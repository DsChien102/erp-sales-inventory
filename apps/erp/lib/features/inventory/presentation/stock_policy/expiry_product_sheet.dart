import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_cubit.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_rules.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_state.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_view.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_fields.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_rulers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../patterns/inventory_meta_text.dart';

/// Sheet sửa số ngày cận hạn riêng của một SP trên iPhone `.t7tem.t7epm` (Q15, Q19, Q25).
class ExpiryProductSheet extends StatefulWidget {
  const ExpiryProductSheet({
    super.key,
    required this.cubit,
    required this.product,
  });

  final StockPolicyCubit cubit;
  final StockPolicyProduct product;

  static Future<bool?> show(
    BuildContext context, {
    required StockPolicyCubit cubit,
    required StockPolicyProduct product,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.vColors.background, // t7.css:2657
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(VRadius.sheet)),
      ),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: ExpiryProductSheet(cubit: cubit, product: product),
      ),
    );
  }

  @override
  State<ExpiryProductSheet> createState() => _ExpiryProductSheetState();
}

class _ExpiryProductSheetState extends State<ExpiryProductSheet> {
  late final TextEditingController _daysController;
  bool _advancedOpen = false;

  @override
  void initState() {
    super.initState();
    final savedDefault = widget.cubit.state.snapshot?.nearExpiryDays;
    final initial = widget.product.nearExpiryDaysOverride ?? savedDefault;
    _daysController = TextEditingController(
      text: initial?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _daysController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final days = int.parse(_daysController.text.trim());
    final ok = await widget.cubit.saveExpiryOverride(
      widget.product.productId,
      days,
    );
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _useDefault() async {
    final ok = await widget.cubit.saveExpiryOverride(
      widget.product.productId,
      null,
    );
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final p = widget.product;

    return BlocBuilder<StockPolicyCubit, StockPolicyState>(
      builder: (context, state) {
        final snap = state.snapshot;
        final savedDefault = snap?.nearExpiryDays;
        final hasOwn = p.nearExpiryDaysOverride != null;
        final text = _daysController.text;
        final err = overrideDaysError(text);
        final parsedDays =
            (text.trim().isEmpty || err != null) ? null : int.tryParse(text.trim());
        final unchanged = hasOwn && parsedDays == p.nearExpiryDaysOverride;
        final canSave =
            err == null && !unchanged && !state.saving && !state.readOnly;

        final currentDays =
            p.nearExpiryDaysOverride ?? savedDefault ?? 30;
        final rulerView = expiryRuler(
          lots: rulerLotsOf([p]),
          days: parsedDays,
          current: currentDays,
        );

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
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
                // .t7tem-head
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
                              p.name,
                              style: VTypography.headingH3.copyWith(
                                fontSize: 20,
                                height: 26 / 20,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              joinMeta([p.code, 'Số ngày cận hạn riêng']),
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
                            onTap: () => Navigator.of(context).pop(false),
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.status == StockPolicyStatus.conflict ||
                          state.saveError != null) ...[
                        PolicySaveAlerts(
                          state: state,
                          onReload: widget.cubit.reloadKeepingView,
                        ),
                        const SizedBox(height: 12),
                      ],
                      // .t7tem-card.t7epm-card (t7.css:2746)
                      Container(
                        padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                        decoration: BoxDecoration(
                          color: c.surface,
                          border: Border.all(color: c.borderDefault),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ExpiryTrackRuler(
                          view: rulerView,
                          days: parsedDays,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // .t7epm-one (t7.css:2747-2748)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Số ngày cận hạn',
                                  style: VTypography.caption.copyWith(
                                    fontSize: 12,
                                    height: 16 / 12,
                                    fontWeight: FontWeight.w600,
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                PolicyNumberField(
                                  fieldKey: const Key('expiry_sheet_days_field'),
                                  controller: _daysController,
                                  unit: 'ngày',
                                  error: err != null,
                                  semanticLabel: 'Số ngày cận hạn',
                                  onChanged: (_) => setState(() {}),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                savedDefault != null
                                    ? 'Mặc định: $savedDefault ngày'
                                    : 'Mặc định: chưa đặt',
                                style: VTypography.bodySmall.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (err != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                          child: Text(
                            err,
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 16 / 12,
                              fontWeight: FontWeight.w400,
                              color: c.danger,
                            ),
                          ),
                        ),
                      if (err == null) ...[
                        const SizedBox(height: 12),
                        PolicyAfterCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Lô cận hạn sau khi lưu',
                                style: VTypography.bodySmall.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: c.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (rulerView.nearLots.isEmpty)
                                Text(
                                  'Không có lô nào trong khoảng này.',
                                  style: VTypography.bodySmall.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                    color: c.textPrimary,
                                  ),
                                )
                              else
                                for (final lot in rulerView.nearLots)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 16),
                                    child: Text.rich(
                                      TextSpan(
                                        style: VTypography.bodySmall.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w400,
                                          color: c.textPrimary,
                                        ),
                                        children: [
                                          const TextSpan(text: '• '),
                                          TextSpan(
                                            text: lot.code,
                                            style: TextStyle(
                                              fontFamily:
                                                  VTypography.monoFontFamily,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const TextSpan(text: ' · HSD '),
                                          TextSpan(
                                            text: lot.expiryLabel,
                                            style: TextStyle(
                                              fontFamily:
                                                  VTypography.monoFontFamily,
                                            ),
                                          ),
                                          TextSpan(
                                            text: ' · còn ${lot.daysLeft} ngày',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ],
                      // .t7epm-adv (chỉ khi SP đang có số ngày riêng)
                      if (hasOwn) ...[
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: c.surface,
                            border: Border.all(color: c.borderDefault),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              InkWell(
                                key: const Key('expiry_sheet_advanced_toggle'),
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => setState(
                                  () => _advancedOpen = !_advancedOpen,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Nâng cao',
                                            style: VTypography.bodyDefault
                                                .copyWith(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: c.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            savedDefault != null
                                                ? 'Dùng mặc định ($savedDefault ngày)'
                                                : 'Dùng mặc định',
                                            style:
                                                VTypography.bodySmall.copyWith(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w400,
                                              color: c.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      VIcon(
                                        icon: _advancedOpen
                                            ? VIcons.chevronUp
                                            : VIcons.chevronDown,
                                        size: 18,
                                        color: c.textMuted,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (_advancedOpen)
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(14, 0, 14, 12),
                                  child: VButton(
                                    key: const Key(
                                      'expiry_sheet_use_default_btn',
                                    ),
                                    variant: VButtonVariant.secondary,
                                    label: 'Dùng mặc định',
                                    fullWidth: true,
                                    onPressed: (!state.saving && !state.readOnly)
                                        ? _useDefault
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: VButton(
                    key: const Key('expiry_sheet_save_btn'),
                    label: 'Lưu',
                    fullWidth: true,
                    isLoading: state.saving,
                    onPressed: canSave ? _save : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
