import 'package:erp/features/inventory/presentation/stocktake/stocktake_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f7_samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('pdf_builds', () async {
    final adjBytes = await buildStocktakePdf(t7f7AdjustedSession());
    expect(adjBytes, isNotEmpty);

    final matchedBytes = await buildStocktakePdf(t7f7MatchedSession());
    expect(matchedBytes, isNotEmpty);

    final cancelledBytes = await buildStocktakePdf(t7f7CancelledSession());
    expect(cancelledBytes, isNotEmpty);

    final noCodeBytes = await buildStocktakePdf(
      t7f7WithoutCodes(t7f7AdjustedSession()),
    );
    expect(noCodeBytes, isNotEmpty);
  });
}
