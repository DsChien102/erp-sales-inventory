import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/presentation.dart';
import 'package:erp/features/catalog/presentation/pages/product_guided_create_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../support/catalog_test_registry.dart';
import '../../../support/fake_catalog_scenario.dart';

void main() {
  final getIt = GetIt.instance;

  setUp(() async {
    await getIt.reset();
  });

  tearDown(() async {
    await getIt.reset();
  });

  Widget buildPage({String scenario = FakeCatalogScenario.guidedCreateOk}) {
    registerFakeCatalog(getIt, scenario: scenario);
    final router = GoRouter(
      initialLocation: '/products/items/new',
      routes: [
        GoRoute(
          path: '/products/items/new',
          builder: (_, _) => const ProductGuidedCreatePage(),
        ),
        GoRoute(
          path: '/products/items',
          builder: (_, _) => const Scaffold(body: Text('items-list')),
        ),
      ],
    );
    return MaterialApp.router(routerConfig: router);
  }

  testWidgets('1280: mục lục 7 dòng + đúng một thẻ mục (mục 0), không Quay lại / Tiếp', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
    final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
    cubit.emit(
      cubit.state.copyWith(
        customFieldGroups: const [
          CustomFieldGroupConfigDto(
            groupId: 'g1',
            name: 'Thông tin dược',
            sortOrder: 0,
            status: CustomFieldConfigStatus.active,
            fieldCount: 1,
            requiredFieldCount: 0,
            fields: [
              CustomFieldDefinitionDto(
                fieldId: 'f1',
                groupId: 'g1',
                name: 'Hoạt chất',
                fieldType: CustomFieldType.text,
                sortOrder: 0,
                status: CustomFieldConfigStatus.active,
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    for (var i = 0; i < 7; i++) {
      expect(find.byKey(Key('guided_nav_$i')), findsOneWidget);
    }
    expect(find.byKey(const Key('guided_section_0')), findsOneWidget);
    expect(find.byKey(const Key('guided_section_1')), findsNothing);
    expect(find.byKey(const Key('btn_guided_step_prev')), findsNothing);
    expect(find.byKey(const Key('btn_guided_step_next')), findsNothing);
  });

  testWidgets('900 vẫn là khuôn web (ngưỡng 840)', (tester) async {
    tester.view.physicalSize = const Size(900, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    expect(find.byType(ProductCreateWebLayout), findsOneWidget);
    expect(find.byType(ProductCreateStepperLayout), findsNothing);
  });

  testWidgets('839 là khuôn iPhone', (tester) async {
    tester.view.physicalSize = const Size(839, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    expect(find.byType(ProductCreateStepperLayout), findsOneWidget);
    expect(find.byType(ProductCreateWebLayout), findsNothing);
  });

  testWidgets('ấn mục lục "Ghi chú": thẻ đổi sang Ghi chú, dòng tô đậm', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    final noteNav = find.ancestor(
      of: find.text('Ghi chú'),
      matching: find.byType(InkWell),
    );
    await tester.tap(noteNav.first);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('input_guided_note')), findsOneWidget);
    expect(find.byKey(const Key('input_guided_name')), findsNothing);
  });

  testWidgets('đổi mục rồi quay lại: chữ tên đã gõ còn', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('input_guided_name')), 'Amoxicillin 500mg');
    await tester.pump();

    await tester.tap(find.byKey(const Key('guided_nav_2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('guided_nav_0')));
    await tester.pumpAndSettle();

    final nameField = tester.widget<VTextField>(find.byKey(const Key('input_guided_name')));
    expect(nameField.controller?.text, 'Amoxicillin 500mg');
  });

  testWidgets('lỗi trường bắt buộc: thẻ đổi sang nhóm, mục lục "Cần sửa" đỏ', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
    final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
    cubit.emit(
      cubit.state.copyWith(
        name: 'Thuốc A',
        customFieldGroups: const [
          CustomFieldGroupConfigDto(
            groupId: 'g1',
            name: 'Thông tin dược',
            sortOrder: 0,
            status: CustomFieldConfigStatus.active,
            fieldCount: 1,
            requiredFieldCount: 1,
            fields: [
              CustomFieldDefinitionDto(
                fieldId: 'f1',
                groupId: 'g1',
                name: 'Dạng bào chế',
                fieldType: CustomFieldType.text,
                isRequired: true,
                sortOrder: 0,
                status: CustomFieldConfigStatus.active,
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_guided_save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('guided_section_5')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('guided_nav_5')),
        matching: find.text('Cần sửa'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('chân: Huỷ | Lưu sản phẩm, Lưu tắt khi chưa nhập gì', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_guided_cancel')), findsOneWidget);
    expect(find.byKey(const Key('btn_guided_save')), findsOneWidget);

    final saveBtn = tester.widget<VButton>(find.byKey(const Key('btn_guided_save')));
    expect(saveBtn.onPressed, isNull);
  });

  testWidgets('thẻ gợi ý: "Giá niêm yết gợi ý (+28%)" (Q28)', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    final pageContext = tester.element(find.byKey(const Key('wgt_e02_u01_fr01_01')));
    final cubit = BlocProvider.of<ProductGuidedCreateCubit>(pageContext);
    cubit
      ..updateBaseUnit('Hộp')
      ..updateBaseCost('80000');
    cubit.emit(
      cubit.state.copyWith(
        storePriceRuleName: 'Khung mặc định',
        storeRuleListMarkupRatio: 0.28,
        storeRuleFloorMarkupRatio: 0.14,
        clearStorePriceRuleUnavailable: true,
        isStorePriceRuleLoading: false,
      ),
    );
    cubit.setStep(4);
    await tester.pumpAndSettle();

    expect(find.text('Giá niêm yết gợi ý (+28%)'), findsOneWidget);
  });
}
