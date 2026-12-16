import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dropdown.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f8_samples.dart';
import '../../support/t7f9_samples.dart';

class _MockProgramRepo extends Mock implements SupplierProgramRepository {}

void main() {
  late _MockProgramRepo repo;

  setUp(() {
    repo = _MockProgramRepo();
    if (getIt.isRegistered<SupplierProgramRepository>()) {
      getIt.unregister<SupplierProgramRepository>();
    }
    getIt.registerSingleton<SupplierProgramRepository>(repo);
    when(() => repo.list()).thenAnswer((_) async => t7f9Programs());
    when(() => repo.formOptions()).thenAnswer((_) async => kT7F9Options);
  });

  tearDown(() {
    if (getIt.isRegistered<SupplierProgramRepository>()) {
      getIt.unregister<SupplierProgramRepository>();
    }
  });

  Widget wrap(Widget child, {GoRouter? router}) {
    if (router != null) {
      return MaterialApp.router(
        theme: VTheme.lightTheme,
        routerConfig: router,
      );
    }
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: child,
    );
  }

  GoRouter buildRouter({
    ProgramStatus? initialStatus,
    List<String>? pushed,
  }) {
    return GoRouter(
      initialLocation: '/warehouse/supplier-programs',
      routes: [
        GoRoute(
          path: '/warehouse',
          builder: (_, _) => const Scaffold(body: Text('Hub')),
        ),
        GoRoute(
          path: '/warehouse/costing',
          builder: (_, _) => const Scaffold(body: Text('Costing')),
        ),
        GoRoute(
          path: '/warehouse/supplier-programs',
          builder: (_, _) => ProgramListPage(initialStatus: initialStatus),
        ),
        GoRoute(
          path: '/warehouse/supplier-programs/new',
          builder: (_, _) {
            pushed?.add('new');
            return const Scaffold(body: Text('Create'));
          },
        ),
        GoRoute(
          path: '/warehouse/supplier-programs/:id',
          builder: (_, state) {
            pushed?.add('detail:${state.pathParameters['id']}');
            return const Scaffold(body: Text('Detail'));
          },
        ),
        GoRoute(
          path: '/warehouse/supplier-programs/:id/rebate',
          builder: (_, state) {
            pushed?.add('rebate:${state.pathParameters['id']}');
            return const Scaffold(body: Text('Rebate'));
          },
        ),
      ],
    );
  }

  group('ProgramListWide (1280)', () {
    testWidgets('wide_title_subtitle_create_and_all_six_rows', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(wrap(const ProgramListPage(), router: buildRouter()));
      await tester.pumpAndSettle();

      expect(find.text('Chương trình nhà cung cấp'), findsOneWidget);
      expect(
        find.text('6 chương trình · chiết khấu và ưu đãi từ nhà cung cấp'),
        findsOneWidget,
      );
      expect(find.text('Tạo chương trình'), findsOneWidget);
      for (final p in t7f9Programs()) {
        expect(find.text(p.name), findsOneWidget);
      }
      // First row is REACHED (An Việt)
      final avY = tester.getTopLeft(find.text('Chiết khấu đạt mốc · An Việt 2026')).dy;
      final mdY = tester.getTopLeft(find.text('Giảm theo bậc Amox · Minh Dũng')).dy;
      expect(avY, lessThan(mdY));
    });

    testWidgets('wide_segment_counts', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(wrap(const ProgramListPage(), router: buildRouter()));
      await tester.pumpAndSettle();

      expect(find.text('Tất cả'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('Đang chạy'), findsWidgets);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Đạt mốc'), findsWidgets);
      expect(find.text('Đã ghi nhận'), findsWidgets);
      expect(find.text('Kết thúc'), findsWidgets);
    });

    testWidgets('wide_supplier_menu_filters_and_empty_vemedim', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(wrap(const ProgramListPage(), router: buildRouter()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('program_filter_supplier')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(InventoryDropdownPanel),
          matching: find.text('Công ty CP Dược thú y Phương Nam'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('NCC: Công ty CP Dược thú y Phương Nam'), findsOneWidget);
      expect(find.text('Xóa bộ lọc'), findsOneWidget);
      expect(find.text('Mua 10 tặng 1 Frontline'), findsOneWidget);
      expect(find.text('Chiết khấu đạt mốc Q3 · Phương Nam'), findsOneWidget);
      expect(find.text('Giảm theo bậc Amox · Minh Dũng'), findsNothing);

      // Filter Vemedim -> empty
      await tester.tap(find.byKey(const Key('program_filter_supplier')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(InventoryDropdownPanel),
          matching: find.text('Công ty CP Vemedim'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Không có chương trình phù hợp'), findsOneWidget);
    });

    testWidgets('wide_time_cell_and_reached_ghi_nhan', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final pushed = <String>[];
      await tester.pumpWidget(
        wrap(const ProgramListPage(), router: buildRouter(pushed: pushed)),
      );
      await tester.pumpAndSettle();

      expect(find.text('01/03/2025'), findsOneWidget);
      expect(find.text('đến 31/08/2026'), findsOneWidget);
      expect(find.text('không thời hạn'), findsWidgets);
      expect(find.text('Ghi nhận'), findsOneWidget);

      await tester.tap(find.text('Ghi nhận'));
      await tester.pumpAndSettle();
      expect(pushed, ['rebate:$kT7F8ProgAvRebate']);
    });

    testWidgets('wide_empty_center_and_error_retry', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      when(() => repo.list()).thenAnswer((_) async => const []);
      await tester.pumpWidget(wrap(const ProgramListPage(), router: buildRouter()));
      await tester.pumpAndSettle();
      expect(find.text('Chưa có chương trình nhà cung cấp'), findsOneWidget);

      when(() => repo.list()).thenThrow(Exception('boom'));
      await tester.pumpWidget(wrap(const ProgramListPage(), router: buildRouter()));
      await tester.pumpAndSettle();
      expect(find.text('Không tải được danh sách'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('wide_slash_focuses_search_and_crumb_goes_costing', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(wrap(const ProgramListPage(), router: buildRouter()));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      await tester.pump();
      final field = tester.widget<TextField>(find.byKey(const Key('program_search_field')));
      expect(field.focusNode?.hasFocus, isTrue);

      await tester.tap(find.text('Kho · Giá trị kho'));
      await tester.pumpAndSettle();
      expect(find.text('Costing'), findsOneWidget);
    });

    testWidgets('wide_loading_no_counts', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final completer = Completer<List<ProgramRow>>();
      when(() => repo.list()).thenAnswer((_) => completer.future);
      await tester.pumpWidget(wrap(const ProgramListPage(), router: buildRouter()));
      await tester.pump();

      expect(find.text('Chương trình nhà cung cấp'), findsOneWidget);
      expect(find.text('Tất cả'), findsOneWidget);
      expect(find.text('Đang chạy'), findsOneWidget);
      expect(find.text('6'), findsNothing);
      expect(find.text('3'), findsNothing);
      expect(
        find.text('6 chương trình · chiết khấu và ưu đãi từ nhà cung cấp'),
        findsNothing,
      );

      completer.complete(t7f9Programs());
      await tester.pumpAndSettle();
      expect(find.text('6'), findsOneWidget);
    });
  });

  group('ProgramListNarrow (390)', () {
    testWidgets('narrow_defaults_active_pills_and_rebate_progress', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(wrap(const ProgramListPage(), router: buildRouter()));
      await tester.pumpAndSettle();

      expect(find.text('Giá trị kho'), findsOneWidget);
      expect(find.text('Chương trình NCC'), findsOneWidget);
      expect(find.text('Giảm theo bậc Amox · Minh Dũng'), findsOneWidget);
      expect(find.text('Mua 10 tặng 1 Frontline'), findsOneWidget);
      expect(find.text('Tích luỹ Royal Canin Q4'), findsOneWidget);
      expect(find.text('140 / 200 gói'), findsOneWidget);
      expect(find.text('Chiết khấu đạt mốc · An Việt 2026'), findsNothing);
      expect(find.text('Tạo chương trình'), findsOneWidget);
    });

    testWidgets('narrow_filter_menu_supplier_chip_and_clear', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(wrap(const ProgramListPage(), router: buildRouter()));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Lọc theo NCC, sản phẩm'));
      await tester.pumpAndSettle();
      expect(find.text('Lọc theo nhà cung cấp'), findsOneWidget);
      expect(find.text('Lọc theo sản phẩm'), findsOneWidget);

      await tester.tap(find.text('Lọc theo nhà cung cấp'));
      await tester.pumpAndSettle();
      expect(find.text('Nhà cung cấp'), findsOneWidget);
      await tester.tap(find.text('Công ty CP Dược thú y Phương Nam'));
      await tester.pumpAndSettle();

      expect(find.text('NCC: Công ty CP Dược thú y Phương Nam'), findsOneWidget);
      await tester.tap(find.text('NCC: Công ty CP Dược thú y Phương Nam'));
      await tester.pumpAndSettle();
      expect(find.text('NCC: Công ty CP Dược thú y Phương Nam'), findsNothing);
    });

    testWidgets('narrow_switch_to_cost_and_empty', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      when(() => repo.list()).thenAnswer((_) async => const []);
      await tester.pumpWidget(wrap(const ProgramListPage(), router: buildRouter()));
      await tester.pumpAndSettle();

      expect(find.text('Chưa có chương trình nhà cung cấp'), findsOneWidget);
      expect(find.text('Tạo chương trình'), findsOneWidget);

      await tester.tap(find.text('Giá vốn'));
      await tester.pumpAndSettle();
      expect(find.text('Costing'), findsOneWidget);
    });

    testWidgets('narrow_bottom_create', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final pushed = <String>[];
      await tester.pumpWidget(
        wrap(const ProgramListPage(), router: buildRouter(pushed: pushed)),
      );
      await tester.pumpAndSettle();

      final createBtn = find.widgetWithText(VButton, 'Tạo chương trình');
      expect(createBtn, findsOneWidget);
      expect(tester.widget<VButton>(createBtn).fullWidth, isTrue);

      await tester.tap(createBtn);
      await tester.pumpAndSettle();
      expect(pushed, ['new']);
    });
  });
}
