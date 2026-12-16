import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/stock_policy/stock_threshold_single_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_router_harness.dart';
import '../../support/t7f1_samples.dart';
import '../../support/t7f3_fake_repo.dart';

void main() {
  late FakeT7F3PolicyRepository repo;

  setUp(() async {
    await setUpInventoryRouterTest();
    repo = FakeT7F3PolicyRepository();
    getIt.unregister<StockPolicyRepository>();
    getIt.registerSingleton<StockPolicyRepository>(repo);
  });

  tearDown(() async {
    await tearDownInventoryRouterTest();
  });

  group('StockThresholdSinglePage narrow (390x844)', () {
    testWidgets('single_loading_title_uses_extra', (tester) async {
      final completer = Completer<StockPolicySnapshot>();
      final slowRepo = FakeT7F3PolicyRepository()..loadCompleter = completer;

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: StockThresholdSinglePage(
            productId: 'amx',
            initialName: 'Amox 500',
            repository: slowRepo,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Amox 500'), findsOneWidget);
      completer.complete(t7PolicySnapshot());
      await tester.pumpAndSettle();

      final completer2 = Completer<StockPolicySnapshot>();
      final slowRepo2 = FakeT7F3PolicyRepository()..loadCompleter = completer2;
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: StockThresholdSinglePage(
            productId: 'amx',
            repository: slowRepo2,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Ngưỡng tồn'), findsWidgets);
      completer2.complete(t7PolicySnapshot());
      await tester.pumpAndSettle();
    });

    testWidgets('single_narrow_oxy_default', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy/product/oxy',
      );
      await tester.pumpAndSettle();

      expect(find.text('Oxytetracycline LA'), findsWidgets);
      expect(find.text('11'), findsWidgets);
      expect(find.text('chai'), findsWidgets);
      expect(find.text('Chưa có ngưỡng tồn'), findsOneWidget);
      expect(
        find.text('Nhập ngưỡng để được cảnh báo khi khả dụng xuống thấp.'),
        findsOneWidget,
      );
      final saveBtn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Lưu'),
      );
      expect(saveBtn.onPressed, isNull);
    });

    testWidgets('single_narrow_filled', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy/product/oxy',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('single_threshold_field')),
        '5',
      );
      await tester.enterText(
        find.byKey(const Key('single_target_field')),
        '20',
      );
      await tester.pumpAndSettle();

      expect(find.text('Sau khi lưu'), findsOneWidget);
      expect(find.text('Không có cảnh báo'), findsOneWidget);
      final saveBtn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Lưu'),
      );
      expect(saveBtn.onPressed, isNotNull);

      await tester.tap(find.widgetWithText(VButton, 'Lưu'));
      await tester.pumpAndSettle();
      expect(repo.thresholdCalls, hasLength(1));
      expect(repo.thresholdCalls.first.changes.first.threshold, 5);
      expect(repo.thresholdCalls.first.changes.first.target, 20);
    });

    testWidgets('single_narrow_error', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy/product/amx',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('single_threshold_field')),
        '50',
      );
      await tester.enterText(
        find.byKey(const Key('single_target_field')),
        '30',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Mục tiêu phải lớn hơn hoặc bằng ngưỡng.'),
        findsOneWidget,
      );
      final saveBtn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Lưu'),
      );
      expect(saveBtn.onPressed, isNull);
    });

    testWidgets('single_not_found_narrow', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy/product/xyz',
      );
      await tester.pumpAndSettle();

      expect(find.text('Ngưỡng tồn'), findsWidgets);
      expect(find.text('Sản phẩm không tồn tại.'), findsOneWidget);
    });
  });

  group('StockThresholdSinglePage wide dialog (1280x800)', () {
    testWidgets('dialog_amox', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy/product/amx',
      );
      await tester.pumpAndSettle();

      expect(find.text('SP-000066'), findsWidgets);
      expect(find.text('41'), findsOneWidget);
      expect(find.text('hộp khả dụng'), findsOneWidget);
      expect(find.text('Ngưỡng 50'), findsOneWidget);
      expect(find.text('Mục tiêu 80'), findsOneWidget);
      expect(find.text('Huỷ'), findsOneWidget);
      final saveBtn = tester.widget<VButton>(
        find.byKey(const Key('threshold_dialog_save_btn')),
      );
      expect(saveBtn.onPressed, isNotNull);
    });

    testWidgets('dialog_preview_change', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy/product/amx',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('threshold_dialog_threshold_field')),
          matching: find.byType(TextField),
        ),
        '20',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('threshold_dialog_target_field')),
          matching: find.byType(TextField),
        ),
        '60',
      );
      await tester.pumpAndSettle();

      expect(find.text('Chỉ báo sau khi lưu'), findsOneWidget);
      expect(find.text('Bình thường'), findsWidgets);
    });

    testWidgets('dialog_error_hides_target_and_preview', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy/product/amx',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('threshold_dialog_threshold_field')),
          matching: find.byType(TextField),
        ),
        '20',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('threshold_dialog_target_field')),
          matching: find.byType(TextField),
        ),
        '10',
      );
      await tester.pumpAndSettle();

      expect(find.text('Mục tiêu 10'), findsNothing);
      expect(find.text('Chỉ báo sau khi lưu'), findsNothing);
      final saveBtn = tester.widget<VButton>(
        find.byKey(const Key('threshold_dialog_save_btn')),
      );
      expect(saveBtn.onPressed, isNull);
    });

    testWidgets('dialog_not_found_toast', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy/product/xyz',
      );
      await tester.pumpAndSettle();

      expect(find.byType(StockThresholdSinglePage), findsNothing);
      expect(find.text('Không tìm thấy sản phẩm'), findsOneWidget);
    });

    testWidgets('dialog_loading_skeleton', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final completer = Completer<StockPolicySnapshot>();
      repo.loadCompleter = completer;

      appRouter.go('/warehouse/stock-policy/product/amx');
      await tester.pumpWidget(
        MaterialApp.router(
          theme: VTheme.lightTheme,
          routerConfig: appRouter,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(VSkeleton), findsWidgets);
      completer.complete(t7PolicySnapshot());
      await tester.pumpAndSettle();
    });

    testWidgets('resize_dialog_to_page_keeps_text', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Pump directly inside a MaterialApp + MediaQuery wrapper so we isolate
      // StockThresholdSinglePage from go_router's internal PopScope LayoutBuilder.
      final sizeNotifier = ValueNotifier<Size>(const Size(1280, 800));
      addTearDown(sizeNotifier.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: ValueListenableBuilder<Size>(
            valueListenable: sizeNotifier,
            builder: (context, size, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(size: size),
              child: InventorySubrouteScope(
                isDialog: size.width >= 1024,
                maxWidth: 560,
                child: child!,
              ),
            ),
            child: Material(
              child: StockThresholdSinglePage(
                productId: 'amx',
                repository: repo,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('threshold_dialog_threshold_field')),
          matching: find.byType(TextField),
        ),
        '20',
      );
      await tester.pumpAndSettle();

      sizeNotifier.value = const Size(390, 844);
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(
        find.byKey(const Key('single_threshold_field')),
      );
      expect(field.controller?.text, '20');
    });
  });
}
