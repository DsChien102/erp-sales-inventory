import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_session_state.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_view.dart';
import 'package:flutter/material.dart';

import '../../models/shared/sales_sellable_product_vm.dart';
import '../../support/sales_exchange_product_search.dart';
import '../compose/sales_compose_web_qty_field.dart';
import '../web/sales_web_panel.dart';
import 'package:erp/core/widgets/web_list/web_list.dart';
import 'sales_exchange_search_menu.dart';

/// SG-12 web ≥ 1024 — hai cột (T5-F7 Q1, Q6, Q7, Q8, Q9, Q10, ← `webCreatePage` `.t5x-*`).
class SalesReturnCreateWide extends StatelessWidget {
  const SalesReturnCreateWide({
    super.key,
    required this.state,
    required this.onBack,
    required this.onReload,
    required this.onReturnQuantityChanged,
    required this.onExchangeQuantityChanged,
    required this.searchProducts,
    required this.onAddExchangeProduct,
    required this.onProceed,
    this.searchController,
    this.initiallyOpenPicker = false,
  });

  final SalesReturnExchangeSessionState state;
  final VoidCallback onBack;
  final VoidCallback onReload;
  final void Function(String unitId, int quantityMicros) onReturnQuantityChanged;
  final void Function(String productUnitId, int quantityMicros) onExchangeQuantityChanged;
  final Future<List<SalesProductSelection>> Function(String query) searchProducts;
  final ValueChanged<SalesProductSelection> onAddExchangeProduct;
  final VoidCallback onProceed;
  final SalesExchangeProductSearch? searchController;
  final bool initiallyOpenPicker;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final subtitle = state.customerDisplayName.isNotEmpty
        ? '${state.orderNumber} · ${state.customerDisplayName}'
        : state.orderNumber;

    return ColoredBox(
      key: const Key('wgt_sg11_return_create_page'),
      color: colors.background,
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WebListPageHead(
              dense: true,
              title: 'Đổi/trả hàng',
              subtitle: subtitle.isNotEmpty ? subtitle : null,
              onBack: onBack,
              backKey: const Key('btn_sg11_back'),
            ),
            Expanded(child: _buildBody(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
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
        return _WebStateCard(
          key: const Key('wgt_sg11_blocked'),
          title: 'Không thể đổi/trả đơn ${state.orderNumber}',
          message: desc.isNotEmpty ? desc : 'Không thể đổi/trả.',
          buttonLabel: 'Tải lại',
          onPressed: onReload,
        );
      case SalesReturnExchangeSessionStatus.failure:
        if (state.returnableLines.isEmpty) {
          return _WebStateCard(
            key: const Key('wgt_sg11_error'),
            title: 'Không thể tải phiên đổi/trả',
            message: state.screenError ?? 'Không thể tải phiên đổi/trả.',
            buttonLabel: 'Tải lại',
            onPressed: onReload,
          );
        }
        return _buildGrid(context);
      case SalesReturnExchangeSessionStatus.ready:
      case SalesReturnExchangeSessionStatus.saving:
      case SalesReturnExchangeSessionStatus.stale:
      case SalesReturnExchangeSessionStatus.retryableFailure:
      case SalesReturnExchangeSessionStatus.discarded:
        return _buildGrid(context);
    }
  }

  Widget _buildGrid(BuildContext context) {
    final colors = context.vColors;
    final compact = MediaQuery.sizeOf(context).width < 1180;
    final isSaving = state.status == SalesReturnExchangeSessionStatus.saving;
    final hasReturn = state.returnEdits.any((e) => e.quantityMicros > 0);
    final editById = {
      for (final e in state.returnEdits) e.salesOrderLineId: e,
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(compact ? 20 : 32, 0, compact ? 20 : 32, 24), // Q6
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            // returns-web.js: thẻ trái cao hết khung (.t5c-main), tự cuộn bên trong.
            child: SizedBox(
              height: double.infinity,
              child: SalesWebPanel(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.screenError != null) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          child: VBanner(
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
                        ),
                        Divider(height: 1, color: colors.borderDefault),
                      ],
                      if (state.fieldError != null) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          child: VBanner(
                            key: const Key('wgt_sg11_field_error'),
                            status: VBannerStatus.warning,
                            title: state.fieldError!,
                          ),
                        ),
                        Divider(height: 1, color: colors.borderDefault),
                      ],
                      _WebSection(
                        title: 'Hàng trả',
                        hint: 'Chọn hàng trả và số lượng.',
                        child: _WebReturnTable(
                          lines: state.returnableLines,
                          editById: editById,
                          isSaving: isSaving,
                          compact: compact,
                          onChanged: onReturnQuantityChanged,
                        ),
                      ),
                      Divider(height: 1, color: colors.borderDefault),
                      _WebSection(
                        title: 'Hàng đổi',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SalesExchangeSearchMenu(
                              enabled: hasReturn && !isSaving,
                              searchProducts: searchProducts,
                              onSelected: onAddExchangeProduct,
                              searchController: searchController,
                              initiallyOpen: initiallyOpenPicker,
                            ),
                            if (state.exchangeEdits.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              _WebExchangeTable(
                                edits: state.exchangeEdits,
                                shortageTextOf: state.exchangeShortageText,
                                isSaving: isSaving,
                                compact: compact,
                                onChanged: onExchangeQuantityChanged,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16), // Q6
          SizedBox(
            width: compact ? 300 : 380, // Q6; thu gọn ở 1024 để tên SP không cắt
            child: _WebExpectedSummary(
              state: state,
              isSaving: isSaving,
              onProceed: onProceed,
            ),
          ),
        ],
      ),
    );
  }
}

class _WebStateCard extends StatelessWidget {
  const _WebStateCard({
    super.key,
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48), // t5.css:1167
        child: SizedBox(
          width: 520, // t5.css:1168
          child: SalesWebPanel(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    VIcon(icon: VIcons.warning, size: 20, color: colors.danger),
                    const SizedBox(width: 6), // t5.css:1488
                    Expanded(
                      child: Text(
                        title,
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16), // t5.css:1168
                Text(
                  message,
                  style: VTypography.bodyDefault.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 40, // t5.css:1170
                  child: VButton(
                    key: const Key('btn_sg11_reload'),
                    label: buttonLabel,
                    variant: VButtonVariant.secondary,
                    onPressed: onPressed,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WebSection extends StatelessWidget {
  const _WebSection({
    required this.title,
    this.hint,
    required this.child,
  });

  final String title;
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18), // t5.css:1440
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: VTypography.bodyDefault.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(
              hint!,
              style: VTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _WebReturnTable extends StatelessWidget {
  const _WebReturnTable({
    required this.lines,
    required this.editById,
    required this.isSaving,
    required this.compact,
    required this.onChanged,
  });

  final List<ReturnableOrderLineDto> lines;
  final Map<String, SalesReturnLineEdit> editById;
  final bool isSaving;
  final bool compact;
  final void Function(String unitId, int quantityMicros) onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final gap = compact ? 8.0 : 12.0;
    final boughtW = compact ? 68.0 : 84.0;
    final priceW = compact ? 82.0 : 100.0;
    final qtyW = compact ? 112.0 : 124.0;
    final valueW = compact ? 82.0 : 100.0;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: VColors.neutral50, // t5.css:1449
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14, vertical: 7),
            child: Row(
              children: [
                Expanded(
                  child: Text('Sản phẩm', style: _headStyle(colors)),
                ),
                SizedBox(width: gap),
                SizedBox(
                  width: boughtW,
                  child: Text('Đã mua', textAlign: TextAlign.right, style: _headStyle(colors)),
                ),
                SizedBox(width: gap),
                SizedBox(
                  width: priceW,
                  child: Text('Đơn giá', textAlign: TextAlign.right, style: _headStyle(colors)),
                ),
                SizedBox(width: gap),
                SizedBox(
                  width: qtyW,
                  child: Text('SL trả', textAlign: TextAlign.center, style: _headStyle(colors)),
                ),
                SizedBox(width: gap),
                SizedBox(
                  width: valueW,
                  child: Text('Giá trị', textAlign: TextAlign.right, style: _headStyle(colors)),
                ),
              ],
            ),
          ),
          for (final line in lines) ...[
            Divider(height: 1, color: colors.borderDefault),
            _WebReturnRow(
              line: line,
              view: returnLineView(line, editById[line.unitId]),
              isSaving: isSaving,
              compact: compact,
              onChanged: (qty) => onChanged(line.unitId, qty * QuantityDto.scale),
            ),
          ],
        ],
      ),
    );
  }

  TextStyle _headStyle(VColorScheme colors) => VTypography.caption.copyWith(
    fontWeight: FontWeight.w600,
    color: colors.textSecondary,
  );
}

class _WebReturnRow extends StatelessWidget {
  const _WebReturnRow({
    required this.line,
    required this.view,
    required this.isSaving,
    required this.compact,
    required this.onChanged,
  });

  final ReturnableOrderLineDto line;
  final ReturnLineView view;
  final bool isSaving;
  final bool compact;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final active = view.qty > 0;
    final gap = compact ? 8.0 : 12.0;
    final boughtW = compact ? 68.0 : 84.0;
    final priceW = compact ? 82.0 : 100.0;
    final qtyW = compact ? 112.0 : 124.0;
    final valueW = compact ? 82.0 : 100.0;

    return Opacity(
      opacity: view.done ? 0.5 : 1, // t5.css:2347
      child: Container(
        color: active ? colors.surfaceBrand : Colors.transparent,
        padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14, vertical: 9), // t5.css:1445
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    line.product.displayName,
                    maxLines: compact ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    line.unit.unitName,
                    style: VTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: gap),
            SizedBox(
              width: boughtW,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${view.bought}',
                    style: VTypography.bodyDefault.copyWith(
                      color: colors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    view.done ? 'Đã trả hết' : 'Còn trả ${view.remaining}',
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: gap),
            SizedBox(
              width: priceW,
              child: Text(
                MoneyFormatter.formatMinor(line.originalUnitPrice.amountMinor),
                textAlign: TextAlign.right,
                style: VTypography.bodySmallMono.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            SizedBox(width: gap),
            SizedBox(
              width: qtyW,
              child: Center(
                child: SalesComposeWebQtyField(
                  key: Key('qty_return_${line.unitId}'),
                  lineId: line.unitId,
                  quantity: view.qty,
                  max: view.remaining,
                  zeroClears: true,
                  enabled: !isSaving && !view.done,
                  onCommit: onChanged,
                  onDecrement: () => onChanged(view.qty - 1),
                  onIncrement: () => onChanged(view.qty + 1),
                ),
              ),
            ),
            SizedBox(width: gap),
            SizedBox(
              width: valueW,
              child: Text(
                view.qty > 0 ? MoneyFormatter.formatMinor(view.valueMinor) : '—',
                textAlign: TextAlign.right,
                style: VTypography.bodyDefaultMono.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WebExchangeTable extends StatelessWidget {
  const _WebExchangeTable({
    required this.edits,
    required this.shortageTextOf,
    required this.isSaving,
    required this.compact,
    required this.onChanged,
  });

  final List<SalesExchangeLineEdit> edits;
  final String? Function(SalesExchangeLineEdit edit) shortageTextOf;
  final bool isSaving;
  final bool compact;
  final void Function(String productUnitId, int quantityMicros) onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < edits.length; i++) ...[
            if (i > 0) Divider(height: 1, color: colors.borderDefault),
            _WebExchangeRow(
              edit: edits[i],
              shortageText: shortageTextOf(edits[i]),
              isSaving: isSaving,
              compact: compact,
              onChanged: (qty) => onChanged(
                edits[i].productUnitId,
                qty * QuantityDto.scale,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WebExchangeRow extends StatelessWidget {
  const _WebExchangeRow({
    required this.edit,
    required this.shortageText,
    required this.isSaving,
    required this.compact,
    required this.onChanged,
  });

  final SalesExchangeLineEdit edit;
  final String? shortageText;
  final bool isSaving;
  final bool compact;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final qty = edit.quantityMicros ~/ QuantityDto.scale;
    final valueMinor = edit.unitPrice.amountMinor * qty;
    final gap = compact ? 8.0 : 12.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14, vertical: 9), // t5.css:1445
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  edit.productName,
                  maxLines: compact ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  edit.unitLabel,
                  style: VTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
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
          SizedBox(width: gap),
          SizedBox(
            width: compact ? 82 : 100,
            child: Text(
              MoneyFormatter.formatMinor(edit.unitPrice.amountMinor),
              textAlign: TextAlign.right,
              style: VTypography.bodySmallMono.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
          SizedBox(width: gap),
          SizedBox(
            width: compact ? 112 : 124,
            child: Center(
              child: SalesComposeWebQtyField(
                key: Key('qty_exchange_${edit.productUnitId}'),
                lineId: edit.productUnitId,
                quantity: qty,
                zeroClears: true,
                enabled: !isSaving,
                onCommit: onChanged,
                onDecrement: () => onChanged(qty - 1),
                onIncrement: () => onChanged(qty + 1),
              ),
            ),
          ),
          SizedBox(width: gap),
          SizedBox(
            width: compact ? 82 : 100,
            child: Text(
              MoneyFormatter.formatMinor(valueMinor),
              textAlign: TextAlign.right,
              style: VTypography.bodyDefaultMono.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ),
          SizedBox(width: gap),
          Semantics(
            button: true,
            label: 'Xóa',
            child: InkWell(
              key: Key('btn_exchange_delete_${edit.productUnitId}'),
              borderRadius: BorderRadius.circular(VRadius.input),
              hoverColor: colors.dangerBg, // t5.css:1460
              onTap: isSaving ? null : () => onChanged(0),
              child: SizedBox(
                width: 32, // t5.css:1459
                height: 32,
                child: Center(
                  child: VIcon(
                    icon: VIcons.delete,
                    size: 18,
                    color: isSaving ? colors.textMuted : colors.textMuted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WebExpectedSummary extends StatelessWidget {
  const _WebExpectedSummary({
    required this.state,
    required this.isSaving,
    required this.onProceed,
  });

  final SalesReturnExchangeSessionState state;
  final bool isSaving;
  final VoidCallback onProceed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final sum = expectedSummary(state);
    final (diffBg, diffFg) = switch (sum.tone) {
      ReturnDiffTone.warning => (colors.warningBg, colors.warning),
      ReturnDiffTone.success => (colors.successBg, colors.success),
      ReturnDiffTone.neutral => (VColors.neutral50, colors.textPrimary),
    };

    return SalesWebPanel(
      key: const Key('wgt_sg11_expected_summary'),
      padding: const EdgeInsets.all(16), // Q6
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Tóm tắt dự kiến',
            style: VTypography.headingH3.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          SalesWebKvRow(
            label: 'Giá trị hàng trả',
            value: MoneyFormatter.formatMinor(sum.returnMinor),
          ),
          SalesWebKvRow(
            label: 'Giá trị hàng đổi',
            value: MoneyFormatter.formatMinor(sum.exchangeMinor),
          ),
          const SizedBox(height: 8), // t5.css:1464
          Container(
            padding: const EdgeInsets.all(12), // t5.css:1464
            decoration: BoxDecoration(
              color: diffBg,
              borderRadius: BorderRadius.circular(VRadius.input),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    'Chênh lệch',
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: diffFg,
                    ),
                  ),
                ),
                Text(
                  MoneyFormatter.formatMinor(sum.diffMinor),
                  style: VTypography.headingH3Mono.copyWith(
                    fontSize: 24, // t5.css:1466
                    height: 32 / 24,
                    fontWeight: FontWeight.w700,
                    color: diffFg,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 52, // t5.css:1471
            child: VButton(
              key: const Key('btn_sg11_proceed_settle'),
              label: isSaving ? 'Đang lưu...' : 'Tiếp tục',
              fullWidth: true,
              onPressed: state.canProceed && !isSaving ? onProceed : null,
            ),
          ),
        ],
      ),
    );
  }
}
