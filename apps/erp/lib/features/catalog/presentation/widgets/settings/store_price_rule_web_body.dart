import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models.dart';
import '../../../logic/product_settings_view.dart';
import '../../../logic/store_price_rule_settings_cubit.dart';
import '../../../logic/store_price_rule_settings_state.dart';
import '../../pages/settings/product_settings_area_shell.dart';
import '../../utils/catalog_currency_formatters.dart';
import '../dashed_border_container.dart';
import 'settings_widgets.dart';

/// SP-18 Khung giá cửa hàng trên web (Q21, Q23).
class StorePriceRuleWebBody extends StatelessWidget {
  const StorePriceRuleWebBody({super.key});

  static const double _exampleBasePrice = 80000;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final compact = ProductSettingsLayout.isCompact(context);
    final horizontalPad = compact ? 24.0 : 32.0; // t2.css:1049, 1589

    return BlocBuilder<StorePriceRuleSettingsCubit, StorePriceRuleSettingsState>(
      builder: (context, state) {
        final isLoadingInitial =
            (state.status == StoreRuleLoadStatus.initial ||
                state.status == StoreRuleLoadStatus.loading) &&
            state.rule == null;
        final isInitialFailure = state.status == StoreRuleLoadStatus.failure && state.rule == null;
        final rule = state.rule;

        return ListView(
          padding: EdgeInsets.fromLTRB(horizontalPad, 24, horizontalPad, 32),
          children: [
            if (state.loadError != null && !isInitialFailure) ...[
              SettingsErrorBanner(
                message: state.loadError!,
                canRetry: state.loadErrorRetryable,
                onRetry: () => context.read<StorePriceRuleSettingsCubit>().loadRule(),
              ),
              const SizedBox(height: 16),
            ],
            if (isInitialFailure) ...[
              SettingsErrorBanner(
                message: state.loadError!,
                canRetry: state.loadErrorRetryable,
                onRetry: () => context.read<StorePriceRuleSettingsCubit>().loadRule(),
              ),
              const SizedBox(height: 16),
            ],
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Giá sàn & Giá niêm yết',
                          style: TextStyle(
                            fontSize: 22, // t2.css:1053
                            height: 32 / 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: Text.rich(
                            TextSpan(
                              style: VTypography.bodyDefault.copyWith(
                                height: 22 / 14,
                                fontWeight: FontWeight.w500,
                                color: colors.textSecondary,
                              ),
                              children: [
                                const TextSpan(text: 'Các đơn vị chọn '),
                                TextSpan(
                                  text: '"Theo khung giá cửa hàng"',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const TextSpan(
                                  text:
                                      ' sẽ tự động áp dụng tỷ lệ dưới đây để tính Giá niêm yết và Giá sàn từ Giá cơ sở.',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLoadingInitial && !isInitialFailure) ...[
                    const SizedBox(width: 16),
                    SizedBox(
                      height: 40,
                      child: VButton(
                        key: const Key('btn_edit_store_rule'),
                        label: 'Sửa',
                        leading: VIcons.edit,
                        variant: VButtonVariant.secondary,
                        onPressed: () => context.push(
                          '/more/product-settings/store-price-rule/edit',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (isLoadingInitial)
              SettingsStateBody.loading()
            else if (!isInitialFailure) ...[
              Text(
                'CẤU HÌNH HIỆN TẠI',
                style: VTypography.bodySmall.copyWith(
                  height: 20 / 13,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              if (rule == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Chưa cấu hình khung giá cửa hàng. Nhấn Sửa để thiết lập tỷ lệ lãi và giá sàn.',
                    style: VTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: _RuleTile(
                      icon: VIcons.trendingUp,
                      title: 'Giá niêm yết',
                      subtitle: 'Tỷ lệ lãi so với Giá cơ sở',
                      value: rule != null
                          ? storeRulePercent(rule.listMarkupRatio, plus: true)
                          : '—',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _RuleTile(
                      icon: VIcons.trendingDown,
                      title: 'Giá sàn',
                      subtitle: 'Tỷ lệ sàn so với Giá cơ sở',
                      value: rule != null ? storeRulePercent(rule.floorMarkupRatio) : '—',
                    ),
                  ),
                ],
              ),
              if (rule != null) ...[
                const SizedBox(height: 12),
                _ExampleStrip(rule: rule, basePrice: _exampleBasePrice),
              ],
              const SizedBox(height: 20),
              _NotesBlock(),
              const SizedBox(height: 20),
              _HistoryRow(
                onTap: () => context.push(
                  '/more/product-settings/store-price-rule/history',
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _RuleTile extends StatelessWidget {
  const _RuleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.surfaceBrand,
                  borderRadius: BorderRadius.circular(VRadius.r12),
                ),
                alignment: Alignment.center,
                child: VIcon(icon: icon, size: 20, color: colors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: VTypography.bodyDefault.copyWith(
                        height: 22 / 14,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28, // t2.css:1066
              height: 40 / 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExampleStrip extends StatelessWidget {
  const _ExampleStrip({
    required this.rule,
    required this.basePrice,
  });

  final StorePriceRuleDto rule;
  final double basePrice;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final listExample = storeRuleExample(basePrice, rule.listMarkupRatio);
    final floorExample = storeRuleExample(basePrice, rule.floorMarkupRatio);

    return DashedBorderContainer(
      radius: VRadius.card,
      color: colors.borderStrong,
      dashWidth: 4,
      dashSpace: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _ExCell(
              label: 'Giá cơ sở',
              value: formatCatalogCurrency(basePrice),
            ),
            const SizedBox(width: 20),
            VIcon(icon: VIcons.arrowRight, size: 18, color: colors.textMuted),
            const SizedBox(width: 20),
            _ExCell(
              label: 'Giá niêm yết',
              value: formatCatalogCurrency(listExample),
            ),
            const SizedBox(width: 20),
            _ExCell(
              label: 'Giá sàn',
              value: formatCatalogCurrency(floorExample),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExCell extends StatelessWidget {
  const _ExCell({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: VTypography.caption.copyWith(
            height: 18 / 12,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            height: 24 / 16,
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _NotesBlock extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            VIcon(icon: VIcons.info, size: 16, color: colors.textSecondary),
            const SizedBox(width: 6),
            Text(
              'Lưu ý',
              style: VTypography.bodySmall.copyWith(
                height: 20 / 13,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bulletLine(
                colors,
                'Giá sẽ tự cập nhật cho các đơn vị chọn ',
                ['"Theo khung giá cửa hàng"'],
                '.',
              ),
              const SizedBox(height: 2),
              _bulletLine(
                colors,
                'Không áp dụng cho đơn vị chọn ',
                ['"Tự động riêng theo cấu hình"', '"Nhập thủ công"'],
                '.',
                joiner: ' hoặc ',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bulletLine(
    VColorScheme colors,
    String prefix,
    List<String> bolds,
    String suffix, {
    String joiner = '',
  }) {
    final baseStyle = VTypography.bodySmall.copyWith(
      height: 22 / 13,
      fontWeight: FontWeight.w500,
      color: colors.textSecondary,
    );
    final boldStyle = baseStyle.copyWith(
      fontWeight: FontWeight.w600,
      color: colors.textPrimary,
    );
    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: '• $prefix'),
          for (var i = 0; i < bolds.length; i++) ...[
            if (i > 0) TextSpan(text: joiner),
            TextSpan(text: bolds[i], style: boldStyle),
          ],
          TextSpan(text: suffix),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('btn_store_rule_history'),
        borderRadius: BorderRadius.circular(VRadius.card),
        hoverColor: VColors.neutral50,
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(VRadius.card),
          ),
          child: Row(
            children: [
              VIcon(icon: VIcons.history, size: 18, color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lịch sử thay đổi',
                      style: VTypography.bodyDefault.copyWith(
                        height: 22 / 14,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      'Xem các thay đổi khung giá cửa hàng',
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              VIcon(
                icon: VIcons.chevronRight,
                size: 18,
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
