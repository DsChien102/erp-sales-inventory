import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/features/receivable/data/receivable_models.dart';
import 'package:erp/features/receivable/presentation/widgets/customer_receivable_summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_receivable_repository.dart';
import 'receivable_test_harness.dart';

void main() {
  Future<FakeReceivableRepository> pump(
    WidgetTester tester,
    Object result, {
    RouteLog? log,
  }) async {
    final repo = FakeReceivableRepository()..summaryResult = result;
    await pumpReceivable(
      tester,
      Scaffold(
        body: CustomerReceivableSummaryCard(
          customerId: 'c1',
          repository: repo,
          today: DateTime(2026, 11, 19),
        ),
      ),
      log: log,
    );
    return repo;
  }

  testWidgets('with debt shows amount, orders and overdue label', (tester) async {
    final handle = tester.ensureSemantics();
    final repo = await pump(
      tester,
      const CustomerReceivableSummary(outstandingMinor: 18000000, openOrderCount: 3, maxOverdueDays: 8),
    );
    expect(repo.summaryCalls, ['c1']);
    expect(find.text('Công nợ'), findsOneWidget);
    expect(find.text('Còn nợ 18.000.000 ₫ · 3 đơn'), findsOneWidget);
    expect(find.text('Quá hạn 8 ngày'), findsOneWidget);
    expect(tester.getSize(find.byKey(const Key('wgt_pt07_receivable_card'))).height, greaterThanOrEqualTo(44));
    expect(
      find.bySemanticsLabel('Công nợ, Còn nợ 18.000.000 ₫ · 3 đơn, Quá hạn 8 ngày'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('no debt shows Không còn nợ without label', (tester) async {
    await pump(
      tester,
      const CustomerReceivableSummary(outstandingMinor: 0, openOrderCount: 0, maxOverdueDays: 0),
    );
    expect(find.text('Không còn nợ'), findsOneWidget);
    expect(find.textContaining('Quá hạn'), findsNothing);
  });

  testWidgets('error hides the card without error text', (tester) async {
    await pump(tester, Exception('boom'));
    expect(find.byKey(const Key('wgt_pt07_receivable_card')), findsNothing);
    expect(find.textContaining('boom'), findsNothing);
    expect(find.text('Công nợ'), findsNothing);
  });

  testWidgets('tap opens customer receivable', (tester) async {
    final log = RouteLog();
    await pump(
      tester,
      const CustomerReceivableSummary(outstandingMinor: 1000, openOrderCount: 1, maxOverdueDays: 0),
      log: log,
    );
    await tester.tap(find.byKey(const Key('wgt_pt07_receivable_card')));
    await tester.pumpAndSettle();
    expect(log.locations, ['/more/receivables/c1/view']);
  });

  testWidgets('returning from CN-02 reloads the summary', (tester) async {
    final repo = FakeReceivableRepository()
      ..summaryResult = const CustomerReceivableSummary(
        outstandingMinor: 18000000,
        openOrderCount: 3,
        maxOverdueDays: 0,
      );
    await pumpReceivable(
      tester,
      Scaffold(
        body: CustomerReceivableSummaryCard(customerId: 'c1', repository: repo, today: DateTime(2026, 11, 19)),
      ),
    );
    expect(find.text('Còn nợ 18.000.000 ₫ · 3 đơn'), findsOneWidget);

    repo.summaryResult = const CustomerReceivableSummary(
      outstandingMinor: 0,
      openOrderCount: 0,
      maxOverdueDays: 0,
    );
    await tester.tap(find.byKey(const Key('wgt_pt07_receivable_card')));
    await tester.pumpAndSettle();
    expect(find.text('detail'), findsOneWidget);
    // Quay lại (pop route CN-02).
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    expect(repo.summaryCalls, ['c1', 'c1']);
    expect(find.text('Không còn nợ'), findsOneWidget);
  });

  testWidgets('receivable narrow: loading and error render SizedBox.shrink', (tester) async {
    final pending = Completer<CustomerReceivableSummary>();
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: CustomerReceivableSummaryCard(
            customerId: 'c1',
            repository: _PendingReceivableRepo(pending.future),
            layout: ProfileBlockLayout.narrow,
          ),
        ),
      ),
    );
    expect(find.byType(VSkeleton), findsNothing);
    expect(find.byKey(const Key('wgt_pt07_receivable_card')), findsNothing);

    await pump(tester, Exception('boom'));
    expect(find.byKey(const Key('wgt_pt07_receivable_card')), findsNothing);
  });

  testWidgets('receivable wide: loading shows a skeleton block; error renders SizedBox.shrink', (
    tester,
  ) async {
    final pending = Completer<CustomerReceivableSummary>();
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: CustomerReceivableSummaryCard(
            customerId: 'c1',
            repository: _PendingReceivableRepo(pending.future),
            layout: ProfileBlockLayout.wide,
          ),
        ),
      ),
    );
    expect(find.byType(VSkeleton), findsWidgets);
    expect(find.text('Công nợ'), findsOneWidget);

    pending.completeError(Exception('boom'));
    await tester.pumpAndSettle();
    expect(find.byType(VSkeleton), findsNothing);
    expect(find.text('Công nợ'), findsNothing);
  });

  testWidgets('receivable wide: amount, orders, overdue', (tester) async {
    final repo = FakeReceivableRepository()
      ..summaryResult = const CustomerReceivableSummary(
        outstandingMinor: 18000000,
        openOrderCount: 3,
        maxOverdueDays: 8,
      );
    await pumpReceivable(
      tester,
      Scaffold(
        body: CustomerReceivableSummaryCard(
          customerId: 'c1',
          repository: repo,
          today: DateTime(2026, 11, 19),
          layout: ProfileBlockLayout.wide,
        ),
      ),
    );

    expect(find.text('18.000.000 ₫'), findsOneWidget);
    expect(find.text('Còn nợ · 3 đơn'), findsOneWidget);
    expect(find.text('Quá hạn 8 ngày'), findsOneWidget);
  });

  testWidgets('receivable keeps wgt_pt07_receivable_card and opens the receivable on tap', (
    tester,
  ) async {
    final log = RouteLog();
    final repo = FakeReceivableRepository()
      ..summaryResult = const CustomerReceivableSummary(
        outstandingMinor: 1000,
        openOrderCount: 1,
        maxOverdueDays: 0,
      );
    await pumpReceivable(
      tester,
      Scaffold(
        body: CustomerReceivableSummaryCard(
          customerId: 'c1',
          repository: repo,
          layout: ProfileBlockLayout.wide,
        ),
      ),
      log: log,
    );
    await tester.tap(find.byKey(const Key('wgt_pt07_receivable_card')));
    await tester.pumpAndSettle();
    expect(log.locations, ['/more/receivables/c1/view']);
  });
}

class _PendingReceivableRepo extends FakeReceivableRepository {
  _PendingReceivableRepo(this.future);
  final Future<CustomerReceivableSummary> future;
  @override
  Future<CustomerReceivableSummary> getSummary(String customerId) => future;
}
