import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_recount_page.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f6_samples.dart';
import '../../support/t7f7_samples.dart';
import '../../support/t7f8_test_fonts.dart';

/// Đo bằng font thật: font giả của flutter_test rộng hơn nên không phản ánh đúng chỗ thiếu.
void main() {
  setUpAll(loadT7F8Fonts);

  StocktakeSession session(num book, num first) => StocktakeSession(
    id: kT7F6Session1Id,
    code: 'KK-261224-02',
    scopeKind: StocktakeScopeKind.product,
    scopeLabel: 'Vòng cổ',
    counterName: 'Lê Quốc Bảo',
    reason: 'Kiểm kê định kỳ',
    status: StocktakeStatus.recount,
    openedAt: DateTime(2026, 12, 24, 21, 40),
    firstSubmittedAt: DateTime(2026, 12, 24, 21, 45),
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
        bookQty: book,
        firstQty: first,
        variance: first - book,
      ),
    ],
  );

  Future<void> pump(WidgetTester tester, num book, num first) async {
    // Khung nội dung khi có thanh menu trái: bảng còn khoảng 1055, sát mức tối thiểu.
    useInventoryTestSurface(const Size(1120, 800));
    await tester.pumpWidget(
      RepositoryProvider<StocktakeRepository>.value(
        value: T7F7StocktakeRepository(session: session(book, first)),
        child: MaterialApp(
          theme: VTheme.lightTheme,
          home: StocktakeRecountPage(
            sessionId: kT7F6Session1Id,
            onNavigate: (id, status, {bool finished = false}) {},
            onBackToList: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectOneLine(WidgetTester tester, String text) {
    final finder = find.text(text);
    expect(finder, findsOneWidget, reason: text);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: finder, matching: find.byType(RichText)),
    );
    final natural = paragraph.getMaxIntrinsicWidth(double.infinity);
    expect(
      paragraph.size.width,
      greaterThanOrEqualTo(natural),
      reason: '"$text" bị xuống dòng hoặc cắt chữ',
    );
  }

  double scrollExtent(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(
          of: find.byKey(const Key('recount_wide_hscroll')),
          matching: find.byType(Scrollable),
        ).first,
      )
      .position
      .maxScrollExtent;

  for (final (book, first, labels) in [
    (119, 120, ['119 cái', '120 cái', 'Thừa 1 cái', 'Vẫn 120']),
    (1200, 1000, ['1200 cái', '1000 cái', 'Thiếu 200 cái', 'Vẫn 1000']),
    (12000, 10500, ['12000 cái', '10500 cái', 'Thiếu 1500 cái', 'Vẫn 10500']),
    (1200, 1199.5, ['1200 cái', '1199,5 cái', 'Thiếu 0,5 cái', 'Vẫn 1199,5']),
  ]) {
    testWidgets('recount_columns_fit_${book}_$first', (tester) async {
      await pump(tester, book, first);

      for (final label in labels) {
        expectOneLine(tester, label);
      }
      expectOneLine(tester, 'Vòng cổ');
      expect(
        tester.getSize(find.byKey(const Key('recount_wide_hscroll'))).width,
        closeTo(1055, 2),
      );
      expect(scrollExtent(tester), 0, reason: 'bảng không được cuộn ngang');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('recount_columns_reason_chips_keep_size', (tester) async {
    await pump(tester, 12000, 10500);

    final chips = find.byType(StocktakeChip);
    expect(chips, findsNWidgets(3));
    for (var i = 0; i < 3; i++) {
      expect(tester.getRect(chips.at(i)).height, closeTo(28, 0.01));
    }
  });
}
