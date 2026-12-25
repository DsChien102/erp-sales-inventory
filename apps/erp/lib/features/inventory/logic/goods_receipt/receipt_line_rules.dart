import 'package:equatable/equatable.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/models/lot_date.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';

/// Kiểm tra tính hợp lệ của một dòng hàng nháp
String? lineInvalidReason(
  ReceiptLineDraft line, {
  required List<KnownLot> knownLots,
}) {
  if (line.lots.isEmpty) {
    return 'Nhập số lượng nhận.';
  }

  if (line.product.isLotTracked) {
    final seenCodes = <String>{};
    for (final lot in line.lots) {
      final trimmed = lot.code.trim();
      if (trimmed.isEmpty) {
        return 'Nhập mã lô';
      }
      final lower = trimmed.toLowerCase();
      if (seenCodes.contains(lower)) {
        return 'Lô này đã được thêm';
      }
      seenCodes.add(lower);

      if (line.product.expiryRequired && lot.expiryText.trim().isEmpty) {
        return 'Nhập hạn dùng';
      }

      if (lot.expiryText.trim().isNotEmpty) {
        final exp = LotDate.tryParseAuto(lot.expiryText);
        if (exp == null) {
          return 'Hạn dùng chưa đúng dạng';
        }
      }

      if (lot.manufactureText.trim().isNotEmpty) {
        final mfg = LotDate.tryParseAuto(lot.manufactureText);
        if (mfg == null) {
          return 'Ngày sản xuất chưa đúng dạng';
        }
      }

      // Check known lots
      for (final known in knownLots) {
        if (known.productId == line.product.id &&
            known.code.trim().toLowerCase() == lower) {
          if (known.expiry != null && lot.expiryText.trim().isNotEmpty) {
            final exp = LotDate.tryParseAuto(lot.expiryText);
            if (exp != null && !exp.isConsistentWith(known.expiry!)) {
              return 'Lô ${lot.code} đã có hạn dùng ${known.expiry!.format()}';
            }
          }
        }
      }

      if (lot.quantity <= 0) {
        return 'Nhập số lượng nhận.';
      }
    }
  } else {
    for (final lot in line.lots) {
      if (lot.quantity <= 0) {
        return 'Nhập số lượng nhận.';
      }
    }
  }

  if (line.unitPriceVnd <= 0) {
    return 'Nhập giá mua';
  }

  if (freeQtyExceeds(line)) {
    return 'Hàng tặng phải nhỏ hơn số lượng nhận';
  }

  if (line.tierPercent != null) {
    if (line.tierPercent! < 0 || line.tierPercent! > 100) {
      return 'Mức giảm từ 0 đến 100%';
    }
  }

  return null;
}

/// SL tặng (ĐVT cơ sở) nằm trong SL nhận: mỗi `mua + tặng` đơn vị thực nhận có `tặng` đơn vị miễn phí.
/// Null khi gợi ý không phải mua X tặng Y.
num? _freeWithinReceived(ReceiptLineDraft line, ProgramHint hint) {
  final buy = hint.buyQty ?? 0;
  final free = hint.freeQty ?? 0;
  if (hint.kind != ProgramKind.buyXGetY || buy <= 0 || free <= 0) return null;
  return (line.totalBaseQuantity / (buy + free)).floor() * free;
}

/// SL tặng được hưởng (ĐVT cơ sở) theo SL trả tiền hiện tại của dòng; null khi không phải mua X tặng Y.
num? entitledFreeBase(ReceiptLineDraft line) {
  final hint = line.hint;
  if (hint == null || hint.kind != ProgramKind.buyXGetY) return null;
  final buy = hint.buyQty ?? 0;
  final free = hint.freeQty ?? 0;
  if (buy <= 0 || free <= 0) return null;
  return (line.paidQuantity * line.unit.rate / buy).floor() * free;
}

/// Nhắc khi SL nhận chưa gồm đủ hàng tặng (vd. mua 10 tặng 1 mà SL nhận mới là 10).
String? missingFreeHint(ReceiptLineDraft line) {
  final entitled = entitledFreeBase(line);
  if (entitled == null || entitled <= line.freeQty * line.unit.rate) {
    return null;
  }
  final total = line.paidQuantity * line.unit.rate + entitled;
  return 'SL nhận gồm cả hàng tặng. Nếu đã nhận đủ hàng tặng, nhập tổng ${formatProgramQuantity(total)} ${line.product.baseUom}.';
}

/// Tự động điền ưu đãi từ gợi ý chương trình NCC
ReceiptLineDraft applyHint(ReceiptLineDraft line, ProgramHint? hint) {
  if (hint == null) {
    return line.copyWith(
      clearProgramId: true,
      clearTierPercent: !line.tierEdited,
      clearHint: true,
    );
  }

  num freeQty = line.freeQty;
  double? tierPercent = line.tierPercent;

  switch (hint.kind) {
    case ProgramKind.buyXGetY:
      if (!line.tierEdited) {
        tierPercent = null;
      }
      final suggested =
          _freeWithinReceived(line, hint) ?? hint.suggestedFreeQty;
      if (!line.freeEdited && suggested != null) {
        final rate = line.unit.rate;
        if (rate > 0 && suggested % rate == 0) {
          freeQty = suggested ~/ rate;
        }
      }
    case ProgramKind.tierDiscount:
      if (!line.tierEdited && hint.tier != null) {
        tierPercent = hint.tier!.percent.toDouble();
      }
    case ProgramKind.volumeRebate:
      if (!line.tierEdited) {
        tierPercent = null;
      }
      break;
  }

  final shouldClearTier =
      !line.tierEdited && hint.kind != ProgramKind.tierDiscount;

  return line.copyWith(
    programId: hint.programId,
    hint: hint,
    freeQty: freeQty,
    tierPercent: tierPercent,
    clearTierPercent: shouldClearTier,
  );
}

/// SL tặng không nhỏ hơn SL nhận; chưa nhập SL nhận thì chưa so được.
bool freeQtyExceeds(ReceiptLineDraft line) =>
    line.totalQuantity > 0 && line.freeQty >= line.totalQuantity;

/// Lỗi theo từng ô của một lô trong ngăn sửa web (Q4).
class ReceiptLotIssues extends Equatable {
  const ReceiptLotIssues({
    this.code,
    this.expiry,
    this.manufacture,
    this.qtyBad = false,
  });

  final String? code;
  final String? expiry;
  final String? manufacture;
  final bool qtyBad;

  bool get hasAny =>
      code != null || expiry != null || manufacture != null || qtyBad;

  @override
  List<Object?> get props => [code, expiry, manufacture, qtyBad];
}

/// Lỗi theo từng ô của một dòng trong ngăn sửa web (Q4).
class ReceiptLineIssues extends Equatable {
  const ReceiptLineIssues({
    required this.lots,
    this.priceBad = false,
    this.free,
    this.tier,
  });

  final List<ReceiptLotIssues> lots;
  final bool priceBad;
  final String? free;
  final String? tier;

  bool get hasAny =>
      lots.isEmpty ||
      lots.any((l) => l.hasAny) ||
      priceBad ||
      free != null ||
      tier != null;

  @override
  List<Object?> get props => [lots, priceBad, free, tier];
}

/// Kiểm tra lỗi theo từng ô cho ngăn sửa web (Q4, khớp luật `lineInvalidReason`).
ReceiptLineIssues lineFieldIssues(
  ReceiptLineDraft line, {
  required List<KnownLot> knownLots,
}) {
  final lotIssues = <ReceiptLotIssues>[];
  final seenCodes = <String>{};

  for (final lot in line.lots) {
    if (!line.product.isLotTracked) {
      lotIssues.add(ReceiptLotIssues(qtyBad: lot.quantity <= 0));
      continue;
    }

    String? codeErr;
    final trimmed = lot.code.trim();
    final lower = trimmed.toLowerCase();
    if (trimmed.isEmpty) {
      codeErr = 'Nhập mã lô';
    } else if (seenCodes.contains(lower)) {
      codeErr = 'Lô này đã được thêm';
    } else {
      seenCodes.add(lower);
    }

    String? expiryErr;
    final expTrimmed = lot.expiryText.trim();
    if (line.product.expiryRequired && expTrimmed.isEmpty) {
      expiryErr = 'Nhập hạn dùng như trên bao bì';
    } else if (expTrimmed.isNotEmpty) {
      final exp = LotDate.tryParseAuto(lot.expiryText);
      if (exp == null) {
        expiryErr = 'Hạn dùng chưa đúng dạng';
      } else if (trimmed.isNotEmpty) {
        for (final known in knownLots) {
          if (known.productId == line.product.id &&
              known.code.trim().toLowerCase() == lower &&
              known.expiry != null &&
              !exp.isConsistentWith(known.expiry!)) {
            expiryErr =
                'Lô ${lot.code} đã có hạn dùng ${known.expiry!.format()}';
            break;
          }
        }
      }
    }

    String? mfgErr;
    if (lot.manufactureText.trim().isNotEmpty &&
        LotDate.tryParseAuto(lot.manufactureText) == null) {
      mfgErr = 'Ngày sản xuất chưa đúng dạng';
    }

    lotIssues.add(
      ReceiptLotIssues(
        code: codeErr,
        expiry: expiryErr,
        manufacture: mfgErr,
        qtyBad: lot.quantity <= 0,
      ),
    );
  }

  return ReceiptLineIssues(
    lots: lotIssues,
    priceBad: line.unitPriceVnd <= 0,
    free: freeQtyExceeds(line) ? 'Phải nhỏ hơn SL nhận' : null,
    tier: (line.tierPercent != null &&
            (line.tierPercent! < 0 || line.tierPercent! > 100))
        ? 'Mức giảm từ 0 đến 100%'
        : null,
  );
}

/// Trích xuất danh sách băng info "Ưu đãi đã cập nhật" khi rà soát (Q11, B6).
List<({String title, String message, String lineKey})> reviewAttention(
  List<ReceiptLineDraft> lines,
) {
  final items = <({String title, String message, String lineKey})>[];

  for (final line in lines) {
    final before = line.hintAtEntry;
    final after = line.hint;
    if (before?.programId == after?.programId) continue;

    final String message;
    if (after == null) {
      message =
          '${line.product.name} không còn ưu đãi "${before!.programName}".';
    } else if (after.kind == ProgramKind.volumeRebate) {
      message =
          '${line.product.name} giờ được tính vào "${after.programName}" (không đổi giá mua).';
    } else {
      message = '${line.product.name} giờ áp "${after.programName}".';
    }

    items.add((
      title: 'Ưu đãi đã cập nhật',
      message: message,
      lineKey: line.key,
    ));
  }

  return items;
}
