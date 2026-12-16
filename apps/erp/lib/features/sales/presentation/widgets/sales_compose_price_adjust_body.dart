import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_price_adjust.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/sales_order_draft/sales_compose_line_vm.dart';
import 'common/sales_pill_segment.dart';

/// Thân biểu mẫu điều chỉnh giá (SG-05) cho cả iPhone (`.t5pa` sheet) và web (`.t5pa` hộp 520).
class SalesComposePriceAdjustBody extends StatelessWidget {
  const SalesComposePriceAdjustBody({
    super.key,
    required this.wide,
    required this.line,
    required this.mode,
    required this.onModeChanged,
    required this.controller,
    required this.inputError,
    required this.previewApplied,
    required this.belowFloor,
    required this.hasPrivatePrice,
    required this.saveAsPrivate,
    required this.canSavePrivatePrice,
    required this.onSaveAsPrivateChanged,
    required this.onOpenKeypad,
    required this.onSubmit,
    required this.submitting,
  });

  final bool wide;
  final SalesComposeLineVm line;
  final SalesPriceAdjustMode mode;
  final ValueChanged<int> onModeChanged;
  final TextEditingController controller;
  final String? inputError;
  final MoneyDto? previewApplied;
  final bool belowFloor;
  final bool hasPrivatePrice;
  final bool saveAsPrivate;
  final bool canSavePrivatePrice;
  final ValueChanged<bool> onSaveAsPrivateChanged;
  final VoidCallback onOpenKeypad;
  final VoidCallback onSubmit;
  final bool submitting;

  int get _modeIndex => switch (mode) {
        SalesPriceAdjustMode.unitPrice => 0,
        SalesPriceAdjustMode.amountOff => 1,
        SalesPriceAdjustMode.percentOff => 2,
      };

  @override
  Widget build(BuildContext context) {
    if (wide) {
      return _buildWide(context);
    }
    return _buildNarrow(context);
  }

  Widget _buildWide(BuildContext context) {
    final colors = context.vColors;
    final list = line.resolvedListPrice;
    final floor = line.pricing.floorUnitPrice;
    final unit = line.identity.unitLabel;
    final isPercent = mode == SalesPriceAdjustMode.percentOff;
    final currency = list.currencyCode;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 20), // t5.css:1097
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (hasPrivatePrice) ...[
                Expanded(
                  child: _WebRefBox(
                    label: 'Giá riêng áp dụng',
                    amount: MoneyFormatter.format(
                      amountMinor: line.pricing.appliedUnitPrice.amountMinor,
                      currencyCode: currency,
                    ),
                    unit: '/$unit',
                  ),
                ),
                const SizedBox(width: 10), // t5.css:1107
              ],
              Expanded(
                child: _WebRefBox(
                  label: 'Giá niêm yết',
                  amount: MoneyFormatter.format(
                    amountMinor: list.amountMinor,
                    currencyCode: currency,
                  ),
                  unit: '/$unit',
                ),
              ),
              if (floor != null) ...[
                const SizedBox(width: 10), // t5.css:1107
                Expanded(
                  child: _WebRefBox(
                    label: 'Giá sàn hiện tại',
                    amount: MoneyFormatter.format(
                      amountMinor: floor.amountMinor,
                      currencyCode: floor.currencyCode,
                    ),
                    unit: '/$unit',
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14), // t5.css:1097
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Cách điều chỉnh',
                style: VTypography.bodyDefault.copyWith(
                  height: 20 / 14, // t5.css:1098
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 6), // t5.css:1098
              SalesPillSegment(
                key: const Key('segment_price_adjust_mode'),
                style: SalesPillSegmentStyle.outlined,
                selectedIndex: _modeIndex,
                onChanged: submitting ? null : onModeChanged,
                items: const [
                  SalesPillSegmentItem('Đơn giá'),
                  SalesPillSegmentItem('Giảm tiền'),
                  SalesPillSegmentItem('Giảm %'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          VField(
            invalid: inputError != null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Nhập điều chỉnh',
                  style: VTypography.bodyDefault.copyWith(
                    height: 20 / 14, // t5.css:1098
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                VTextField(
                  key: const Key('input_price_adjust_value'),
                  controller: controller,
                  autofocus: true,
                  enabled: !submitting,
                  keyboardType: isPercent
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : TextInputType.number,
                  inputFormatters: isPercent
                      ? [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9.,]'),
                          ),
                        ]
                      : const [_DotThousandsFormatter()],
                  suffixText: isPercent ? '%' : 'đ',
                  textStyle: VTypography.bodyDefaultMono.copyWith(
                    fontSize: 18, // t5.css:1104
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                  textAlign: TextAlign.start,
                  onSubmitted: (_) => onSubmit(),
                ),
                if (inputError != null) ...[
                  const SizedBox(height: 4),
                  VFieldError(inputError!),
                ],
                const SizedBox(height: 6), // t5.css:1106
                Text(
                  'Áp dụng cho 1 $unit',
                  style: VTypography.bodySmall.copyWith(
                    height: 20 / 13,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ), // t5.css:1112
            decoration: BoxDecoration(
              color: belowFloor
                  ? colors.warningBg
                  : colors.surfaceBrand, // t5.css:1112 / 1120
              borderRadius: BorderRadius.circular(VRadius.input),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    'Giá sau điều chỉnh',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: belowFloor
                          ? colors.warning
                          : colors.textBrand, // t5.css:1113 / 1121
                    ),
                  ),
                ),
                const SizedBox(width: 12), // t5.css:1112
                Text(
                  previewApplied != null
                      ? MoneyFormatter.format(
                          amountMinor: previewApplied!.amountMinor,
                          currencyCode: currency,
                        )
                      : '—',
                  style: VTypography.bodyDefaultMono.copyWith(
                    fontSize: 20, // t5.css:1114
                    height: 28 / 20,
                    fontWeight: FontWeight.w700,
                    color: belowFloor ? colors.warning : colors.textBrand,
                  ),
                ),
                Text(
                  '/$unit',
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                    color: belowFloor ? colors.warning : colors.textBrand,
                  ),
                ),
              ],
            ),
          ),
          if (belowFloor && floor != null) ...[
            const SizedBox(height: 14),
            VBanner(
              status: VBannerStatus.warning,
              title: 'Dưới giá sàn',
              description:
                  'Giá sàn hiện tại: ${MoneyFormatter.format(amountMinor: floor.amountMinor, currencyCode: floor.currencyCode)}/$unit',
            ),
          ],
          if (hasPrivatePrice && !saveAsPrivate) ...[
            const SizedBox(height: 14),
            const _PrivatePriceHint(),
          ],
          const SizedBox(height: 14),
          Opacity(
            opacity: canSavePrivatePrice ? 1.0 : 0.6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                VCheckbox(
                  key: const Key('chk_save_private_price'),
                  value: saveAsPrivate,
                  enabled: canSavePrivatePrice && !submitting,
                  onChanged: (v) => onSaveAsPrivateChanged(v ?? false),
                  label: 'Lưu làm giá riêng',
                  tone: VComponentTone.primary,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 42), // t5.css:1124
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lưu ngay làm giá riêng cho khách hàng này.',
                        style: VTypography.bodySmall.copyWith(
                          height: 20 / 13,
                          color: colors.textSecondary,
                        ),
                      ),
                      if (!canSavePrivatePrice)
                        Text(
                          'Chọn khách hàng để lưu giá riêng.',
                          style: VTypography.bodySmall.copyWith(
                            height: 20 / 13,
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNarrow(BuildContext context) {
    final colors = context.vColors;
    final list = line.resolvedListPrice;
    final floor = line.pricing.floorUnitPrice;
    final unit = line.identity.unitLabel;
    final isPercent = mode == SalesPriceAdjustMode.percentOff;
    final currency = list.currencyCode;
    final diff = previewApplied != null
        ? list.amountMinor - previewApplied!.amountMinor
        : 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 40, // t5.css:1719
              height: 40,
              decoration: BoxDecoration(
                color: colors.background, // t5.css:1719
                borderRadius: BorderRadius.circular(VRadius.input),
              ),
              alignment: Alignment.center,
              child: VIcon(
                icon: VIcons.inventory,
                size: 20, // t5.css:1719
                color: colors.textMuted,
              ),
            ),
            const SizedBox(width: 12), // t5.css:1718
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    line.identity.productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 15, // t5.css:1721
                      height: 20 / 15,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    'Giá niêm yết: ${MoneyFormatter.format(amountMinor: list.amountMinor, currencyCode: currency)}/$unit',
                    style: VTypography.caption.copyWith(
                      height: 16 / 12, // t5.css:1722
                      color: colors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (hasPrivatePrice)
                    Text(
                      'Giá riêng áp dụng: ${MoneyFormatter.format(amountMinor: line.pricing.appliedUnitPrice.amountMinor, currencyCode: currency)}/$unit',
                      style: VTypography.caption.copyWith(
                        height: 16 / 12,
                        color: colors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  if (floor != null)
                    Text(
                      'Giá sàn hiện tại: ${MoneyFormatter.format(amountMinor: floor.amountMinor, currencyCode: floor.currencyCode)}/$unit',
                      style: VTypography.caption.copyWith(
                        height: 16 / 12,
                        color: colors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12), // t5.css:1715
        SalesPillSegment(
          key: const Key('segment_price_adjust_mode'),
          style: SalesPillSegmentStyle.ios,
          selectedIndex: _modeIndex,
          onChanged: submitting ? null : onModeChanged,
          items: const [
            SalesPillSegmentItem('Đơn giá'),
            SalesPillSegmentItem('Giảm tiền'),
            SalesPillSegmentItem('Giảm %'),
          ],
        ),
        const SizedBox(height: 12),
        VField(
          invalid: inputError != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                label: 'Nhập điều chỉnh',
                child: Material(
                  color: colors.surface,
                  borderRadius:
                      BorderRadius.circular(VRadius.card), // t5.css:1726
                  child: InkWell(
                    key: const Key('input_price_adjust_value'),
                    borderRadius: BorderRadius.circular(VRadius.card),
                    onTap: submitting ? null : onOpenKeypad,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ), // t5.css:1726
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(VRadius.card),
                        border: Border.all(
                          color: inputError != null
                              ? colors.danger
                              : colors.primary, // t5.css:1726
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Nhập điều chỉnh',
                            style: VTypography.caption.copyWith(
                              height: 16 / 12, // t5.css:1727
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2), // t5.css:1726
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: controller.text.isEmpty
                                      ? '0'
                                      : controller.text,
                                  style: VTypography.headingH1.copyWith(
                                    fontSize: 34, // t5.css:1728
                                    height: 42 / 34,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.8,
                                    color: colors.textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                TextSpan(
                                  text: isPercent ? '%' : 'đ',
                                  style: VTypography.headingH3.copyWith(
                                    fontSize: 18, // t5.css:1729
                                    fontWeight: FontWeight.w600,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Áp dụng cho 1 $unit',
                            style: VTypography.caption.copyWith(
                              height: 16 / 12,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (inputError != null) ...[
                const SizedBox(height: 6),
                VFieldError(inputError!),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ), // t5.css:1730
          decoration: BoxDecoration(
            color: belowFloor
                ? colors.warningBg
                : colors.surfaceBrand, // t5.css:1730 / 1733
            borderRadius: BorderRadius.circular(VRadius.input),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Giá áp dụng',
                    style: VTypography.bodySmall.copyWith(
                      height: 20 / 13,
                      color: colors.textSecondary,
                    ),
                  ),
                  Text(
                    previewApplied != null
                        ? '${MoneyFormatter.format(amountMinor: previewApplied!.amountMinor, currencyCode: currency)}/$unit'
                        : '—',
                    style: VTypography.bodySmall.copyWith(
                      height: 20 / 13,
                      fontWeight: FontWeight.w700,
                      color: belowFloor
                          ? colors.warning
                          : colors.textBrand, // t5.css:1731 / 1734
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (diff > 0)
                    Text(
                      '−${MoneyFormatter.format(amountMinor: diff, currencyCode: currency)} so với niêm yết',
                      style: VTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
              if (belowFloor && floor != null) ...[
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: VIcon(
                        icon: VIcons.warning,
                        size: 14, // t5.css:1736
                        color: colors.warning,
                      ),
                    ),
                    const SizedBox(width: 6), // t5.css:1735
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: VTypography.caption.copyWith(
                            height: 17 / 12,
                            color: colors.textSecondary,
                          ),
                          children: [
                            TextSpan(
                              text: 'Dưới giá sàn',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: colors.warning, // t5.css:1737
                              ),
                            ),
                            TextSpan(
                              text:
                                  ' · Giá sàn hiện tại: ${MoneyFormatter.format(amountMinor: floor.amountMinor, currencyCode: floor.currencyCode)}/$unit',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (hasPrivatePrice && !saveAsPrivate) ...[
          const SizedBox(height: 12),
          const _PrivatePriceHint(),
        ],
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56), // t5.css:1738
          child: Row(
            children: [
              Expanded(
                child: Opacity(
                  opacity: canSavePrivatePrice ? 1.0 : 0.45, // t5.css:1740
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lưu làm giá riêng',
                        style: VTypography.bodyDefault.copyWith(
                          height: 20 / 14, // t5.css:1742
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        'Lưu ngay làm giá riêng cho khách hàng này.',
                        style: VTypography.caption.copyWith(
                          height: 16 / 12, // t5.css:1743
                          color: colors.textSecondary,
                        ),
                      ),
                      if (!canSavePrivatePrice)
                        Text(
                          'Chọn khách hàng để lưu giá riêng.',
                          style: VTypography.caption.copyWith(
                            height: 16 / 12,
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12), // t5.css:1738
              Opacity(
                opacity: canSavePrivatePrice ? 1.0 : 0.45, // t5.css:1740
                child: VSwitch(
                  key: const Key('chk_save_private_price'),
                  value: saveAsPrivate,
                  onChanged: canSavePrivatePrice && !submitting
                      ? onSaveAsPrivateChanged
                      : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WebRefBox extends StatelessWidget {
  const _WebRefBox({
    required this.label,
    required this.amount,
    required this.unit,
  });

  final String label;
  final String amount;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ), // t5.css:1108
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(VRadius.input),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: VTypography.caption.copyWith(
              height: 18 / 12, // t5.css:1109
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: amount,
                  style: VTypography.bodyDefaultMono.copyWith(
                    height: 22 / 14, // t5.css:1110
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                TextSpan(
                  text: unit,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivatePriceHint extends StatelessWidget {
  const _PrivatePriceHint();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ), // t5.css:1125
      decoration: BoxDecoration(
        color: colors.infoBg, // t5.css:1125
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: VIcon(
              icon: VIcons.info,
              size: 16, // t5.css:1126
              color: colors.info,
            ),
          ),
          const SizedBox(width: 8), // t5.css:1125
          Expanded(
            child: Text.rich(
              TextSpan(
                style: VTypography.caption.copyWith(
                  height: 18 / 12, // t5.css:1125
                  color: colors.textSecondary,
                ),
                children: [
                  const TextSpan(text: 'Dòng đang dùng giá riêng — bật '),
                  TextSpan(
                    text: 'Lưu làm giá riêng',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary, // t5.css:1127
                    ),
                  ),
                  const TextSpan(text: ' để đổi giá.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DotThousandsFormatter extends TextInputFormatter {
  const _DotThousandsFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
