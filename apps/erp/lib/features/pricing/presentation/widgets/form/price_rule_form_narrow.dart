import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/formatting/money_formatter.dart';
import '../../../logic/price_rule_form_state.dart';
import '../../../logic/price_rule_form_view.dart';
import '../price_rule_price_field.dart';

/// Màn tạo / sửa giá riêng bản iPhone ("gọn, giá nổi bật" — `form.js:141-193`, `t4.css:888-944`, T4-F3 Q12).
class PriceRuleFormNarrow extends StatelessWidget {
  const PriceRuleFormNarrow({
    super.key,
    required this.form,
    required this.priceController,
    required this.noteController,
    required this.onBack,
    required this.onCancel,
    required this.onSave,
    required this.onPickCustomer,
    required this.onPickProductUnit,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onReload,
    required this.onViewConflict,
    required this.onPriceChanged,
    required this.onNoteChanged,
  });

  final PriceRuleFormEditing form;
  final TextEditingController priceController;
  final TextEditingController noteController;
  final VoidCallback onBack;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final VoidCallback onPickCustomer;
  final VoidCallback onPickProductUnit;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final VoidCallback onReload;
  final ValueChanged<String> onViewConflict;
  final ValueChanged<int?> onPriceChanged;
  final ValueChanged<String> onNoteChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isEdit = form.mode == PriceRuleFormMode.edit;
    final title = isEdit ? 'Sửa giá riêng' : 'Tạo giá riêng';
    final productUnitText = form.productName != null
        ? '${form.productName} · ${form.productUnitName ?? 'chưa chọn đơn vị'}'
        : null;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ColoredBox(
      key: const Key('price_rule_form_narrow'),
      color: colors.background,
      child: Column(
        children: [
          _NarrowTopBar(title: title, onBack: onBack),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16, // t4.css:892
                0,
                16, // t4.css:892
                24 + bottomInset, // t4.css:892
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (form.hasStateChanged)
                    Padding(
                      padding: const EdgeInsets.only(top: 16), // t4.css:894
                      child: _NarrowInfoNote(
                        isWarn: true,
                        title: 'Dữ liệu đã thay đổi',
                        description:
                            'Giá riêng này vừa được cập nhật bởi người khác. '
                            'Tải lại để xem phiên bản mới nhất.',
                        linkLabel: 'Tải lại',
                        linkKey: const Key('btn_price_rule_form_reload'),
                        onLinkTap: onReload,
                      ),
                    ),
                  Container(
                    margin: EdgeInsets.only(
                      top: form.hasStateChanged ? 12 : 16, // t4.css:894,924
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(VRadius.card),
                      border: Border.all(color: colors.borderDefault),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _PickLine(
                          key: const Key('btn_price_rule_pick_customer'),
                          label: 'Khách hàng',
                          value: form.customerName,
                          hint: 'Chọn khách hàng',
                          readonly: isEdit,
                          onTap: isEdit ? null : onPickCustomer,
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: colors.borderDefault,
                        ),
                        _PickLine(
                          key: const Key('btn_price_rule_pick_product_unit'),
                          label: 'Sản phẩm & đơn vị',
                          value: productUnitText,
                          hint: 'Chọn sản phẩm và đơn vị bán',
                          readonly: isEdit,
                          onTap: isEdit ? null : onPickProductUnit,
                        ),
                      ],
                    ),
                  ),
                  _PriceBlock(
                    form: form,
                    priceController: priceController,
                    onPriceChanged: onPriceChanged,
                  ),
                  if (form.conflictingRuleId != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12), // t4.css:918
                      child: _NarrowInfoNote(
                        isWarn: false,
                        title: 'Lưu ý tự động ghi đè giá trùng',
                        description:
                            'Thời gian hiệu lực trùng với giá riêng đang áp dụng khác. '
                            'Khi lưu, giá riêng cũ sẽ bị ghi đè.',
                        linkLabel: 'Xem giá riêng hiện có',
                        linkKey: const Key('btn_price_rule_view_conflict'),
                        onLinkTap: () => onViewConflict(form.conflictingRuleId!),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 12), // t4.css:926
                    child: Row(
                      children: [
                        Expanded(
                          child: _DateCardButton(
                            key: const Key('btn_price_rule_effective_from'),
                            label: 'Từ ngày *',
                            value: form.effectiveFrom != null
                                ? VDateTime.date(form.effectiveFrom!)
                                : null,
                            hint: 'Chọn ngày',
                            onTap: onPickFrom,
                          ),
                        ),
                        const SizedBox(width: 8), // t4.css:926
                        Expanded(
                          child: _DateCardButton(
                            key: const Key('btn_price_rule_effective_to'),
                            label: 'Đến ngày',
                            value: form.effectiveTo != null
                                ? VDateTime.date(form.effectiveTo!)
                                : null,
                            hint: 'Không giới hạn',
                            onTap: onPickTo,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _NoteCardField(
                    controller: noteController,
                    onChanged: onNoteChanged,
                  ),
                  if (isEdit && form.updatedByName != null && form.updatedAt != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 16, 4, 0), // t4.css:935
                      child: Text(
                        'Cập nhật gần nhất bởi '
                        '${priceRuleLastUpdatedText(form.updatedByName!, form.updatedAt!)}',
                        style: VTypography.caption.copyWith(
                          height: 16 / 12, // t4.css:935
                          fontWeight: FontWeight.w400, // t4.css:939 (không đậm)
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          _NarrowFooter(
            isSubmitting: form.isSubmitting,
            canSave: form.canSave,
            onCancel: onCancel,
            onSave: onSave,
          ),
        ],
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
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 52, // t4.css:889
          padding: const EdgeInsets.symmetric(horizontal: 4), // t4.css:889
          child: Row(
            children: [
              Semantics(
                button: true,
                label: 'Quay lại',
                child: InkWell(
                  key: const Key('btn_price_rule_form_back'),
                  onTap: onBack,
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(
                    width: 44, // t4.css:891
                    height: 44, // t4.css:891
                    child: Center(
                      child: VIcon(
                        icon: VIcons.arrowBack,
                        size: 22, // t4.css:891
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4), // t4.css:889
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.headingH3.copyWith(
                      fontSize: 17, // t4.css:890
                      height: 24 / 17, // t4.css:890
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickLine extends StatelessWidget {
  const _PickLine({
    super.key,
    required this.label,
    required this.value,
    required this.hint,
    required this.readonly,
    required this.onTap,
  });

  final String label;
  final String? value;
  final String hint;
  final bool readonly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasValue = value != null && value!.isNotEmpty;
    final display = hasValue ? value! : hint;
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56), // t4.css:895
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8), // t4.css:895
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    readonly ? label : '$label *',
                    style: VTypography.caption.copyWith(
                      height: 16 / 12, // t4.css:893
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                  Text(
                    display,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 15, // t4.css:899
                      height: 20 / 15, // t4.css:899
                      fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                      color: hasValue ? colors.textPrimary : colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (!readonly) ...[
              const SizedBox(width: 8), // t4.css:895
              VIcon(
                icon: VIcons.chevronRight,
                size: 16, // t4.css:901
                color: VColors.neutral400, // t4.css:901
              ),
            ],
          ],
        ),
      ),
    );

    if (readonly) {
      return Semantics(label: '$label, $display', child: content);
    }
    return Semantics(
      button: true,
      label: '$label, $display',
      child: InkWell(onTap: onTap, child: content),
    );
  }
}

class _PriceBlock extends StatelessWidget {
  const _PriceBlock({
    required this.form,
    required this.priceController,
    required this.onPriceChanged,
  });

  final PriceRuleFormEditing form;
  final TextEditingController priceController;
  final ValueChanged<int?> onPriceChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final floor = form.floorPriceHidden ? null : form.floorPriceMinor;
    final below = form.isBelowFloor;
    final price = form.rulePriceMinor;
    final hasPositivePrice = price != null && price > 0;

    return Container(
      key: const Key('price_rule_narrow_price_card'),
      margin: const EdgeInsets.only(top: 12), // t4.css:902
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(
          color: below ? colors.danger : colors.borderDefault, // t4.css:903
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              16, // t4.css:902
              12, // t4.css:902
              16, // t4.css:902
              below ? 10 : 12, // t4.css:916
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Giá riêng cho khách *',
                  style: VTypography.caption.copyWith(
                    height: 16 / 12, // t4.css:893
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2), // t4.css:904
                PriceRuleHeroPriceField(
                  controller: priceController,
                  onChanged: onPriceChanged,
                  isBelowFloor: below,
                ),
                Container(
                  margin: const EdgeInsets.only(top: 8), // t4.css:909
                  padding: const EdgeInsets.only(top: 8), // t4.css:909
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: colors.borderDefault)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _CmpPair(
                          label: 'Giá hiện tại',
                          amountMinor: form.listPriceMinor,
                          currencyCode: form.currencyCode,
                        ),
                      ),
                      const SizedBox(width: 16), // t4.css:909
                      Expanded(
                        child: _CmpPair(
                          label: 'Giá sàn',
                          amountMinor: floor,
                          currencyCode: form.currencyCode,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasPositivePrice && form.listPriceMinor != null)
                  _DiffRow(
                    label: 'So với giá hiện tại',
                    value: signedDiff(
                      price - form.listPriceMinor!,
                      form.listPriceMinor,
                      currencyCode: form.currencyCode,
                    ),
                    valueColor: colors.textSecondary, // t4.css:913
                  ),
                if (hasPositivePrice && floor != null)
                  _DiffRow(
                    label: 'So với giá sàn',
                    value: signedDiff(
                      price - floor,
                      floor,
                      currencyCode: form.currencyCode,
                    ),
                    valueColor: below ? colors.danger : colors.textBrand, // t4.css:914-915
                  ),
              ],
            ),
          ),
          if (below)
            Container(
              color: const Color(0xFFFBE8E8), // tokens.css:6 (danger-50)
              padding: const EdgeInsets.symmetric(
                horizontal: 16, // t4.css:916
                vertical: 8, // t4.css:916
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1), // t4.css:917
                    child: VIcon(
                      icon: VIcons.warning,
                      size: 14, // t4.css:917
                      color: colors.danger,
                    ),
                  ),
                  const SizedBox(width: 8), // t4.css:916
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: VTypography.caption.copyWith(
                          height: 16 / 12, // t4.css:916
                          color: colors.danger,
                        ),
                        children: const [
                          TextSpan(
                            text: 'Thấp hơn giá sàn.',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          TextSpan(
                            text: ' Bạn vẫn có thể lưu nếu có quyền ghi đè giá sàn.',
                          ),
                        ],
                      ),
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

class _CmpPair extends StatelessWidget {
  const _CmpPair({
    required this.label,
    required this.amountMinor,
    required this.currencyCode,
  });

  final String label;
  final int? amountMinor;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final val = amountMinor != null
        ? MoneyFormatter.format(
            amountMinor: amountMinor!,
            currencyCode: currencyCode,
          )
        : '—';
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 4, // t4.css:910
      runSpacing: 2,
      children: [
        Text(
          label,
          style: VTypography.caption.copyWith(
            height: 16 / 12, // t4.css:910
            color: colors.textSecondary,
          ),
        ),
        Text(
          val,
          style: VTypography.monoNumeric.copyWith(
            fontSize: VTypography.caption.fontSize,
            height: 16 / 12, // t4.css:910
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _DiffRow extends StatelessWidget {
  const _DiffRow({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.only(top: 6), // t4.css:912
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: VTypography.caption.copyWith(
                height: 16 / 12, // t4.css:912
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8), // t4.css:912
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: VTypography.monoNumeric.copyWith(
                fontSize: VTypography.caption.fontSize,
                height: 16 / 12, // t4.css:912
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NarrowInfoNote extends StatelessWidget {
  const _NarrowInfoNote({
    required this.isWarn,
    required this.title,
    required this.description,
    required this.linkLabel,
    required this.linkKey,
    required this.onLinkTap,
  });

  final bool isWarn;
  final String title;
  final String description;
  final String linkLabel;
  final Key linkKey;
  final VoidCallback onLinkTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final bg = isWarn
        ? const Color(0xFFFDF3E0) // tokens.css:38 (warning-50)
        : const Color(0xFFE8F0FC); // tokens.css:9 (info-50)
    final borderColor = isWarn ? colors.warning : colors.info;
    final iconColor = isWarn ? colors.warning : colors.info;
    final linkColor = isWarn ? colors.textPrimary : colors.info;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10), // t4.css:918
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2), // t4.css:919
            child: VIcon(
              icon: isWarn ? VIcons.warning : VIcons.info,
              size: 18, // t4.css:919
              color: iconColor,
            ),
          ),
          const SizedBox(width: 10), // t4.css:918
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: VTypography.bodySmall.copyWith(
                    height: 18 / 13, // t4.css:921
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2), // t4.css:920
                Text(
                  description,
                  style: VTypography.caption.copyWith(
                    height: 16 / 12, // t4.css:922
                    color: colors.textSecondary,
                  ),
                ),
                InkWell(
                  key: linkKey,
                  onTap: onLinkTap,
                  borderRadius: BorderRadius.circular(4),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 36), // t4.css:923
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: 1,
                      child: Text(
                        linkLabel,
                        style: VTypography.caption.copyWith(
                          fontWeight: FontWeight.w600,
                          color: linkColor,
                        ),
                      ),
                    ),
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

class _DateCardButton extends StatelessWidget {
  const _DateCardButton({
    super.key,
    required this.label,
    required this.value,
    required this.hint,
    required this.onTap,
  });

  final String label;
  final String? value;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasValue = value != null && value!.isNotEmpty;
    final display = hasValue ? value! : hint;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VRadius.card),
        side: BorderSide(color: colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60), // t4.css:927
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12, // t4.css:927
              vertical: 8, // t4.css:927
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: VTypography.caption.copyWith(
                    height: 16 / 12, // t4.css:893
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4), // t4.css:927
                Row(
                  children: [
                    VIcon(
                      icon: VIcons.calendar,
                      size: 15, // t4.css:930
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: 6), // t4.css:928
                    Expanded(
                      child: Text(
                        display,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefault.copyWith(
                          height: 20 / 14, // t4.css:928
                          fontWeight: FontWeight.w500,
                          color: hasValue ? colors.textPrimary : colors.textMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoteCardField extends StatelessWidget {
  const _NoteCardField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      margin: const EdgeInsets.only(top: 12), // t4.css:931
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20), // t4.css:931
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Ghi chú',
                  style: VTypography.caption.copyWith(
                    height: 16 / 12, // t4.css:893
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2), // t4.css:932
                TextField(
                  key: const Key('input_price_rule_note'),
                  controller: controller,
                  minLines: 2,
                  maxLines: 3,
                  inputFormatters: [LengthLimitingTextInputFormatter(500)],
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 15, // t4.css:932
                    height: 20 / 15, // t4.css:932
                    color: colors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: 'Không bắt buộc',
                    hintStyle: VTypography.bodyDefault.copyWith(
                      fontSize: 15, // t4.css:932
                      height: 20 / 15, // t4.css:932
                      color: colors.textMuted,
                    ),
                  ),
                  onChanged: onChanged,
                ),
              ],
            ),
          ),
          Positioned(
            right: 12, // t4.css:934
            bottom: 6, // t4.css:934
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) => Text(
                '${value.text.characters.length}/500',
                style: VTypography.caption.copyWith(
                  fontSize: 11, // t4.css:934
                  color: colors.textMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NarrowFooter extends StatelessWidget {
  const _NarrowFooter({
    required this.isSubmitting,
    required this.canSave,
    required this.onCancel,
    required this.onSave,
  });

  final bool isSubmitting;
  final bool canSave;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: Padding(
        // t4.css:936 padding 10/16; t4.css:942 iPhone padding-bottom 34
        // THAY cho 10 (không cộng thêm vùng an toàn).
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          math.max(10, MediaQuery.viewPaddingOf(context).bottom),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 112, // t4.css:939
              height: 48, // t4.css:938
              child: VButton(
                key: const Key('btn_price_rule_form_cancel'),
                label: 'Hủy',
                variant: VButtonVariant.secondary,
                fullWidth: true,
                onPressed: isSubmitting ? null : onCancel,
              ),
            ),
            const SizedBox(width: 12), // t4.css:936
            Expanded(
              child: SizedBox(
                height: 48, // t4.css:938
                child: VButton(
                  key: const Key('btn_price_rule_form_save'),
                  label: isSubmitting ? 'Đang lưu...' : 'Lưu',
                  variant: VButtonVariant.primary,
                  fullWidth: true,
                  onPressed: canSave ? onSave : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
