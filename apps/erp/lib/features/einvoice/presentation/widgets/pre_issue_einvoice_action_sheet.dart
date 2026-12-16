import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../logic/order_einvoice_view.dart';
import '../support/order_einvoice_copy.dart';
import 'einvoice_inline_error.dart';
import 'web/einvoice_dialog_frame.dart';
import 'web/einvoice_steps.dart';

export '../../logic/order_einvoice_view.dart' show PreIssueSheetState;

/// Actions returned by [showPreIssueEInvoiceActionSheet].
enum PreIssueAction { issue, preview, correctBuyer }

/// Shows the pre-issue E-Invoice sheet (narrow) or 540px dialog (wide).
Future<PreIssueAction?> showPreIssueEInvoiceActionSheet(
  BuildContext context, {
  PreIssueSheetState state = const PreIssueSheetState(),
  Stream<PreIssueSheetState>? states,
  VoidCallback? onPreview,
  String orderCode = '',
  String? orderTotalFormatted,
  String? customerLabel,
}) {
  final wide = einvoiceUsesWebLayout(MediaQuery.sizeOf(context));
  Widget buildBody(BuildContext ctx) => StreamBuilder<PreIssueSheetState>(
        initialData: state,
        stream: states,
        builder: (context, snapshot) {
          final current = snapshot.data ?? state;
          if (wide) {
            return PreIssueEInvoiceDialogBody(
              state: current,
              orderCode: orderCode,
              orderTotalFormatted: orderTotalFormatted,
              customerLabel: customerLabel,
              onPreview: onPreview,
            );
          }
          return PreIssueEInvoiceActionSheet(
            state: current,
            orderCode: orderCode,
            onPreview: onPreview,
          );
        },
      );

  if (wide) {
    return showEInvoiceDialog<PreIssueAction>(
      context,
      maxWidth: 540, // einvoice.css:33
      builder: buildBody,
    );
  }
  return showVBottomSheet<PreIssueAction>(
    context: context,
    semanticLabel: OrderEInvoiceCopy.sheetTitle,
    child: buildBody(context),
  );
}

/// Narrow HD-07 "danh sách nhóm" (`.t5ra-*`, t5.css:1862-1874, 2249-2264).
class PreIssueEInvoiceActionSheet extends StatelessWidget {
  const PreIssueEInvoiceActionSheet({
    super.key,
    this.state = const PreIssueSheetState(),
    this.orderCode = '',
    this.onPreview,
    this.onSelectAction,
  });

  final PreIssueSheetState state;
  final String orderCode;
  final VoidCallback? onPreview;
  final ValueChanged<PreIssueAction>? onSelectAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final view = preIssueView(state, wide: false);

    void select(PreIssueAction action) {
      if (onSelectAction != null) {
        onSelectAction!(action);
      } else {
        Navigator.of(context).pop(action);
      }
    }

    final cleanOrderCode = orderCode.trim().replaceFirst(RegExp(r'^#+'), '');
    final statusText = state.isFailed
        ? 'Phát hành không thành công'
        : OrderEInvoiceCopy.badgeNotIssued;
    final subtitleText = cleanOrderCode.isEmpty
        ? statusText
        : 'Đơn $cleanOrderCode · $statusText';

    final hasNotes = state.isFailed || state.isBuyerNotReady;

    return Material(
      key: const Key('wgt_einvoice_pre_issue'),
      color: colors.surface,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), // t5.css:1862 (bottom SafeArea handled by VBottomSheet)
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                OrderEInvoiceCopy.sheetTitle,
                style: VTypography.headingH2.copyWith(
                  fontSize: 20,
                  height: 26 / 20,
                  fontWeight: FontWeight.w700, // t5.css:1864
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 2), // t5.css:1865
              Text(
                subtitleText,
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 18 / 13,
                  fontWeight: FontWeight.w400, // t5.css:1865
                  color: colors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (hasNotes) ...[
                const SizedBox(height: 12), // t5.css:2250
                if (state.isFailed)
                  EInvoiceInlineError(
                    wide: false,
                    message: OrderEInvoiceCopy.safeFailureMessage(
                      failureCode: state.failureCode,
                      lastFailureMessage: state.lastFailureMessage,
                    ),
                  ),
                if (state.isFailed && state.isBuyerNotReady)
                  const SizedBox(height: 8), // t5.css:2250
                if (state.isBuyerNotReady)
                  _NarrowBuyerWarnBanner(
                    showAction: state.showBuyerCorrection,
                    enabled: !state.isPreviewLoading,
                    onTap: () => select(PreIssueAction.correctBuyer),
                  ),
              ],
              const SizedBox(height: 14), // t5.css:1866
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(VRadius.card),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(VRadius.card),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _PreIssueGroupRow(
                        key: const Key('action_issue'),
                        icon: VIcons.receipt,
                        title: OrderEInvoiceCopy.issueTitle,
                        subtitle: view.issueSubtitle,
                        subtitleWarn: view.issueWarn,
                        enabled: view.issueEnabled,
                        onTap: () => select(PreIssueAction.issue),
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        indent: 58, // t5.css:1868
                        color: colors.borderDefault,
                      ),
                      _PreIssueGroupRow(
                        key: const Key('action_preview'),
                        icon: VIcons.visibility,
                        title: OrderEInvoiceCopy.previewTitle,
                        subtitle: view.previewSubtitle,
                        subtitleWarn: view.previewWarn,
                        enabled: view.previewEnabled,
                        loading: state.isPreviewLoading,
                        onTap: onPreview ?? () => select(PreIssueAction.preview),
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        indent: 58, // t5.css:1868
                        color: colors.borderDefault,
                      ),
                      _PreIssueGroupRow(
                        key: const Key('action_send'),
                        icon: VIcons.send,
                        title: OrderEInvoiceCopy.sendTitle,
                        subtitle: OrderEInvoiceCopy.sendSupporting,
                        enabled: false,
                        trailingBadge: OrderEInvoiceCopy.deliveryNotSent,
                        onTap: null,
                      ),
                    ],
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

class _NarrowBuyerWarnBanner extends StatelessWidget {
  const _NarrowBuyerWarnBanner({
    required this.showAction,
    required this.enabled,
    required this.onTap,
  });

  final bool showAction;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      constraints: const BoxConstraints(minHeight: 40), // t5.css:2257
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6), // t5.css:2257
      decoration: BoxDecoration(
        color: colors.warningBg,
        border: Border.all(color: colors.warning),
        borderRadius: BorderRadius.circular(VRadius.r12), // t5.css:142 radius-4 = 12 (tokens.css:120)
      ),
      child: Row(
        children: [
          VIcon(icon: VIcons.warning, size: 16, color: colors.warning), // t5.css:2258
          const SizedBox(width: 8), // t5.css:2257
          Expanded(
            child: Text(
              OrderEInvoiceCopy.buyerWarningTitle,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 18 / 13,
                fontWeight: FontWeight.w600, // t5.css:2259
                color: colors.textPrimary,
              ),
            ),
          ),
          if (showAction) ...[
            const SizedBox(width: 8),
            Opacity(
              opacity: enabled ? 1 : VOpacity.disabled, // t5.css:2261
              child: SizedBox(
                height: 28, // t5.css:2260
                child: OutlinedButton(
                  key: const Key('action_correct_buyer'),
                  onPressed: enabled ? onTap : null,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor: colors.warning,
                    disabledForegroundColor: colors.warning,
                    side: const BorderSide(color: VColors.yellow200), // t5.css:2260
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 10), // t5.css:2260
                    minimumSize: const Size(0, 28),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Cập nhật',
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600, // t5.css:2260
                      color: colors.warning,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PreIssueGroupRow extends StatelessWidget {
  const _PreIssueGroupRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.subtitleWarn = false,
    required this.enabled,
    this.loading = false,
    this.trailingBadge,
    this.onTap,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final bool subtitleWarn;
  final bool enabled;
  final bool loading;
  final String? trailingBadge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final interactive = enabled && !loading && onTap != null;

    return Semantics(
      button: true,
      enabled: interactive,
      child: InkWell(
        onTap: interactive ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60), // t5.css:1867
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 12, 8), // t5.css:1867
            child: Row(
              children: [
                Container(
                  width: 32, // t5.css:1869
                  height: 32,
                  decoration: BoxDecoration(
                    color: enabled ? colors.surfaceBrand : VColors.neutral150, // t5.css:2252
                    borderRadius: BorderRadius.circular(8), // t5.css:1869
                  ),
                  alignment: Alignment.center,
                  child: VIcon(
                    icon: icon,
                    size: 18, // t5.css:1869
                    color: enabled ? colors.textBrand : colors.textMuted,
                  ),
                ),
                const SizedBox(width: 12), // t5.css:1867
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                          fontWeight: FontWeight.w600, // t5.css:1871
                          color: enabled ? colors.textPrimary : colors.textMuted, // t5.css:2253
                        ),
                      ),
                      Text(
                        subtitle,
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w400, // t5.css:1872
                          color: subtitleWarn
                              ? colors.warning // t5.css:2255
                              : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (trailingBadge != null) ...[
                  Container(
                    height: 20, // t5.css:2256
                    padding: const EdgeInsets.symmetric(horizontal: 8), // t5.css:2256
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: VColors.neutral150, // t5.css:2256
                      borderRadius: BorderRadius.circular(VRadius.pill),
                    ),
                    child: Text(
                      trailingBadge!,
                      style: VTypography.caption.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600, // t5.css:2256
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                if (loading)
                  SizedBox.square(
                    dimension: 20, // einvoice.css:10 / t5.css:2318
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.primary,
                    ),
                  )
                else
                  Opacity(
                    opacity: enabled ? 1 : VOpacity.disabled, // t5.css:2254
                    child: VIcon(
                      icon: VIcons.chevronRight,
                      size: 18, // t5.css:1873
                      color: colors.textMuted,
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

/// Web HD-07 "Ba bước" dialog body (540px, `.t5hdw--steps`, einvoice-web.js:33-63).
class PreIssueEInvoiceDialogBody extends StatelessWidget {
  const PreIssueEInvoiceDialogBody({
    super.key,
    this.state = const PreIssueSheetState(),
    this.orderCode = '',
    this.orderTotalFormatted,
    this.customerLabel,
    this.onPreview,
    this.onSelectAction,
    this.onClose,
  });

  final PreIssueSheetState state;
  final String orderCode;
  final String? orderTotalFormatted;
  final String? customerLabel;
  final VoidCallback? onPreview;
  final ValueChanged<PreIssueAction>? onSelectAction;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final view = preIssueView(state, wide: true);

    void select(PreIssueAction action) {
      if (onSelectAction != null) {
        onSelectAction!(action);
      } else {
        Navigator.of(context).pop(action);
      }
    }

    final cleanCustomer = (customerLabel ?? '').trim().isEmpty
        ? 'Khách lẻ'
        : customerLabel!.trim();
    final ref = orderCode.trim().isEmpty ? '' : orderRef(orderCode);
    final total = (orderTotalFormatted ?? '').trim();

    final hasNotes = state.isFailed || state.isBuyerNotReady;

    return KeyedSubtree(
      key: const Key('wgt_einvoice_pre_issue'),
      child: EInvoiceDialogFrame(
        title: OrderEInvoiceCopy.sheetTitle,
        maxWidth: 540, // einvoice.css:33
        onClose: onClose,
        subtitle: EInvoiceDialogContextText(
          parts: [
            if (ref.isNotEmpty) (text: ref, mono: true),
            if (ref.isNotEmpty && total.isNotEmpty) (text: ' · ', mono: false),
            if (total.isNotEmpty) (text: total, mono: true),
            if (ref.isNotEmpty || total.isNotEmpty) (text: ' · ', mono: false),
            (text: cleanCustomer, mono: false),
          ],
        ),
        badge: VBadge(
          label: state.isFailed
              ? OrderEInvoiceCopy.badgeIssueFailed
              : OrderEInvoiceCopy.badgeNotIssued,
          tone: state.isFailed ? VComponentTone.danger : VComponentTone.neutral,
        ),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasNotes)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0), // einvoice.css:45
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (state.isFailed)
                      EInvoiceInlineError(
                        wide: true,
                        title: OrderEInvoiceCopy.failureBannerTitle,
                        message: OrderEInvoiceCopy.safeFailureMessage(
                          failureCode: state.failureCode,
                          lastFailureMessage: state.lastFailureMessage,
                        ),
                      ),
                    if (state.isFailed && state.isBuyerNotReady)
                      const SizedBox(height: 8), // einvoice.css:45
                    if (state.isBuyerNotReady)
                      _WebBuyerWarnBanner(
                        showAction: state.showBuyerCorrection,
                        enabled: !state.isPreviewLoading,
                        onTap: () => select(PreIssueAction.correctBuyer),
                      ),
                  ],
                ),
              ),
            EInvoiceStepList(
              steps: [
                EInvoiceStep(
                  dotState: EInvoiceStepDotState.todo,
                  number: 1,
                  title: OrderEInvoiceCopy.previewTitle,
                  subtitle: Text(
                    view.previewSubtitle,
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 20 / 13,
                      fontWeight: FontWeight.w400, // einvoice.css:55
                      color: view.previewWarn
                          ? colors.warning // einvoice.css:56
                          : colors.textSecondary,
                    ),
                  ),
                  trailing: EInvoiceWebButton(
                    key: const Key('action_preview'),
                    label: state.isPreviewLoading ? 'Đang tạo' : 'Xem trước',
                    variant: VButtonVariant.secondary,
                    icon: VIcons.visibility,
                    isLoading: state.isPreviewLoading,
                    onPressed: view.previewEnabled
                        ? (onPreview ?? () => select(PreIssueAction.preview))
                        : null,
                  ),
                ),
                EInvoiceStep(
                  dotState: EInvoiceStepDotState.current,
                  number: 2,
                  title: OrderEInvoiceCopy.issueTitle,
                  subtitle: Text(
                    view.issueSubtitle,
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 20 / 13,
                      fontWeight: FontWeight.w400, // einvoice.css:55
                      color: view.issueWarn
                          ? colors.warning // einvoice.css:56
                          : colors.textSecondary,
                    ),
                  ),
                  trailing: EInvoiceWebButton(
                    key: const Key('action_issue'),
                    label: 'Phát hành',
                    variant: VButtonVariant.primary,
                    icon: VIcons.receipt,
                    onPressed: view.issueEnabled
                        ? () => select(PreIssueAction.issue)
                        : null,
                  ),
                ),
                EInvoiceStep(
                  key: const Key('action_send'),
                  dotState: EInvoiceStepDotState.locked,
                  title: OrderEInvoiceCopy.sendTitle,
                  subtitle: Text(
                    'Gửi qua email · mở sau khi phát hành',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 20 / 13,
                      fontWeight: FontWeight.w400, // einvoice.css:55
                      color: colors.textSecondary,
                    ),
                  ),
                  trailingAlignTop: true,
                  trailing: const VBadge(
                    label: OrderEInvoiceCopy.deliveryNotSent,
                    tone: VComponentTone.neutral,
                    isSmall: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WebBuyerWarnBanner extends StatelessWidget {
  const _WebBuyerWarnBanner({
    required this.showAction,
    required this.enabled,
    required this.onTap,
  });

  final bool showAction;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), // einvoice.css:59
      decoration: BoxDecoration(
        color: colors.warningBg,
        border: Border.all(color: colors.warning),
        borderRadius: BorderRadius.circular(VRadius.r12), // t5.css:142 radius-4 = 12 (tokens.css:120)
      ),
      child: Row(
        children: [
          VIcon(icon: VIcons.warning, size: 18, color: colors.warning), // einvoice.css:60
          const SizedBox(width: 10), // einvoice.css:59
          Expanded(
            child: Text(
              OrderEInvoiceCopy.buyerWarningTitle,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w600, // einvoice.css:61
                color: colors.textPrimary,
              ),
            ),
          ),
          if (showAction) ...[
            const SizedBox(width: 10),
            Opacity(
              opacity: enabled ? 1 : VOpacity.disabled,
              child: TextButton(
                key: const Key('action_correct_buyer'),
                onPressed: enabled ? onTap : null,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: colors.textBrand,
                ),
                child: Text(
                  'Cập nhật khách hàng',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 20 / 13,
                    fontWeight: FontWeight.w600, // einvoice.css:62
                    color: colors.textBrand,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
