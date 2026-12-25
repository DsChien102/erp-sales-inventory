import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_view.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_report_paper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f6_samples.dart';
import '../../support/t7f7_samples.dart';
import '../../support/t7f8_test_fonts.dart';

/// Đo bằng font thật, tờ biên bản rộng 912 như trong hộp 960.
void main() {
  setUpAll(loadT7F8Fonts);

  Future<void> pump(
    WidgetTester tester, {
    required num book,
    required num counted,
    required int value,
    StocktakeLossReason? reason,
  }) async {
    useInventoryTestSurface(const Size(1280, 800));
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 912,
              child: StocktakeReportPaper(
                now: DateTime(2026, 12, 24, 22),
                session: StocktakeSession(
                  id: kT7F6Session1Id,
                  code: 'KK-261224-02',
                  scopeKind: StocktakeScopeKind.product,
                  scopeLabel: 'Vòng cổ',
                  counterName: 'Lê Quốc Bảo',
                  reason: 'Kiểm kê định kỳ',
                  status: StocktakeStatus.completed,
                  resultKind: StocktakeResultKind.adjusted,
                  openedAt: DateTime(2026, 12, 24, 21, 31),
                  firstSubmittedAt: DateTime(2026, 12, 24, 21, 33),
                  completedAt: DateTime(2026, 12, 24, 21, 35),
                  completedByName: 'Lê Quốc Bảo',
                  adjustmentValueVnd: value,
                  lines: [
                    StocktakeLine(
                      lineId: kT7F7LineA,
                      productId: kT7F7ProdBravecto,
                      productName: 'Vòng cổ',
                      productCode: '',
                      isExpired: false,
                      uom: 'cái',
                      isUnexpected: false,
                      needsRecount: true,
                      lossReason: reason,
                      bookQty: book,
                      firstQty: counted,
                      recountQty: counted,
                      variance: counted - book,
                      adjustQty: counted - book,
                      adjustValueVnd: value,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectOneLine(WidgetTester tester, String text, {int count = 1}) {
    final finder = find.text(text);
    expect(finder, findsNWidgets(count), reason: text);
    for (var i = 0; i < count; i++) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: finder.at(i), matching: find.byType(RichText)),
      );
      expect(
        paragraph.size.width,
        greaterThanOrEqualTo(paragraph.getMaxIntrinsicWidth(double.infinity)),
        reason: '"$text" bị xuống dòng',
      );
    }
  }

  testWidgets('report_columns_fit_119', (tester) async {
    await pump(tester, book: 119, counted: 120, value: 10151);

    expectOneLine(tester, '119');
    expectOneLine(tester, '120', count: 2);
    expectOneLine(tester, 'Thừa 1 cái');
    expectOneLine(tester, '+10.151');
  });

  testWidgets('report_columns_fit_big_numbers', (tester) async {
    await pump(
      tester,
      book: 12000,
      counted: 10500.5,
      value: -15220500,
      reason: StocktakeLossReason.loss,
    );

    expectOneLine(tester, '12000');
    expectOneLine(tester, '10500,5', count: 2);
    expectOneLine(tester, 'Thất thoát');
    expectOneLine(tester, stocktakeWebMoney(-15220500));
    expect(tester.takeException(), isNull);
  });
}
