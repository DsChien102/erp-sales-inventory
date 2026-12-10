import 'catalog_currency_formatters.dart';

enum PriceChangeTone { up, down, muted }

/// Dòng "Thay đổi" của Giá cơ sở (iPhone). Dấu trừ U+2212, % làm tròn 1 chữ số, dấu phẩy.
/// ← `app/sub.js` `basePriceRows`.
({String text, PriceChangeTone tone}) basePriceChangeText(double? current, int? next) {
  if (current == null || next == null) return (text: '—', tone: PriceChangeTone.muted);
  final diff = next - current;
  if (diff == 0) return (text: 'Chưa đổi', tone: PriceChangeTone.muted);
  final up = diff > 0;
  final sign = up ? '+' : '−';
  final money = '$sign${formatCatalogCurrency(diff.abs())}';
  if (current == 0) return (text: money, tone: PriceChangeTone.up);
  final pct = (diff / current * 1000).round() / 10;
  var pctText = pct.abs().toStringAsFixed(1);
  if (pctText.endsWith('.0')) pctText = pctText.substring(0, pctText.length - 2);
  pctText = pctText.replaceAll('.', ',');
  return (
    text: '$money ($sign$pctText%)',
    tone: up ? PriceChangeTone.up : PriceChangeTone.down,
  );
}
