// T2-F3 Task 5 — SP-08 hỏi "Thoát mà không lưu?" khi rời lúc đã sửa (router thật).
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/presentation/pages/product_custom_field_group_edit_page.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/catalog_router_harness.dart';
import '../../support/fake_catalog_scenario.dart';

const _path = '/products/items/product-1/custom-fields/edit';
const _ask = 'Thoát mà không lưu?';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _openGroup(WidgetTester tester, Size size) async {
  await pumpCatalogApp(
    tester,
    scenario: FakeCatalogScenario.e2eCfValuesSaveOk,
    location: '/products/items/product-1',
    size: size,
  );
  await _settle(tester);
  final row = find.text('Thông tin thuốc').first;
  await tester.ensureVisible(row);
  await tester.pump();
  await tester.tap(row);
  await _settle(tester);
  expect(catalogCurrentPath, _path);
}

Future<void> _dirty(WidgetTester tester) async {
  await tester.enterText(
    find
        .descendant(
          of: find.byType(ProductCustomFieldGroupEditPage),
          matching: find.byType(TextField),
        )
        .first,
    'Vitamin A, D, E',
  );
  await tester.pump();
}

Future<void> _leave(WidgetTester tester, String how) async {
  switch (how) {
    case 'close':
      await tester.tap(find.byTooltip('Đóng').last);
    case 'cancel':
      await tester.tap(find.text('Huỷ'));
    case 'back':
      await tester.tap(
        find
            .descendant(of: find.byType(VPageScaffold), matching: find.byType(IconButton))
            .first,
      );
    case 'scrim':
      await tester.tapAt(const Offset(20, 20));
    case 'esc':
      // Esc khi con trỏ đang trong ô nhập bị Flutter nuốt (DoNothingAndStopPropagationTextIntent):
      // bỏ focus ô trước, như người dùng bấm ra ngoài ô.
      final focus = FocusManager.instance.primaryFocus;
      if (focus?.context?.findAncestorWidgetOfExactType<EditableText>() != null) {
        focus!.unfocus(disposition: UnfocusDisposition.previouslyFocusedChild);
        await tester.pump();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    case 'browser_back':
      appRouter.go('/products/items/product-1');
  }
  await _settle(tester);
}

void main() {
  setUp(setUpCatalogRouterTest);
  tearDown(tearDownCatalogRouterTest);

  const wide = Size(1280, 800);
  const narrow = Size(390, 844);

  for (final how in ['close', 'cancel', 'scrim', 'esc', 'browser_back']) {
    testWidgets('leave_${how}_asks_when_dirty_1280', (tester) async {
      await _openGroup(tester, wide);
      await _dirty(tester);
      await _leave(tester, how);
      expect(find.text(_ask), findsOneWidget);
      expect(find.text('Thay đổi chưa lưu sẽ bị mất.'), findsOneWidget);
    });
  }

  for (final how in ['cancel', 'back', 'browser_back']) {
    testWidgets('leave_${how}_asks_when_dirty_390', (tester) async {
      await _openGroup(tester, narrow);
      await _dirty(tester);
      await _leave(tester, how);
      expect(find.text(_ask), findsOneWidget);
    });
  }

  for (final size in [wide, narrow]) {
    testWidgets('stay_keeps_values_and_url_${size.width}', (tester) async {
      await _openGroup(tester, size);
      await _dirty(tester);
      await _leave(tester, 'browser_back');
      await tester.tap(find.byKey(const Key('btn_unsaved_stay')));
      await _settle(tester);

      expect(find.text(_ask), findsNothing);
      expect(catalogCurrentPath, _path);
      expect(find.text('Vitamin A, D, E'), findsOneWidget);
    });

    testWidgets('leave_closes_once_${size.width}', (tester) async {
      await _openGroup(tester, size);
      await _dirty(tester);
      await _leave(tester, 'browser_back');
      await tester.tap(find.byKey(const Key('btn_unsaved_leave')));
      await _settle(tester);

      expect(catalogCurrentPath, '/products/items/product-1');
      expect(find.text(_ask), findsNothing);
    });

    testWidgets('not_dirty_no_ask_${size.width}', (tester) async {
      await _openGroup(tester, size);
      await _leave(tester, size == wide ? 'close' : 'cancel');
      expect(find.text(_ask), findsNothing);
      expect(catalogCurrentPath, '/products/items/product-1');
    });

    testWidgets('save_success_no_ask_${size.width}', (tester) async {
      await _openGroup(tester, size);
      await _dirty(tester);
      await tester.tap(find.text('Lưu thay đổi'));
      await _settle(tester);

      expect(find.text(_ask), findsNothing);
      expect(catalogCurrentPath, '/products/items/product-1');
      expect(find.text('Lưu thông tin thành công'), findsOneWidget);
    });
  }

  testWidgets('esc_closes_when_not_dirty_1280', (tester) async {
    await _openGroup(tester, wide);
    await _leave(tester, 'esc');
    expect(catalogCurrentPath, '/products/items/product-1');
  });

  testWidgets('browser_back_while_asking_single_sheet', (tester) async {
    await _openGroup(tester, wide);
    await _dirty(tester);
    await _leave(tester, 'close');
    expect(find.text(_ask), findsOneWidget);

    appRouter.go('/products/items/product-1');
    await _settle(tester);
    expect(find.text(_ask), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_unsaved_stay')));
    await _settle(tester);
    expect(catalogCurrentPath, _path);
  });

  testWidgets('unsaved_confirm_dialog_at_900', (tester) async {
    await _openGroup(tester, const Size(900, 700));
    await _dirty(tester);
    await _leave(tester, 'cancel');
    expect(find.text(_ask), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(Dialog), findsWidgets);
  });

  testWidgets('profile_and_note_do_not_ask', (tester) async {
    await pumpCatalogApp(
      tester,
      scenario: FakeCatalogScenario.e2eCfValuesSaveOk,
      location: '/products/items/product-1',
      size: wide,
    );
    await _settle(tester);
    await tester.tap(find.text('Ghi chú').first);
    await _settle(tester);
    await tester.enterText(find.byKey(const Key('input_product_note')), 'sửa');
    await tester.pump();
    await tester.tap(find.text('Huỷ'));
    await _settle(tester);
    expect(find.text(_ask), findsNothing);
    expect(catalogCurrentPath, '/products/items/product-1');
  });
}
