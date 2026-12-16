import 'package:c45_design_system/design_system.dart';
import 'package:equatable/equatable.dart';
import 'package:erp/core/formatting/money_formatter.dart';

import '../presentation/models/sales_order/sales_order_detail_vm.dart';
import '../presentation/models/sales_order_settlement/sales_order_payment_vm.dart';
import 'sales_order_detail_state.dart';

/// Q21: Nhãn 3 chip lý do hủy dùng chung cho SG-10 hai khổ.
const List<String> kCancelReasonChips = [
  'Khách yêu cầu hủy',
  'Tạo trùng đơn',
  'Lý do khác',
];

final class SalesOrderDetailMoney extends Equatable {
  const SalesOrderDetailMoney({
    required this.total,
    required this.paid,
    required this.outstanding,
  });

  final int total;
  final int? paid;
  final int? outstanding;

  @override
  List<Object?> get props => [total, paid, outstanding];
}

/// Q11: Tiền hiển thị theo tab "Đơn gốc" / "Sau đổi/trả".
SalesOrderDetailMoney orderDetailMoney({
  required SalesOrderDetailVm vm,
  required SalesOrderPaymentVm? payment,
  required bool showCurrentHoldings,
  required bool hasReturns,
}) {
  final currentHoldingsTotal = vm.currentItems.fold<int>(
    0,
    (sum, item) => sum + item.totalAmountMinor,
  );
  final int total;
  if (showCurrentHoldings && (vm.currentItems.isNotEmpty || hasReturns)) {
    total = currentHoldingsTotal > 0
        ? currentHoldingsTotal
        : (payment?.orderTotalMinor ?? vm.totalAmountMinor);
  } else {
    total = payment?.originalOrderBreakdown?.orderTotalMinor ?? vm.totalAmountMinor;
  }

  if (payment == null) {
    return SalesOrderDetailMoney(
      total: total,
      paid: null,
      outstanding: null,
    );
  }

  final int paid;
  final int outstanding;
  if (showCurrentHoldings && (vm.currentItems.isNotEmpty || hasReturns)) {
    final currentTotalMinor = currentHoldingsTotal > 0
        ? currentHoldingsTotal
        : payment.orderTotalMinor;
    paid = payment.paidTotalMinor;
    outstanding = currentTotalMinor > paid ? currentTotalMinor - paid : 0;
  } else if (payment.originalOrderBreakdown != null) {
    final breakdown = payment.originalOrderBreakdown!;
    paid = breakdown.paidCashMinor + breakdown.paidBankMinor;
    outstanding = breakdown.outstandingMinor;
  } else {
    paid = payment.paidTotalMinor;
    outstanding = payment.outstandingMinor;
  }

  return SalesOrderDetailMoney(
    total: total,
    paid: paid,
    outstanding: outstanding,
  );
}

final class SalesOrderDetailFootState extends Equatable {
  const SalesOrderDetailFootState({
    required this.ready,
    required this.returnEnabled,
    required this.cancelEnabled,
    this.hint,
  });

  final bool ready;
  final bool returnEnabled;
  final bool cancelEnabled;
  final String? hint;

  @override
  List<Object?> get props => [ready, returnEnabled, cancelEnabled, hint];
}

/// Q19: Trạng thái bật/tắt hai nút ở chân hộp SG-09 web.
SalesOrderDetailFootState orderDetailFoot(SalesOrderDetailState s) {
  final hasCollectedPayment = (s.payment?.paidTotalMinor ?? 0) > 0;
  final status = s.actionsStatus;
  if (status == SalesOrderDetailSectionStatus.idle ||
      status == SalesOrderDetailSectionStatus.loading) {
    return const SalesOrderDetailFootState(
      ready: false,
      returnEnabled: false,
      cancelEnabled: false,
    );
  }

  if (status == SalesOrderDetailSectionStatus.error ||
      status == SalesOrderDetailSectionStatus.blocked ||
      status == SalesOrderDetailSectionStatus.projectionPending ||
      s.actions == null) {
    return const SalesOrderDetailFootState(
      ready: true,
      returnEnabled: true,
      cancelEnabled: true,
    );
  }

  final actions = s.actions!;
  final cancelEnabled = actions.canCancel && !hasCollectedPayment;
  final hint = hasCollectedPayment
      ? 'Hủy đơn: Đơn đã có thanh toán, vui lòng đổi/trả'
      : null;
  return SalesOrderDetailFootState(
    ready: true,
    returnEnabled: actions.canReturnExchange,
    cancelEnabled: cancelEnabled,
    hint: hint,
  );
}

/// Q22: Sắp phiếu đổi/trả mới nhất trước theo `completedAt`.
List<SalesReturnExchangeSlipItemVm> newestFirst(
  List<SalesReturnExchangeSlipItemVm> slips,
) {
  if (slips.length <= 1) return List<SalesReturnExchangeSlipItemVm>.from(slips);
  final indexed = slips.asMap().entries.toList();
  indexed.sort((a, b) {
    final ca = a.value.completedAt;
    final cb = b.value.completedAt;
    if (ca != null && cb != null) {
      final cmp = cb.compareTo(ca);
      if (cmp != 0) return cmp;
    } else if (ca != null) {
      return -1;
    } else if (cb != null) {
      return 1;
    }
    return a.key.compareTo(b.key);
  });
  return indexed.map((e) => e.value).toList(growable: false);
}

/// Q22: "2 phiếu · Mới nhất 26/11".
String returnsSummary(List<SalesReturnExchangeSlipItemVm> slips) {
  if (slips.isEmpty) return '';
  final sorted = newestFirst(slips);
  final latest = sorted.first;
  final String dayMonth;
  final completedAt = latest.completedAt;
  if (completedAt != null) {
    final ict = VDateTime.toIct(completedAt);
    final dd = ict.day.toString().padLeft(2, '0');
    final mm = ict.month.toString().padLeft(2, '0');
    dayMonth = '$dd/$mm';
  } else if (latest.dateFormatted.length >= 5) {
    dayMonth = latest.dateFormatted.substring(0, 5);
  } else {
    dayMonth = latest.dateFormatted;
  }
  return '${slips.length} phiếu · Mới nhất $dayMonth';
}

/// Q22: "Khách trả thêm 23.000đ" / "Hoàn lại 95.000đ" / "Không chênh lệch".
String returnDiffText(int differenceMinor) {
  if (differenceMinor > 0) {
    return 'Khách trả thêm ${MoneyFormatter.formatMinor(differenceMinor)}';
  }
  if (differenceMinor < 0) {
    return 'Hoàn lại ${MoneyFormatter.formatMinor(-differenceMinor)}';
  }
  return 'Không chênh lệch';
}

/// Q22: "+23.000đ" / "−95.000đ" / "0đ" (dấu trừ dài U+2212).
String signedMoney(int minor) {
  if (minor > 0) return '+${MoneyFormatter.formatMinor(minor)}';
  if (minor < 0) return '−${MoneyFormatter.formatMinor(-minor)}';
  return MoneyFormatter.formatMinor(0);
}

/// Q22: ("Khách trả thêm", "+23.000đ") / ("Hoàn cho khách", "−95.000đ") / ("Không chênh lệch", "0đ").
({String label, String amount}) slipMoneyLine(int differenceMinor) {
  if (differenceMinor > 0) {
    return (label: 'Khách trả thêm', amount: '+${MoneyFormatter.formatMinor(differenceMinor)}');
  }
  if (differenceMinor < 0) {
    return (label: 'Hoàn cho khách', amount: '−${MoneyFormatter.formatMinor(-differenceMinor)}');
  }
  return (label: 'Không chênh lệch', amount: MoneyFormatter.formatMinor(0));
}

/// Q29: Tổng chênh lệch cộng dồn của các phiếu đổi/trả.
int cumulativeDifference(List<SalesReturnExchangeSlipItemVm> slips) {
  return slips.fold<int>(0, (sum, s) => sum + s.differenceMinor);
}

final class SalesCancelImpact extends Equatable {
  const SalesCancelImpact({
    required this.qty,
    required this.itemCount,
    required this.stockText,
    required this.debtText,
  });

  final int qty;
  final int itemCount;
  final String stockText;
  final String debtText;

  @override
  List<Object?> get props => [qty, itemCount, stockText, debtText];
}

/// Q22: Tác động huỷ đơn.
SalesCancelImpact cancelImpact(
  List<SalesOrderDetailItemVm> items,
  int totalMinor,
) {
  final qty = items.fold<int>(0, (sum, item) => sum + item.quantity);
  final itemCount = items.length;
  return SalesCancelImpact(
    qty: qty,
    itemCount: itemCount,
    stockText: 'Hoàn lại $qty đơn vị · $itemCount mặt hàng',
    debtText: 'Giảm ${MoneyFormatter.formatMinor(totalMinor)}',
  );
}

/// Q21: Chuyển chip / chữ tự do sang `reasonText` gửi máy chủ.
String cancelReasonText({
  required int? selectedChip,
  required String otherText,
}) {
  if (selectedChip == 0) return kCancelReasonChips[0];
  if (selectedChip == 1) return kCancelReasonChips[1];
  if (selectedChip == 2) return otherText.trim();
  return '';
}

/// Q22: "<người> · <thời gian>" bỏ phần rỗng.
String cancelSubtitle(String? by, String? at) {
  return [
    if (by != null && by.trim().isNotEmpty) by.trim(),
    if (at != null && at.trim().isNotEmpty) at.trim(),
  ].join(' · ');
}

/// Q22: "22/11/2026 10:32" → "22/11/2026 · 10:32".
String orderDetailAtLabel(String createdAtFormatted) {
  return createdAtFormatted.trim().replaceFirst(' ', ' · ');
}

final class SalesTimelineRowVm extends Equatable {
  const SalesTimelineRowVm({
    required this.title,
    required this.actorLine,
    required this.kind,
    this.amountMinor,
    this.description,
  });

  final String title;
  final int? amountMinor;
  final String actorLine;
  final String? description;
  final SalesTimelineKind kind;

  @override
  List<Object?> get props => [title, amountMinor, actorLine, description, kind];
}

final RegExp _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

final RegExp _rawCodePattern = RegExp(
  r'^[a-z0-9_]+(\.v\d+)?$',
  caseSensitive: false,
);

const Map<String, String> _timelineTitles = {
  'ORDER_COMPLETED': 'Hoàn tất đơn hàng',
  'SALES_ORDER_COMPLETED': 'Hoàn tất đơn hàng',
  'SALES_ORDER_FINALIZED': 'Hoàn tất đơn hàng',
  'ORDER_CREATED': 'Tạo đơn hàng',
  'SALES_ORDER_CREATED': 'Tạo đơn hàng',
  'ORDER_CONFIRMED': 'Xác nhận đơn hàng',
  'SALES_ORDER_CONFIRMED': 'Xác nhận đơn hàng',
  'PAYMENT_CASH_RECORDED': 'Ghi nhận thanh toán tiền mặt',
  'CASH_PAYMENT_RECORDED': 'Ghi nhận thanh toán tiền mặt',
  'SALES_PAYMENT_CASH_RECORDED': 'Ghi nhận thanh toán tiền mặt',
  'PAYMENT_BANK_RECORDED': 'Ghi nhận thanh toán chuyển khoản',
  'BANK_PAYMENT_RECORDED': 'Ghi nhận thanh toán chuyển khoản',
  'SALES_PAYMENT_BANK_RECORDED': 'Ghi nhận thanh toán chuyển khoản',
  'PAYMENT_RECORDED': 'Ghi nhận thanh toán',
  'SALES_PAYMENT_RECORDED': 'Ghi nhận thanh toán',
  'REFUND_RECORDED': 'Ghi nhận hoàn tiền',
  'SALES_REFUND_RECORDED': 'Ghi nhận hoàn tiền',
  'PAYMENT_VOIDED': 'Hủy thanh toán',
  'SALES_PAYMENT_VOIDED': 'Hủy thanh toán',
  'RECEIVABLE_OFFSET_RECORDED': 'Cấn trừ công nợ',
  'SETTLEMENT_CHANGED': 'Cập nhật quyết toán',
  'SALES_SETTLEMENT_CHANGED': 'Cập nhật quyết toán',
  'SETTLEMENT_RECOMPUTED': 'Tính lại quyết toán',
  'SALES_SETTLEMENT_RECOMPUTED': 'Tính lại quyết toán',
  'RECEIPT_PRINTED': 'In phiếu bán hàng',
  'SALES_RECEIPT_PRINTED': 'In phiếu bán hàng',
  'RECEIPT_SHARED': 'Chia sẻ phiếu bán hàng',
  'SALES_RECEIPT_SHARED': 'Chia sẻ phiếu bán hàng',
  'RECEIPT_ARCHIVED': 'Lưu trữ phiếu bán hàng',
  'SALES_RECEIPT_ARCHIVED': 'Lưu trữ phiếu bán hàng',
  'RECEIPT_GENERATED': 'Tạo phiếu bán hàng',
  'SALES_RECEIPT_GENERATED': 'Tạo phiếu bán hàng',
  'RETURN_EXCHANGE_COMPLETED': 'Hoàn tất đổi/trả',
  'RETURN_EXCHANGE_CONFIRMED': 'Hoàn tất đổi/trả',
  'RETURN_COMPLETED': 'Hoàn tất đổi/trả',
  'RETURN_CONFIRMED': 'Hoàn tất đổi/trả',
  'ORDER_NOTE_UPDATED': 'Cập nhật ghi chú đơn hàng',
  'SALES_ORDER_NOTE_UPDATED': 'Cập nhật ghi chú đơn hàng',
  'ORDER_ADJUSTED': 'Điều chỉnh đơn hàng',
  'SALES_ORDER_ADJUSTED': 'Điều chỉnh đơn hàng',
  'ORDER_CANCELLED': 'Hủy đơn hàng',
  'SALES_ORDER_CANCELLED': 'Hủy đơn hàng',
  'SALES_ORDER_CANCELLATION_CONFIRMED': 'Hủy đơn hàng',
  'SALES_ORDER_PRICING_REVERSAL_REQUESTED': 'Yêu cầu hoàn tác giá bán',
};

const Set<String> _hiddenEventCodes = {
  'SALES_ORDER_REPORTING_CANCELLATION_RECORDED',
  'SALES_REPORTING_CANCELLATION_RECORDED',
};

String _normalizeCode(String value) {
  return value
      .trim()
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9]+'), '_')
      .replaceFirst(RegExp(r'_V[0-9]+$'), '')
      .replaceAll(RegExp(r'^_+|_+$'), '');
}

bool _isReturnExchangeCompletion(String value) {
  final normalized = _normalizeCode(value);
  return normalized == 'RETURN_EXCHANGE_COMPLETED' || normalized == 'RETURN_COMPLETED';
}

/// Q27: rỗng / UUID / "Không rõ" / "unknown" → fallback, nếu không có → "Nhân viên".
String displayActorName(String name, {String? fallback}) {
  final trimmed = name.trim();
  final fb = fallback?.trim();
  final isUnknown = trimmed.isEmpty ||
      _uuidPattern.hasMatch(trimmed) ||
      trimmed == 'Không rõ' ||
      trimmed.toLowerCase() == 'unknown';
  if (isUnknown) {
    return (fb != null && fb.isNotEmpty) ? fb : 'Nhân viên';
  }
  return trimmed;
}

/// Q27, Q28: Lọc mốc nội bộ / mã thô, gộp trùng, dịch mô tả, trả mới nhất trước.
List<SalesTimelineRowVm> orderTimelineRows(
  List<SalesOrderDetailTimelineVm> entries, {
  String? fallbackActorName,
}) {
  final seen = <String>{};
  final rows = <SalesTimelineRowVm>[];

  for (final entry in entries) {
    final normEventCode = entry.eventCode.isNotEmpty
        ? _normalizeCode(entry.eventCode)
        : _normalizeCode(entry.title);
    if (_hiddenEventCodes.contains(normEventCode)) continue;

    final normTitleCode = _normalizeCode(entry.title);
    final localizedBase = _timelineTitles[normTitleCode] ?? entry.title.trim();

    // Bỏ mốc không dịch được mà tiêu đề có dạng mã thô.
    if (!_timelineTitles.containsKey(normTitleCode) &&
        _rawCodePattern.hasMatch(localizedBase)) {
      continue;
    }

    final rawDesc = entry.description?.trim();
    String title = localizedBase;
    if (_isReturnExchangeCompletion(entry.title) &&
        rawDesc != null &&
        rawDesc.startsWith('#')) {
      title = '$localizedBase $rawDesc';
    }

    String? description;
    if (rawDesc != null && rawDesc.isNotEmpty) {
      final normDesc = _normalizeCode(rawDesc);
      final localizedDesc = _timelineTitles[normDesc] ?? rawDesc;
      final isReturnHash =
          _isReturnExchangeCompletion(entry.title) && rawDesc.startsWith('#');
      if (rawDesc != entry.title &&
          rawDesc != title &&
          localizedDesc != title &&
          !isReturnHash) {
        description = localizedDesc;
      }
    }

    final dedupKey = '$title|${entry.amountMinor ?? ''}|${entry.timestamp}';
    if (!seen.add(dedupKey)) continue;

    final actor = displayActorName(entry.actorName, fallback: fallbackActorName);
    rows.add(
      SalesTimelineRowVm(
        title: title,
        amountMinor: entry.amountMinor,
        actorLine: '$actor · ${entry.timestamp}',
        description: description,
        kind: entry.kind,
      ),
    );
  }

  return rows.reversed.toList(growable: false);
}
