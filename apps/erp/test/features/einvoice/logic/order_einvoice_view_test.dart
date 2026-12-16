import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/order_einvoice_state.dart';
import 'package:erp/features/einvoice/logic/order_einvoice_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

OrderEInvoiceState _state({
  IssuanceDisplayState issuance = IssuanceDisplayState.notIssued,
  List<OrderInvoiceAction> actions = const [OrderInvoiceAction.issue],
  bool isBuyerNotReady = false,
  bool hasLoadedProjection = true,
  IssuanceReadinessDto? readiness = const IssuanceReadinessDto(
    level: IssuanceReadinessLevel.ready,
    blockers: [],
    warnings: [],
    buyerCompletionState: BuyerCompletionStatus.open,
  ),
}) {
  return OrderEInvoiceState(
    salesOrderId: 'order-1',
    orderVersion: 1,
    hasLoadedProjection: hasLoadedProjection,
    isBuyerNotReady: isBuyerNotReady,
    readiness: readiness,
    projection: OrderInvoiceProjectionDto(
      salesOrderId: 'order-1',
      issuanceDisplayState: issuance,
      actions: actions,
    ),
  );
}

InvoiceDeliveryItemDto _delivery({
  required int no,
  required DeliveryStatus status,
  String email = 'buyer@fake.test',
  DateTime? startedAt,
  DateTime? completedAt,
}) {
  return InvoiceDeliveryItemDto(
    deliveryId: 'del-$no',
    deliveryNo: no,
    kind: no == 1 ? DeliveryKind.initial : DeliveryKind.resend,
    triggerType: no == 1 ? DeliveryTriggerType.automatic : DeliveryTriggerType.manual,
    recipientEmail: email,
    status: status,
    initiatedByActorType:
        no == 1 ? DeliveryActorType.system : DeliveryActorType.user,
    initiatedByActorId: no == 1 ? 'system' : 'actor-1',
    startedAt: startedAt ?? DateTime(2026, 11, 22, 10, 40),
    completedAt: completedAt,
    failureCode: null,
  );
}

void main() {
  test('web layout from 1024', () {
    expect(einvoiceUsesWebLayout(const Size(390, 844)), isFalse);
    expect(einvoiceUsesWebLayout(const Size(840, 900)), isFalse);
    expect(einvoiceUsesWebLayout(const Size(1023, 900)), isFalse);
    expect(einvoiceUsesWebLayout(const Size(1024, 900)), isTrue);
    expect(einvoiceUsesWebLayout(const Size(1280, 800)), isTrue);
  });

  test('row view per issuance', () {
    final notIssued = orderEInvoiceRowView(_state(issuance: IssuanceDisplayState.notIssued));
    expect(notIssued.title, 'Hóa đơn điện tử');
    expect(notIssued.subtitle, 'Quản lý HĐĐT');
    expect(notIssued.subtitleWarn, isFalse);
    expect(notIssued.badgeLabel, 'Chưa phát hành');
    expect(notIssued.badgeTone, VComponentTone.neutral);

    final buyerMissing = orderEInvoiceRowView(
      _state(issuance: IssuanceDisplayState.notIssued, isBuyerNotReady: true),
    );
    expect(buyerMissing.subtitle, 'Chưa đủ thông tin');
    expect(buyerMissing.subtitleWarn, isTrue);
    expect(buyerMissing.badgeLabel, 'Chưa phát hành');

    final processing = orderEInvoiceRowView(_state(issuance: IssuanceDisplayState.processing));
    expect(processing.badgeLabel, 'Đang xử lý');
    expect(processing.badgeTone, VComponentTone.primary);

    final issued = orderEInvoiceRowView(_state(issuance: IssuanceDisplayState.issued));
    expect(issued.badgeLabel, 'Đã phát hành');
    expect(issued.badgeTone, VComponentTone.success);

    final failed = orderEInvoiceRowView(_state(issuance: IssuanceDisplayState.failed));
    expect(failed.badgeLabel, 'Phát hành lỗi');
    expect(failed.badgeTone, VComponentTone.danger);
  });

  test('row tappable', () {
    expect(orderEInvoiceRowTappable(_state(hasLoadedProjection: false)), isFalse);
    expect(orderEInvoiceRowTappable(_state(readiness: null)), isFalse);
    expect(orderEInvoiceRowTappable(_state(issuance: IssuanceDisplayState.notIssued)), isTrue);
    expect(orderEInvoiceRowTappable(_state(issuance: IssuanceDisplayState.processing)), isFalse);
    expect(orderEInvoiceRowTappable(_state(issuance: IssuanceDisplayState.issued)), isTrue);
    expect(
      orderEInvoiceRowTappable(
        _state(issuance: IssuanceDisplayState.failed, actions: const []),
      ),
      isFalse,
    );
    expect(
      orderEInvoiceRowTappable(
        _state(
          issuance: IssuanceDisplayState.failed,
          actions: const [OrderInvoiceAction.retryIssue],
        ),
      ),
      isTrue,
    );
    expect(
      orderEInvoiceRowTappable(
        _state(
          issuance: IssuanceDisplayState.failed,
          actions: const [OrderInvoiceAction.issue],
        ),
      ),
      isTrue,
    );
  });

  test('pre issue view cases narrow and wide', () {
    final defNarrow = preIssueView(const PreIssueSheetState(), wide: false);
    expect(defNarrow.issueEnabled, isTrue);
    expect(defNarrow.issueSubtitle, 'Gửi phát hành qua MISA');
    expect(defNarrow.issueWarn, isFalse);
    expect(defNarrow.previewEnabled, isTrue);
    expect(defNarrow.previewSubtitle, 'Kiểm tra và mở bản xem trước từ MISA');
    expect(defNarrow.previewWarn, isFalse);

    final defWide = preIssueView(const PreIssueSheetState(), wide: true);
    expect(
      defWide.previewSubtitle,
      'Mở bản xem trước từ MISA để rà lại trước khi phát hành',
    );

    final buyer = preIssueView(
      const PreIssueSheetState(isBuyerNotReady: true, showBuyerCorrection: true),
      wide: false,
    );
    expect(buyer.issueEnabled, isFalse);
    expect(buyer.issueSubtitle, 'Cần bổ sung đủ thông tin');
    expect(buyer.issueWarn, isTrue);
    expect(buyer.previewEnabled, isFalse);
    expect(buyer.previewSubtitle, 'Cần bổ sung thông tin khách trước khi xem trước');
    expect(buyer.previewWarn, isTrue);

    final walkIn = preIssueView(
      const PreIssueSheetState(isBuyerNotReady: true, showBuyerCorrection: false),
      wide: true,
    );
    expect(walkIn.issueEnabled, isFalse);
    expect(walkIn.issueSubtitle, 'Thông tin người mua trên đơn chưa đủ');
    expect(walkIn.issueWarn, isTrue);
    expect(walkIn.previewEnabled, isFalse);
    expect(walkIn.previewSubtitle, 'Thông tin người mua trên đơn chưa đủ');
    expect(walkIn.previewWarn, isTrue);

    final notConnected = preIssueView(
      const PreIssueSheetState(isProviderConnected: false),
      wide: false,
    );
    expect(notConnected.issueEnabled, isFalse);
    expect(notConnected.issueSubtitle, 'Chưa kết nối MISA meInvoice');
    expect(notConnected.issueWarn, isTrue);
    expect(notConnected.previewEnabled, isFalse);
    expect(notConnected.previewSubtitle, 'Chưa kết nối MISA meInvoice');
    expect(notConnected.previewWarn, isTrue);

    final unsupported = preIssueView(
      const PreIssueSheetState(isPreviewSupported: false),
      wide: false,
    );
    expect(unsupported.issueEnabled, isTrue);
    expect(unsupported.previewEnabled, isFalse);
    expect(unsupported.previewSubtitle, 'Hồ sơ hóa đơn này không hỗ trợ xem trước');
    expect(unsupported.previewWarn, isFalse);

    final loading = preIssueView(
      const PreIssueSheetState(isPreviewLoading: true),
      wide: false,
    );
    expect(loading.issueEnabled, isFalse);
    expect(loading.previewEnabled, isFalse);

    final failed = preIssueView(
      const PreIssueSheetState(isFailed: true),
      wide: false,
    );
    expect(failed.issueEnabled, isTrue);
    expect(failed.issueSubtitle, 'Gửi phát hành qua MISA');
  });

  test('post issue send view cases narrow and wide', () {
    final pendingNarrow = postIssueSendView(
      const PostIssueSheetState(
        deliveryStatus: DeliveryDisplayState.sent,
        isDeliveryPending: true,
      ),
      wide: false,
    );
    expect(pendingNarrow.badgeLabel, 'Đang chờ gửi');
    expect(pendingNarrow.badgeTone, VComponentTone.primary);
    expect(pendingNarrow.subtitle, 'Hệ thống đang tự gửi hóa đơn cho khách');
    expect(pendingNarrow.interactive, isFalse);

    final pendingWide = postIssueSendView(
      const PostIssueSheetState(
        deliveryStatus: DeliveryDisplayState.sent,
        isDeliveryPending: true,
      ),
      wide: true,
    );
    expect(pendingWide.badgeLabel, 'Đang chờ gửi tự động');
    expect(pendingWide.interactive, isFalse);

    final notSent = postIssueSendView(const PostIssueSheetState(), wide: true);
    expect(notSent.badgeLabel, 'Chưa gửi');
    expect(notSent.badgeTone, VComponentTone.neutral);
    expect(notSent.subtitle, 'Gửi qua email cho khách');
    expect(notSent.actionLabel, 'Gửi hóa đơn');
    expect(notSent.isResend, isFalse);
    expect(notSent.interactive, isTrue);

    final sending = postIssueSendView(
      const PostIssueSheetState(deliveryStatus: DeliveryDisplayState.sending),
      wide: true,
    );
    expect(sending.badgeLabel, 'Đang gửi');
    expect(sending.subtitle, 'Đang gửi hóa đơn cho khách');
    expect(sending.interactive, isFalse);

    final sent = postIssueSendView(
      const PostIssueSheetState(deliveryStatus: DeliveryDisplayState.sent),
      wide: true,
    );
    expect(sent.badgeLabel, 'Đã gửi');
    expect(sent.badgeTone, VComponentTone.success);
    expect(sent.subtitle, 'Đã gửi hóa đơn cho khách');
    expect(sent.actionLabel, 'Gửi lại');
    expect(sent.isResend, isTrue);

    final sentAttn = postIssueSendView(
      const PostIssueSheetState(
        deliveryStatus: DeliveryDisplayState.sent,
        hasSecondaryAttention: true,
      ),
      wide: false,
    );
    expect(sentAttn.subtitle, 'Kiểm tra lần gửi gần nhất trong lịch sử');
    expect(sentAttn.subtitleTone, VComponentTone.warning);

    final failed = postIssueSendView(
      const PostIssueSheetState(deliveryStatus: DeliveryDisplayState.failed),
      wide: true,
    );
    expect(failed.badgeLabel, 'Gửi lỗi');
    expect(failed.subtitle, 'Lần gửi gần nhất không thành công');
    expect(failed.subtitleTone, VComponentTone.danger);
    expect(failed.actionLabel, 'Gửi lại');

    final unknownNarrow = postIssueSendView(
      const PostIssueSheetState(deliveryStatus: DeliveryDisplayState.unknown),
      wide: false,
    );
    expect(unknownNarrow.badgeLabel, 'Chưa rõ');
    expect(unknownNarrow.badgeTone, VComponentTone.warning);
    expect(unknownNarrow.subtitle, 'Kiểm tra lần gửi gần nhất trong lịch sử');

    final unknownWide = postIssueSendView(
      const PostIssueSheetState(deliveryStatus: DeliveryDisplayState.unknown),
      wide: true,
    );
    expect(unknownWide.badgeLabel, 'Không xác định kết quả');
    expect(
      unknownWide.subtitle,
      'Lần gửi gần nhất cần được kiểm tra trong lịch sử gửi.',
    );
    expect(unknownWide.actionLabel, 'Gửi lại');
  });

  test('order ref adds single hash', () {
    expect(orderRef('DH-000130'), '#DH-000130');
    expect(orderRef('#DH-000130'), '#DH-000130');
    expect(orderRef('  ##DH-000130  '), '#DH-000130');
  });

  test('issued meta full partial none', () {
    expect(
      issuedInvoiceMeta(
        number: '00000057',
        series: '1C26TAA',
        issuedAt: DateTime(2026, 11, 22, 10, 0),
      ),
      'Số 00000057 · Ký hiệu 1C26TAA · 22/11/2026',
    );
    expect(
      issuedInvoiceMeta(number: '00000057', series: null, issuedAt: null),
      'Số 00000057',
    );
    expect(
      issuedInvoiceMeta(number: null, series: null, issuedAt: null),
      isNull,
    );
  });

  test('invoice context line narrow wide no number', () {
    expect(
      invoiceContextLine(
        number: '00000057',
        orderCode: 'DH-000130',
        customerLabel: 'Nguyễn Văn Hùng',
        wide: false,
      ),
      'Hóa đơn 00000057 · #DH-000130',
    );
    expect(
      invoiceContextLine(
        number: '00000057',
        orderCode: '#DH-000130',
        customerLabel: 'Nguyễn Văn Hùng',
        wide: true,
      ),
      'Hóa đơn 00000057 · #DH-000130 · Nguyễn Văn Hùng',
    );
    expect(
      invoiceContextLine(
        number: null,
        orderCode: 'DH-000130',
        customerLabel: null,
        wide: false,
      ),
      'Đơn #DH-000130',
    );
    expect(
      invoiceContextLine(
        number: null,
        orderCode: 'DH-000130',
        customerLabel: null,
        wide: true,
      ),
      '#DH-000130 · Khách lẻ',
    );
  });

  test('recipient suggestion source labels', () {
    expect(
      deliverySuggestionSourceLabel(DeliveryRecipientSource.currentPartnerProfile),
      'Hồ sơ khách hàng',
    );
    expect(
      deliverySuggestionSourceLabel(DeliveryRecipientSource.lastInvoiceDelivery),
      'Lần gửi gần nhất của hóa đơn này',
    );
    expect(
      deliverySuggestionSourceLabel(
        DeliveryRecipientSource.lastSuccessfulPartnerDelivery,
      ),
      'Email đã dùng gần nhất cho khách hàng này',
    );
    expect(
      deliverySuggestionSourceLabel(DeliveryRecipientSource.buyerInvoiceSnapshot),
      'Thông tin người mua trên hóa đơn',
    );
    expect(
      deliverySuggestionSourceLabel(DeliveryRecipientSource.userInput),
      isNull,
    );
    expect(deliverySuggestionSourceLabel(null), isNull);

    expect(
      recipientSuggestion(
        const SendInvoiceSheetContextDto(
          mode: SendInvoiceSheetMode.send,
          suggestedEmail: 'hung.nguyen@gmail.com',
          suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
          history: [],
          operationLocked: false,
          displayState: DeliveryDisplayState.notSent,
        ),
      ),
      const RecipientSuggestion(
        email: 'hung.nguyen@gmail.com',
        sourceLabel: 'Hồ sơ khách hàng',
      ),
    );
    expect(
      recipientSuggestion(
        const SendInvoiceSheetContextDto(
          mode: SendInvoiceSheetMode.send,
          suggestedEmail: '   ',
          suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
          history: [],
          operationLocked: false,
          displayState: DeliveryDisplayState.notSent,
        ),
      ),
      isNull,
    );
  });

  test('latest delivery prefers newest success', () {
    final d1 = _delivery(
      no: 1,
      status: DeliveryStatus.succeeded,
      email: 'ok@fake.test',
      completedAt: DateTime(2026, 11, 22, 10, 41),
    );
    final d2 = _delivery(
      no: 2,
      status: DeliveryStatus.failed,
      email: 'fail@fake.test',
      completedAt: DateTime(2026, 11, 23, 9, 3),
    );
    final d3 = _delivery(
      no: 3,
      status: DeliveryStatus.unknown,
      email: 'unk@fake.test',
      startedAt: DateTime(2026, 11, 23, 9, 10),
    );

    final asc = latestDeliveryView([d1, d2, d3]);
    final desc = latestDeliveryView([d3, d2, d1]);
    expect(asc, desc);
    expect(asc!.hasSuccess, isTrue);
    expect(asc.caption, 'Gửi thành công gần nhất');
    expect(asc.title, 'Đã gửi · ok@fake.test');
    expect(asc.subtitle, '22/11/2026 · 10:41');
  });

  test('latest delivery without success', () {
    final d2 = _delivery(
      no: 2,
      status: DeliveryStatus.failed,
      email: 'fail@fake.test',
      completedAt: DateTime(2026, 11, 23, 9, 3),
    );
    final d3 = _delivery(
      no: 3,
      status: DeliveryStatus.unknown,
      email: 'unk@fake.test',
      startedAt: DateTime(2026, 11, 23, 9, 10),
    );
    final view = latestDeliveryView([d2, d3]);
    expect(view!.hasSuccess, isFalse);
    expect(view.caption, 'Lần gửi gần nhất');
    expect(view.title, 'Chưa có lần gửi thành công');
    expect(view.subtitle, 'Lần gần nhất: Không xác định kết quả · 23/11/2026 · 09:10');
    expect(latestDeliveryView(const []), isNull);
  });

  test('delivery stamp local time', () {
    final local = DateTime.utc(2026, 11, 22, 3, 41).toLocal();
    final expected =
        '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year} · '
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    expect(deliveryStamp(DateTime.utc(2026, 11, 22, 3, 41)), expected);
  });

  test('short status label unknown narrow and wide', () {
    expect(deliveryStatusShortLabel(DeliveryStatus.unknown, wide: false), 'Chưa rõ');
    expect(
      deliveryStatusShortLabel(DeliveryStatus.unknown, wide: true),
      'Không xác định',
    );
    expect(deliveryStatusShortLabel(DeliveryStatus.succeeded, wide: true), 'Đã gửi');
    expect(deliveryStatusShortLabel(DeliveryStatus.failed, wide: false), 'Gửi lỗi');
    expect(deliveryStatusShortLabel(DeliveryStatus.processing, wide: true), 'Đang gửi');
  });
}
