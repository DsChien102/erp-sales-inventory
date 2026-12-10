import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/config/wide_layout.dart';
import '../../../data/models.dart';
import '../../../logic/product_settings_view.dart';
import '../../../logic/store_price_rule_settings_cubit.dart';
import '../../../logic/store_price_rule_settings_state.dart';
import '../../utils/catalog_currency_formatters.dart';
import '../../widgets/settings/settings_widgets.dart';
import '../../widgets/settings/store_price_rule_web_body.dart';

/// SP-18 Khung giá cửa hàng (Q21, Q22, Q23).
class StorePriceRuleSettingsPage extends StatelessWidget {
  const StorePriceRuleSettingsPage({super.key});

  static const double _exampleBasePrice = 100000;

  @override
  Widget build(BuildContext context) {
    if (isWideLayout(context)) {
      return const StorePriceRuleWebBody();
    }

    final colors = context.vColors;
    return VPageScaffold(
      title: 'Giá sàn & Giá niêm yết',
      showBackButton: true,
      body: BlocBuilder<StorePriceRuleSettingsCubit, StorePriceRuleSettingsState>(
        builder: (context, state) {
          final isLoadingInitial =
              (state.status == StoreRuleLoadStatus.initial ||
                  state.status == StoreRuleLoadStatus.loading) &&
              state.rule == null;
          if (isLoadingInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          final isInitialFailure =
              state.status == StoreRuleLoadStatus.failure && state.rule == null;
          final rule = state.rule;

          if (isInitialFailure) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SettingsErrorBanner(
                  message: state.loadError!,
                  canRetry: state.loadErrorRetryable,
                  onRetry: () => context.read<StorePriceRuleSettingsCubit>().loadRule(),
                ),
              ],
            );
          }

          final historySubtitle = _historySubtitle(rule);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.loadError != null) ...[
                SettingsErrorBanner(
                  message: state.loadError!,
                  canRetry: state.loadErrorRetryable,
                  onRetry: () => context.read<StorePriceRuleSettingsCubit>().loadRule(),
                ),
                const SizedBox(height: 12),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text.rich(
                  TextSpan(
                    style: VTypography.bodySmall.copyWith(
                      height: 20 / 13,
                      color: colors.textSecondary,
                    ),
                    children: [
                      const TextSpan(text: 'Áp dụng cho mọi đơn vị chọn '),
                      TextSpan(
                        text: '"Theo khung giá cửa hàng"',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      const TextSpan(text: ', tính từ Giá cơ sở.'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(VRadius.card),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        children: [
                          Expanded(
                            child: _MobileMetricCell(
                              title: 'Giá niêm yết',
                              value: rule != null
                                  ? storeRulePercent(
                                      rule.listMarkupRatio,
                                      plus: true,
                                    )
                                  : '—',
                              caption: 'Tỷ lệ lãi',
                              valueColor: rule != null ? colors.textBrand : colors.textMuted,
                            ),
                          ),
                          VerticalDivider(
                            width: 1,
                            thickness: 1,
                            color: colors.borderDefault,
                          ),
                          Expanded(
                            child: _MobileMetricCell(
                              title: 'Giá sàn',
                              value: rule != null ? storeRulePercent(rule.floorMarkupRatio) : '—',
                              caption: 'Tỷ lệ sàn',
                              valueColor: rule != null ? colors.textPrimary : colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: VColors.neutral50,
                        border: Border(
                          top: BorderSide(color: colors.borderDefault),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      child: rule == null
                          ? Text(
                              'Chưa cấu hình khung giá cửa hàng. Nhấn Sửa để thiết lập tỷ lệ lãi và giá sàn.',
                              style: VTypography.caption.copyWith(
                                height: 17 / 12,
                                color: colors.textSecondary,
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Text.rich(
                                    TextSpan(
                                      style: VTypography.caption.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                      children: [
                                        const TextSpan(
                                          text: 'Ví dụ với Giá cơ sở ',
                                        ),
                                        TextSpan(
                                          text: formatCatalogCurrency(
                                            _exampleBasePrice,
                                          ),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: colors.textPrimary,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                _exampleLine(
                                  colors,
                                  'Giá niêm yết',
                                  formatCatalogCurrency(
                                    storeRuleExample(
                                      _exampleBasePrice,
                                      rule.listMarkupRatio,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _exampleLine(
                                  colors,
                                  'Giá sàn',
                                  formatCatalogCurrency(
                                    storeRuleExample(
                                      _exampleBasePrice,
                                      rule.floorMarkupRatio,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              VButton(
                key: const Key('btn_edit_store_rule'),
                label: 'Sửa khung giá',
                fullWidth: true,
                onPressed: () => context.push(
                  '/more/product-settings/store-price-rule/edit',
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: Text(
                  'Giá tự cập nhật khi đổi tỷ lệ. Không áp dụng cho đơn vị chọn "Tự động riêng theo cấu hình" hoặc "Nhập thủ công".',
                  style: VTypography.caption.copyWith(
                    height: 17 / 12,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              SettingsRowBlock(
                children: [
                  SettingsRow(
                    rowKey: const Key('btn_store_rule_history'),
                    icon: VIcons.history,
                    title: 'Lịch sử thay đổi',
                    subtitle: historySubtitle,
                    onTap: () => context.push(
                      '/more/product-settings/store-price-rule/history',
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  String _historySubtitle(StorePriceRuleDto? rule) {
    final at = rule?.updatedAt;
    if (rule == null || at == null) {
      return 'Xem các thay đổi khung giá cửa hàng';
    }
    final ict = toIct(at);
    final dd = ict.day.toString().padLeft(2, '0');
    final mm = ict.month.toString().padLeft(2, '0');
    final yyyy = ict.year.toString();
    final hh = ict.hour.toString().padLeft(2, '0');
    final min = ict.minute.toString().padLeft(2, '0');
    return 'Sửa gần nhất $dd/$mm/$yyyy $hh:$min';
  }

  Widget _exampleLine(VColorScheme colors, String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
        ),
        Text(
          amount,
          style: VTypography.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _MobileMetricCell extends StatelessWidget {
  const _MobileMetricCell({
    required this.title,
    required this.value,
    required this.caption,
    required this.valueColor,
  });

  final String title;
  final String value;
  final String caption;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: VTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 28, // t2.css:1485
              height: 40 / 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: VTypography.caption.copyWith(color: colors.textMuted),
          ),
        ],
      ),
    );
  }
}
