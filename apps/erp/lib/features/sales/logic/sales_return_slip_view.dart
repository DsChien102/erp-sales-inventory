import 'package:equatable/equatable.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/presentation/models/return_exchange_order/sales_return_exchange_detail_vm.dart';

enum ReturnSlipTone { success, primary, info, neutral, danger }

class ReturnSlipStatusView extends Equatable {
  const ReturnSlipStatusView({
    required this.title,
    required this.label,
    required this.tone,
    required this.ok,
    required this.busy,
  });

  final String title;
  final String label;
  final ReturnSlipTone tone;
  final bool ok;
  final bool busy;

  @override
  List<Object?> get props => [title, label, tone, ok, busy];
}

ReturnSlipStatusView returnSlipStatus(ReturnExchangeStatus status) {
  return switch (status) {
    ReturnExchangeStatus.completed => const ReturnSlipStatusView(
      title: 'Đã hoàn tất đổi/trả',
      label: 'Hoàn tất',
      tone: ReturnSlipTone.success,
      ok: true,
      busy: false,
    ),
    ReturnExchangeStatus.processing => const ReturnSlipStatusView(
      title: 'Đang xử lý đổi/trả',
      label: 'Đang xử lý',
      tone: ReturnSlipTone.primary,
      ok: false,
      busy: true,
    ),
    ReturnExchangeStatus.confirmed => const ReturnSlipStatusView(
      title: 'Đã ghi nhận đổi/trả',
      label: 'Đã xác nhận',
      tone: ReturnSlipTone.info,
      ok: true,
      busy: false,
    ),
    ReturnExchangeStatus.draft => const ReturnSlipStatusView(
      title: 'Phiếu nháp đổi/trả',
      label: 'Nháp',
      tone: ReturnSlipTone.neutral,
      ok: false,
      busy: false,
    ),
    ReturnExchangeStatus.cancelled => const ReturnSlipStatusView(
      title: 'Phiếu đổi/trả đã hủy',
      label: 'Đã hủy',
      tone: ReturnSlipTone.neutral,
      ok: false,
      busy: false,
    ),
    ReturnExchangeStatus.blocked => const ReturnSlipStatusView(
      title: 'Phiếu đổi/trả bị chặn',
      label: 'Bị chặn',
      tone: ReturnSlipTone.danger,
      ok: false,
      busy: false,
    ),
    ReturnExchangeStatus.failed => const ReturnSlipStatusView(
      title: 'Phiếu đổi/trả thất bại',
      label: 'Thất bại',
      tone: ReturnSlipTone.danger,
      ok: false,
      busy: false,
    ),
  };
}

DateTime? returnSlipTime(SalesReturnExchangeDetailVm detail) =>
    detail.completedAt ?? detail.confirmedAt ?? detail.createdAt;

enum ReturnSlipLineKind { ret, exc }

class ReturnSlipLineView extends Equatable {
  const ReturnSlipLineView({
    required this.kind,
    required this.name,
    required this.unitName,
    required this.qtyText,
    required this.unitPriceMinor,
    required this.totalMinor,
  });

  final ReturnSlipLineKind kind;
  final String name;
  final String unitName;
  final String qtyText;
  final int unitPriceMinor;
  final int totalMinor;

  @override
  List<Object?> get props => [kind, name, unitName, qtyText, unitPriceMinor, totalMinor];
}

List<ReturnSlipLineView> returnSlipLines(SalesReturnExchangeDetailVm detail) {
  ReturnSlipLineView map(ReturnExchangeDetailLineDto line, ReturnSlipLineKind kind) {
    return ReturnSlipLineView(
      kind: kind,
      name: line.product.displayName,
      unitName: line.unit.unitName,
      qtyText: _formatQty(line.quantity.quantityMicros),
      unitPriceMinor: line.unitPrice.amountMinor,
      totalMinor: line.lineTotal.amountMinor,
    );
  }

  return [
    for (final line in detail.lines)
      if (line.kind == ReturnExchangeLineKind.returnLine) map(line, ReturnSlipLineKind.ret),
    for (final line in detail.lines)
      if (line.kind == ReturnExchangeLineKind.exchangeLine) map(line, ReturnSlipLineKind.exc),
  ];
}

String _formatQty(int quantityMicros) {
  final value = quantityMicros / QuantityDto.scale;
  if (value == value.roundToDouble()) {
    return value.round().toString();
  }
  return value
      .toStringAsFixed(3)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '')
      .replaceAll('.', ',');
}

String? sourceOrderStatusText(SalesOrderReturnProjectionStatus? status) {
  return switch (status) {
    SalesOrderReturnProjectionStatus.partiallyReturned => 'Đã trả một phần',
    SalesOrderReturnProjectionStatus.fullyReturned => 'Đã trả hết',
    SalesOrderReturnProjectionStatus.none || null => null,
  };
}

enum ReturnResultSettlementKind { offset, pay, debt }

class ReturnResultSettlementLine extends Equatable {
  const ReturnResultSettlementLine({
    required this.label,
    required this.value,
    required this.kind,
    required this.warn,
  });

  final String label;
  final String value;
  final ReturnResultSettlementKind kind;
  final bool warn;

  @override
  List<Object?> get props => [label, value, kind, warn];
}

List<ReturnResultSettlementLine> returnResultSettlementLines(
  ReturnExchangeSettlementPlanDto plan, {
  required bool wide,
}) {
  final lines = <ReturnResultSettlementLine>[];
  for (final candidate in plan.offsetCandidates) {
    if (candidate.offsetAmountMinor <= 0) continue;
    final formatted = MoneyFormatter.formatMinor(candidate.offsetAmountMinor);
    if (wide) {
      lines.add(
        ReturnResultSettlementLine(
          label: 'Cấn trừ vào ${candidate.orderCode}: $formatted',
          value: '',
          kind: ReturnResultSettlementKind.offset,
          warn: false,
        ),
      );
    } else {
      lines.add(
        ReturnResultSettlementLine(
          label: 'Cấn trừ vào ${candidate.orderCode}',
          value: formatted,
          kind: ReturnResultSettlementKind.offset,
          warn: false,
        ),
      );
    }
  }

  if (wide) {
    final payText = plan.refundAmountMinor > 0
        ? 'Hoàn cho khách: ${MoneyFormatter.formatMinor(plan.refundAmountMinor)}'
        : plan.collectAmountMinor > 0
        ? 'Thu thêm từ khách: ${MoneyFormatter.formatMinor(plan.collectAmountMinor)}'
        : plan.offsetAmountMinor > 0
        ? 'Hoàn cho khách: ${MoneyFormatter.formatMinor(0)}'
        : 'Không phát sinh thu hoặc hoàn tiền';
    lines.add(
      ReturnResultSettlementLine(
        label: payText,
        value: '',
        kind: ReturnResultSettlementKind.pay,
        warn: true,
      ),
    );

    final debtText = plan.receivableCreateAmountMinor > 0
        ? 'Ghi nợ khách: ${MoneyFormatter.formatMinor(plan.receivableCreateAmountMinor)}'
        : plan.receivableReverseAmountMinor > 0
        ? 'Giảm nợ khách: ${MoneyFormatter.formatMinor(plan.receivableReverseAmountMinor)}'
        : 'Không phát sinh công nợ';
    lines.add(
      ReturnResultSettlementLine(
        label: debtText,
        value: '',
        kind: ReturnResultSettlementKind.debt,
        warn: false,
      ),
    );
  } else {
    if (plan.refundAmountMinor > 0) {
      lines.add(
        ReturnResultSettlementLine(
          label: 'Hoàn cho khách',
          value: MoneyFormatter.formatMinor(plan.refundAmountMinor),
          kind: ReturnResultSettlementKind.pay,
          warn: false,
        ),
      );
    } else if (plan.collectAmountMinor > 0) {
      lines.add(
        ReturnResultSettlementLine(
          label: 'Thu thêm từ khách',
          value: MoneyFormatter.formatMinor(plan.collectAmountMinor),
          kind: ReturnResultSettlementKind.pay,
          warn: false,
        ),
      );
    } else {
      lines.add(
        const ReturnResultSettlementLine(
          label: 'Thu/hoàn tiền',
          value: 'Không phát sinh',
          kind: ReturnResultSettlementKind.pay,
          warn: false,
        ),
      );
    }

    if (plan.receivableCreateAmountMinor > 0) {
      lines.add(
        ReturnResultSettlementLine(
          label: 'Ghi nợ khách',
          value: MoneyFormatter.formatMinor(plan.receivableCreateAmountMinor),
          kind: ReturnResultSettlementKind.debt,
          warn: true,
        ),
      );
    } else if (plan.receivableReverseAmountMinor > 0) {
      lines.add(
        ReturnResultSettlementLine(
          label: 'Giảm nợ khách',
          value: MoneyFormatter.formatMinor(plan.receivableReverseAmountMinor),
          kind: ReturnResultSettlementKind.debt,
          warn: false,
        ),
      );
    } else {
      lines.add(
        const ReturnResultSettlementLine(
          label: 'Công nợ',
          value: 'Không phát sinh',
          kind: ReturnResultSettlementKind.debt,
          warn: false,
        ),
      );
    }
  }

  return lines;
}

/// Narrow SG-14 "Chênh lệch": negative uses U+2212 minus sign; positive has no "+".
String signedMinusNarrow(int amountMinor) {
  if (amountMinor < 0) return '−${MoneyFormatter.formatMinor(-amountMinor)}';
  return MoneyFormatter.formatMinor(amountMinor);
}

enum ReturnDetailAmountKind { collect, refund, entitled, zero }

class ReturnDetailAmount extends Equatable {
  const ReturnDetailAmount({
    required this.label,
    required this.amountMinor,
    required this.kind,
  });

  final String label;
  final int amountMinor;
  final ReturnDetailAmountKind kind;

  @override
  List<Object?> get props => [label, amountMinor, kind];
}

ReturnDetailAmount returnDetailAmount(ReturnExchangeSettlementPlanDto plan) {
  if (plan.collectAmountMinor > 0 || plan.netDifferenceMinor > 0) {
    return ReturnDetailAmount(
      label: 'Khách trả thêm',
      amountMinor: plan.collectAmountMinor > 0 ? plan.collectAmountMinor : plan.netDifferenceMinor,
      kind: ReturnDetailAmountKind.collect,
    );
  }
  if (plan.refundAmountMinor <= 0 && plan.offsetAmountMinor > 0) {
    return ReturnDetailAmount(
      label: 'Khách được hưởng',
      amountMinor: plan.netDifferenceMinor.abs(),
      kind: ReturnDetailAmountKind.entitled,
    );
  }
  if (plan.refundAmountMinor > 0 || plan.netDifferenceMinor < 0) {
    return ReturnDetailAmount(
      label: 'Hoàn trả khách',
      amountMinor: plan.refundAmountMinor > 0
          ? plan.refundAmountMinor
          : plan.netDifferenceMinor.abs(),
      kind: ReturnDetailAmountKind.refund,
    );
  }
  return const ReturnDetailAmount(
    label: 'Không chênh lệch',
    amountMinor: 0,
    kind: ReturnDetailAmountKind.zero,
  );
}
