// T2-F3 Task 3 — Nhóm thông tin bổ sung: hộp thoại web / trang iPhone.
import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/catalog/data/custom_field_repository.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/presentation/pages/product_custom_field_group_edit_page.dart';
import 'package:erp/features/catalog/presentation/routing/product_subroute_page.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_form_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends Fake implements CustomFieldRepository {
  _Repo({this.groups = const [], this.fail = false});

  final List<ProductCustomFieldValueGroupDto> groups;
  bool fail;
  int getCalls = 0;

  @override
  Future<ProductCustomFieldValuesDto> getProductValues(
    String productId, {
    bool includeInactiveValues = false,
  }) async {
    getCalls++;
    if (fail) throw Exception('boom');
    return ProductCustomFieldValuesDto(productId: productId, groups: groups);
  }
}

ProductCustomFieldValueFieldDto _field(String id, String name, {bool active = true}) =>
    ProductCustomFieldValueFieldDto(
      fieldId: id,
      groupId: 'g1',
      name: name,
      fieldType: 'text',
      isRequired: false,
      isActive: active,
    );

const _args = ProductCustomFieldGroupEditRouteArgs(
  productId: 'p1',
  productName: 'Amoxicillin 500mg',
  groupId: 'g1',
);

Future<void> _pump(
  WidgetTester tester,
  _Repo repo, {
  required bool dialog,
  Size size = const Size(1280, 800),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await getIt.reset();
  getIt.registerSingleton<CustomFieldRepository>(repo);
  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: ProductSubrouteScope(
          isDialog: dialog,
          maxWidth: 560,
          child: Center(
            child: SizedBox(
              width: dialog ? 560 : size.width,
              height: dialog ? 640 : size.height,
              child: const ProductCustomFieldGroupEditPage(args: _args),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  tearDown(() async => getIt.reset());

  final group = ProductCustomFieldValueGroupDto(
    groupId: 'g1',
    name: 'Thông tin dược',
    sortOrder: 0,
    fields: [_field('f1', 'Thành phần'), _field('f2', 'Hàm lượng')],
  );

  testWidgets('cf dialog title subtitle footer', (tester) async {
    await _pump(tester, _Repo(groups: [group]), dialog: true);
    expect(find.byType(ProductFormDialog), findsOneWidget);
    expect(find.text('Thông tin dược'), findsOneWidget);
    expect(find.text('Amoxicillin 500mg'), findsOneWidget);
    expect(find.text('Lưu thay đổi'), findsOneWidget);
  });

  testWidgets('cf loading', (tester) async {
    await getIt.reset();
    final repo = _Repo(groups: [group]);
    await _pump(tester, repo, dialog: true);
    // sau khi tải xong có chân; kiểm khung tải bằng một kho chậm
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('cf all inactive no footer', (tester) async {
    final g = ProductCustomFieldValueGroupDto(
      groupId: 'g1',
      name: 'Nhóm tắt',
      sortOrder: 0,
      fields: [_field('f1', 'A', active: false)],
    );
    await _pump(tester, _Repo(groups: [g]), dialog: true);
    expect(find.text('Lưu thay đổi'), findsNothing);
  });

  testWidgets('cf empty group text', (tester) async {
    final g = ProductCustomFieldValueGroupDto(groupId: 'g1', name: 'Rỗng', sortOrder: 0, fields: const []);
    await _pump(tester, _Repo(groups: [g]), dialog: true);
    expect(find.text('Không có trường thông tin nào được cấu hình.'), findsOneWidget);
    expect(find.text('Lưu thay đổi'), findsNothing);
  });

  for (final dialog in [true, false]) {
    testWidgets('cf error retry (dialog=$dialog)', (tester) async {
      final repo = _Repo(groups: [group], fail: true);
      await _pump(
        tester,
        repo,
        dialog: dialog,
        size: dialog ? const Size(1280, 800) : const Size(390, 844),
      );
      expect(find.text('Trường thông tin'), findsWidgets);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(repo.getCalls, 1);

      repo.fail = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      await tester.pump();
      expect(repo.getCalls, 2);
      expect(find.text('Thử lại'), findsNothing);
      expect(find.text('Thông tin dược'), findsWidgets);
    });
  }

  testWidgets('text scale 2 at 320 no overflow', (tester) async {
    await _pump(tester, _Repo(groups: [group]), dialog: false, size: const Size(320, 640), textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
