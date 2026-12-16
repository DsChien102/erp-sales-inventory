import 'dart:ui';

import 'package:c45_design_system/design_system.dart';
import 'package:equatable/equatable.dart';
import 'package:erp/features/einvoice/data/models.dart';

import 'invoice_delivery_history_vm.dart';
import 'order_einvoice_state.dart';

/// Threshold matching SG-07 / SG-09 desktop layout without importing `sales`.
bool einvoiceUsesWebLayout(Size size) => size.width >= VBreakpoints.desktop;

/// State passed to HD-07 pre-issue sheet / dialog.
class PreIssueSheetState {
  const PreIssueSheetState({
    this.isPreviewLoading = false,
    this.isBuyerNotReady = false,
    this.showBuyerCorrection = true,
    this.isPreviewSupported = true,
    this.isProviderConnected = true,
    this.isFailed = false,
    this.failureCode,
    this.lastFailureMessage,
  });

  final bool isPreviewLoading;
  final bool isBuyerNotReady;

  /// False when the order has no partner to open on the edit screen.
  final bool showBuyerCorrection;

  /// False only when readiness reports `PREVIEW_UNSUPPORTED`.
  final bool isPreviewSupported;

  /// False when issuance readiness reports `PROVIDER_NOT_CONNECTED`.
  final bool isProviderConnected;
  final bool isFailed;
  final String? failureCode;
  final String? lastFailureMessage;

  static const idle = PreIssueSheetState();
  static const previewLoading = PreIssueSheetState(isPreviewLoading: true);
  static const buyerNotReady = PreIssueSheetState(isBuyerNotReady: true);
}

/// State passed to HD-09 post-issue sheet / dialog.
class PostIssueSheetState {
  const PostIssueSheetState({
    this.deliveryStatus = DeliveryDisplayState.notSent,
    this.isOfficialViewLoading = false,
    this.isDeliveryPending = false,
    this.hasSecondaryAttention = false,
  });

  final DeliveryDisplayState deliveryStatus;
  final bool isOfficialViewLoading;
  final bool isDeliveryPending;
  final bool hasSecondaryAttention;

  static const idle = PostIssueSheetState();
  static const officialViewLoading = PostIssueSheetState(
    isOfficialViewLoading: true,
  );
}

/// Presentation state for SG-06 / HD-10 document sheet variants.
enum InvoiceDocumentsSheetState {
  idle,
  loadingPdf,
  loadingXml,
}

/// View model passed to host `rowBuilder` (HD-06).
class OrderEInvoiceRowView extends Equatable {
  const OrderEInvoiceRowView({
    required this.title,
    required this.subtitle,
    required this.subtitleWarn,
    required this.badgeLabel,
    required this.badgeTone,
  });

  final String title;
  final String subtitle;
  final bool subtitleWarn;
  final String badgeLabel;
  final VComponentTone badgeTone;

  @override
  List<Object?> get props => [title, subtitle, subtitleWarn, badgeLabel, badgeTone];
}

OrderEInvoiceRowView orderEInvoiceRowView(OrderEInvoiceState state) {
  final (label, tone) = switch (state.projection.issuanceDisplayState) {
    IssuanceDisplayState.notIssued => ('Chưa phát hành', VComponentTone.neutral),
    IssuanceDisplayState.processing => ('Đang xử lý', VComponentTone.primary),
    IssuanceDisplayState.issued => ('Đã phát hành', VComponentTone.success),
    IssuanceDisplayState.failed => ('Phát hành lỗi', VComponentTone.danger),
  };

  return OrderEInvoiceRowView(
    title: 'Hóa đơn điện tử',
    subtitle: state.isBuyerNotReady ? 'Chưa đủ thông tin' : 'Quản lý HĐĐT',
    subtitleWarn: state.isBuyerNotReady,
    badgeLabel: label,
    badgeTone: tone,
  );
}

bool orderEInvoiceRowTappable(OrderEInvoiceState state) {
  if (!state.canInteract) return false;
  final issuance = state.projection.issuanceDisplayState;
  if (issuance == IssuanceDisplayState.processing) return false;
  if (issuance == IssuanceDisplayState.failed) {
    final actions = state.projection.actions;
    return actions.contains(OrderInvoiceAction.issue) ||
        actions.contains(OrderInvoiceAction.retryIssue);
  }
  return true;
}

class PreIssueView extends Equatable {
  const PreIssueView({
    required this.issueEnabled,
    required this.issueSubtitle,
    required this.issueWarn,
    required this.previewEnabled,
    required this.previewSubtitle,
    required this.previewWarn,
  });

  final bool issueEnabled;
  final String issueSubtitle;
  final bool issueWarn;
  final bool previewEnabled;
  final String previewSubtitle;
  final bool previewWarn;

  @override
  List<Object?> get props => [
    issueEnabled,
    issueSubtitle,
    issueWarn,
    previewEnabled,
    previewSubtitle,
    previewWarn,
  ];
}

PreIssueView preIssueView(PreIssueSheetState state, {required bool wide}) {
  final isWalkInIncomplete = state.isBuyerNotReady && !state.showBuyerCorrection;
  final issueEnabled =
      state.isProviderConnected && !state.isBuyerNotReady && !state.isPreviewLoading;

  final (String issueSub, bool issueWarn) = switch ((
    state.isBuyerNotReady,
    isWalkInIncomplete,
    state.isProviderConnected,
  )) {
    (true, true, _) => ('Thông tin người mua trên đơn chưa đủ', true),
    (true, false, _) => ('Cần bổ sung đủ thông tin', true),
    (false, _, false) => ('Chưa kết nối MISA meInvoice', true),
    _ => ('Gửi phát hành qua MISA', false),
  };

  final defaultPreviewSub = wide
      ? 'Mở bản xem trước từ MISA để rà lại trước khi phát hành'
      : 'Kiểm tra và mở bản xem trước từ MISA';

  final (bool pvBaseEnabled, String pvSub, bool pvWarn) = !state.isPreviewSupported
      ? (false, 'Hồ sơ hóa đơn này không hỗ trợ xem trước', false)
      : isWalkInIncomplete
          ? (false, 'Thông tin người mua trên đơn chưa đủ', true)
          : state.isBuyerNotReady
              ? (false, 'Cần bổ sung thông tin khách trước khi xem trước', true)
              : !state.isProviderConnected
                  ? (false, 'Chưa kết nối MISA meInvoice', true)
                  : (true, defaultPreviewSub, false);

  return PreIssueView(
    issueEnabled: issueEnabled,
    issueSubtitle: issueSub,
    issueWarn: issueWarn,
    previewEnabled: pvBaseEnabled && !state.isPreviewLoading,
    previewSubtitle: pvSub,
    previewWarn: pvWarn,
  );
}

class PostIssueSendView extends Equatable {
  const PostIssueSendView({
    required this.badgeLabel,
    required this.badgeTone,
    required this.subtitle,
    required this.subtitleTone,
    required this.actionLabel,
    required this.isResend,
    required this.interactive,
  });

  final String badgeLabel;
  final VComponentTone badgeTone;
  final String subtitle;
  final VComponentTone subtitleTone;
  final String actionLabel;
  final bool isResend;
  final bool interactive;

  @override
  List<Object?> get props => [
    badgeLabel,
    badgeTone,
    subtitle,
    subtitleTone,
    actionLabel,
    isResend,
    interactive,
  ];
}

PostIssueSendView postIssueSendView(
  PostIssueSheetState state, {
  required bool wide,
}) {
  final (String badgeLabel, VComponentTone badgeTone) = state.isDeliveryPending
      ? (wide ? 'Đang chờ gửi tự động' : 'Đang chờ gửi', VComponentTone.primary)
      : switch (state.deliveryStatus) {
          DeliveryDisplayState.notSent => ('Chưa gửi', VComponentTone.neutral),
          DeliveryDisplayState.sending => ('Đang gửi', VComponentTone.primary),
          DeliveryDisplayState.sent => ('Đã gửi', VComponentTone.success),
          DeliveryDisplayState.failed => ('Gửi lỗi', VComponentTone.danger),
          DeliveryDisplayState.unknown => (
            wide ? 'Không xác định kết quả' : 'Chưa rõ',
            VComponentTone.warning,
          ),
        };

  final bool isResend =
      !state.isDeliveryPending &&
      (state.deliveryStatus == DeliveryDisplayState.sent ||
          state.deliveryStatus == DeliveryDisplayState.failed ||
          state.deliveryStatus == DeliveryDisplayState.unknown);

  final (String subtitle, VComponentTone subtitleTone) = state.isDeliveryPending
      ? ('Hệ thống đang tự gửi hóa đơn cho khách', VComponentTone.neutral)
      : wide
          ? switch (state.deliveryStatus) {
              DeliveryDisplayState.notSent => (
                'Gửi qua email cho khách',
                VComponentTone.neutral,
              ),
              DeliveryDisplayState.sending => (
                'Đang gửi hóa đơn cho khách',
                VComponentTone.neutral,
              ),
              DeliveryDisplayState.sent => state.hasSecondaryAttention
                  ? (
                      'Lần gửi gần nhất cần được kiểm tra trong lịch sử gửi.',
                      VComponentTone.warning,
                    )
                  : ('Đã gửi hóa đơn cho khách', VComponentTone.neutral),
              DeliveryDisplayState.failed => (
                'Lần gửi gần nhất không thành công',
                VComponentTone.danger,
              ),
              DeliveryDisplayState.unknown => (
                'Lần gửi gần nhất cần được kiểm tra trong lịch sử gửi.',
                VComponentTone.warning,
              ),
            }
          : (state.hasSecondaryAttention ||
                  state.deliveryStatus == DeliveryDisplayState.unknown)
              ? (
                  'Kiểm tra lần gửi gần nhất trong lịch sử',
                  VComponentTone.warning,
                )
              : ('Gửi qua email', VComponentTone.neutral);

  final interactive =
      !state.isOfficialViewLoading &&
      !state.isDeliveryPending &&
      state.deliveryStatus != DeliveryDisplayState.sending;

  return PostIssueSendView(
    badgeLabel: badgeLabel,
    badgeTone: badgeTone,
    subtitle: subtitle,
    subtitleTone: subtitleTone,
    actionLabel: isResend ? 'Gửi lại' : 'Gửi hóa đơn',
    isResend: isResend,
    interactive: interactive,
  );
}

String orderRef(String orderCode) {
  final stripped = orderCode.trim().replaceFirst(RegExp(r'^#+'), '');
  return '#$stripped';
}

String _two(int n) => n.toString().padLeft(2, '0');

String _formatDate(DateTime value) {
  final local = value.toLocal();
  return '${_two(local.day)}/${_two(local.month)}/${local.year}';
}

String deliveryStamp(DateTime value) {
  final local = value.toLocal();
  return '${_formatDate(local)} · ${_two(local.hour)}:${_two(local.minute)}';
}

String? issuedInvoiceMeta({
  String? number,
  String? series,
  DateTime? issuedAt,
}) {
  final parts = <String>[];
  final cleanNum = number?.trim();
  if (cleanNum != null && cleanNum.isNotEmpty) {
    parts.add('Số $cleanNum');
  }
  final cleanSeries = series?.trim();
  if (cleanSeries != null && cleanSeries.isNotEmpty) {
    parts.add('Ký hiệu $cleanSeries');
  }
  if (issuedAt != null) {
    parts.add(_formatDate(issuedAt));
  }
  if (parts.isEmpty) return null;
  return parts.join(' · ');
}

String invoiceContextLine({
  String? number,
  required String orderCode,
  String? customerLabel,
  required bool wide,
}) {
  final ref = orderRef(orderCode);
  final cleanNum = number?.trim();
  final hasNum = cleanNum != null && cleanNum.isNotEmpty;
  final cleanCustomer = customerLabel?.trim();
  final customer = (cleanCustomer == null || cleanCustomer.isEmpty)
      ? 'Khách lẻ'
      : cleanCustomer;

  if (wide) {
    return hasNum
        ? 'Hóa đơn $cleanNum · $ref · $customer'
        : '$ref · $customer';
  }
  return hasNum ? 'Hóa đơn $cleanNum · $ref' : 'Đơn $ref';
}

String? deliverySuggestionSourceLabel(DeliveryRecipientSource? source) =>
    switch (source) {
      DeliveryRecipientSource.currentPartnerProfile => 'Hồ sơ khách hàng',
      DeliveryRecipientSource.lastSuccessfulPartnerDelivery =>
        'Email đã dùng gần nhất cho khách hàng này',
      DeliveryRecipientSource.buyerInvoiceSnapshot =>
        'Thông tin người mua trên hóa đơn',
      DeliveryRecipientSource.lastInvoiceDelivery =>
        'Lần gửi gần nhất của hóa đơn này',
      DeliveryRecipientSource.userInput || null => null,
    };

class RecipientSuggestion extends Equatable {
  const RecipientSuggestion({
    required this.email,
    required this.sourceLabel,
  });

  final String email;
  final String sourceLabel;

  @override
  List<Object?> get props => [email, sourceLabel];
}

RecipientSuggestion? recipientSuggestion(SendInvoiceSheetContextDto context) {
  final email = context.suggestedEmail?.trim();
  final sourceLabel = deliverySuggestionSourceLabel(context.suggestedEmailSource);
  if (email == null || email.isEmpty || sourceLabel == null) return null;
  return RecipientSuggestion(email: email, sourceLabel: sourceLabel);
}

class LatestDeliveryView extends Equatable {
  const LatestDeliveryView({
    required this.hasSuccess,
    required this.caption,
    required this.title,
    required this.subtitle,
  });

  final bool hasSuccess;
  final String caption;
  final String title;
  final String subtitle;

  @override
  List<Object?> get props => [hasSuccess, caption, title, subtitle];
}

LatestDeliveryView? latestDeliveryView(List<InvoiceDeliveryItemDto> history) {
  if (history.isEmpty) return null;
  final sorted = [...history]..sort((a, b) => b.deliveryNo.compareTo(a.deliveryNo));
  InvoiceDeliveryItemDto? latestSuccess;
  for (final item in sorted) {
    if (item.status == DeliveryStatus.succeeded) {
      latestSuccess = item;
      break;
    }
  }
  if (latestSuccess != null) {
    final ts = latestSuccess.completedAt ?? latestSuccess.startedAt;
    return LatestDeliveryView(
      hasSuccess: true,
      caption: 'Gửi thành công gần nhất',
      title: 'Đã gửi · ${latestSuccess.recipientEmail}',
      subtitle: deliveryStamp(ts),
    );
  }
  final newest = sorted.first;
  final ts = newest.completedAt ?? newest.startedAt;
  return LatestDeliveryView(
    hasSuccess: false,
    caption: 'Lần gửi gần nhất',
    title: 'Chưa có lần gửi thành công',
    subtitle:
        'Lần gần nhất: ${deliveryStatusLabel(newest.status)} · ${deliveryStamp(ts)}',
  );
}

String deliveryStatusShortLabel(DeliveryStatus status, {required bool wide}) {
  if (status == DeliveryStatus.unknown) {
    return wide ? 'Không xác định' : 'Chưa rõ';
  }
  return deliveryStatusLabel(status);
}
