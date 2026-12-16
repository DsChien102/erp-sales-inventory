import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/return_settlement_preview.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_session_state.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_settlement_state.dart';

/// Tông màu của chênh lệch đổi/trả (T5-F7 Q2).
enum ReturnDiffTone { warning, success, neutral }

/// Dữ liệu hiển thị một dòng hàng trả ở SG-12.
final class ReturnLineView {
  const ReturnLineView({
    required this.bought,
    required this.remaining,
    required this.qty,
    required this.done,
    required this.sub,
    required this.valueMinor,
  });

  final int bought;
  final int remaining;
  final int qty;
  final bool done;
  final String sub;
  final int valueMinor;
}

/// Dữ liệu tóm tắt dự kiến SG-12.
final class ReturnExpectedSummary {
  const ReturnExpectedSummary({
    required this.returnMinor,
    required this.exchangeMinor,
    required this.diffMinor,
    required this.tone,
  });

  final int returnMinor;
  final int exchangeMinor;
  final int diffMinor;
  final ReturnDiffTone tone;
}

/// Nội dung hộp "Xác nhận đổi/trả?" ở SG-13 (T5-F7 Q20).
final class SalesReturnConfirmCopy {
  const SalesReturnConfirmCopy({
    this.message,
    this.bullets = const [],
    this.recapLine,
    this.cells = const [],
  });

  final String? message;
  final List<String> bullets;
  final String? recapLine;
  final List<(String, String)> cells;
}

int _lineAmountMinor({
  required int unitPriceMinor,
  required int quantityMicros,
}) {
  return (unitPriceMinor * quantityMicros + (QuantityDto.scale ~/ 2)) ~/ QuantityDto.scale;
}

/// Tính hiển thị cho một dòng hàng trả SG-12 (T5-F7 Q2).
ReturnLineView returnLineView(ReturnableOrderLineDto line, SalesReturnLineEdit? edit) {
  final bought = line.soldQuantity.quantityMicros ~/ QuantityDto.scale;
  final remaining = line.returnableQuantity.quantityMicros ~/ QuantityDto.scale;
  final qtyMicros = edit?.quantityMicros ?? 0;
  final qty = qtyMicros ~/ QuantityDto.scale;
  final done = remaining == 0;
  final sub = done ? 'Mua $bought · Đã trả hết' : 'Mua $bought · Còn trả $remaining';
  final valueMinor = qtyMicros > 0
      ? _lineAmountMinor(
          unitPriceMinor: line.originalUnitPrice.amountMinor,
          quantityMicros: qtyMicros,
        )
      : 0;
  return ReturnLineView(
    bought: bought,
    remaining: remaining,
    qty: qty,
    done: done,
    sub: sub,
    valueMinor: valueMinor,
  );
}

/// Tổng hợp dự kiến SG-12 (T5-F7 Q2).
ReturnExpectedSummary expectedSummary(SalesReturnExchangeSessionState s) {
  final lineById = <String, ReturnableOrderLineDto>{
    for (final line in s.returnableLines) line.unitId: line,
  };
  var returnMinor = 0;
  for (final edit in s.returnEdits) {
    if (edit.quantityMicros <= 0) continue;
    final line = lineById[edit.salesOrderLineId];
    if (line == null) continue;
    returnMinor += _lineAmountMinor(
      unitPriceMinor: line.originalUnitPrice.amountMinor,
      quantityMicros: edit.quantityMicros,
    );
  }
  var exchangeMinor = 0;
  for (final edit in s.exchangeEdits) {
    if (edit.quantityMicros <= 0) continue;
    exchangeMinor += _lineAmountMinor(
      unitPriceMinor: edit.unitPrice.amountMinor,
      quantityMicros: edit.quantityMicros,
    );
  }
  final diffMinor = exchangeMinor - returnMinor;
  final tone = diffMinor > 0
      ? ReturnDiffTone.warning
      : diffMinor < 0
      ? ReturnDiffTone.success
      : ReturnDiffTone.neutral;
  return ReturnExpectedSummary(
    returnMinor: returnMinor,
    exchangeMinor: exchangeMinor,
    diffMinor: diffMinor,
    tone: tone,
  );
}

/// Chênh lệch có dấu cho iPhone: `+23.000đ` / `−95.000đ` (U+2212) / `0đ`.
String signedDiffNarrow(int amountMinor) {
  if (amountMinor > 0) return '+${MoneyFormatter.formatMinor(amountMinor)}';
  if (amountMinor < 0) return '−${MoneyFormatter.formatMinor(-amountMinor)}';
  return MoneyFormatter.formatMinor(0);
}

/// Chênh lệch có dấu cho web: `+23.000đ` / `-95.000đ` (gạch nối) / `0đ`.
String signedMoneyWeb(int amountMinor) {
  if (amountMinor > 0) return '+${MoneyFormatter.formatMinor(amountMinor)}';
  if (amountMinor < 0) return '-${MoneyFormatter.formatMinor(-amountMinor)}';
  return MoneyFormatter.formatMinor(0);
}

/// Nhãn tồn kho trong picker chọn hàng đổi (T5-F7 Q2, `returns.js:48-53`).
({String text, bool low}) pickerStockLabel(int? stock) {
  if (stock == null) return (text: '', low: false);
  if (stock > 0 && stock <= 5) return (text: 'Còn $stock', low: true);
  return (text: '$stock', low: false);
}

/// Các phần chia trong thẻ "Phân bổ" / "Hoàn tiền" nhánh khách được hưởng (T5-F7 Q17).
List<({String key, String label, int amount})> entitledParts(
  ReturnSettlementPreview preview,
) {
  final all = <({String key, String label, int amount})>[
    (key: 'own', label: 'Giảm nợ đơn này', amount: preview.reduceOwnDebtMinor),
    (
      key: 'offset',
      label: 'Cấn trừ vào đơn khác',
      amount: preview.showOffsetBlock ? preview.offsetTotalMinor : 0,
    ),
    (key: 'refund', label: 'Hoàn cho khách', amount: preview.refundMinor),
  ];
  return [
    for (final p in all)
      if (p.amount > 0 ||
          (p.key == 'offset' && preview.showOffsetBlock) ||
          (p.key == 'refund' && preview.reduceOwnDebtMinor == 0 && !preview.showOffsetBlock))
        p,
  ];
}

// Chép từ receivable_format.dart (tránh import feature khác trong file mới).
String _formatVndSpaced(int minor) {
  final formatted = MoneyFormatter.formatMinor(minor);
  return formatted.endsWith('đ')
      ? '${formatted.substring(0, formatted.length - 1)} ₫'
      : formatted;
}

String _formatDateDdMmYyyy(DateTime date) {
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  final y = date.year.toString().padLeft(4, '0');
  return '$d/$m/$y';
}

String _capitalize(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}

String _confirmationMessage({
  int collect = 0,
  int refund = 0,
  int receivableCreate = 0,
  int receivableReverse = 0,
}) {
  if (refund <= 0 && collect <= 0 && receivableCreate <= 0 && receivableReverse <= 0) {
    return 'Xác nhận đổi/trả hàng không phát sinh chênh lệch.';
  }
  final parts = <String>[];
  if (collect > 0) parts.add('Thu thêm ${MoneyFormatter.formatMinor(collect)} từ khách');
  if (refund > 0) parts.add('Hoàn ${MoneyFormatter.formatMinor(refund)} cho khách');
  if (receivableCreate > 0) {
    parts.add('ghi nhận công nợ ${MoneyFormatter.formatMinor(receivableCreate)}');
  }
  if (receivableReverse > 0) {
    parts.add('ghi giảm công nợ ${MoneyFormatter.formatMinor(receivableReverse)}');
  }
  final sentence = parts.length == 1
      ? '${parts.first}.'
      : '${parts.sublist(0, parts.length - 1).join(', ')} và ${parts.last}.';
  return _capitalize(sentence);
}

/// Dựng chữ hộp "Xác nhận đổi/trả?" theo số thu ngay + công nợ + ngày hẹn (T5-F7 Q20).
SalesReturnConfirmCopy returnConfirmCopy(
  SalesReturnExchangeSettlementState s, {
  required bool wide,
}) {
  final preview = s.offsetPreview;
  if (preview != null) {
    String fmt(int minor) => wide ? _formatVndSpaced(minor) : MoneyFormatter.formatMinor(minor);
    final bullets = <String>[
      if (preview.reduceOwnDebtMinor > 0) 'Giảm nợ đơn này ${fmt(preview.reduceOwnDebtMinor)}',
      for (final o in preview.offsets)
        if (o.amountMinor > 0) 'Cấn trừ ${fmt(o.amountMinor)} vào đơn ${o.orderCode}',
      if (preview.refundMinor > 0) 'Hoàn ${fmt(preview.refundMinor)} cho khách',
    ];
    final entitled = preview.reduceOwnDebtMinor + preview.distributableMinor;
    final cells = <(String, String)>[
      ('Khách được hưởng', MoneyFormatter.formatMinor(entitled)),
      if (preview.reduceOwnDebtMinor > 0)
        ('Giảm nợ đơn này', MoneyFormatter.formatMinor(preview.reduceOwnDebtMinor)),
      if (preview.showOffsetBlock) ('Cấn trừ', MoneyFormatter.formatMinor(preview.offsetTotalMinor)),
      ('Hoàn cho khách', MoneyFormatter.formatMinor(preview.refundMinor)),
    ];
    return SalesReturnConfirmCopy(
      bullets: bullets,
      cells: wide ? cells : const [],
    );
  }

  final settlement = s.effectiveSettlement;
  final collect = settlement?.customerCollectMinor ?? 0;
  if (collect > 0) {
    final settled = s.settledNowMinor ?? collect;
    final debt = s.outstandingCollectMinor;
    final methodLabel =
        s.paymentMethod == SalesPaymentMethod.manualBankTransfer ? 'Chuyển khoản' : 'Tiền mặt';
    final dueText = s.paymentDueDate != null ? _formatDateDdMmYyyy(s.paymentDueDate!) : null;
    final message = _confirmationMessage(collect: settled, receivableCreate: debt);
    final head = 'Thu ngay ${MoneyFormatter.formatMinor(settled)} ($methodLabel)';
    final debtWithDue = debt > 0
        ? '${MoneyFormatter.formatMinor(debt)}${dueText != null ? ', hẹn $dueText' : ''}'
        : MoneyFormatter.formatMinor(0);
    final recapLine = debt > 0 ? '$head · Ghi nợ $debtWithDue' : head;
    final cells = <(String, String)>[
      ('Thu ngay', MoneyFormatter.formatMinor(settled)),
      ('Phương thức thu', methodLabel),
      ('Ghi nợ', debtWithDue),
    ];
    return SalesReturnConfirmCopy(
      message: message,
      recapLine: wide ? null : recapLine,
      cells: wide ? cells : const [],
    );
  }

  return SalesReturnConfirmCopy(
    message: _confirmationMessage(),
  );
}
