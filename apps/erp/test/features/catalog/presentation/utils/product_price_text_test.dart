import 'package:erp/features/catalog/presentation/utils/product_price_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('change_text', () {
    expect(basePriceChangeText(80000, 85000), (text: '+5,000 đ (+6,3%)', tone: PriceChangeTone.up));
    expect(basePriceChangeText(80000, 72000), (text: '−8,000 đ (−10%)', tone: PriceChangeTone.down));
    expect(basePriceChangeText(80000, 80000), (text: 'Chưa đổi', tone: PriceChangeTone.muted));
    expect(basePriceChangeText(null, 85000), (text: '—', tone: PriceChangeTone.muted));
    expect(basePriceChangeText(80000, null), (text: '—', tone: PriceChangeTone.muted));
    expect(basePriceChangeText(0, 45000), (text: '+45,000 đ', tone: PriceChangeTone.up));
  });
}
