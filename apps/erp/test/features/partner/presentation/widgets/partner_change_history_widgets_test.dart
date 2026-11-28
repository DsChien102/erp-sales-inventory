import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/features/partner/data/models/partner_action_log.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:erp/features/partner/presentation/pages/partner_change_history_page.dart';
import 'package:erp/features/partner/presentation/widgets/partner_change_history_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  final occurredAt = DateTime.utc(2026, 7, 16, 11, 26);

  test('month and time labels use ICT', () {
    final utc = DateTime.utc(2026, 11, 30, 17, 30);
    expect(partnerHistoryMonth(utc), 'Tháng 12/2026');
    expect(partnerHistoryShortAt(utc), '01/12 · 00:30');
    expect(partnerHistoryLongAt(utc), '2026-12-01 00:30');
  });

  testWidgets('groups entries by month with one header each', (tester) async {
    final entries = [
      PartnerChangeHistoryEntry(
        id: 'al-1',
        occurredAt: DateTime.utc(2026, 11, 20, 10, 0),
        actorDisplayName: 'user-1',
        changeType: 'update',
        summary: 'Cập nhật 1',
        changes: const [],
      ),
      PartnerChangeHistoryEntry(
        id: 'al-2',
        occurredAt: DateTime.utc(2026, 11, 10, 10, 0),
        actorDisplayName: 'user-1',
        changeType: 'create',
        summary: 'Tạo mới',
        changes: const [],
      ),
      PartnerChangeHistoryEntry(
        id: 'al-3',
        occurredAt: DateTime.utc(2026, 10, 5, 10, 0),
        actorDisplayName: 'user-1',
        changeType: 'create',
        summary: 'Tháng trước',
        changes: const [],
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: PartnerHistoryTimeline(
            entries: entries,
            layout: ProfileBlockLayout.wide,
          ),
        ),
      ),
    );

    expect(find.text('Tháng 11/2026'), findsOneWidget);
    expect(find.text('Tháng 10/2026'), findsOneWidget);
  });

  testWidgets(
    'change row shows before struck through and after bold; added / removed tags & keys',
    (tester) async {
      final entry = PartnerChangeHistoryEntry(
        id: 'al-1',
        occurredAt: occurredAt,
        actorDisplayName: 'user-1',
        changeType: 'update',
        summary: 'Cập nhật MST, SĐT chính và 1 thông tin khác',
        reason: 'Chuẩn hóa hồ sơ',
        changes: [
          PartnerFieldChange(
            label: 'MST',
            before: PartnerActionLogDiff.emptyValueLabel,
            after: '2201018022',
            kind: PartnerFieldChangeKind.added,
          ),
          PartnerFieldChange(
            label: 'SĐT chính',
            before: '0901234567',
            after: '0907654321',
            kind: PartnerFieldChangeKind.modified,
          ),
          PartnerFieldChange(
            label: 'Ghi chú',
            before: 'Khách cũ',
            after: PartnerActionLogDiff.emptyValueLabel,
            kind: PartnerFieldChangeKind.removed,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: PartnerHistoryTimeline(
              entries: [entry],
              layout: ProfileBlockLayout.wide,
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('partner_change_history_entry_al-1')), findsOneWidget);
      expect(find.byKey(const Key('partner_change_al-1_0')), findsOneWidget);
      expect(find.byKey(const Key('partner_change_al-1_1')), findsOneWidget);
      expect(find.byKey(const Key('partner_change_al-1_2')), findsOneWidget);

      expect(find.text('Thêm mới'), findsOneWidget);
      expect(find.text('Đã xóa'), findsOneWidget);
      expect(find.text('Lý do: Chuẩn hóa hồ sơ'), findsOneWidget);
      expect(find.text('user-1'), findsOneWidget);

      final beforeText = tester.widget<Text>(find.text('0901234567'));
      expect(beforeText.style?.decoration, TextDecoration.lineThrough);
      final afterText = tester.widget<Text>(find.text('0907654321'));
      expect(afterText.style?.fontWeight, FontWeight.w600);
    },
  );

  testWidgets('deactivate dot uses warning colors', (tester) async {
    final entry = PartnerChangeHistoryEntry(
      id: 'al-deact',
      occurredAt: occurredAt,
      actorDisplayName: 'user-1',
      changeType: 'deactivate',
      summary: 'Ngừng hoạt động',
      changes: const [],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: PartnerHistoryTimeline(
            entries: [entry],
            layout: ProfileBlockLayout.narrow,
          ),
        ),
      ),
    );

    final icon = tester.widget<VIcon>(find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.pause));
    expect(icon.color, VTheme.lightTheme.extension<VColorScheme>()!.warning);
  });

  testWidgets('error retries; empty shows the empty text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: PartnerChangeHistoryBody(
          state: const PartnerChangeHistoryState(
            status: PartnerChangeHistoryStatus.success,
          ),
          onRetry: () {},
          onRefresh: () async {},
        ),
      ),
    );

    expect(find.byType(VEmptyState), findsOneWidget);
    expect(find.text('Chưa có lịch sử thao tác nào'), findsOneWidget);

    var retryCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: PartnerChangeHistoryBody(
          state: const PartnerChangeHistoryState(
            status: PartnerChangeHistoryStatus.failure,
            errorMessage: 'Không thể tải lịch sử',
          ),
          onRetry: () => retryCount += 1,
          onRefresh: () async {},
        ),
      ),
    );

    expect(find.byType(VEmptyState), findsOneWidget);
    expect(find.text('Không thể tải lịch sử'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    expect(retryCount, 1);
  });

  testWidgets('1280: crumb back pops to the profile', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = _emptyRepository();
    final router = GoRouter(
      initialLocation: '/partner/p-1',
      routes: [
        GoRoute(
          path: '/partner/:id',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/partner/${state.pathParameters['id']}/history'),
              child: const Text('PROFILE'),
            ),
          ),
        ),
        GoRoute(
          path: '/partner/:id/history',
          builder: (context, state) => PartnerChangeHistoryPage(
            partnerId: state.pathParameters['id']!,
            partnerName: 'Nguyễn Văn A',
            repository: repo,
          ),
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('PROFILE'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('partner_change_history_page')), findsOneWidget);

    await tester.tap(find.text('Hồ sơ KH & NCC'));
    await tester.pumpAndSettle();
    expect(find.text('PROFILE'), findsOneWidget);
  });

  testWidgets('1280: opened by URL, crumb goes to /partner/<id>', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = _emptyRepository();
    final router = GoRouter(
      initialLocation: '/partner/p-1/history',
      routes: [
        GoRoute(
          path: '/partner/:id',
          builder: (context, state) => Scaffold(
            body: Text('PROFILE:${state.pathParameters['id']}'),
          ),
        ),
        GoRoute(
          path: '/partner/:id/history',
          builder: (context, state) => PartnerChangeHistoryPage(
            partnerId: state.pathParameters['id']!,
            partnerName: 'Đối tác',
            repository: repo,
          ),
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hồ sơ KH & NCC'));
    await tester.pumpAndSettle();
    expect(find.text('PROFILE:p-1'), findsOneWidget);
  });
}

class _MockPartnerRepository extends Mock implements PartnerRepository {}

PartnerRepository _emptyRepository() {
  final repository = _MockPartnerRepository();
  when(
    () => repository.getActionLogs(
      any(),
      page: any(named: 'page'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer(
    (_) async => const PartnerActionLogPage(items: [], total: 0, page: 1, limit: 20),
  );
  return repository;
}
