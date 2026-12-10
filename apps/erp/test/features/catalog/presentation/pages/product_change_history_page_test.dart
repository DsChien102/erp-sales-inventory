import 'package:erp/features/catalog/presentation/pages/product_change_history_page.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/catalog/data/models.dart' hide ProductChangeHistoryPage;
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/presentation/routing/product_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import '../../support/catalog_test_registry.dart';
import '../../support/fake_catalog_scenario.dart';


void main() {
  final getIt = GetIt.instance;

  setUp(() async {
    await getIt.reset();
  });

  Widget buildTestWidget({required String scenarioId, String productId = 'product-1'}) {
    registerFakeCatalog(getIt, scenario: scenarioId);

    final router = GoRouter(
      initialLocation: '/change-history',
      routes: [
        GoRoute(
          path: '/change-history',
          builder: (context, state) => ProductChangeHistoryPage(
            productId: productId,
            productName: 'Thuốc A',
          ),
        ),
      ],
    );

    return MaterialApp.router(
      routerConfig: router,
    );
  }

  group('ProductChangeHistoryPage', () {
    testWidgets('renders history items when successful (scn_contract_e07_u04_fr02_01)', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          scenarioId: FakeCatalogScenario.scnContractE07U04Fr02_01,
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Lịch sử thay đổi'), findsOneWidget);
      expect(find.text('Thuốc A'), findsOneWidget);

      // Look for an item
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('renders empty state when no history (scn_contract_e07_u04_fr02_02)', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          scenarioId: FakeCatalogScenario.scnContractE07U04Fr02_02,
          productId: 'product-6',
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Chưa có lịch sử thay đổi nào'), findsOneWidget);
    });

    testWidgets('shows error state when permission denied (scn_contract_e07_u04_fr03_01)', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          scenarioId: FakeCatalogScenario.scnContractE07U04Fr03_01,
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('load more failure toasts once', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repo = _PagedRepository();
      getIt.registerSingleton<ProductRepository>(repo);
      final router = GoRouter(
        initialLocation: '/change-history',
        routes: [
          GoRoute(path: '/', builder: (_, _) => const Scaffold()),
          GoRoute(
            path: '/change-history',
            pageBuilder: (context, state) => ProductSubroutePage<void>(
              key: state.pageKey,
              maxWidth: 880,
              child: const ProductChangeHistoryPage(productId: 'p', productName: 'Thuốc A'),
            ),
          ),
        ],
      );
      await tester.pumpWidget(MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.textContaining('Không tải thêm được'), findsOneWidget);
      expect(find.text('mục 19'), findsOneWidget);
      expect(repo.offsets, [0, 20]); // không gọi lại liên tục theo đà cuộn
    });
  });
}

final class _PagedRepository extends Fake implements ProductRepository {
  final offsets = <int>[];

  @override
  Future<ProductChangeHistoryResultDto> getChangeHistory({
    required String productId,
    List<String>? changeCategories,
    int limit = 50,
    int offset = 0,
  }) async {
    offsets.add(offset);
    if (offset > 0) throw const AppException(AppErrorCode.unknown);
    return ProductChangeHistoryResultDto(
      productId: productId,
      totalCount: 45,
      items: [
        for (var i = 0; i < 20; i++)
          ProductChangeHistoryEntryDto(
            id: 'h$i',
            summary: 'mục $i',
            changeType: null,
            actorDisplayName: 'A',
            occurredAt: DateTime.utc(2026, 11, 3),
          ),
      ],
    );
  }
}

