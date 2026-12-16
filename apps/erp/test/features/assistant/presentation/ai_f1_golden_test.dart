import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/assistant/data.dart';
import 'package:erp/features/assistant/logic.dart';
import 'package:erp/features/assistant/presentation.dart';
import 'package:flutter/material.dart' hide TableRow;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../inventory/support/inventory_test_surface.dart';
import '../../inventory/support/t7f8_test_fonts.dart';
import '../support/assistant_samples.dart';

class _NoopRepo implements AssistantRepository {
  @override
  Future<AssistantReply> ask({
    required String tenantId,
    required String question,
    List<AssistantTurn> history = const [],
  }) => throw UnimplementedError();
}

class _FixedCubit extends AskAssistantCubit {
  _FixedCubit(AskAssistantState initial)
    : super(repository: _NoopRepo(), tenantId: () async => 'T') {
    emit(initial);
  }
}

UserMessage _u(String text) => UserMessage(text);
AssistantMessage _a(AssistantReply reply) => AssistantMessage(reply);
ErrorMessage _e([bool offline = false]) => ErrorMessage(offline: offline);

const _longQ =
    'Cho mình xem doanh thu từng ngày trong tuần này so với tuần trước, ngày nào giảm mạnh nhất và mặt hàng nào kéo doanh thu xuống nhiều nhất?';

class _Case {
  const _Case(
    this.id, {
    this.messages = const [],
    this.waiting = false,
    this.slow = false,
    this.draft = '',
    this.focused = false,
  });

  final String id;
  final List<ChatMessage> messages;
  final bool waiting;
  final bool slow;
  final String draft;
  final bool focused;
}

AskAssistantState _stateOf(_Case c) {
  int? remaining;
  var locked = false;
  for (final m in c.messages) {
    if (m is AssistantMessage) {
      if (m.reply.remaining != null) remaining = m.reply.remaining;
      if (m.reply.status == AssistantStatus.hetLuot) locked = true;
    }
  }
  return AskAssistantState(
    messages: c.messages,
    waiting: c.waiting,
    locked: locked,
    remaining: remaining,
  );
}

final _cases = <_Case>[
  const _Case('start__empty'),
  const _Case('start__typing', draft: 'Tuần này bán được bao nhiêu đơn', focused: true),
  _Case('start__waiting', messages: [_u(sampleQForecast)], waiting: true),
  _Case('start__waiting-slow', messages: [_u(sampleQForecast)], waiting: true, slow: true),
  _Case('start__long-question', messages: [_u(_longQ)], waiting: true),
  _Case('answer__revenue', messages: [_u(sampleQRevenue), _a(sampleRRevenue)]),
  _Case('answer__forecast', messages: [_u(sampleQForecast), _a(sampleRForecast)]),
  _Case('answer__top5', messages: [_u(sampleQTop5), _a(sampleRTop5)]),
  _Case('answer__orders', messages: [_u('Mấy đơn gần nhất là đơn nào?'), _a(sampleROrders)]),
  _Case('answer__stock-mixed', messages: [_u('Còn bao nhiêu sữa?'), _a(sampleRStock)]),
  _Case('answer__two-tables', messages: [_u('Hàng bán chạy tháng này còn đủ bán không?'), _a(sampleRTwoTables)]),
  _Case('answer__empty-table', messages: [_u(sampleQForecast), _a(sampleREmptyTable)]),
  _Case('answer__chat', messages: [_u(sampleQRevenue), _a(sampleRRevenue), _u('Cảm ơn nhé'), _a(sampleRChat)]),
  _Case('answer__too-complex', messages: [_u('So sánh doanh thu, lãi gộp, tồn kho và công nợ của từng nhóm hàng theo từng tuần trong quý này'), _a(sampleRTooComplex)]),
  _Case('answer__remaining-low', messages: [_u(sampleQRevenue), _a(sampleRRevenueLow)]),
  _Case('problem__out-of-scope', messages: [_u('Mai trời mưa không?'), _a(sampleROutOfScope)]),
  _Case('problem__unsupported', messages: [_u(sampleQHowTo), _a(sampleRUnsupported)]),
  _Case('problem__refuse', messages: [_u('Xoá đơn DH-000129 giúp tôi'), _a(sampleRRefuse)]),
  _Case('problem__no-permission', messages: [_u('Lãi gộp tháng này?'), _a(sampleRNoPermission)]),
  _Case('problem__busy', messages: [_u(sampleQRevenue), _a(sampleRBusy)]),
  _Case('problem__slow', messages: [_u(sampleQForecast), _a(sampleRSlow)]),
  _Case('problem__error', messages: [_u(sampleQRevenue), _e(false)]),
  _Case('problem__offline', messages: [_u(sampleQRevenue), _e(true)]),
  _Case('problem__error-earlier', messages: [_u(sampleQRevenue), _e(false), _u(sampleQTop5), _a(sampleRTop5)]),
  _Case('problem__limit', messages: [_u(sampleQRevenue), _a(sampleRRevenueLow), _u(sampleQTop5), _a(sampleRLimit)]),
  _Case(
    'problem__conversation',
    messages: [
      _u(sampleQRevenue),
      _a(sampleRRevenue),
      _u(sampleQForecast),
      _a(sampleRForecast),
      _u('Mai trời mưa không?'),
      _a(sampleROutOfScope),
      _u('Còn bao nhiêu sữa?'),
      _a(sampleRStock),
    ],
  ),
];

const _goldenDir = '../../../goldens/AI/AI-F1';

void main() {
  setUpAll(loadT7F8Fonts);

  for (final device in [('390', const Size(390, 844)), ('1280', const Size(1280, 800))]) {
    final (tag, size) = device;
    final isPhone = tag == '390';

    for (final c in _cases) {
      testWidgets('${c.id}-$tag', (tester) async {
        useInventoryTestSurface(size);
        final AskAssistantCubit cubit = _FixedCubit(_stateOf(c));
        addTearDown(cubit.close);

        final router = GoRouter(
          initialLocation: '/ask',
          routes: [
            GoRoute(path: '/', builder: (_, _) => const Scaffold()),
            GoRoute(
              path: '/ask',
              builder: (_, _) => BlocProvider.value(
                value: cubit,
                child: const AskAssistantPage(),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: VTheme.lightTheme,
            routerConfig: router,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: size,
                disableAnimations: true,
                padding: isPhone
                    ? const EdgeInsets.only(top: 30, bottom: 34)
                    : EdgeInsets.zero,
                viewPadding: isPhone
                    ? const EdgeInsets.only(top: 30, bottom: 34)
                    : EdgeInsets.zero,
              ),
              child: child!,
            ),
          ),
        );
        await tester.pump();
        if (c.slow) {
          await tester.pump(const Duration(seconds: 8));
          await tester.pump();
        }
        if (c.draft.isNotEmpty) {
          final field = find.byType(EditableText);
          await tester.enterText(field, c.draft);
          await tester.pump();
        }
        if (c.focused) {
          await tester.tap(find.byType(EditableText));
          await tester.pump();
        }
        // Cuộn sẵn tới cuối để khớp cách chụp của prototype (kể cả ca dài theo D5).
        final listView = find.byType(ListView);
        if (listView.evaluate().isNotEmpty) {
          final scrollable = tester.state<ScrollableState>(
            find.descendant(of: listView, matching: find.byType(Scrollable)).first,
          );
          if (scrollable.position.hasContentDimensions) {
            scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
            await tester.pump();
          }
        }
        await tester.pump(const Duration(milliseconds: 50));

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$_goldenDir/flutter-${c.id}-$tag.png'),
        );
      });
    }
  }
}
