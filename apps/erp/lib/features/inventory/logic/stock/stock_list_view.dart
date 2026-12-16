import 'dart:math' as math;

import '../../data/stock/stock_models.dart';
import '../inventory_format.dart';

enum StockMeterTone { ok, warning, danger }

final class StockMeterView {
  final bool hasPolicy;
  final double fill;
  final double tick;
  final StockMeterTone tone;
  final num? threshold;
  final num? cap;

  const StockMeterView({
    required this.hasPolicy,
    required this.fill,
    required this.tick,
    required this.tone,
    this.threshold,
    this.cap,
  });

  const StockMeterView.none()
      : hasPolicy = false,
        fill = 0,
        tick = 0,
        tone = StockMeterTone.ok,
        threshold = null,
        cap = null;
}

/// Thước tồn so với ngưỡng và mục tiêu (T7-F1 Q16, T7-F2 Q12).
StockMeterView stockMeterFor({
  required num available,
  num? threshold,
  num? target,
}) {
  final cap = target ?? threshold;
  if (cap == null) return const StockMeterView.none();
  final thresh = threshold ?? 0;
  final tone = available == 0
      ? StockMeterTone.danger
      : (threshold != null && available <= threshold)
          ? StockMeterTone.warning
          : StockMeterTone.ok;
  if (cap == 0) {
    return StockMeterView(
      hasPolicy: true,
      fill: 0,
      tick: 0,
      tone: tone,
      threshold: threshold,
      cap: cap,
    );
  }
  final fill = math.min(1.0, math.max(0.0, available.toDouble() / cap.toDouble()));
  final tick = math.min(1.0, math.max(0.0, thresh.toDouble() / cap.toDouble()));
  return StockMeterView(
    hasPolicy: true,
    fill: fill,
    tick: tick,
    tone: tone,
    threshold: threshold,
    cap: cap,
  );
}

/// Thước tồn so với ngưỡng và mục tiêu (Q16).
StockMeterView stockMeterView(StockOverviewItem i) => stockMeterFor(
      available: i.available,
      threshold: i.threshold,
      target: i.targetLevel,
    );

enum StockLotNoteTone { danger, warning }

final class StockLotNote {
  final String text;
  final StockLotNoteTone tone;

  const StockLotNote({
    required this.text,
    required this.tone,
  });
}

/// Dòng lô cần chú ý trên thẻ iPhone (Q17).
StockLotNote? stockLotNote(StockOverviewItem i) {
  final lot = i.nearestLot;
  if (lot == null) return null;
  final expiry = lot.expiry?.format() ?? '';
  if (lot.isExpired) {
    return StockLotNote(
      tone: StockLotNoteTone.danger,
      text: 'Lô ${lot.code} hết hạn $expiry · ${formatStockQuantity(lot.physical, i.uom)}',
    );
  }
  if (lot.isNearExpiry) {
    final days = lot.daysToExpiry ?? 0;
    return StockLotNote(
      tone: StockLotNoteTone.warning,
      text: 'Lô ${lot.code} hết hạn $expiry · còn $days ngày',
    );
  }
  return null;
}

/// Nhãn cột Ngưỡng / mục tiêu trên bảng web (Q20).
String stockThresholdLabel(StockOverviewItem i) {
  if (i.threshold == null) return 'Chưa đặt';
  final target = i.targetLevel ?? i.threshold!;
  return '${formatQuantity(i.threshold!.toDouble())} / ${formatQuantity(target.toDouble())}';
}
