import 'package:erp/features/inventory/logic/costing/cost_result_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f8_samples.dart';

void main() {
  test('published_toast', () {
    expect(
      publishedToast(t7f8PublishedRun()),
      'Đã công bố giá vốn 11/2026 · giá vốn mới đã có hiệu lực',
    );
  });

  test('result_meta', () {
    final meta = resultMeta(t7f8PublishedRun());
    expect(meta, hasLength(4));
    expect(meta[0], ('Kỳ ghi nhận', '11/2026', true));
    expect(meta[1], ('Phương pháp', 'Bình quân liên hoàn', false));
    expect(meta[2], ('Sản phẩm có giá vốn mới', '7', true));
    expect(meta[3], ('Công bố lúc', '01/12/2026 · 09:41', true));

    final notPub = resultMeta(t7f8ReadyRun());
    expect(notPub, hasLength(1));
    expect(notPub[0], ('Kỳ ghi nhận', '11/2026', true));
  });
}
