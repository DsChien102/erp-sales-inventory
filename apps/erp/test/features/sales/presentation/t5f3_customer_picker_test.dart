import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _hung = SalesCustomerListItemVm(
  partnerId: 'c2',
  displayName: 'Nguyễn Văn Hùng',
  phone: '0912345678',
  subtitle: 'Khách hàng',
);

const _inactive = SalesCustomerListItemVm(
  partnerId: 'c6',
  displayName: 'Lê Hoàng Phúc',
  phone: '0933445566',
  subtitle: 'Khách hàng · Không hoạt động',
  isBlocked: true,
);

Widget _host({
  required Size size,
  required SalesCustomerSearchFn searchCustomers,
  String? selectedPartnerId,
  bool selectedWalkIn = true,
  VoidCallback? onCreateCustomer,
  ValueChanged<SalesCustomerSelection?>? onResult,
}) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            final res = await showSalesCustomerSelectSheet(
              context,
              searchCustomers: searchCustomers,
              selectedPartnerId: selectedPartnerId,
              selectedWalkIn: selectedWalkIn,
              onCreateCustomer: onCreateCustomer,
            );
            onResult?.call(res);
          },
          child: const Text('OPEN_PICKER'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('wide opens 560 dialog with footer hint', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        size: const Size(1280, 800),
        searchCustomers: (_) async => const [_hung],
        onCreateCustomer: () {},
      ),
    );

    await tester.tap(find.text('OPEN_PICKER'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Bấm một khách để chọn'), findsOneWidget);
    expect(find.text('Tạo nhanh khách hàng'), findsOneWidget);
    final dialogSize = tester.getSize(
      find.byKey(const Key('wgt_sg04_customer_dialog')),
    );
    expect(dialogSize.width, 560);
  });

  testWidgets('narrow header has quick create and no bottom button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        size: const Size(390, 844),
        searchCustomers: (_) async => const [_hung],
        onCreateCustomer: () {},
      ),
    );

    await tester.tap(find.text('OPEN_PICKER'));
    await tester.pumpAndSettle();

    final btn = find.byKey(const Key('btn_sg04_open_create_customer_sheet'));
    expect(btn, findsOneWidget);
    expect(find.text('Tạo nhanh'), findsOneWidget);
    expect(find.text('Tạo nhanh khách hàng'), findsNothing);
    final headerRect = tester.getRect(find.text('Chọn khách hàng'));
    final btnRect = tester.getRect(btn);
    expect((btnRect.center.dy - headerRect.center.dy).abs(), lessThan(24));
  });

  testWidgets('selected row shows check and no radio', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        size: const Size(390, 844),
        searchCustomers: (_) async => const [_hung],
        selectedPartnerId: 'c2',
        selectedWalkIn: false,
      ),
    );

    await tester.tap(find.text('OPEN_PICKER'));
    await tester.pumpAndSettle();

    expect(find.byType(VRadio<bool>), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('card_sg04_customer_c2')),
        matching: find.byWidgetPredicate(
          (w) => w is VIcon && w.icon == VIcons.check,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('inactive row not tappable', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SalesCustomerSelection? result;
    await tester.pumpWidget(
      _host(
        size: const Size(390, 844),
        searchCustomers: (_) async => const [_inactive],
        onResult: (r) => result = r,
      ),
    );

    await tester.tap(find.text('OPEN_PICKER'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('card_sg04_customer_c6')));
    await tester.pumpAndSettle();

    expect(find.text('Chọn khách hàng'), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('error retry searches same query', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final queries = <String>[];
    var fail = true;
    await tester.pumpWidget(
      _host(
        size: const Size(390, 844),
        searchCustomers: (q) async {
          queries.add(q);
          if (fail) throw Exception('offline');
          return const [_hung];
        },
      ),
    );

    await tester.tap(find.text('OPEN_PICKER'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_sg04_retry')), findsOneWidget);
    fail = false;
    await tester.tap(find.byKey(const Key('btn_sg04_retry')));
    await tester.pumpAndSettle();

    expect(queries, ['', '']);
    expect(find.text('Nguyễn Văn Hùng'), findsOneWidget);
  });

  testWidgets('escape closes wide dialog returning null', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var called = false;
    SalesCustomerSelection? result = SalesCustomerSelection.walkIn();
    await tester.pumpWidget(
      _host(
        size: const Size(1280, 800),
        searchCustomers: (_) async => const [_hung],
        onResult: (r) {
          called = true;
          result = r;
        },
      ),
    );

    await tester.tap(find.text('OPEN_PICKER'));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(called, isTrue);
    expect(result, isNull);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('wide picker 1024x600 no overflow', (tester) async {
    tester.view.physicalSize = const Size(1024, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        size: const Size(1024, 600),
        searchCustomers: (_) async => const [_hung, _inactive],
        onCreateCustomer: () {},
      ),
    );

    await tester.tap(find.text('OPEN_PICKER'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Tạo nhanh khách hàng'), findsOneWidget);
  });
}
