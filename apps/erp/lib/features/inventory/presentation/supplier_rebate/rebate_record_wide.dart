import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_record_state.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_view.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_center_card.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_text_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Màn ghi nhận chiết khấu P4 — bản web ≥ 1024 (Q4 — `rebate-web.js`, `t7.css:1382-1503`).
class RebateRecordWide extends StatelessWidget {
  const RebateRecordWide({
    super.key,
    required this.state,
    required this.docNoController,
    required this.amountController,
    required this.reasonController,
    required this.moneyFormatter,
    required this.onBack,
    required this.onRetry,
    required this.onViewProgram,
    required this.onDocNoChanged,
    required this.onPickDate,
    required this.onAmountChanged,
    required this.onReasonChanged,
    required this.onSubmit,
  });

  final RebateRecordState state;
  final TextEditingController docNoController;
  final TextEditingController amountController;
  final TextEditingController reasonController;
  final TextInputFormatter moneyFormatter;
  final VoidCallback onBack;
  final VoidCallback onRetry;
  final VoidCallback onViewProgram;
  final ValueChanged<String> onDocNoChanged;
  final VoidCallback onPickDate;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<String> onReasonChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final preview = state.preview;
    final program = state.program;
    final subtitle = preview != null
        ? '${preview.programName} · ${preview.supplierName}'
        : program != null
            ? '${program.row.name} · ${program.row.supplierName}'
            : null;

    final isForm = state.status == RebateRecordStatus.ready ||
        state.status == RebateRecordStatus.submitting ||
        state.status == RebateRecordStatus.recorded;

    final Widget body;
    Widget? footer;

    switch (state.status) {
      case RebateRecordStatus.loading:
        body = const _LoadingSkeleton();
      case RebateRecordStatus.loadError:
        final desc = state.errorCode != null
            ? inventoryErrorMessage(
                AppException(state.errorCode!),
                fallback: 'Kiểm tra kết nối rồi thử lại.',
              )
            : 'Kiểm tra kết nối rồi thử lại.';
        body = WarehouseWebCard(
          child: InventoryCenterCard(
            icon: VIcons.error,
            tone: InventoryIconTone.danger,
            title: 'Không tải được chương trình',
            description: desc,
            action: VButton(
              label: 'Thử lại',
              variant: VButtonVariant.secondary,
              onPressed: onRetry,
            ),
          ),
        );
      case RebateRecordStatus.notReached:
        body = WarehouseWebCard(
          child: InventoryCenterCard(
            icon: VIcons.lock,
            tone: InventoryIconTone.warn,
            title: 'Chương trình chưa đạt mốc hoặc đã ghi nhận.',
            action: VButton(
              label: 'Về chương trình',
              variant: VButtonVariant.secondary,
              onPressed: onBack,
            ),
          ),
        );
      case RebateRecordStatus.stale:
        body = WarehouseWebCard(
          child: InventoryCenterCard(
            icon: VIcons.warning,
            tone: InventoryIconTone.warn,
            title: 'Chương trình đã được ghi nhận chiết khấu',
            description: 'Có người vừa ghi nhận chiết khấu cho chương trình này.',
            action: VButton(
              label: 'Xem chương trình',
              variant: VButtonVariant.secondary,
              onPressed: onViewProgram,
            ),
          ),
        );
      case RebateRecordStatus.ready:
      case RebateRecordStatus.submitting:
      case RebateRecordStatus.recorded:
        if (preview == null || program == null) {
          body = const _LoadingSkeleton();
        } else {
          final isSubmitting = state.status == RebateRecordStatus.submitting;
          final parsedAmount = parseMoneyInput(state.amountText);
          final buttonLabel = parsedAmount != null && parsedAmount > 0
              ? 'Ghi nhận ${formatVnd(parsedAmount)}'
              : 'Ghi nhận';
          final banner = state.errorCode != null
              ? VBanner(
                  tone: VComponentTone.danger,
                  title: inventoryErrorMessage(
                    AppException(state.errorCode!),
                    fallback: 'Không ghi nhận được chiết khấu. Thử lại.',
                  ),
                )
              : null;

          body = _FormBody(
            state: state,
            preview: preview,
            docNoController: docNoController,
            amountController: amountController,
            reasonController: reasonController,
            moneyFormatter: moneyFormatter,
            enabled: !isSubmitting,
            onDocNoChanged: onDocNoChanged,
            onPickDate: onPickDate,
            onAmountChanged: onAmountChanged,
            onReasonChanged: onReasonChanged,
          );

          footer = InventoryFlowFooter(
            leading: InventoryTextLink(
              label: 'Hủy',
              onTap: isSubmitting ? null : onBack,
            ),
            banner: banner,
            actions: [
              VButton(
                label: buttonLabel,
                variant: VButtonVariant.primary,
                isLoading: isSubmitting,
                onPressed: isSubmitting ? null : onSubmit,
              ),
            ],
          );
        }
    }

    return InventoryFlowPage(
      crumb: 'Kho · Chương trình nhà cung cấp',
      title: 'Ghi nhận chiết khấu',
      subtitle: isForm ? subtitle : subtitle,
      width: 720, // t7.css:1178 (.t7rn-wrap--center)
      onCrumb: onBack,
      footer: footer,
      body: body,
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WarehouseWebCard(
          child: Padding(
            padding: EdgeInsets.all(20), // t7.css:1466 (.t7pf-sk)
            child: VSkeleton(height: 48, borderRadius: 8),
          ),
        ),
        SizedBox(height: 12), // t7.css:1445 (.t7pf1)
        WarehouseWebCard(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.3,
                  child: VSkeleton(height: 18, borderRadius: 4),
                ),
                SizedBox(height: 12),
                VSkeleton(height: 40, borderRadius: 8),
              ],
            ),
          ),
        ),
        SizedBox(height: 12),
        WarehouseWebCard(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: VSkeleton(height: 140, borderRadius: 8),
          ),
        ),
      ],
    );
  }
}

class _FormBody extends StatelessWidget {
  const _FormBody({
    required this.state,
    required this.preview,
    required this.docNoController,
    required this.amountController,
    required this.reasonController,
    required this.moneyFormatter,
    required this.enabled,
    required this.onDocNoChanged,
    required this.onPickDate,
    required this.onAmountChanged,
    required this.onReasonChanged,
  });

  final RebateRecordState state;
  final RebatePreview preview;
  final TextEditingController docNoController;
  final TextEditingController amountController;
  final TextEditingController reasonController;
  final TextInputFormatter moneyFormatter;
  final bool enabled;
  final ValueChanged<String> onDocNoChanged;
  final VoidCallback onPickDate;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<String> onReasonChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final uom = preview.uom ?? state.program?.row.commonUom ?? '';
    final uomSuffix = uom.isNotEmpty ? ' $uom' : '';
    final parsedAmount = parseMoneyInput(state.amountText);
    final isDiff =
        needsOverrideReason(parsedAmount, preview.proposedAmountVnd);
    final showErrors = state.showErrors;
    final errors = state.errors;
    final docNoErr = showErrors ? errors['documentNo'] : null;
    final docDateErr = showErrors ? errors['documentDate'] : null;
    final amountErr = showErrors ? errors['amount'] : null;
    final reasonErr = showErrors ? errors['reason'] : null;

    // 1. Dải 4 số căn cứ (.t7cr1-strip.t7rb2-n)
    final strip = WarehouseWebCard(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 198, // đo proto-rebate__*-1280: 198 / 185 / 163 / 174 (grid 1fr + nowrap)
              child: _StripCell(
                label: 'Đã mua',
                value:
                    '${formatProgramQuantity(preview.progressQty)} / ${formatProgramQuantity(preview.targetQty)}$uomSuffix',
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: colors.borderDefault),
            Expanded(
              flex: 185,
              child: _StripCell(
                label: 'Tổng tiền mua',
                value: formatVnd(preview.baseAmountVnd),
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: colors.borderDefault),
            Expanded(
              flex: 163,
              child: _StripCell(
                label: 'Mức chiết khấu',
                value: '${formatPercent(preview.rebatePercent)}%',
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: colors.borderDefault),
            Expanded(
              flex: 174,
              child: _StripCell(
                label: 'Đề xuất',
                value: formatVnd(preview.proposedAmountVnd),
                highlight: true,
              ),
            ),
          ],
        ),
      ),
    );

    // 2. Thẻ Chứng từ chiết khấu (.t7pd-c)
    final Widget? amountHint;
    if (amountErr != null || parsedAmount == null) {
      amountHint = null;
    } else if (!isDiff) {
      amountHint = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          VIcon(icon: VIcons.check, size: 14, color: colors.textBrand), // t7.css:1495
          const SizedBox(width: 4),
          Text(
            'Bằng đề xuất',
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:1495
              height: 1.55,
              fontWeight: FontWeight.w600,
              color: colors.textBrand,
            ),
          ),
        ],
      );
    } else {
      amountHint = Text(
        'Khác đề xuất ${rebateAmountDiffText(parsedAmount, preview.proposedAmountVnd)}',
        style: VTypography.caption.copyWith(
          fontSize: 12, // t7.css:1496
          height: 1.55,
          fontWeight: FontWeight.w600,
          color: colors.warning,
        ),
      );
    }

    final docCard = WarehouseWebCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), // t7.css:1478
            child: Text(
              'Chứng từ chiết khấu',
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14, // t7.css:1478
                height: 1.55,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18), // t7.css:1478
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start, // t7.css:1493
                  children: [
                    Expanded(
                      child: _WebField(
                        label: 'Số chứng từ',
                        error: docNoErr,
                        child: _WebTextInput(
                          fieldKey: const Key('rebate_doc_no_field'),
                          controller: docNoController,
                          hintText: 'VD: CK-2026-11',
                          enabled: enabled,
                          invalid: docNoErr != null,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(60),
                          ],
                          onChanged: onDocNoChanged,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12), // t7.css:1493
                    SizedBox(
                      key: const Key('rebate_date_field'),
                      width: 200, // t7.css:1493
                      child: _WebField(
                        label: 'Ngày chứng từ',
                        error: docDateErr,
                        child: InkWell(
                          onTap: enabled ? onPickDate : null,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            height: 44, // t7.css:78
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: docDateErr != null
                                    ? colors.danger
                                    : colors.borderInput,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    formatDateDdMmYyyy(state.documentDate),
                                    style: VTypography.monoNumeric.copyWith(
                                      fontSize: 14,
                                      height: 22 / 14,
                                      fontWeight: FontWeight.w500,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                VIcon(
                                  icon: VIcons.calendar,
                                  size: 18,
                                  color: colors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _WebField(
                        label: 'Số tiền ghi nhận',
                        error: amountErr,
                        hint: amountHint,
                        child: _WebTextInput(
                          fieldKey: const Key('rebate_amount_field'),
                          controller: amountController,
                          suffixText: 'đ',
                          mono: true,
                          enabled: enabled,
                          invalid: amountErr != null,
                          keyboardType: TextInputType.number,
                          inputFormatters: [moneyFormatter],
                          onChanged: onAmountChanged,
                        ),
                      ),
                    ),
                  ],
                ),
                if (isDiff) ...[
                  const SizedBox(height: 12), // t7.css:1478
                  _WebField(
                    label: 'Lý do khác đề xuất',
                    error: reasonErr,
                    child: _WebTextInput(
                      fieldKey: const Key('rebate_reason_field'),
                      controller: reasonController,
                      hintText: 'VD: NCC trừ phần hàng trả lại',
                      enabled: enabled,
                      invalid: reasonErr != null,
                      multiline: true,
                      inputFormatters: [LengthLimitingTextInputFormatter(300)],
                      onChanged: onReasonChanged,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    // 3. Thẻ Phân bổ (xem trước) — bảng 6 cột tràn mép
    final allocCard = WarehouseWebCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16), // t7.css:1478, 1481
            child: Text(
              'Phân bổ (xem trước)',
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14, // t7.css:1478
                height: 1.55,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ),
          if (state.previewErrorCode != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              child: VBanner(
                tone: VComponentTone.danger,
                title: inventoryErrorMessage(
                  AppException(state.previewErrorCode!),
                  fallback: 'Không tính lại được phân bổ. Thử lại.',
                ),
              ),
            )
          else
            Opacity(
              opacity: state.previewLoading ? 0.5 : 1.0,
              child: _AllocationTable(
                preview: preview,
                uom: uom,
              ),
            ),
        ],
      ),
    );

    // 4. Ghi chú (.t7rb-note)
    final note = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t7.css:1499
      decoration: BoxDecoration(
        color: colors.background, // t7.css:1499
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: VIcon(
              icon: VIcons.warning,
              size: 16, // t7.css:1499
              color: colors.warning,
            ),
          ),
          const SizedBox(width: 8), // t7.css:1499
          Expanded(
            child: Text(
              'Hàng đang tồn được coi là thuộc các lần nhập của chương trình (tối đa số đã mua). Ghi nhận xong không sửa được.',
              style: VTypography.caption.copyWith(
                fontSize: 12, // t7.css:1499
                height: 18 / 12,
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        strip,
        const SizedBox(height: 12), // t7.css:1445
        docCard,
        const SizedBox(height: 12),
        allocCard,
        const SizedBox(height: 12),
        note,
      ],
    );
  }
}

class _StripCell extends StatelessWidget {
  const _StripCell({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14), // t7.css:1383
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:1384
              height: 1.55,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2), // t7.css:1383
          Text(
            value,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: VTypography.monoNumeric.copyWith(
              fontSize: 20, // t7.css:1501
              height: 28 / 20,
              fontWeight: FontWeight.w600,
              color: highlight ? colors.textBrand : colors.textPrimary, // t7.css:1492
            ),
          ),
        ],
      ),
    );
  }
}

class _WebField extends StatelessWidget {
  const _WebField({
    required this.label,
    required this.child,
    this.hint,
    this.error,
  });

  final String label;
  final Widget child;
  final Widget? hint;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:78 (.t7-label)
              height: 1.55,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
            children: [
              TextSpan(
                text: ' *',
                style: TextStyle(color: colors.danger), // t7.css:1494
              ),
            ],
          ),
        ),
        const SizedBox(height: 6), // t7.css:1482 (.t7pd-f)
        child,
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(
            error!,
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 1.55,
              fontWeight: FontWeight.w400,
              color: colors.danger,
            ),
          ),
        ] else if (hint != null) ...[
          const SizedBox(height: 6),
          hint!,
        ],
      ],
    );
  }
}

class _WebTextInput extends StatelessWidget {
  const _WebTextInput({
    required this.fieldKey,
    required this.controller,
    this.hintText,
    this.suffixText,
    this.mono = false,
    this.enabled = true,
    this.invalid = false,
    this.multiline = false,
    this.keyboardType,
    this.inputFormatters,
    required this.onChanged,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String? hintText;
  final String? suffixText;
  final bool mono;
  final bool enabled;
  final bool invalid;
  final bool multiline;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final textStyle = (mono ? VTypography.monoNumeric : VTypography.bodyDefault)
        .copyWith(
      fontSize: 14, // t7.css:79
      height: 22 / 14,
      fontWeight: FontWeight.w400,
      color: colors.textPrimary,
    );

    return Container(
      constraints: BoxConstraints(minHeight: multiline ? 60 : 44),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: invalid ? colors.danger : colors.borderInput,
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: multiline ? 8 : 0, // t7.css:1497 (.t7rb-ta)
      ),
      alignment: multiline ? Alignment.topLeft : Alignment.centerLeft,
      child: Row(
        crossAxisAlignment:
            multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Expanded(
            child: TextField(
              key: fieldKey,
              controller: controller,
              enabled: enabled,
              minLines: multiline ? 2 : 1, // t7.css:1497
              maxLines: multiline ? 4 : 1,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              onChanged: onChanged,
              style: textStyle,
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: hintText,
                hintStyle: VTypography.bodyDefault.copyWith(
                  fontSize: 14,
                  height: 22 / 14,
                  fontWeight: FontWeight.w400,
                  color: colors.textMuted,
                ),
              ),
            ),
          ),
          if (suffixText != null) ...[
            const SizedBox(width: 8),
            Text(
              suffixText!,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 22 / 14,
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AllocationTable extends StatelessWidget {
  const _AllocationTable({
    required this.preview,
    required this.uom,
  });

  final RebatePreview preview;
  final String uom;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final avgHeader = uom.isNotEmpty ? 'Bình quân (đ/$uom)' : 'Bình quân';

    return Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: const {
        0: FixedColumnWidth(134), // Sản phẩm (20 + text + 8)
        1: FixedColumnWidth(130), // Tồn / mua ("120 / 250 hộp")
        2: FixedColumnWidth(96), // Chiết khấu (đ)
        3: FixedColumnWidth(90), // Giảm giá trị tồn (đ)
        4: FixedColumnWidth(84), // Giảm giá vốn (đ)
        5: FlexColumnWidth(), // Bình quân (đ/hộp) (~186px)
      },
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: colors.background,
            border: Border(
              top: BorderSide(color: colors.borderDefault),
              bottom: BorderSide(color: colors.borderDefault),
            ),
          ),
          children: [
            _th(context, 'Sản phẩm', leftPad: 20),
            _th(context, 'Tồn / mua', numeric: true),
            _th(context, 'Chiết khấu (đ)', numeric: true),
            _th(context, 'Giảm giá trị tồn (đ)', numeric: true),
            _th(context, 'Giảm giá vốn (đ)', numeric: true),
            _th(context, avgHeader, numeric: true, rightPad: 20),
          ],
        ),
        for (final a in preview.allocations)
          TableRow(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: colors.borderDefault),
              ),
            ),
            children: [
              _td(
                context,
                a.name,
                leftPad: 20,
                bold: true,
              ),
              _td(
                context,
                '${formatProgramQuantity(a.onHandQty)} / ${formatProgramQuantity(a.paidQty)} ${a.uom}',
                numeric: true,
                mono: true,
              ),
              _td(
                context,
                groupPlain(a.rebatePartVnd),
                numeric: true,
                mono: true,
              ),
              _td(
                context,
                groupPlain(a.inventoryPartVnd),
                numeric: true,
                mono: true,
              ),
              _td(
                context,
                groupPlain(a.cogsPartVnd),
                numeric: true,
                mono: true,
              ),
              _td(
                context,
                rebateAvgText(a.avgCostBefore, a.avgCostAfter),
                numeric: true,
                mono: true,
                rightPad: 20,
              ),
            ],
          ),
        // Dòng Tổng nền canvas (.t7pd-rt tfoot td)
        TableRow(
          decoration: BoxDecoration(color: colors.background),
          children: [
            _td(context, 'Tổng', leftPad: 20, bold: true),
            const SizedBox.shrink(),
            _td(
              context,
              groupPlain(preview.amountVnd),
              numeric: true,
              mono: true,
              bold: true,
            ),
            _td(
              context,
              groupPlain(preview.inventoryPartTotal),
              numeric: true,
              mono: true,
              bold: true,
            ),
            _td(
              context,
              groupPlain(preview.cogsPartTotal),
              numeric: true,
              mono: true,
              bold: true,
            ),
            const SizedBox.shrink(),
          ],
        ),
      ],
    );
  }

  Widget _th(
    BuildContext context,
    String text, {
    bool numeric = false,
    double leftPad = 8,
    double rightPad = 8,
  }) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40), // t7.css:609
      child: Padding(
        padding: EdgeInsets.fromLTRB(leftPad, 0, rightPad, 0), // t7.css:609 (padding 0 12, height 40), 1503
        child: Align(
          alignment: numeric ? Alignment.centerRight : Alignment.centerLeft,
          child: Text(
            text,
            textAlign: numeric ? TextAlign.right : TextAlign.left,
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:611
              height: 18 / 12,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _td(
    BuildContext context,
    String text, {
    bool numeric = false,
    bool mono = false,
    bool bold = false,
    double leftPad = 8,
    double rightPad = 8,
  }) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56), // t7.css:610
      child: Padding(
        padding: EdgeInsets.fromLTRB(leftPad, 8, rightPad, 8), // t7.css:610, 1503
        child: Align(
          alignment: numeric ? Alignment.centerRight : Alignment.centerLeft,
          child: Text(
            text,
            textAlign: numeric ? TextAlign.right : TextAlign.left,
            softWrap: !numeric,
            style: (mono ? VTypography.monoNumeric : VTypography.bodyDefault)
                .copyWith(
              fontSize: 14, // t7.css:610 (--sh-fs-md đè .t7rb-t 13)
              height: 1.55,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              color: colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
