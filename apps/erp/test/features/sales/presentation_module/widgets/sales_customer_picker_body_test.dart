import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation.dart';

void main() {
  testWidgets('loading state renders card skeletons plus a count skeleton', (
    tester,
  ) async {
    await _pumpBody(tester, const SalesCustomerPickerLoading());

    expect(find.byKey(const Key('wgt_sg04_loading')), findsOneWidget);
    expect(find.byKey(const Key('txt_sg04_result_count')), findsNothing);
    expect(find.byKey(const Key('skeleton_sg04_count')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('skeleton_sg04_row_'),
      ),
      findsNWidgets(5),
    );
  });

  testWidgets('loaded state renders the count label and cards', (tester) async {
    await _pumpBody(
      tester,
      const SalesCustomerPickerLoaded(
        query: 'Nguyen',
        items: [
          SalesCustomerListItemVm(
            partnerId: 'partner-1',
            displayName: 'Nguyen Van A',
          ),
        ],
      ),
    );

    expect(find.byKey(const Key('txt_sg04_result_count')), findsOneWidget);
    expect(find.text('1 kết quả · “Nguyen”'), findsOneWidget);
    expect(find.byType(VSkeleton), findsNothing);
  });
}

Future<void> _pumpBody(
  WidgetTester tester,
  SalesCustomerPickerState state, {
  bool wide = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: SalesCustomerPickerBody(
          state: state,
          wide: wide,
          onRetry: () {},
          onTapCustomer: (_) {},
        ),
      ),
    ),
  );
  await tester.pump();
}
