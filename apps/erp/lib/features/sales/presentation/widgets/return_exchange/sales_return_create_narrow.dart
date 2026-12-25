import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_session_state.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_view.dart';
import 'package:flutter/material.dart';

import 'sales_return_round_stepper.dart';

/// SG-12 iPhone / hẹp (T5-F7 Q1, Q4, Q5, Q9, Q10, ← `createPage` `.t5rk-*`).
class SalesReturnCreateNarrow extends StatelessWidget {
  const SalesReturnCreateNarrow({
    super.key,
    required this.state,
    required this.showProceedBar,
    required this.onBack,
    required this.onReload,
    required this.onReturnQuantityChanged,
    required this.onExchangeQuantityChanged,
    required this.onAddExchangePressed,
    required this.onProceed,
  });

  final SalesReturnExchangeSessionState state;
  final bool showProceedBar;
  final VoidCallback onBack;
  final VoidCallback onReload;
  final void Function(String unitId, int quantityMicros) onReturnQuantityChanged;
  final void Function(String productUnitId, int quantityMicros) onExchangeQuantityChanged;
  final VoidCallback onAddExchangePressed;
  final VoidCallback onProceed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final width = MediaQuery.sizeOf(context).width;
    final maxBodyWidth = width >= 840 ? 720.0 : double.infinity; // Q1

    return Scaffold(
      key: const Key('wgt_sg11_return_create_page'),
      backgroundColor: colors.background,
      body: Column(
        children: [
          _NarrowTopBar(title: 'Đổi/trả hàng', onBack: onBack),
          Expanded(child: _buildBody(context, maxBodyWidth)),
        ],
      ),
      bottomNavigationBar: showProceedBar
          ? _NarrowProceedBar(
              state: state,
              maxBodyWidth: maxBodyWidth,
              onProceed: onProceed,
            )
          : null,
    );
  }

  Widget _buildBody(BuildContext context, double maxBodyWidth) {
    final colors = context.vColors;
    switch (state.status) {
      case SalesReturnExchangeSessionStatus.initial:
      case SalesReturnExchangeSessionStatus.loading:
        return const Center(
          key: Key('wgt_sg11_loading'),
          child: SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(),
          ),
        );
      case SalesReturnExchangeSessionStatus.blocked:
        final desc = state.blockers.map((b) => b.message).join(' ');
        return Center(
          key: const Key('wgt_sg11_blocked'),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: VEmptyState(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VEmptyHeader(
                    children: [
                      VEmptyMedia(
                        tone: VComponentTone.warning,
                        icon: VIcons.lock,
                      ),
                      VEmptyTitle('Không thể đổi/trả đơn ${state.orderNumber}'),
                      VEmptyDescription(
                        desc.isNotEmpty ? desc : 'Không thể đổi/trả.',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  VEmptyContent(
                    child: VButton(
                      key: const Key('btn_sg11_reload'),
                      label: 'Tải lại',
                      variant: VButtonVariant.secondary,
                      onPressed: onReload,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      case SalesReturnExchangeSessionStatus.failure:
        if (state.returnableLines.isEmpty) {
          return Center(
            key: const Key('wgt_sg11_error'),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: VEmptyState(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VEmptyHeader(
                      children: [
                        VEmptyMedia(
                          tone: VComponentTone.danger,
                          icon: VIcons.warning,
                        ),
                        const VEmptyTitle('Không thể tải phiên đổi/trả'),
                        VEmptyDescription(
                          state.screenError ?? 'Không thể tải phiên đổi/trả.',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    VEmptyContent(
                      child: VButton(
                        key: const Key('btn_sg11_reload'),
                        label: 'Thử lại',
                        variant: VButtonVariant.secondary,
                        onPressed: onReload,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return _buildReady(context, colors, maxBodyWidth);
      case SalesReturnExchangeSessionStatus.ready:
      case SalesReturnExchangeSessionStatus.saving:
      case SalesReturnExchangeSessionStatus.stale:
      case SalesReturnExchangeSessionStatus.retryableFailure:
      case SalesReturnExchangeSessionStatus.discarded:
        return _buildReady(context, colors, maxBodyWidth);
    }
  }

  Widget _buildReady(
    BuildContext context,
    VColorScheme colors,
    double maxBodyWidth,
  ) {
    final isSaving = state.status == SalesReturnExchangeSessionStatus.saving;
    final hasReturn = state.returnEdits.any((e) => e.quantityMicros > 0);
    final editById = {
      for (final e in state.returnEdits) e.salesOrderLineId: e,
    };

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxBodyWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16), // t5.css:2110
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 2, 2, 0), // t5.css:2112
                child: Text.rich(
                  TextSpan(
                    text: state.orderNumber,
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                    children: [
                      TextSpan(
                        text: ' · ${state.customerDisplayName}',
                        style: VTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (state.screenError != null) ...[
                const SizedBox(height: 10), // t5.css:2114
                VBanner(
                  key: const Key('wgt_sg11_screen_error'),
                  status: state.status == SalesReturnExchangeSessionStatus.stale
                      ? VBannerStatus.info
                      : VBannerStatus.error,
                  title: state.screenError!,
                  trailing: VButton(
                    key: const Key('btn_sg11_retry'),
                    label: 'Thử lại',
                    variant: VButtonVariant.secondary,
                    size: VButtonSize.small,
                    onPressed: isSaving ? null : onReload,
                  ),
                ),
              ],
              if (state.fieldError != null) ...[
                const SizedBox(height: 10),
                VBanner(
                  key: const Key('wgt_sg11_field_error'),
                  status: VBannerStatus.warning,
                  title: state.fieldError!,
                ),
              ],
              const _GroupCaption(title: 'Hàng trả', hint: ' · chọn số lượng trả'),
              _GroupCard(
                children: [
                  for (final line in state.returnableLines)
                    _NarrowReturnRow(
                      line: line,
                      view: returnLineView(line, editById[line.unitId]),
                      isSaving: isSaving,
                      onChanged: (qty) => onReturnQuantityChanged(
                        line.unitId,
                        qty * QuantityDto.scale,
                      ),
                    ),
                ],
              ),
              const _GroupCaption(title: 'Hàng đổi', hint: ' · không bắt buộc'),
              _GroupCard(
                children: [
                  for (final ex in state.exchangeEdits)
                    _NarrowExchangeRow(
                      edit: ex,
                      shortageText: state.exchangeShortageText(ex),
                      isSaving: isSaving,
                      onChanged: (qty) => onExchangeQuantityChanged(
                        ex.productUnitId,
                        qty * QuantityDto.scale,
                      ),
                    ),
                  _AddExchangeButton(
                    enabled: hasReturn && !isSaving,
                    onPressed: onAddExchangePressed,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NarrowTopBar extends StatelessWidget {
  const _NarrowTopBar({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: colors.surface,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 56, // ds.js:183, t5.css:38-43 (prototype, khác Q4)
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.borderDefault)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                child: IconButton(
                  key: const Key('btn_sg11_back'),
                  icon: VIcon(icon: VIcons.chevronLeft, color: colors.textPrimary),
                  onPressed: onBack,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.headingH3.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupCaption extends StatelessWidget {
  const _GroupCaption({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 6), // t5.css:2115
      child: Text.rich(
        TextSpan(
          text: title,
          style: VTypography.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
          children: [
            TextSpan(
              text: hint,
              style: VTypography.caption.copyWith(
                fontWeight: FontWeight.w400,
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 14, color: colors.borderDefault),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _NarrowReturnRow extends StatelessWidget {
  const _NarrowReturnRow({
    required this.line,
    required this.view,
    required this.isSaving,
    required this.onChanged,
  });

  final ReturnableOrderLineDto line;
  final ReturnLineView view;
  final bool isSaving;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final priceText = MoneyFormatter.formatMinor(line.originalUnitPrice.amountMinor);
    final active = view.qty > 0;

    return Opacity(
      opacity: view.done ? 0.5 : 1, // t5.css:2347
      child: Container(
        constraints: const BoxConstraints(minHeight: 58), // t5.css:2120
        color: active ? colors.surfaceBrand : Colors.transparent,
        padding: const EdgeInsets.fromLTRB(14, 8, 10, 8), // t5.css:2120
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    line.product.displayName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodySmall.copyWith(
                      height: 18 / 13,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$priceText/${line.unit.unitName} · ${view.sub}',
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                      color: colors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SalesReturnRoundStepper(
              key: Key('qty_return_${line.unitId}'),
              id: line.unitId,
              quantity: view.qty,
              max: view.remaining,
              enabled: !isSaving && !view.done,
              onDecrement: () => onChanged(view.qty - 1),
              onIncrement: () => onChanged(view.qty + 1),
            ),
          ],
        ),
      ),
    );
  }
}

class _NarrowExchangeRow extends StatelessWidget {
  const _NarrowExchangeRow({
    required this.edit,
    required this.shortageText,
    required this.isSaving,
    required this.onChanged,
  });

  final SalesExchangeLineEdit edit;
  final String? shortageText;
  final bool isSaving;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final qty = edit.quantityMicros ~/ QuantityDto.scale;
    final priceText = MoneyFormatter.formatMinor(edit.unitPrice.amountMinor);

    return Container(
      constraints: const BoxConstraints(minHeight: 58), // t5.css:2120
      padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  edit.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodySmall.copyWith(
                    height: 18 / 13,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$priceText/${edit.unitLabel}',
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (shortageText != null)
                  Text(
                    shortageText!,
                    key: Key('txt_exchange_shortage_${edit.productUnitId}'),
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.danger,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SalesReturnRoundStepper(
            key: Key('qty_exchange_${edit.productUnitId}'),
            id: edit.productUnitId,
            quantity: qty,
            enabled: !isSaving,
            onDecrement: () => onChanged(qty - 1),
            onIncrement: () => onChanged(qty + 1),
          ),
        ],
      ),
    );
  }
}

class _AddExchangeButton extends StatelessWidget {
  const _AddExchangeButton({
    required this.enabled,
    required this.onPressed,
  });

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final fg = enabled ? colors.textBrand : colors.textMuted;
    return InkWell(
      key: const Key('btn_add_exchange_product'),
      onTap: enabled ? onPressed : null,
      child: SizedBox(
        height: 44, // t5.css:2129
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              VIcon(icon: VIcons.add, size: 18, color: fg),
              const SizedBox(width: 8),
              Text(
                'Chọn hàng đổi',
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NarrowProceedBar extends StatelessWidget {
  const _NarrowProceedBar({
    required this.state,
    required this.maxBodyWidth,
    required this.onProceed,
  });

  final SalesReturnExchangeSessionState state;
  final double maxBodyWidth;
  final VoidCallback onProceed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final sum = expectedSummary(state);
    final isSaving = state.status == SalesReturnExchangeSessionStatus.saving;
    final diffColor = switch (sum.tone) {
      ReturnDiffTone.warning => colors.warning,
      ReturnDiffTone.success => colors.success,
      ReturnDiffTone.neutral => colors.textPrimary,
    };

    return Container(
      key: const Key('wgt_sg11_expected_summary'),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.center,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxBodyWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12), // t5.css:2132
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          'Trả ${MoneyFormatter.formatMinor(sum.returnMinor)} · Đổi ${MoneyFormatter.formatMinor(sum.exchangeMinor)}',
                          style: VTypography.caption.copyWith(
                            fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                            color: colors.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Chênh lệch',
                            style: VTypography.caption.copyWith(
                              fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                              color: colors.textSecondary,
                            ),
                          ),
                          Text(
                            signedDiffNarrow(sum.diffMinor),
                            style: TextStyle(
                              fontSize: 18, // t5.css:2138
                              height: 22 / 18,
                              fontWeight: FontWeight.w700,
                              color: diffColor,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8), // t5.css:2132
                  SizedBox(
                    height: 44, // Q4
                    child: VButton(
                      key: const Key('btn_sg11_proceed_settle'),
                      label: isSaving ? 'Đang lưu...' : 'Tiếp tục',
                      fullWidth: true,
                      onPressed: state.canProceed && !isSaving ? onProceed : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
