import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_record_state.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Màn ghi nhận chiết khấu P4 — bản iPhone < 1024 (Q6 — `supplier.js:361-426`, `t7.css:2387-2436`).
class RebateRecordNarrow extends StatelessWidget {
  const RebateRecordNarrow({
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
    final colors = context.vColors;
    final isSubmitting = state.status == RebateRecordStatus.submitting;
    final showBottom = (state.status == RebateRecordStatus.ready ||
            state.status == RebateRecordStatus.submitting ||
            state.status == RebateRecordStatus.recorded) &&
        state.preview != null;

    final Widget body;
    switch (state.status) {
      case RebateRecordStatus.loading:
        body = const Padding(
          padding: EdgeInsets.all(16),
          child: InventoryLoading(
            blocks: [
              InventorySkeletonBlock.card,
              InventorySkeletonBlock.row,
              InventorySkeletonBlock.card,
            ],
          ),
        );
      case RebateRecordStatus.loadError:
        final desc = state.errorCode != null
            ? inventoryErrorMessage(
                AppException(state.errorCode!),
                fallback: 'Kiểm tra kết nối rồi thử lại.',
              )
            : 'Kiểm tra kết nối rồi thử lại.';
        body = Center(
          child: InventoryEmpty(
            title: 'Không tải được chương trình',
            description: desc,
            actionLabel: 'Thử lại',
            onAction: onRetry,
          ),
        );
      case RebateRecordStatus.notReached:
        body = Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const InventoryLocked(
                title: 'Chương trình chưa đạt mốc hoặc đã ghi nhận.',
                description: '',
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: VButton(
                  label: 'Về chương trình',
                  variant: VButtonVariant.secondary,
                  onPressed: onBack,
                ),
              ),
            ],
          ),
        );
      case RebateRecordStatus.stale:
        body = SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: InventoryStale(
            title: 'Chương trình đã được ghi nhận chiết khấu',
            description: '',
            actionLabel: 'Xem chương trình',
            onAction: onViewProgram,
          ),
        );
      case RebateRecordStatus.ready:
      case RebateRecordStatus.submitting:
      case RebateRecordStatus.recorded:
        final preview = state.preview;
        if (preview == null) {
          body = const SizedBox.shrink();
        } else {
          body = _NarrowFormBody(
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
        }
    }

    Widget? bottomBar;
    if (showBottom) {
      final parsedAmount = parseMoneyInput(state.amountText);
      final buttonLabel = parsedAmount != null && parsedAmount > 0
          ? 'Ghi nhận ${formatVnd(parsedAmount)}'
          : 'Ghi nhận';
      bottomBar = Container(
        decoration: BoxDecoration(
          color: colors.surface, // t7.css:2388
          border: Border(top: BorderSide(color: colors.borderDefault)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.errorCode != null) ...[
                VBanner(
                  tone: VComponentTone.danger,
                  title: inventoryErrorMessage(
                    AppException(state.errorCode!),
                    fallback: 'Không ghi nhận được chiết khấu. Thử lại.',
                  ),
                ),
                const SizedBox(height: 8), // t7.css:2424
              ],
              VButton(
                label: buttonLabel,
                variant: VButtonVariant.primary,
                fullWidth: true,
                isLoading: isSubmitting,
                onPressed: isSubmitting ? null : onSubmit,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.background, // t7.css:2387
      appBar: VAppBar(
        title: 'Ghi nhận chiết khấu',
        leading: IconButton(
          tooltip: 'Quay lại',
          icon: VIcon(
            icon: VIcons.arrowLeft,
            size: 22,
            color: colors.textPrimary,
          ),
          onPressed: isSubmitting ? null : onBack,
        ),
      ),
      body: body,
      bottomNavigationBar: bottomBar,
    );
  }
}

class _NarrowFormBody extends StatelessWidget {
  const _NarrowFormBody({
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
    final parsedAmount = parseMoneyInput(state.amountText);
    final isDiff =
        needsOverrideReason(parsedAmount, preview.proposedAmountVnd);
    final showErrors = state.showErrors;
    final errors = state.errors;
    final amountErr = showErrors ? errors['amount'] : null;
    final docNoErr = showErrors ? errors['documentNo'] : null;
    final docDateErr = showErrors ? errors['documentDate'] : null;
    final reasonErr = showErrors ? errors['reason'] : null;
    final groupErrors = [
      ?docNoErr,
      ?docDateErr,
      ?reasonErr,
    ];
    final hasGroupError = groupErrors.isNotEmpty;

    final hero = Container(
      padding: const EdgeInsets.all(16), // t7.css:2425
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              text: 'Số tiền ghi nhận ',
              style: VTypography.caption.copyWith(
                fontSize: 12, // t7.css:2426
                height: 1.55,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
              children: [
                TextSpan(
                  text: '*',
                  style: TextStyle(color: colors.danger), // t7.css:2389
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // t7.css:2427
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), // t7.css:2427
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: amountErr != null ? colors.danger : colors.primary,
                width: 1.5, // t7.css:2427
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('rebate_amount_field'),
                    controller: amountController,
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    inputFormatters: [moneyFormatter],
                    onChanged: onAmountChanged,
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 28, // t7.css:2428
                      height: 38 / 28,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'đ',
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 15, // t7.css:2429
                    height: 1.55,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10), // t7.css:2430
          Row(
            children: [
              Expanded(
                child: _CompareBox(
                  label: 'Đề xuất',
                  value: formatVnd(preview.proposedAmountVnd),
                  mono: true,
                ),
              ),
              const SizedBox(width: 8), // t7.css:2430
              Expanded(
                child: _CompareBox(
                  label: 'Chênh',
                  value: parsedAmount == null
                      ? '—'
                      : rebateAmountDiffText(
                          parsedAmount,
                          preview.proposedAmountVnd,
                        ),
                  mono: parsedAmount != null && isDiff,
                  warn: parsedAmount != null && isDiff,
                  same: parsedAmount != null && !isDiff,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10), // t7.css:2436
          Text(
            rebateBasisLine(preview),
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:2436
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );

    final docGroup = Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12), // t7.css:2391
        border: Border.all(
          color: hasGroupError ? colors.danger : colors.borderDefault,
        ),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasGroupError ? colors.danger : colors.borderDefault,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52), // t7.css:2394
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10), // t7.css:2392
              child: Row(
                children: [
                  SizedBox(
                    width: 120, // t7.css:2395
                    child: _ReqLabel('Số chứng từ'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 38, // t7.css:2398
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: docNoErr != null
                              ? colors.danger
                              : colors.borderStrong,
                        ),
                      ),
                      alignment: Alignment.centerLeft,
                      child: TextField(
                        key: const Key('rebate_doc_no_field'),
                        controller: docNoController,
                        enabled: enabled,
                        inputFormatters: [LengthLimitingTextInputFormatter(60)],
                        onChanged: onDocNoChanged,
                        style: VTypography.monoNumeric.copyWith(
                          fontSize: 14, // t7.css:2399
                          height: 1.55,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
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
                          hintText: 'VD: CK-2026-11',
                          hintStyle: VTypography.bodyDefault.copyWith(
                            fontSize: 14, // t7.css:2418
                            height: 1.55,
                            fontWeight: FontWeight.w400,
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _InsetDivider(),
          InkWell(
            key: const Key('rebate_date_field'),
            onTap: enabled ? onPickDate : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 120,
                      child: _ReqLabel('Ngày chứng từ'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        formatDateDdMmYyyy(state.documentDate),
                        textAlign: TextAlign.right,
                        style: VTypography.monoNumeric.copyWith(
                          fontSize: 14, // t7.css:2397
                          height: 1.55,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    VIcon(
                      icon: VIcons.chevronRight,
                      size: 18, // t7.css:2396
                      color: colors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isDiff) ...[
            _InsetDivider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ReqLabel('Lý do khác đề xuất'),
                  const SizedBox(height: 10),
                  Container(
                    height: 72, // t7.css:2423
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: reasonErr != null
                            ? colors.danger
                            : colors.borderStrong,
                      ),
                    ),
                    alignment: Alignment.topLeft,
                    child: TextField(
                      key: const Key('rebate_reason_field'),
                      controller: reasonController,
                      enabled: enabled,
                      maxLines: 3,
                      inputFormatters: [LengthLimitingTextInputFormatter(300)],
                      onChanged: onReasonChanged,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 14,
                        height: 1.55,
                        fontWeight: FontWeight.w400,
                        color: colors.textPrimary,
                      ),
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
                        hintText: 'VD: NCC trừ hàng trả lại',
                        hintStyle: VTypography.bodyDefault.copyWith(
                          fontSize: 14,
                          height: 1.55,
                          fontWeight: FontWeight.w400,
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    final allocGroup = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12), // t7.css:2391
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Opacity(
        opacity: state.previewLoading ? 0.5 : 1.0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < preview.allocations.length; i++) ...[
              if (i > 0) _InsetDivider(),
              _AllocItem(alloc: preview.allocations[i]),
            ],
            _InsetDivider(),
            Container(
              color: VColors.neutral150, // t7.css:2410 (.t7rbm-tot)
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tổng',
                    style: VTypography.caption.copyWith(
                      fontSize: 12, // t7.css:2410
                      height: 1.55,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'tồn ${groupPlain(preview.inventoryPartTotal)} · giá vốn ${groupPlain(preview.cogsPartTotal)}',
                      textAlign: TextAlign.right,
                      style: VTypography.monoNumeric.copyWith(
                        fontSize: 12,
                        height: 1.55,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final legend = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: colors.primary, // t7.css:2411
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          'tồn',
          style: VTypography.caption.copyWith(
            fontSize: 12,
            height: 16 / 12,
            fontWeight: FontWeight.w500, // t7.css:2413
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(width: 6), // t7.css:2415
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: colors.warning, // t7.css:2412
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          'giá vốn',
          style: VTypography.caption.copyWith(
            fontSize: 12,
            height: 16 / 12,
            fontWeight: FontWeight.w500,
            color: colors.textSecondary,
          ),
        ),
      ],
    );

    final allocAmt = parsedAmount ?? preview.amountVnd;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), // t7.css:2387
      children: [
        hero,
        if (amountErr != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), // t7.css:2420
            child: Text(
              amountErr,
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w400,
                color: colors.danger,
              ),
            ),
          ),
        _SectionLabel('Chứng từ'),
        docGroup,
        for (final err in groupErrors)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(
              err,
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w400,
                color: colors.danger,
              ),
            ),
          ),
        _SectionLabel(
          'Phân bổ ${formatVnd(allocAmt)} (xem trước)',
          trailing: legend,
        ),
        if (state.previewErrorCode != null)
          VBanner(
            tone: VComponentTone.danger,
            title: inventoryErrorMessage(
              AppException(state.previewErrorCode!),
              fallback: 'Không tính lại được phân bổ. Thử lại.',
            ),
          )
        else
          allocGroup,
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 0), // t7.css:2403
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: VIcon(
                  icon: VIcons.info,
                  size: 14, // t7.css:2404
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Hàng đang tồn được coi là thuộc các lần nhập của chương trình (tối đa số đã mua). Ghi nhận xong không sửa được.',
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:2403
                    height: 16 / 12,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompareBox extends StatelessWidget {
  const _CompareBox({
    required this.label,
    required this.value,
    this.mono = false,
    this.warn = false,
    this.same = false,
  });

  final String label;
  final String value;
  final bool mono;
  final bool warn;
  final bool same;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), // t7.css:2431
      decoration: BoxDecoration(
        color: VColors.neutral150, // t7.css:2431
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:2432
              height: 1.55,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: (mono ? VTypography.monoNumeric : VTypography.bodySmall)
                .copyWith(
              fontSize: same ? 13 : 15, // t7.css:2433, 2435
              height: 1.55,
              fontWeight: same ? FontWeight.w600 : FontWeight.w700,
              color: warn
                  ? colors.warning
                  : same
                      ? colors.textSecondary
                      : colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8), // t7.css:2390
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              text,
              style: VTypography.caption.copyWith(
                fontSize: 12, // t7.css:2390
                height: 16 / 12,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class _ReqLabel extends StatelessWidget {
  const _ReqLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Text.rich(
      TextSpan(
        text: '$text ',
        style: VTypography.bodySmall.copyWith(
          fontSize: 13, // t7.css:2394
          height: 1.55,
          fontWeight: FontWeight.w400,
          color: colors.textPrimary,
        ),
        children: [
          TextSpan(
            text: '*',
            style: TextStyle(color: colors.danger), // t7.css:2389
          ),
        ],
      ),
    );
  }
}

class _InsetDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16), // t7.css:2393
      child: Divider(
        height: 1,
        thickness: 1,
        color: context.vColors.borderDefault,
      ),
    );
  }
}

class _AllocItem extends StatelessWidget {
  const _AllocItem({required this.alloc});

  final RebateAllocation alloc;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final inv = (alloc.inventoryPartVnd ?? 0).clamp(0, 1 << 30);
    final cogs = (alloc.cogsPartVnd ?? 0).clamp(0, 1 << 30);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10), // t7.css:2392
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  alloc.name,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 15, // t7.css:2406
                    height: 20 / 15,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatVnd(alloc.rebatePartVnd),
                style: VTypography.monoNumeric.copyWith(
                  fontSize: 15, // t7.css:2406
                  height: 20 / 15,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10), // t7.css:2416
          ClipRRect(
            key: Key('rebate_alloc_bar_${alloc.productId}'),
            borderRadius: BorderRadius.circular(4), // t7.css:2416
            child: SizedBox(
              height: 8, // t7.css:2416
              child: Row(
                children: [
                  if (inv > 0)
                    Expanded(
                      flex: inv,
                      child: Container(color: colors.primary),
                    ),
                  if (inv > 0 && cogs > 0) const SizedBox(width: 2), // t7.css:2416
                  if (cogs > 0)
                    Expanded(
                      flex: cogs,
                      child: Container(color: colors.warning),
                    ),
                  if (inv == 0 && cogs == 0)
                    Expanded(child: Container(color: VColors.neutral200)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4), // t7.css:2407
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                groupPlain(alloc.inventoryPartVnd),
                style: VTypography.monoNumeric.copyWith(
                  fontSize: 12, // t7.css:2407
                  height: 1.55,
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
              Text(
                groupPlain(alloc.cogsPartVnd),
                style: VTypography.monoNumeric.copyWith(
                  fontSize: 12,
                  height: 1.55,
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6), // t7.css:2408
          Text(
            rebateAvgLine(alloc.avgCostBefore, alloc.avgCostAfter, alloc.uom),
            style: VTypography.monoNumeric.copyWith(
              fontSize: 12, // t7.css:2408
              height: 1.55,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
