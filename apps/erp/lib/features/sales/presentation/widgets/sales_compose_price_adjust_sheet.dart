import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:erp/features/sales/logic/sales_price_adjust.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/sales_order_draft/sales_compose_line_vm.dart';
import '../models/shared/sales_pricing_models.dart';
import 'common/sales_stacked_prompt.dart';
import 'sales_compose_price_adjust_body.dart';
import 'web/sales_form_dialog_frame.dart';

/// SG-05 — Điều chỉnh giá. Giữ hộp mở khi hỏi dưới sàn / ghi đè (Q15).
abstract final class SalesComposePriceAdjustSheet {
  static Future<void> show(
    BuildContext context, {
    required SalesComposeLineVm line,
    required bool canSavePrivatePrice,
    required Future<bool> Function(
      BuildContext sheetContext,
      SalesManualPriceDraft draft,
    ) onSubmit,
  }) {
    final wide = composeUsesWebLayout(MediaQuery.sizeOf(context));
    if (wide) {
      return showDialog<void>(
        context: context,
        useRootNavigator: true,
        barrierDismissible: false,
        barrierColor: VColors.neutral900.withValues(alpha: 0.48),
        builder: (dialogContext) => Semantics(
          label: 'Điều chỉnh giá',
          scopesRoute: true,
          explicitChildNodes: true,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.all(16),
            child: _SalesComposePriceAdjustContent(
              wide: true,
              line: line,
              canSavePrivatePrice: canSavePrivatePrice,
              onSubmit: onSubmit,
            ),
          ),
        ),
      );
    }

    return showVBottomSheet<void>(
      context: context,
      enableDrag: false, // Q15: vuốt xuống không bỏ qua PopScope
      semanticLabel: 'Điều chỉnh giá',
      child: _SalesComposePriceAdjustContent(
        wide: false,
        line: line,
        canSavePrivatePrice: canSavePrivatePrice,
        onSubmit: onSubmit,
      ),
    );
  }

  static Future<bool> confirmBelowFloor(BuildContext context) async {
    final wide = composeUsesWebLayout(MediaQuery.sizeOf(context));
    final result = await showSalesStackedPrompt<bool>(
      context,
      wide: wide,
      tone: VComponentTone.warning,
      semanticLabel: 'Xác nhận giá dưới sàn',
      builder: (_) => const _PriceConfirmationContent(
        title: 'Xác nhận giá dưới sàn?',
        message: 'Giá này cần quyền ghi đè và sẽ được lưu kèm cảnh báo.',
        confirmLabel: 'Xác nhận áp dụng',
      ),
    );
    return result ?? false;
  }

  static Future<bool> confirmOverwrite(BuildContext context) async {
    final wide = composeUsesWebLayout(MediaQuery.sizeOf(context));
    final result = await showSalesStackedPrompt<bool>(
      context,
      wide: wide,
      semanticLabel: 'Xác nhận ghi đè giá riêng',
      builder: (_) => const _PriceConfirmationContent(
        title: 'Ghi đè giá riêng hiện có?',
        message: 'Giá riêng đang áp dụng sẽ được cập nhật ngay.',
        confirmLabel: 'Ghi đè và áp dụng',
      ),
    );
    return result ?? false;
  }
}

class _PriceConfirmationContent extends StatelessWidget {
  const _PriceConfirmationContent({
    required this.title,
    required this.message,
    required this.confirmLabel,
  });

  final String title;
  final String message;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) => VPagePadding(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VText(
              title,
              variant: VTextVariant.headingH4,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const VGap.sm(),
            VText(
              message,
              variant: VTextVariant.bodySmall,
              color: context.vColors.textSecondary,
            ),
            const VGap.md(),
            VButton(
              label: confirmLabel,
              fullWidth: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const VGap.sm(),
            VButton(
              label: 'Quay lại',
              variant: VButtonVariant.secondary,
              fullWidth: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      );
}

class _SalesComposePriceAdjustContent extends StatefulWidget {
  const _SalesComposePriceAdjustContent({
    required this.wide,
    required this.line,
    required this.canSavePrivatePrice,
    required this.onSubmit,
  });

  final bool wide;
  final SalesComposeLineVm line;
  final bool canSavePrivatePrice;
  final Future<bool> Function(
    BuildContext sheetContext,
    SalesManualPriceDraft draft,
  ) onSubmit;

  @override
  State<_SalesComposePriceAdjustContent> createState() =>
      _SalesComposePriceAdjustContentState();
}

class _SalesComposePriceAdjustContentState
    extends State<_SalesComposePriceAdjustContent> {
  SalesPriceAdjustMode _mode = SalesPriceAdjustMode.unitPrice;
  late final TextEditingController _controller;
  bool _saveAsPrivate = false;
  bool _submitting = false;
  String? _inputError;

  SalesComposeLineVm get _line => widget.line;

  bool get _hasPrivatePrice =>
      _line.pricing.sourceCode == 'CUSTOMER_PRIVATE_RULE'; // Q17

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: _formatDigits(_line.pricing.appliedUnitPrice.amountMinor),
    );
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (!mounted) return;
    setState(() {
      if (_inputError != null) _inputError = null; // Q16
    });
  }

  static String _formatDigits(int amount) {
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  int? get _parsedInput {
    final raw = _mode == SalesPriceAdjustMode.percentOff
        ? _controller.text
        : _controller.text.replaceAll(',', '');
    return parsePriceAdjustInput(raw, _mode);
  }

  MoneyDto? get _previewApplied {
    final minor = previewManualUnitPriceMinor(
      mode: _mode,
      input: _parsedInput,
      listMinor: _line.resolvedListPrice.amountMinor,
    );
    if (minor == null) return null;
    return MoneyDto(
      amountMinor: minor,
      currencyCode: _line.resolvedListPrice.currencyCode,
    );
  }

  bool get _belowFloor {
    final applied = _previewApplied;
    final floor = _line.pricing.floorUnitPrice;
    if (applied == null || floor == null) return false;
    return applied.amountMinor < floor.amountMinor;
  }

  void _onModeChanged(int index) {
    final next = switch (index) {
      1 => SalesPriceAdjustMode.amountOff,
      2 => SalesPriceAdjustMode.percentOff,
      _ => SalesPriceAdjustMode.unitPrice,
    };
    if (next == _mode) return;
    setState(() {
      _mode = next;
      _inputError = null; // Q16
      _controller.text = switch (next) {
        SalesPriceAdjustMode.unitPrice =>
          _formatDigits(_line.pricing.appliedUnitPrice.amountMinor),
        SalesPriceAdjustMode.amountOff => '0',
        SalesPriceAdjustMode.percentOff => '0',
      };
    });
  }

  Future<void> _openKeypad() async {
    if (_submitting) return;
    final isPercent = _mode == SalesPriceAdjustMode.percentOff;
    final raw = await showVNumericKeypadSheet(
      context: context,
      mode: isPercent ? VNumericKeypadMode.quantity : VNumericKeypadMode.money,
      title: switch (_mode) {
        SalesPriceAdjustMode.unitPrice => 'Nhập số tiền',
        SalesPriceAdjustMode.amountOff => 'Nhập số tiền giảm',
        SalesPriceAdjustMode.percentOff => 'Nhập phần trăm',
      },
      unitLabel: isPercent ? 'Đơn vị: %' : 'Đơn vị: VND',
      initialRaw: _controller.text.replaceAll('.', ''),
      allowDecimal: isPercent,
    );
    if (raw == null || !mounted) return;
    setState(() {
      _inputError = null;
      _controller.text =
          isPercent ? raw : _formatDigits(int.tryParse(raw) ?? 0);
    });
  }

  void _close() {
    if (_submitting) return; // Q15
    Navigator.of(context).pop();
  }

  Future<void> _apply() async {
    if (_submitting) return; // Q15
    final parsed = _parsedInput;
    final applied = _previewApplied;
    if (applied == null || parsed == null) {
      setState(() => _inputError = 'Vui lòng nhập giá trị hợp lệ.'); // Q16
      return;
    }

    final draft = SalesManualPriceDraft(
      mode: _mode,
      acceptedUnitPrice: applied,
      manualUnitPriceMinor:
          _mode == SalesPriceAdjustMode.unitPrice ? applied.amountMinor : null,
      manualDiscountMinor:
          _mode == SalesPriceAdjustMode.amountOff ? parsed : null,
      manualDiscountBasisPoints:
          _mode == SalesPriceAdjustMode.percentOff ? parsed : null,
      saveAsPrivatePrice: widget.canSavePrivatePrice && _saveAsPrivate,
    );

    setState(() => _submitting = true);
    try {
      final shouldClose = await widget.onSubmit(context, draft);
      if (!mounted) return;
      if (shouldClose) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = SalesComposePriceAdjustBody(
      wide: widget.wide,
      line: _line,
      mode: _mode,
      onModeChanged: _onModeChanged,
      controller: _controller,
      inputError: _inputError,
      previewApplied: _previewApplied,
      belowFloor: _belowFloor,
      hasPrivatePrice: _hasPrivatePrice,
      saveAsPrivate: _saveAsPrivate,
      canSavePrivatePrice: widget.canSavePrivatePrice,
      onSaveAsPrivateChanged: (v) => setState(() => _saveAsPrivate = v),
      onOpenKeypad: _openKeypad,
      onSubmit: _apply,
      submitting: _submitting,
    );

    final content = widget.wide
        ? CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): _close,
            },
            child: _buildWideDialog(context, body),
          )
        : _buildNarrowSheet(context, body);

    return PopScope(
      canPop: !_submitting,
      child: content,
    );
  }

  Widget _buildWideDialog(BuildContext context, Widget body) {
    return SalesFormDialogFrame(
      key: const Key('wgt_sg02_price_adjust_sheet'),
      width: 520, // t5.css:1088
      title: 'Điều chỉnh giá',
      subtitle: '${_line.identity.productName} · ${_line.identity.unitLabel}',
      headerDivider: true,
      onClose: _submitting ? null : _close,
      closeKey: const Key('btn_price_adjust_close'),
      body: body,
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            height: 40, // t5.css:1118
            child: VButton(
              key: const Key('btn_price_adjust_cancel'),
              label: 'Hủy',
              variant: VButtonVariant.secondary,
              onPressed: _submitting ? null : _close,
            ),
          ),
          const SizedBox(width: 8), // t5.css:1117
          SizedBox(
            height: 40, // t5.css:1118
            child: VButton(
              key: const Key('btn_apply_price_adjust'),
              label: 'Áp dụng',
              isLoading: _submitting,
              onPressed: _submitting ? null : _apply,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNarrowSheet(BuildContext context, Widget body) {
    final colors = context.vColors;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), // t5.css:1715
      child: Column(
        key: const Key('wgt_sg02_price_adjust_sheet'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Điều chỉnh giá',
            style: VTypography.headingH3.copyWith(
              height: 26 / 18, // t5.css:1717
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12), // t5.css:1715
          body,
          const SizedBox(height: 16), // 12 gap + 4 padding-top t5.css:1747
          Row(
            children: [
              Expanded(
                flex: 10, // 1 : 1.6 t5.css:1747
                child: SizedBox(
                  height: 48, // t5.css:1748
                  child: VButton(
                    key: const Key('btn_price_adjust_cancel'),
                    label: 'Hủy',
                    variant: VButtonVariant.secondary,
                    fullWidth: true,
                    onPressed: _submitting ? null : _close,
                  ),
                ),
              ),
              const SizedBox(width: 8), // t5.css:1747
              Expanded(
                flex: 16, // 1 : 1.6 t5.css:1747
                child: SizedBox(
                  height: 48, // t5.css:1748
                  child: VButton(
                    key: const Key('btn_apply_price_adjust'),
                    label: 'Áp dụng',
                    fullWidth: true,
                    isLoading: _submitting,
                    onPressed: _submitting ? null : _apply,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
