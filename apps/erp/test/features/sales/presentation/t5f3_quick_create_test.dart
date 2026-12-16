import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host({
  required SalesCustomerDuplicateCheckFn checkDuplicate,
  required SalesCustomerCreateFn createCustomer,
  ValueChanged<SalesCustomerSelection?>? onResult,
  EdgeInsets viewInsets = EdgeInsets.zero,
}) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        viewInsets: viewInsets,
      ),
      child: Scaffold(
        key: const Key('wgt_sg02_compose_page'),
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final res = await SalesCustomerQuickCreateSheet.show(
                context,
                checkDuplicate: checkDuplicate,
                createCustomer: createCustomer,
              );
              onResult?.call(res);
            },
            child: const Text('OPEN_QUICK'),
          ),
        ),
      ),
    ),
  );
}

Widget _sizedHost({
  required Size size,
  required SalesCustomerDuplicateCheckFn checkDuplicate,
  required SalesCustomerCreateFn createCustomer,
  ValueChanged<SalesCustomerSelection?>? onResult,
}) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: Scaffold(
      key: const Key('wgt_sg02_compose_page'),
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            final res = await SalesCustomerQuickCreateSheet.show(
              context,
              checkDuplicate: checkDuplicate,
              createCustomer: createCustomer,
            );
            onResult?.call(res);
          },
          child: const Text('OPEN_QUICK'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('narrow more fields closed by default, cannot collapse with content', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _sizedHost(
        size: const Size(390, 844),
        checkDuplicate: (_) async => null,
        createCustomer: (_, {required confirmDuplicate}) async => SalesCustomerSelection.walkIn(),
      ),
    );

    await tester.tap(find.text('OPEN_QUICK'));
    await tester.pumpAndSettle();

    expect(find.text('Mã số thuế'), findsNothing);
    expect(find.byKey(const Key('btn_sg04_quick_more')), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_sg04_quick_more')));
    await tester.pumpAndSettle();
    expect(find.text('Mã số thuế'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Ví dụ: 0101234567'),
      '0315678901',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_sg04_quick_more')));
    await tester.pumpAndSettle();
    expect(find.text('Mã số thuế'), findsOneWidget);
  });

  testWidgets('wide shows tax and address, cancel asks when dirty', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _sizedHost(
        size: const Size(1280, 800),
        checkDuplicate: (_) async => null,
        createCustomer: (_, {required confirmDuplicate}) async => SalesCustomerSelection.walkIn(),
      ),
    );

    await tester.tap(find.text('OPEN_QUICK'));
    await tester.pumpAndSettle();

    expect(find.text('Mã số thuế'), findsOneWidget);
    expect(find.text('Địa chỉ'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('input_sg04_quick_name')),
      'Khách mới',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_sg04_quick_create_cancel')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg04_discard_unsaved_sheet')), findsOneWidget);
  });

  testWidgets('wide escape on dirty form asks', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _sizedHost(
        size: const Size(1280, 800),
        checkDuplicate: (_) async => null,
        createCustomer: (_, {required confirmDuplicate}) async => SalesCustomerSelection.walkIn(),
      ),
    );

    await tester.tap(find.text('OPEN_QUICK'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('input_sg04_quick_name')),
      'Dirty',
    );
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg04_discard_unsaved_sheet')), findsOneWidget);
  });

  testWidgets('wide barrier tap keeps dialog', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _sizedHost(
        size: const Size(1280, 800),
        checkDuplicate: (_) async => null,
        createCustomer: (_, {required confirmDuplicate}) async => SalesCustomerSelection.walkIn(),
      ),
    );

    await tester.tap(find.text('OPEN_QUICK'));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    expect(find.text('Tạo nhanh khách hàng'), findsOneWidget);
  });

  testWidgets('close ignored while submitting', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final pending = Completer<SalesCustomerListItemVm?>();
    await tester.pumpWidget(
      _sizedHost(
        size: const Size(390, 844),
        checkDuplicate: (_) => pending.future,
        createCustomer: (_, {required confirmDuplicate}) async => SalesCustomerSelection.walkIn(),
      ),
    );

    await tester.tap(find.text('OPEN_QUICK'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('input_sg04_quick_name')),
      'Phạm Minh Tuấn',
    );
    await tester.enterText(
      find.byKey(const Key('input_sg04_quick_phone')),
      '0978123456',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_sg04_quick_create_submit')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_sg04_quick_create_close')));
    await tester.pump();
    await tester.drag(find.text('Tạo nhanh khách hàng'), const Offset(0, 300));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(find.text('Tạo nhanh khách hàng'), findsOneWidget);
    expect(find.byKey(const Key('wgt_sg04_discard_unsaved_sheet')), findsNothing);

    pending.complete(null);
    await tester.pumpAndSettle();
  });

  testWidgets('wide escape on clean form closes only the dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _sizedHost(
        size: const Size(1280, 800),
        checkDuplicate: (_) async => null,
        createCustomer: (_, {required confirmDuplicate}) async => SalesCustomerSelection.walkIn(),
      ),
    );

    await tester.tap(find.text('OPEN_QUICK'));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('Tạo nhanh khách hàng'), findsNothing);
    expect(find.byKey(const Key('wgt_sg02_compose_page')), findsOneWidget);
  });

  Future<int> dismissDuplicatePrompt(
    WidgetTester tester, {
    required Size size,
    required Future<void> Function() dismiss,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    var createCalls = 0;

    await tester.pumpWidget(
      _sizedHost(
        size: size,
        checkDuplicate: (_) async => const SalesCustomerListItemVm(
          partnerId: 'c2',
          displayName: 'Nguyễn Văn Hùng',
          phone: '0912345678',
        ),
        createCustomer: (_, {required confirmDuplicate}) async {
          createCalls++;
          return SalesCustomerSelection.walkIn();
        },
      ),
    );
    await tester.tap(find.text('OPEN_QUICK'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('input_sg04_quick_name')),
      'Phạm Minh',
    );
    await tester.enterText(
      find.byKey(const Key('input_sg04_quick_phone')),
      '0912345678',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_sg04_quick_create_submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('btn_sg04_duplicate_force_create')), findsOneWidget);

    await dismiss();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('btn_sg04_duplicate_force_create')), findsNothing);
    expect(find.byKey(const Key('btn_sg04_quick_create_submit')), findsOneWidget);
    expect(find.text('Phạm Minh'), findsOneWidget);
    final submit = tester.widget<VButton>(
      find.byKey(const Key('btn_sg04_quick_create_submit')),
    );
    expect(submit.isLoading, isFalse);
    expect(submit.onPressed, isNotNull);
    return createCalls;
  }

  testWidgets('narrow dismiss duplicate prompt does not create', (tester) async {
    final calls = await dismissDuplicatePrompt(
      tester,
      size: const Size(390, 844),
      dismiss: () => tester.tapAt(const Offset(195, 20)),
    );
    expect(calls, 0);
  });

  testWidgets('wide escape on duplicate prompt does not create', (tester) async {
    final calls = await dismissDuplicatePrompt(
      tester,
      size: const Size(1280, 800),
      dismiss: () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
    );
    expect(calls, 0);
  });

  testWidgets('blocked duplicate has no choose button', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _sizedHost(
        size: const Size(390, 844),
        checkDuplicate: (_) async => const SalesCustomerListItemVm(
          partnerId: 'c5',
          displayName: 'Phòng khám Bình An',
          phone: '0912345678',
          isBlocked: true,
        ),
        createCustomer: (_, {required confirmDuplicate}) async => SalesCustomerSelection.walkIn(),
      ),
    );

    await tester.tap(find.text('OPEN_QUICK'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('input_sg04_quick_name')),
      'Test',
    );
    await tester.enterText(
      find.byKey(const Key('input_sg04_quick_phone')),
      '0912345678',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_sg04_quick_create_submit')));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('btn_sg04_duplicate_choose_existing')), findsNothing);
    expect(
      find.text('Khách này không còn hoạt động hoặc không có vai trò khách hàng.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('btn_sg04_duplicate_force_create')), findsOneWidget);
  });

  testWidgets('tax code duplicate wording', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _sizedHost(
        size: const Size(390, 844),
        checkDuplicate: (_) async => const SalesCustomerListItemVm(
          partnerId: 'c1',
          displayName: 'Công ty An Phát',
          taxCode: '0312345678',
          matchedByTaxCode: true,
        ),
        createCustomer: (_, {required confirmDuplicate}) async => SalesCustomerSelection.walkIn(),
      ),
    );

    await tester.tap(find.text('OPEN_QUICK'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('input_sg04_quick_name')),
      'Test',
    );
    await tester.enterText(
      find.byKey(const Key('input_sg04_quick_phone')),
      '0912345678',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_sg04_quick_create_submit')));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Trùng mã số thuế'), findsOneWidget);
    expect(find.text('0312345678 trùng với Công ty An Phát.'), findsOneWidget);
  });

  testWidgets('narrow with keyboard inset scrolls to submit', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        viewInsets: const EdgeInsets.only(bottom: 336),
        checkDuplicate: (_) async => null,
        createCustomer: (_, {required confirmDuplicate}) async => SalesCustomerSelection.walkIn(),
      ),
    );

    await tester.tap(find.text('OPEN_QUICK'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_sg04_quick_more')));
    await tester.pumpAndSettle();

    final submit = find.byKey(const Key('btn_sg04_quick_create_submit'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(submit, findsOneWidget);
  });
}
