import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dropdown.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f6_samples.dart';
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
    when(() => repo.formOptions()).thenAnswer((_) async => kT7F9Options);
  });

  tearDown(() {
    if (getIt.isRegistered<SupplierProgramRepository>()) {
      getIt.unregister<SupplierProgramRepository>();
    }
  });

  Widget wrap(Widget child) => MaterialApp.router(
        theme: VTheme.lightTheme,
        routerConfig: GoRouter(
          initialLocation: '/form',
          routes: [
            GoRoute(
              path: '/warehouse/costing',
              builder: (_, _) => const Scaffold(body: Text('Costing')),
            ),
            GoRoute(
              path: '/warehouse/supplier-programs/:id',
              builder: (_, state) =>
                  Scaffold(body: Text('Detail:${state.pathParameters['id']}')),
            ),
            GoRoute(path: '/form', builder: (_, _) => child),
          ],
        ),
      );

  group('ProgramFormWide (1280)', () {
    testWidgets('wide_four_numbered_sections_and_kind_switch', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      await tester.pumpWidget(wrap(const ProgramFormPage.create()));
      await tester.pumpAndSettle();

      expect(find.text('Nhà cung cấp và loại ưu đãi'), findsOneWidget);
      expect(find.text('Tên và sản phẩm áp dụng'), findsOneWidget);
      expect(find.text('Tham số'), findsOneWidget);
      expect(find.text('Thời gian và ghi chú'), findsOneWidget);
      expect(find.text('Điền các mục có dấu *'), findsOneWidget);

      await tester.tap(find.text('Mua X tặng Y'));
      await tester.pumpAndSettle();
      expect(find.text('Mua'), findsOneWidget);
      expect(find.text('tặng'), findsOneWidget);
      expect(find.text('Một sản phẩm'), findsOneWidget);
    });

    testWidgets('wide_save_reason_errors_and_button_enabled', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      await tester.pumpWidget(wrap(const ProgramFormPage.create()));
      await tester.pumpAndSettle();

      // D1: button enabled even when missing required fields
      await tester.tap(find.text('Lưu chương trình'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn nhà cung cấp'), findsWidgets);
      expect(find.text('Nhập tên chương trình'), findsOneWidget);
      expect(find.text('Chọn ít nhất một sản phẩm'), findsOneWidget);
      expect(find.text('Sửa các mục báo đỏ'), findsOneWidget);
    });

    testWidgets('wide_overlap_banner_disables_save', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      await tester.pumpWidget(
        wrap(const ProgramFormPage.create(supplierId: kT7F8SupAv)),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('NCC này đang có chương trình "Chiết khấu đạt mốc · An Việt 2026".'),
        findsOneWidget,
      );
      expect(find.text('NCC đang có chương trình khác'), findsOneWidget);
      expect(find.text('Xem chương trình'), findsOneWidget);

      final btn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Lưu chương trình'),
      );
      expect(btn.onPressed, isNull);
    });

    testWidgets('wide_product_dropdown_multi_done', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      await tester.pumpWidget(wrap(const ProgramFormPage.create()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('form_product_search')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('form_product_search')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(InventoryDropdownPanel),
          matching: find.text('Nobivac DHPPi'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xong'));
      await tester.pumpAndSettle();

      expect(find.text('Nobivac DHPPi'), findsOneWidget);
    });

    testWidgets('wide_edit_section1_readonly_and_locked_end_dialog_520',
        (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      when(() => repo.get(kT7F8ProgMdTier))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgMdTier));

      await tester.pumpWidget(
        wrap(const ProgramFormPage.edit(programId: kT7F8ProgMdTier)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Không đổi được sau khi tạo'), findsOneWidget);
      expect(find.text('Lưu thay đổi'), findsOneWidget);

      when(() => repo.get(kT7F8ProgPnBxgy))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgPnBxgy));
      await tester.pumpWidget(
        wrap(const ProgramFormPage.edit(programId: kT7F8ProgPnBxgy)),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Chương trình đã có phiếu nhận gắn nên không sửa được tham số.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Kết thúc chương trình').last);
      await tester.pumpAndSettle();
      expect(
        find.text('Kết thúc chương trình "Mua 10 tặng 1 Frontline"?'),
        findsOneWidget,
      );
    });

    testWidgets('wide_from_compare_prefill', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      await tester.pumpWidget(
        wrap(
          const ProgramFormPage.create(
            supplierId: kT7F9SupVm,
            productId: kT7F6ProdNobivac,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Công ty CP Vemedim'), findsOneWidget);
      expect(find.text('Nobivac DHPPi'), findsOneWidget);
    });

    testWidgets('wide_tier_order_error', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      await tester.pumpWidget(wrap(const ProgramFormPage.create()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Thêm bậc'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thêm bậc'));
      await tester.pumpAndSettle();

      final inputs = find.byType(TextField);
      // 0: name, 1: product search, 2: tier1 qty, 3: tier1 pct, 4: tier2 qty, 5: tier2 pct
      await tester.enterText(inputs.at(2), '20');
      await tester.enterText(inputs.at(3), '5');
      await tester.enterText(inputs.at(4), '20');
      await tester.enterText(inputs.at(5), '4');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lưu chương trình'));
      await tester.pumpAndSettle();

      expect(
        find.text('Số lượng bậc sau phải lớn hơn bậc trước'),
        findsOneWidget,
      );
    });

    testWidgets('wide_mixed_uom_error', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      await tester.pumpWidget(wrap(const ProgramFormPage.create()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chiết khấu đạt mốc'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('form_product_search')));
      await tester.tap(find.byKey(const Key('form_product_search')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(InventoryDropdownPanel),
          matching: find.text('Nobivac DHPPi'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(InventoryDropdownPanel),
          matching: find.text('Tylosin 20%'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xong'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lưu chương trình'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('cùng đơn vị tính'),
        findsWidgets,
      );
    });

    testWidgets('wide_product_dropdown_bxgy_single', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      await tester.pumpWidget(wrap(const ProgramFormPage.create()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mua X tặng Y'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('form_product_search')));
      await tester.tap(find.byKey(const Key('form_product_search')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(InventoryDropdownPanel),
          matching: find.text('Xong'),
        ),
        findsNothing,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(InventoryDropdownPanel),
          matching: find.text('Frontline Plus chó 10–20kg'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(InventoryDropdownPanel), findsNothing);
      expect(find.text('Frontline Plus chó 10–20kg'), findsOneWidget);
    });

    testWidgets('cancel_pops', (tester) async {
      useInventoryTestSurface(const Size(1280, 900));
      final router = GoRouter(
        initialLocation: '/list',
        routes: [
          GoRoute(
            path: '/list',
            builder: (context, _) => Scaffold(
              body: ElevatedButton(
                onPressed: () => context.push('/form'),
                child: const Text('OpenForm'),
              ),
            ),
          ),
          GoRoute(
            path: '/form',
            builder: (_, _) => const ProgramFormPage.create(),
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('OpenForm'));
      await tester.pumpAndSettle();
      expect(find.text('Tạo chương trình'), findsOneWidget);

      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(find.text('OpenForm'), findsOneWidget);
    });
  });

  group('ProgramFormNarrow (390)', () {
    testWidgets('narrow_groups_overlap_and_single_save', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(
        wrap(const ProgramFormPage.create(supplierId: kT7F8SupAv)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nhà cung cấp *'), findsOneWidget);
      expect(find.text('Loại ưu đãi *'), findsOneWidget);
      expect(find.text('Tên chương trình *'), findsOneWidget);
      expect(find.text('Sản phẩm *'), findsOneWidget);
      expect(find.text('Bậc giảm giá'), findsOneWidget);
      expect(find.text('Khác'), findsOneWidget);
      expect(find.text('Lưu'), findsOneWidget);
      expect(find.text('Huỷ'), findsNothing);
      expect(find.text('Xem'), findsOneWidget);
    });

    testWidgets('narrow_edit_readonly_and_locked_old_frame', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      when(() => repo.get(kT7F8ProgPnBxgy))
          .thenAnswer((_) async => t7f9Detail(kT7F8ProgPnBxgy));

      await tester.pumpWidget(
        wrap(const ProgramFormPage.edit(programId: kT7F8ProgPnBxgy)),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Chương trình đã có phiếu nhận gắn nên không sửa được tham số.'),
        findsOneWidget,
      );
      expect(find.text('Kết thúc chương trình'), findsOneWidget);
      expect(find.text('Lưu'), findsNothing);
    });

    testWidgets('narrow_kind_check', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(wrap(const ProgramFormPage.create()));
      await tester.pumpAndSettle();

      // Default tierDiscount -> tap Mua X tặng Y -> switches parameters
      expect(find.text('Bậc giảm giá'), findsOneWidget);
      await tester.tap(find.text('Mua X tặng Y'));
      await tester.pumpAndSettle();
      expect(find.text('Mua'), findsOneWidget);
      expect(find.text('tặng'), findsOneWidget);

      await tester.tap(find.text('Chiết khấu đạt mốc số lượng tích luỹ'));
      await tester.pumpAndSettle();
      expect(find.text('Mốc chiết khấu'), findsOneWidget);
      expect(find.text('Mốc'), findsOneWidget);
      expect(find.text('Chiết khấu'), findsOneWidget);
    });

    testWidgets('narrow_errors_under_groups', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(wrap(const ProgramFormPage.create()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn nhà cung cấp'), findsWidgets);
      expect(find.text('Nhập tên chương trình'), findsOneWidget);
      expect(find.text('Chọn ít nhất một sản phẩm'), findsOneWidget);
    });

    testWidgets('narrow_tier_add_remove', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(wrap(const ProgramFormPage.create()));
      await tester.pumpAndSettle();

      expect(find.text('Từ'), findsOneWidget);
      await tester.ensureVisible(find.text('Thêm bậc'));
      await tester.tap(find.text('Thêm bậc'));
      await tester.pumpAndSettle();
      expect(find.text('Từ'), findsNWidgets(2));

      // Remove tier 2 via its delete button
      final removeBtns = find.byTooltip('Xoá bậc');
      expect(removeBtns, findsNWidgets(2));
      await tester.ensureVisible(removeBtns.last);
      await tester.tap(removeBtns.last);
      await tester.pumpAndSettle();
      expect(find.text('Từ'), findsOneWidget);
    });
  });
}
