import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_settlement_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'sales_return_entitled_narrow.dart';

/// SG-13 iPhone / hẹp — bố cục "kết quả đi đầu" (T5-F7 Q1, Q12, Q14–Q17, Q19, Q25).
class SalesReturnSettleNarrow extends StatefulWidget {
  const SalesReturnSettleNarrow({
    super.key,
    required this.state,
    required this.showConfirmBar,
    required this.onBack,
    required this.onBackToReturn,
    required this.onReload,
    required this.onSettledNowChanged,
    required this.onPaymentMethodChanged,
    required this.onPickDueDate,
    required this.onToggleOffsetTarget,
    required this.onConfirm,
    this.today,
  });

  final SalesReturnExchangeSettlementState state;
  final bool showConfirmBar;
  final VoidCallback onBack;
  final VoidCallback onBackToReturn;
  final VoidCallback onReload;
  final ValueChanged<int?> onSettledNowChanged;
  final ValueChanged<SalesPaymentMethod> onPaymentMethodChanged;
  final VoidCallback onPickDueDate;
  final ValueChanged<String> onToggleOffsetTarget;
  final VoidCallback onConfirm;
  final DateTime? today;

  @override
  State<SalesReturnSettleNarrow> createState() => _SalesReturnSettleNarrowState();
}

class _SalesReturnSettleNarrowState extends State<SalesReturnSettleNarrow> {
  late final TextEditingController _amountCtrl;

  int get _displayAmountMinor {
    final s = widget.state.effectiveSettlement;
    if (s == null) return 0;
    return widget.state.settledNowMinor ?? s.customerCollectMinor;
  }

  String _digitsDot(int minor) {
    final s = MoneyFormatter.formatMinor(minor);
    return s.endsWith('đ') ? s.substring(0, s.length - 1) : s;
  }

  int _parseDigits(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    final clipped = digits.length > 12 ? digits.substring(0, 12) : digits;
    return int.tryParse(clipped) ?? 0;
  }

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController(text: _digitsDot(_displayAmountMinor));
  }

  @override
  void didUpdateWidget(covariant SalesReturnSettleNarrow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextMinor = _displayAmountMinor;
    if (_parseDigits(_amountCtrl.text) != nextMinor) {
      final formatted = _digitsDot(nextMinor);
      _amountCtrl.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  void _onAmountChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      _amountCtrl.clear();
      widget.onSettledNowChanged(0);
      return;
    }
    final parsed = _parseDigits(raw);
    final formatted = _digitsDot(parsed);
    if (_amountCtrl.text != formatted) {
      final oldOffset = _amountCtrl.selection.extentOffset.clamp(0, raw.length);
      final digitsBefore = raw.substring(0, oldOffset).replaceAll(RegExp(r'[^0-9]'), '').length;
      var seen = 0;
      var newOffset = formatted.length;
      for (var i = 0; i < formatted.length; i++) {
        final code = formatted.codeUnitAt(i);
        if (code >= 48 && code <= 57) {
          seen++;
          if (seen >= digitsBefore) {
            newOffset = i + 1;
            break;
          }
        }
      }
      if (digitsBefore == 0) newOffset = 0;
      _amountCtrl.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: newOffset),
      );
    }
    widget.onSettledNowChanged(parsed);
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString().padLeft(4, '0');
    return '$d/$m/$y';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final state = widget.state;
    final isConfirming = state.status == SalesReturnExchangeSettlementStatus.confirming;
    final width = MediaQuery.sizeOf(context).width;
    final maxBodyWidth = width >= 840 ? 720.0 : double.infinity; // Q1

    return Scaffold(
      key: const Key('wgt_sg12_return_settlement_page'),
      backgroundColor: colors.background,
      body: Column(
        children: [
          _SettleTopBar(
            title: 'Quyết toán đổi/trả',
            onBack: isConfirming ? null : widget.onBack,
          ),
          Expanded(child: _buildBody(context, maxBodyWidth)),
        ],
      ),
      bottomNavigationBar: widget.showConfirmBar
          ? _SettleConfirmBar(
              maxBodyWidth: maxBodyWidth,
              isConfirming: isConfirming,
              enabled: state.canConfirm && !isConfirming,
              onConfirm: widget.onConfirm,
            )
          : null,
    );
  }

  Widget _buildBody(BuildContext context, double maxBodyWidth) {
    final colors = context.vColors;
    final state = widget.state;

    switch (state.status) {
      case SalesReturnExchangeSettlementStatus.initial:
      case SalesReturnExchangeSettlementStatus.loading:
        return const Center(
          key: Key('wgt_sg12_loading'),
          child: SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(),
          ),
        );
      case SalesReturnExchangeSettlementStatus.blocked:
        final desc = state.blockers.map((b) => b.message).join(' ');
        return Center(
          key: const Key('wgt_sg12_blocked'),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: VEmptyState(
              child: VEmptyHeader(
                children: [
                  VEmptyMedia(
                    tone: VComponentTone.warning,
                    icon: VIcons.lock,
                  ),
                  const VEmptyTitle('Không thể quyết toán'),
                  VEmptyDescription(desc.isNotEmpty ? desc : 'Không thể quyết toán.'),
                ],
              ),
            ),
          ),
        );
      case SalesReturnExchangeSettlementStatus.failure:
      case SalesReturnExchangeSettlementStatus.stale:
      case SalesReturnExchangeSettlementStatus.retryableFailure:
        if (state.effectiveSettlement == null) {
          final isPriceChanged = state.priceChanged;
          return Center(
            key: const Key('wgt_sg12_failure'),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: VEmptyState(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VEmptyHeader(
                      children: [
                        VEmptyMedia(
                          tone: isPriceChanged ? VComponentTone.warning : VComponentTone.danger,
                          icon: VIcons.warning,
                        ),
                        const VEmptyTitle('Không tải được quyết toán'),
                        VEmptyDescription(
                          state.screenError ??
                              'Không quyết toán được phiếu đổi/trả. Vui lòng thử lại.',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    VEmptyContent(
                      child: VButton(
                        key: Key(
                          isPriceChanged ? 'btn_sg12_back_to_return' : 'btn_sg12_retry',
                        ),
                        label: isPriceChanged ? 'Quay lại đổi/trả' : 'Thử lại',
                        variant: VButtonVariant.secondary,
                        onPressed: isPriceChanged ? widget.onBackToReturn : widget.onReload,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return _buildReady(context, colors, maxBodyWidth);
      case SalesReturnExchangeSettlementStatus.ready:
      case SalesReturnExchangeSettlementStatus.confirming:
      case SalesReturnExchangeSettlementStatus.processing:
      case SalesReturnExchangeSettlementStatus.success:
        if (state.effectiveSettlement == null) {
          return Center(
            key: const Key('wgt_sg12_failure'),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: VEmptyState(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const VEmptyHeader(
                      children: [
                        VEmptyMedia(
                          tone: VComponentTone.danger,
                          icon: VIcons.warning,
                        ),
                        VEmptyTitle('Không tải được quyết toán'),
                        VEmptyDescription('Thiếu kế hoạch quyết toán.'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    VEmptyContent(
                      child: VButton(
                        key: const Key('btn_sg12_retry'),
                        label: 'Thử lại',
                        variant: VButtonVariant.secondary,
                        onPressed: widget.onReload,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return _buildReady(context, colors, maxBodyWidth);
    }
  }

  Widget _buildReady(
    BuildContext context,
    VColorScheme colors,
    double maxBodyWidth,
  ) {
    final state = widget.state;
    final settlement = state.effectiveSettlement!;
    final isConfirming = state.status == SalesReturnExchangeSettlementStatus.confirming;
    final preview = state.offsetPreview;
    final returnMinor = state.valuation?.returnValue.amountMinor ?? 0;
    final exchangeMinor = state.valuation?.exchangeValue.amountMinor ?? 0;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxBodyWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16), // t5.css:2174
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 2, 2, 10), // t5.css:2175
                child: Text.rich(
                  TextSpan(
                    text: state.orderNumber,
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                    children: [
                      if (state.customerDisplayName.isNotEmpty)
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
              if (state.screenError != null && !state.receivableChanged) ...[
                VBanner(
                  key: const Key('wgt_sg12_screen_error'),
                  status: VBannerStatus.warning,
                  title: state.screenError!,
                  // returns.js: nút nằm dưới câu (không đặt bên phải).
                  footer: Align(
                    alignment: Alignment.centerLeft,
                    child: VButton(
                      key: Key(
                        state.priceChanged ? 'btn_sg12_back_to_return' : 'btn_sg12_retry',
                      ),
                      label: state.priceChanged ? 'Quay lại đổi/trả' : 'Tải lại',
                      variant: VButtonVariant.secondary,
                      size: VButtonSize.small,
                      onPressed: isConfirming
                          ? null
                          : (state.priceChanged ? widget.onBackToReturn : widget.onReload),
                    ),
                  ),
                ),
                const SizedBox(height: 10), // t5.css:2176
              ],
              if (preview != null)
                SalesReturnEntitledNarrow(
                  entitledMinor: preview.reduceOwnDebtMinor + preview.distributableMinor,
                  returnValueMinor: returnMinor,
                  exchangeValueMinor: exchangeMinor,
                  preview: preview,
                  candidates: state.valuation?.settlementPlan.offsetCandidates ?? const [],
                  selectedIds: state.selectedOffsetOrderIds,
                  onToggle: isConfirming ? null : widget.onToggleOffsetTarget,
                  method: state.paymentMethod,
                  onMethodChanged: isConfirming ? null : widget.onPaymentMethodChanged,
                  today: widget.today,
                )
              else if (settlement.customerCollectMinor > 0)
                _buildCollectBody(
                  colors,
                  collectMinor: settlement.customerCollectMinor,
                  returnMinor: returnMinor,
                  exchangeMinor: exchangeMinor,
                  isConfirming: isConfirming,
                )
              else
                _buildZeroBody(
                  colors,
                  returnMinor: returnMinor,
                  exchangeMinor: exchangeMinor,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCollectBody(
    VColorScheme colors, {
    required int collectMinor,
    required int returnMinor,
    required int exchangeMinor,
    required bool isConfirming,
  }) {
    final state = widget.state;
    final outstanding = state.outstandingCollectMinor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SettleHero(
          key: const Key('wgt_sg12_primary_amount'),
          markerKey: const Key('wgt_sg12_plan_collect'),
          warning: true,
          icon: VIcons.banknoteArrowDown,
          label: 'Phải thu thêm',
          amountMinor: collectMinor,
        ),
        const SizedBox(height: 6),
        Column(
          key: const Key('wgt_sg12_plan_breakdown'),
          children: [
            _KvRow(label: 'Giá trị hàng đổi', value: MoneyFormatter.formatMinor(exchangeMinor)),
            Divider(height: 1, color: colors.borderDefault),
            _KvRow(label: 'Giá trị hàng trả', value: '−${MoneyFormatter.formatMinor(returnMinor)}'),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 6), // t5.css:2197
          child: Text(
            'Thu tiền',
            style: VTypography.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12), // t5.css:2198
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.card),
            border: Border.all(color: colors.borderDefault),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _NarrowMethodSegment(
                key: const Key('seg_sg12_settlement_method'),
                selected: state.paymentMethod,
                onChanged: isConfirming ? null : widget.onPaymentMethodChanged,
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  'Khách thanh toán ngay',
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                height: 48, // t5.css:2207
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: state.isWalkIn ? colors.background : colors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.borderDefault),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('txt_sg12_settlement_amount'),
                        controller: _amountCtrl,
                        enabled: !state.isWalkIn && !isConfirming,
                        readOnly: state.isWalkIn,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        onChanged: state.isWalkIn ? null : _onAmountChanged,
                        style: TextStyle(
                          fontSize: 20, // t5.css:2208
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    Text(
                      'đ',
                      style: VTypography.bodyDefault.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (state.isWalkIn) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    'Thu đủ, không phát sinh công nợ.',
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              _KvRow(
                label: 'Công nợ phát sinh',
                value: MoneyFormatter.formatMinor(outstanding),
                valueColor: outstanding > 0 ? colors.warning : colors.textPrimary,
                valueWeight: outstanding > 0 ? FontWeight.w700 : FontWeight.w600,
              ),
              if (outstanding > 0) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text.rich(
                    TextSpan(
                      text: 'Ngày hẹn thanh toán ',
                      style: VTypography.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                      children: [
                        TextSpan(
                          text: '*',
                          style: TextStyle(color: colors.danger),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  key: const Key('fld_sg12_due_date'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: isConfirming ? null : widget.onPickDueDate,
                  child: Container(
                    height: 44, // Q15
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: colors.borderDefault),
                    ),
                    child: Row(
                      children: [
                        VIcon(
                          icon: VIcons.calendar,
                          size: 18,
                          color: colors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.paymentDueDate != null
                                ? _formatDate(state.paymentDueDate!)
                                : 'Chọn ngày hẹn',
                            style: VTypography.bodySmall.copyWith(
                              // t5.css:2215 .t5sq-date.has-value w600
                              fontWeight: state.paymentDueDate != null
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: state.paymentDueDate != null
                                  ? colors.textPrimary
                                  : colors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildZeroBody(
    VColorScheme colors, {
    required int returnMinor,
    required int exchangeMinor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SettleHero(
          key: Key('wgt_sg12_primary_amount'),
          markerKey: Key('wgt_sg12_plan_diff'),
          warning: false,
          icon: VIcons.check,
          label: 'Chênh lệch',
          amountMinor: 0,
          note: 'Không cần thu thêm, hoàn tiền hoặc ghi nhận công nợ.',
        ),
        const SizedBox(height: 6),
        Column(
          key: const Key('wgt_sg12_plan_breakdown'),
          children: [
            _KvRow(label: 'Giá trị hàng đổi', value: MoneyFormatter.formatMinor(exchangeMinor)),
            Divider(height: 1, color: colors.borderDefault),
            _KvRow(label: 'Giá trị hàng trả', value: '−${MoneyFormatter.formatMinor(returnMinor)}'),
          ],
        ),
      ],
    );
  }
}

class _SettleHero extends StatelessWidget {
  const _SettleHero({
    super.key,
    required this.markerKey,
    required this.warning,
    required this.icon,
    required this.label,
    required this.amountMinor,
    this.note,
  });

  final Key markerKey;
  final bool warning;
  final VIcons icon;
  final String label;
  final int amountMinor;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final iconBg = warning ? colors.warningBg : colors.successBg;
    final iconFg = warning ? colors.warning : colors.success;
    final amtFg = warning ? colors.warning : colors.textPrimary;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18), // t5.css:2178
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      child: KeyedSubtree(
        key: markerKey,
        child: Column(
          children: [
            Container(
              width: 44, // t5.css:2179
              height: 44,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Center(
                child: VIcon(icon: icon, size: 22, color: iconFg),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              MoneyFormatter.formatMinor(amountMinor),
              style: TextStyle(
                fontSize: 32, // t5.css:2182
                height: 38 / 32,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: amtFg,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (note != null) ...[
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: Text(
                  note!,
                  textAlign: TextAlign.center,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                    height: 18 / 13,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  const _KvRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueWeight = FontWeight.w600,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final FontWeight valueWeight;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 34), // t5.css:2192
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                  color: colors.textSecondary,
                ),
              ),
            ),
            Text(
              value,
              style: VTypography.bodySmall.copyWith(
                fontWeight: valueWeight,
                color: valueColor ?? colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NarrowMethodSegment extends StatelessWidget {
  const _NarrowMethodSegment({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final SalesPaymentMethod selected;
  final ValueChanged<SalesPaymentMethod>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isBank = selected == SalesPaymentMethod.manualBankTransfer;
    return Container(
      padding: const EdgeInsets.all(2), // t5.css:2200
      decoration: BoxDecoration(
        color: VColors.neutral100, // Q12
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: _MethodPill(
              label: 'Tiền mặt',
              selected: !isBank,
              onTap: onChanged == null ? null : () => onChanged!(SalesPaymentMethod.cash),
              colors: colors,
            ),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: _MethodPill(
              label: 'Chuyển khoản',
              selected: isBank,
              onTap: onChanged == null
                  ? null
                  : () => onChanged!(SalesPaymentMethod.manualBankTransfer),
              colors: colors,
            ),
          ),
        ],
      ),
    );
  }
}

class _MethodPill extends StatelessWidget {
  const _MethodPill({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.colors,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final VColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 32, // t5.css:2201
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: VColors.neutral900.withValues(alpha: 0.08), // t5.css:2202
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: VTypography.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: selected ? colors.textPrimary : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SettleTopBar extends StatelessWidget {
  const _SettleTopBar({required this.title, required this.onBack});

  final String title;
  final VoidCallback? onBack;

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
                  key: const Key('btn_sg12_back'),
                  icon: VIcon(
                    icon: VIcons.chevronLeft,
                    color: onBack == null ? colors.textMuted : colors.textPrimary,
                  ),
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

class _SettleConfirmBar extends StatelessWidget {
  const _SettleConfirmBar({
    required this.maxBodyWidth,
    required this.isConfirming,
    required this.enabled,
    required this.onConfirm,
  });

  final double maxBodyWidth;
  final bool isConfirming;
  final bool enabled;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: SizedBox(
                height: 48, // Q12
                child: VButton(
                  key: const Key('btn_sg12_confirm_settlement'),
                  label: isConfirming ? 'Đang xử lý...' : 'Xác nhận đổi/trả',
                  fullWidth: true,
                  onPressed: enabled ? onConfirm : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
