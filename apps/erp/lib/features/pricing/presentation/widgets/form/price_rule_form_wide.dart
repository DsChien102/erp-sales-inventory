import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/formatting/money_formatter.dart';
import '../../../logic/price_rule_form_state.dart';
import '../../../logic/price_rule_form_view.dart';
import '../price_rule_form_edit_header.dart';
import '../price_rule_price_field.dart';
import '../price_rule_warning_banner.dart';
import 'pricing_dialog_frame.dart';

/// Màn tạo / sửa giá riêng bản web trong hộp 640 (`form-web.js:12-44`, `t4.css:542-560`, T4-F3 Q14/Q16).
class PriceRuleFormWide extends StatelessWidget {
  const PriceRuleFormWide({
    super.key,
    required this.form,
    required this.priceController,
    this.priceFocusNode,
    this.isPriceEditing = false,
    required this.noteController,
    required this.onClose,
    required this.onCancel,
    required this.onSave,
    required this.onPickCustomer,
    required this.onPickProduct,
    required this.onPickUnit,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onReload,
    required this.onViewConflict,
    required this.onPriceChanged,
    required this.onNoteChanged,
  });

  final PriceRuleFormEditing form;
  final TextEditingController priceController;

  /// Focus của ô giá; khi đang gõ thì chưa hiện banner dưới giá sàn.
  final FocusNode? priceFocusNode;
  final bool isPriceEditing;
  final TextEditingController noteController;
  final VoidCallback onClose;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final VoidCallback onPickCustomer;
  final VoidCallback onPickProduct;
  final VoidCallback onPickUnit;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final VoidCallback onReload;
  final ValueChanged<String> onViewConflict;
  final ValueChanged<int?> onPriceChanged;
  final ValueChanged<String> onNoteChanged;

  @override
  Widget build(BuildContext context) {
    final isEdit = form.mode == PriceRuleFormMode.edit;
    final title = isEdit ? 'Sửa giá riêng' : 'Tạo giá riêng';
    final unitEnabled = form.productId != null && !isEdit;
    final warnings = _buildWarnings(context);

    return PricingDialogFrame(
      key: const Key('price_rule_form_wide'),
      title: title,
      subtitle: isEdit ? form.customerName : null,
      onClose: form.isSubmitting ? null : onClose,
      bodyPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20), // t4.css:551
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (warnings.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8), // t4.css:552
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < warnings.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16), // t4.css:319
                    warnings[i],
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14), // t4.css:551
          ],
          const _WebSectionLabel('Thông tin áp dụng'),
          const SizedBox(height: 10), // t4.css:551 + t4.css:556 (14 - 4)
          if (isEdit)
            PriceRuleFormIdentityCard(
              customerName: form.customerName ?? '—',
              productName: form.productName ?? '—',
              productUnitName: form.productUnitName ?? '—',
            )
          else ...[
            _WebPickerField(
              key: const Key('btn_price_rule_pick_customer'),
              label: 'Khách hàng',
              isRequired: true,
              value: form.customerName,
              hint: 'Tìm và chọn khách hàng...',
              onTap: onPickCustomer,
            ),
            const SizedBox(height: 14), // t4.css:551
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _WebPickerField(
                    key: const Key('btn_price_rule_pick_product'),
                    label: 'Sản phẩm',
                    isRequired: true,
                    value: form.productName,
                    hint: 'Tìm và chọn sản phẩm...',
                    onTap: onPickProduct,
                  ),
                ),
                const SizedBox(width: 16), // t4.css:557
                Expanded(
                  child: _WebPickerField(
                    key: const Key('btn_price_rule_pick_unit'),
                    label: 'Đơn vị bán',
                    isRequired: true,
                    value: form.productUnitName,
                    hint: form.productId != null
                        ? 'Chọn đơn vị bán...'
                        : 'Chọn sản phẩm trước',
                    enabled: unitEnabled,
                    onTap: unitEnabled ? onPickUnit : null,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14), // t4.css:551
          const _WebSectionLabel('Mức giá áp dụng'),
          const SizedBox(height: 10), // t4.css:556
          // Key giữ nguyên ô giá (và focus) khi banner / bảng so sánh chèn vào Column.
          Row(
            key: const ValueKey('price_rule_web_price_row'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: KeyedSubtree(
                  key: const Key('price_rule_web_price_box'),
                  child: PriceRuleWebPriceField(
                    controller: priceController,
                    focusNode: priceFocusNode,
                    onChanged: onPriceChanged,
                  ),
                ),
              ),
              const SizedBox(width: 16), // t4.css:557
              const Expanded(child: SizedBox.shrink()),
            ],
          ),
          if (form.showReadinessSummary) ...[
            const SizedBox(height: 14), // t4.css:551
            _WebSummaryCard(form: form),
          ],
          const SizedBox(height: 14), // t4.css:551
          const _WebSectionLabel('Thời gian hiệu lực'),
          const SizedBox(height: 10), // t4.css:556
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _WebDateField(
                  key: const Key('btn_price_rule_effective_from'),
                  label: 'Từ ngày',
                  isRequired: true,
                  value: form.effectiveFrom != null
                      ? VDateTime.date(form.effectiveFrom!)
                      : null,
                  hint: 'Chọn ngày',
                  onTap: onPickFrom,
                ),
              ),
              const SizedBox(width: 16), // t4.css:557
              Expanded(
                child: _WebDateField(
                  key: const Key('btn_price_rule_effective_to'),
                  label: 'Đến ngày',
                  isRequired: false,
                  value: form.effectiveTo != null
                      ? VDateTime.date(form.effectiveTo!)
                      : null,
                  hint: 'Không giới hạn',
                  onTap: onPickTo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14), // t4.css:551
          _WebNoteField(
            controller: noteController,
            onChanged: onNoteChanged,
          ),
          if (isEdit &&
              form.updatedByName != null &&
              form.updatedAt != null) ...[
            const SizedBox(height: 14), // t4.css:551
            PriceRuleFormLastUpdatedCard(
              updatedAt: form.updatedAt!,
              updatedBy: form.updatedByName!,
            ),
          ],
        ],
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            height: 40, // t4.css:559
            child: VButton(
              key: const Key('btn_price_rule_form_cancel'),
              label: 'Hủy',
              variant: VButtonVariant.secondary,
              onPressed: form.isSubmitting ? null : onCancel,
            ),
          ),
          const SizedBox(width: 8), // t4.css:558
          SizedBox(
            height: 40, // t4.css:559
            child: VButton(
              key: const Key('btn_price_rule_form_save'),
              label: form.isSubmitting ? 'Đang lưu...' : 'Lưu',
              variant: VButtonVariant.primary,
              onPressed: form.canSave ? onSave : null,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildWarnings(BuildContext context) {
    final colors = context.vColors;
    final out = <Widget>[];
    if (form.hasStateChanged) {
      out.add(
        VBanner(
          tone: VComponentTone.warning,
          title: 'Dữ liệu đã thay đổi',
          description:
              'Giá riêng này vừa được cập nhật bởi người khác. '
              'Tải lại để xem phiên bản mới nhất.',
          footer: GestureDetector(
            key: const Key('btn_price_rule_form_reload'),
            onTap: onReload,
            child: Text(
              'Tải lại',
              style: VTypography.caption.copyWith(
                fontSize: 11, // t4.css:252
                height: 16 / 11, // t4.css:252
                fontWeight: FontWeight.w600,
                color: colors.primary,
              ),
            ),
          ),
        ),
      );
    }
    if (form.isBelowFloor && !isPriceEditing) {
      out.add(const PriceRuleBelowFloorBanner());
    }
    if (form.conflictingRuleId != null) {
      out.add(
        VBanner(
          tone: VComponentTone.info,
          title: 'Lưu ý tự động ghi đè giá trùng',
          description:
              'Khoảng thời gian hiệu lực mới bị trùng với giá riêng đang áp dụng khác. '
              'Khi lưu, hệ thống sẽ tự động ghi đè giá riêng cũ.',
          footer: GestureDetector(
            key: const Key('btn_price_rule_view_conflict'),
            onTap: () => onViewConflict(form.conflictingRuleId!),
            child: Text(
              'Xem giá riêng hiện có >',
              style: VTypography.caption.copyWith(
                fontSize: 11, // t4.css:252
                height: 16 / 11, // t4.css:252
                fontWeight: FontWeight.w600,
                color: colors.primary,
              ),
            ),
          ),
        ),
      );
    }
    return out;
  }
}

/// Hộp chặn web: không quyền / không tìm thấy / lỗi tải (`t4fd--blocked`, Q17/Q18).
class PriceRuleFormBlockedWide extends StatelessWidget {
  const PriceRuleFormBlockedWide({
    super.key,
    required this.title,
    required this.icon,
    required this.heading,
    required this.description,
    required this.onClose,
    required this.actions,
  });

  final String title;
  final VIcons icon;
  final String heading;
  final String description;
  final VoidCallback onClose;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return PricingDialogFrame(
      title: title,
      onClose: onClose,
      bodyPadding: const EdgeInsets.fromLTRB(24, 32, 24, 36), // t4.css:560
      body: Center(
        child: VEmptyState(
          tone: VComponentTone.primary,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VEmptyHeader(
                children: [
                  VEmptyMedia(icon: icon),
                  VEmptyTitle(heading),
                  VEmptyDescription(description),
                ],
              ),
              const SizedBox(height: 24), // form-web.js:51
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: actions,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hộp khung xương web khi đang tải `/pricing/:id/edit` (Q18).
class PriceRuleFormSkeletonWide extends StatelessWidget {
  const PriceRuleFormSkeletonWide({
    super.key,
    required this.title,
    required this.onClose,
  });

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return PricingDialogFrame(
      key: const Key('price_rule_form_skeleton'),
      title: title,
      onClose: onClose,
      bodyPadding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      body: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VSkeleton(width: 120, height: 16, borderRadius: VRadius.input),
          SizedBox(height: 10),
          VSkeleton(height: 112, borderRadius: VRadius.card),
          SizedBox(height: 16),
          VSkeleton(width: 120, height: 16, borderRadius: VRadius.input),
          SizedBox(height: 10),
          VSkeleton(height: 40, borderRadius: VRadius.input),
          SizedBox(height: 16),
          VSkeleton(width: 140, height: 16, borderRadius: VRadius.input),
          SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: VSkeleton(height: 40, borderRadius: VRadius.input)),
              SizedBox(width: 16),
              Expanded(child: VSkeleton(height: 40, borderRadius: VRadius.input)),
            ],
          ),
          SizedBox(height: 16),
          VSkeleton(height: 84, borderRadius: VRadius.input),
        ],
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            height: 40,
            child: VButton(
              key: const Key('btn_price_rule_form_cancel'),
              label: 'Hủy',
              variant: VButtonVariant.secondary,
              onPressed: onClose,
            ),
          ),
          const SizedBox(width: 8),
          const SizedBox(
            height: 40,
            child: VButton(
              key: Key('btn_price_rule_form_save'),
              label: 'Lưu',
              variant: VButtonVariant.primary,
              onPressed: null,
            ),
          ),
        ],
      ),
    );
  }
}

class _WebSectionLabel extends StatelessWidget {
  const _WebSectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.only(top: 6), // t4.css:556
      child: Text(
        text,
        style: VTypography.caption.copyWith(
          height: 18 / 12, // t4.css:556
          fontWeight: FontWeight.w600,
          letterSpacing: 0.24, // t4.css:556 (.02em)
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

class _WebPickerField extends StatelessWidget {
  const _WebPickerField({
    super.key,
    required this.label,
    required this.isRequired,
    required this.value,
    required this.hint,
    this.enabled = true,
    required this.onTap,
  });

  final String label;
  final bool isRequired;
  final String? value;
  final String hint;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasValue = value != null && value!.isNotEmpty;
    final field = VField(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VFieldLabel(label, isRequired: isRequired),
          Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(VRadius.input),
              side: BorderSide(color: colors.borderInput),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled ? onTap : null,
              child: Container(
                height: 40, // t4.css:555
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        hasValue ? value! : hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefault.copyWith(
                          color: hasValue
                              ? colors.textPrimary
                              : colors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    VIcon(
                      icon: VIcons.chevronRight,
                      size: 20, // t4.css:321
                      color: colors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (!enabled) {
      return Opacity(opacity: 0.5, child: field);
    }
    return field;
  }
}

class _WebDateField extends StatelessWidget {
  const _WebDateField({
    super.key,
    required this.label,
    required this.isRequired,
    required this.value,
    required this.hint,
    required this.onTap,
  });

  final String label;
  final bool isRequired;
  final String? value;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasValue = value != null && value!.isNotEmpty;
    return VField(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VFieldLabel(label, isRequired: isRequired),
          Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(VRadius.input),
              side: BorderSide(color: colors.borderInput),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Container(
                height: 40, // t4.css:555
                padding: const EdgeInsets.symmetric(horizontal: 12), // t4.css:324
                child: Row(
                  children: [
                    VIcon(
                      icon: VIcons.calendar,
                      size: 20, // t4.css:325
                      color: colors.textMuted,
                    ),
                    const SizedBox(width: 8), // t4.css:324
                    Expanded(
                      child: Text(
                        hasValue ? value! : hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w500,
                          color: hasValue
                              ? colors.textPrimary
                              : colors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WebNoteField extends StatelessWidget {
  const _WebNoteField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return VField(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const VFieldLabel('Ghi chú'),
          Container(
            constraints: const BoxConstraints(minHeight: 84), // ds.js:245 (2*22+24+16)
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(VRadius.input),
              border: Border.all(color: colors.borderInput),
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 28), // t4.css:225
                  child: TextField(
                    key: const Key('input_price_rule_note'),
                    controller: controller,
                    minLines: 2,
                    maxLines: 4,
                    inputFormatters: [LengthLimitingTextInputFormatter(500)],
                    style: VTypography.bodyDefault.copyWith(
                      color: colors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                    onChanged: onChanged,
                  ),
                ),
                Positioned(
                  right: 12, // t4.css:226
                  bottom: 8, // t4.css:226
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, _) => Text(
                      '${value.text.characters.length}/500',
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13, // t4.css:226
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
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

/// Thẻ so sánh web (`t4-summary`, `form.js:80-89`, T4-F3 Q16).
class _WebSummaryCard extends StatelessWidget {
  const _WebSummaryCard({required this.form});

  final PriceRuleFormEditing form;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final floor = form.floorPriceHidden ? null : form.floorPriceMinor;
    final price = form.rulePriceMinor;
    final rows = <(String, String, Color)>[];

    if (form.listPriceMinor != null) {
      rows.add((
        'Giá hiện tại',
        MoneyFormatter.format(
          amountMinor: form.listPriceMinor!,
          currencyCode: form.currencyCode,
        ),
        colors.textPrimary,
      ));
    }
    if (floor != null) {
      rows.add((
        'Giá sàn',
        MoneyFormatter.format(
          amountMinor: floor,
          currencyCode: form.currencyCode,
        ),
        colors.textPrimary,
      ));
    }
    if (price != null && form.listPriceMinor != null) {
      // Q16: So với giá hiện tại không tô màu (textPrimary).
      rows.add((
        'So với giá hiện tại',
        signedDiff(
          price - form.listPriceMinor!,
          form.listPriceMinor,
          currencyCode: form.currencyCode,
        ),
        colors.textPrimary,
      ));
    }
    if (price != null && floor != null) {
      rows.add((
        'So với giá sàn',
        signedDiff(price - floor, floor, currencyCode: form.currencyCode),
        price < floor ? colors.danger : colors.primary,
      ));
    }

    return Container(
      padding: const EdgeInsets.all(16), // t4.css:324
      decoration: BoxDecoration(
        color: colors.successBg,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (label, value, color) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8), // t4.css:325
              child: isLongValue(value)
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          label,
                          style: VTypography.bodySmall.copyWith(
                            height: 20 / 13, // t4.css:325
                            fontWeight: FontWeight.w500,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2), // t4.css:329
                        Text(
                          value,
                          textAlign: TextAlign.right,
                          style: VTypography.monoNumeric.copyWith(
                            fontSize: 14, // t4.css:326
                            height: 20 / 14, // t4.css:326
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            style: VTypography.bodySmall.copyWith(
                              height: 20 / 13, // t4.css:325
                              fontWeight: FontWeight.w500,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8), // t4.css:325
                        Text(
                          value,
                          textAlign: TextAlign.right,
                          style: VTypography.monoNumeric.copyWith(
                            fontSize: 14, // t4.css:326
                            height: 20 / 14, // t4.css:326
                            fontWeight: FontWeight.w600,
                            color: color,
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
