import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_repository.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_detail_page.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_form_page.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f6_samples.dart';
import '../../support/t7f8_samples.dart';
import '../../support/t7f9_samples.dart';

class _MockProgramRepo extends Mock implements SupplierProgramRepository {}

class _MockRebateRepo extends Mock implements SupplierRebateRepository {}

class _FakePayload extends Fake implements ProgramPayload {}

void main() {
  late _MockProgramRepo programRepo;
  late _MockRebateRepo rebateRepo;

  setUpAll(() {
    registerFallbackValue(_FakePayload());
  });

  setUp(() {
    programRepo = _MockProgramRepo();
    rebateRepo = _MockRebateRepo();
    if (getIt.isRegistered<SupplierProgramRepository>()) {
      getIt.unregister<SupplierProgramRepository>();
    }
    if (getIt.isRegistered<SupplierRebateRepository>()) {
      getIt.unregister<SupplierRebateRepository>();
    }
    getIt.registerSingleton<SupplierProgramRepository>(programRepo);
    getIt.registerSingleton<SupplierRebateRepository>(rebateRepo);

    when(() => programRepo.list()).thenAnswer((_) async => t7f9Programs());
    when(() => programRepo.formOptions()).thenAnswer((_) async => kT7F9Options);
    when(() => programRepo.get(any())).thenAnswer(
      (inv) async => t7f9Detail(inv.positionalArguments.first as String),
    );
    when(
      () => rebateRepo.projectedCost(
        programId: any(named: 'programId'),
        productId: any(named: 'productId'),
        extraQty: any(named: 'extraQty'),
        unitPrice: any(named: 'unitPrice'),
      ),
    ).thenAnswer((inv) async => t7f9ProjectedRoyalCanin(extraQty: 0));
  });

  tearDown(() {
    if (getIt.isRegistered<SupplierProgramRepository>()) {
      getIt.unregister<SupplierProgramRepository>();
    }
    if (getIt.isRegistered<SupplierRebateRepository>()) {
      getIt.unregister<SupplierRebateRepository>();
    }
  });

  GoRouter buildAppRouter(String initialLocation) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/warehouse/costing',
          builder: (_, _) => const Scaffold(body: Text('Costing')),
        ),
        GoRoute(
          path: '/warehouse/supplier-programs',
          builder: (_, _) => const ProgramListPage(),
        ),
        GoRoute(
          path: '/warehouse/supplier-programs/new',
          builder: (_, state) => ProgramFormPage.create(
            supplierId: state.uri.queryParameters['supplierId'],
            productId: state.uri.queryParameters['productId'],
          ),
        ),
        GoRoute(
          path: '/warehouse/supplier-programs/:id',
          builder: (_, state) =>
              ProgramDetailPage(programId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/warehouse/supplier-programs/:id/edit',
          builder: (_, state) =>
              ProgramFormPage.edit(programId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/warehouse/supplier-programs/:id/rebate',
          builder: (_, state) => Scaffold(
            body: Text('RebatePage:${state.pathParameters['id']}'),
          ),
        ),
      ],
    );
  }

  group('supplier_program_flow (web 1280)', () {
    testWidgets('row_action_reached_opens_rebate', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      await tester.pumpWidget(
        MaterialApp.router(
          theme: VTheme.lightTheme,
          routerConfig: buildAppRouter('/warehouse/supplier-programs'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ghi nhận'));
      await tester.pumpAndSettle();
      expect(find.text('RebatePage:$kT7F8ProgAvRebate'), findsOneWidget);
    });

    testWidgets('row_tap_opens_detail_and_crumb_goes_list', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      await tester.pumpWidget(
        MaterialApp.router(
          theme: VTheme.lightTheme,
          routerConfig: buildAppRouter('/warehouse/supplier-programs'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Giảm theo bậc Amox · Minh Dũng'));
      await tester.pumpAndSettle();
      expect(find.text('Bậc giảm giá'), findsOneWidget);

      await tester.tap(find.text('Kho · Chương trình nhà cung cấp'));
      await tester.pumpAndSettle();
      expect(find.text('Chương trình nhà cung cấp'), findsOneWidget);
    });

    testWidgets('create_lands_on_detail_with_toast', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      when(
        () => programRepo.create(
          idempotencyKey: any(named: 'idempotencyKey'),
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => (id: kT7F8ProgMdTier, revision: 1));

      final router = buildAppRouter('/warehouse/supplier-programs');
      await tester.pumpWidget(
        MaterialApp.router(
          theme: VTheme.lightTheme,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tạo chương trình'));
      await tester.pumpAndSettle();

      // Select Vemedim via supplier dropdown
      await tester.tap(find.byKey(const Key('form_supplier_select')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Công ty CP Vemedim').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('form_name_input')),
        'Chương trình mới',
      );
      await tester.ensureVisible(find.byKey(const Key('form_product_search')));
      await tester.tap(find.byKey(const Key('form_product_search')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nobivac DHPPi').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xong'));
      await tester.pumpAndSettle();

      final inputs = find.byType(TextField);
      await tester.enterText(inputs.at(2), '100');
      await tester.enterText(inputs.at(3), '3');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lưu chương trình'));
      await tester.pumpAndSettle();

      expect(find.text('Đã lưu chương trình'), findsOneWidget);
      expect(find.text('Bậc giảm giá'), findsOneWidget);
      // pushReplacement -> popping goes back to list, not form
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Chương trình nhà cung cấp'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('compare_add_offer_prefill', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      await tester.pumpWidget(
        MaterialApp.router(
          theme: VTheme.lightTheme,
          routerConfig: buildAppRouter(
            '/warehouse/supplier-programs/new?supplierId=$kT7F9SupVm&productId=$kT7F6ProdNobivac',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Công ty CP Vemedim'), findsOneWidget);
      expect(find.text('Nobivac DHPPi'), findsOneWidget);
    });

    testWidgets('edit_pops_to_detail_refreshed', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      final original = t7f9Detail(kT7F8ProgMdTier);
      final updated = ProgramDetail(
        row: ProgramRow(
          id: original.row.id,
          name: 'Giảm theo bậc Amox · Đã sửa',
          supplierId: original.row.supplierId,
          supplierName: original.row.supplierName,
          kind: original.row.kind,
          status: original.row.status,
          startedOn: original.row.startedOn,
          productIds: original.row.productIds,
          productCount: original.row.productCount,
          commonUom: original.row.commonUom,
          tiers: original.row.tiers,
          progressQty: original.row.progressQty,
        ),
        revision: 2,
        isLocked: false,
        products: original.products,
        receipts: original.receipts,
        baseAmountVnd: original.baseAmountVnd,
      );
      var getCount = 0;
      when(() => programRepo.get(kT7F8ProgMdTier)).thenAnswer((_) async {
        getCount++;
        return getCount <= 2 ? original : updated;
      });
      when(
        () => programRepo.update(
          idempotencyKey: any(named: 'idempotencyKey'),
          id: kT7F8ProgMdTier,
          expectedRevision: 1,
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((_) async => (id: kT7F8ProgMdTier, revision: 2));

      final router = buildAppRouter('/warehouse/supplier-programs/$kT7F8ProgMdTier');
      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sửa'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('form_name_input')),
        'Giảm theo bậc Amox · Đã sửa',
      );
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();

      expect(find.text('Giảm theo bậc Amox · Đã sửa'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('list_refreshes_after_end', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      var listCalls = 0;
      when(() => programRepo.list()).thenAnswer((_) async {
        listCalls++;
        return t7f9Programs();
      });
      when(
        () => programRepo.end(
          idempotencyKey: any(named: 'idempotencyKey'),
          id: kT7F8ProgMdTier,
          expectedRevision: 1,
        ),
      ).thenAnswer((_) async => 2);

      final router = buildAppRouter('/warehouse/supplier-programs');
      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();
      expect(listCalls, 1);

      await tester.tap(find.text('Giảm theo bậc Amox · Minh Dũng'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kết thúc chương trình'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kết thúc'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kho · Chương trình nhà cung cấp'));
      await tester.pumpAndSettle();
      expect(listCalls, greaterThanOrEqualTo(2));
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('valuation_see_all_opens_list', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      final router = GoRouter(
        initialLocation: '/warehouse/costing',
        routes: [
          GoRoute(
            path: '/warehouse/costing',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () => context.push('/warehouse/supplier-programs'),
                child: const Text('Xem tất cả 6 chương trình'),
              ),
            ),
          ),
          GoRoute(
            path: '/warehouse/supplier-programs',
            builder: (_, _) => const ProgramListPage(),
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Xem tất cả 6 chương trình'));
      await tester.pumpAndSettle();
      expect(find.text('Chương trình nhà cung cấp'), findsOneWidget);
    });
  });
}
