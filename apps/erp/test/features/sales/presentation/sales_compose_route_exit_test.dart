import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation/navigation/sales_typed_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../support/compose_test_harness.dart';

/// TH-05 BR-08: đổi mục ở thanh bên / Back trình duyệt (`router.go`) cũng phải
/// hỏi khi đơn còn thay đổi chưa lưu. Dùng route thật.
void main() {
  late ComposeTestHarness harness;
  late GoRouter router;

  final sheet = find.byKey(const Key('wgt_sg02_leave_sheet'));
  final page = find.byKey(const Key('wgt_sg02_compose_page'));

  setUp(() async {
    harness = await ComposeTestHarness.register();
    harness.pricing.previewResponder = ({
      required String storeId,
      String? customerId,
      required String currencyCode,
      required int contextVersion,
      required DateTime effectiveAt,
      required List lines,
    }) async => composeTestPricingPreview(
      storeId: storeId,
      customerId: customerId,
      currencyCode: currencyCode,
      contextVersion: contextVersion,
      effectiveAt: effectiveAt,
      lines: lines.cast(),
    );
  });

  tearDown(() => GetIt.instance.reset());

  Future<void> open(WidgetTester tester, {bool withLine = true}) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Widget stub(String text) => Scaffold(body: Text(text));
    router = GoRouter(
      initialLocation: '/sales/orders',
      routes: [
        GoRoute(path: '/sales/orders', builder: (_, _) => stub('ORDERS')),
        GoRoute(path: '/sales/checkout', builder: (_, _) => stub('CHECKOUT')),
        GoRoute(path: '/sales/result', builder: (_, _) => stub('RESULT')),
        $salesDraftShellRoute,
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();
    router.push('/sales/compose');
    await tester.pumpAndSettle();
    if (!withLine) return;
    await tester.enterText(
      find.byKey(const Key('input_compose_product_search')),
      'dầu',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('card_compose_suggest_product-shampoo')),
    );
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String key) async {
    router.go('/sales/orders');
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
  }

  testWidgets('đơn trống: rời luôn, không hỏi', (tester) async {
    await open(tester, withLine: false);
    router.go('/sales/orders');
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(page, findsNothing);
    expect(find.text('ORDERS'), findsOneWidget);
  });

  testWidgets('tiếp tục soạn: ở lại, giữ dòng hàng', (tester) async {
    await open(tester);
    await choose(tester, 'btn_compose_leave_continue');
    expect(page, findsOneWidget);
    expect(find.textContaining('Dầu tắm'), findsWidgets);
    expect(harness.drafts.saveCalls, isEmpty);
  });

  testWidgets('bỏ thay đổi: rời màn, không lưu', (tester) async {
    await open(tester);
    await choose(tester, 'btn_compose_leave_discard');
    expect(page, findsNothing);
    expect(find.text('ORDERS'), findsOneWidget);
    expect(harness.drafts.saveCalls, isEmpty);
  });

  testWidgets('lưu nháp và đóng: lưu một lần rồi rời màn', (tester) async {
    await open(tester);
    await choose(tester, 'btn_compose_leave_save');
    expect(page, findsNothing);
    expect(find.text('ORDERS'), findsOneWidget);
    expect(harness.drafts.saveCalls, hasLength(1));
  });

  testWidgets('hoàn tất từ màn thanh toán: không hỏi', (tester) async {
    await open(tester);
    router.push('/sales/checkout');
    await tester.pumpAndSettle();
    router.go('/sales/result');
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(find.text('RESULT'), findsOneWidget);
  });
}
