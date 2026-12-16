import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _ProbeChild extends StatefulWidget {
  const _ProbeChild();

  @override
  State<_ProbeChild> createState() => _ProbeChildState();
}

class _ProbeChildState extends State<_ProbeChild> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = PricingSubrouteScope.maybeOf(context)?.isDialog ?? false;
    return Material(
      key: const Key('probe_dialog_box'),
      color: Colors.white,
      child: Column(
        children: [
          Text('isDialog:$isDialog'),
          TextField(
            key: const Key('probe_text_field'),
            controller: _controller,
          ),
        ],
      ),
    );
  }
}

void main() {
  GoRouter buildRouter({String initialLocation = '/'}) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => context.push('/x'),
                child: const Text('OPEN'),
              ),
            ),
          ),
          routes: [
            GoRoute(
              path: 'x',
              pageBuilder: (context, state) => PricingSubroutePage<void>(
                key: state.pageKey,
                maxWidth: 760,
                child: const _ProbeChild(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  testWidgets('wide shows dialog with scrim over whole window', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = buildRouter(initialLocation: '/x');
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(find.text('isDialog:true'), findsOneWidget);
    final boxRect = tester.getRect(find.byKey(const Key('probe_dialog_box')));
    expect(boxRect.width, 760);
    expect(boxRect.center.dx, closeTo(640, 1));

    final scrimFinder = find.byWidgetPredicate(
      (w) =>
          w is ColoredBox &&
          w.color == VColors.neutral900.withValues(alpha: 0.48),
    );
    expect(scrimFinder, findsOneWidget);
    expect(tester.getSize(scrimFinder), const Size(1280, 800));
  });

  testWidgets('narrow is full page', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = buildRouter(initialLocation: '/x');
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(find.text('isDialog:false'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('probe_dialog_box'))),
      const Size(390, 844),
    );
  });

  testWidgets('scrim tap and Esc close', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = buildRouter(initialLocation: '/');
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('probe_dialog_box')), findsOneWidget);

    // Chạm nền mờ góc trái ngoài hộp 760 → đóng
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('probe_dialog_box')), findsNothing);
    expect(find.text('OPEN'), findsOneWidget);

    // Mở lại, nhấn Esc → đóng
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('probe_dialog_box')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('probe_dialog_box')), findsNothing);
  });

  testWidgets('resize keeps child state', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = buildRouter(initialLocation: '/x');
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('probe_text_field')), 'abc');
    await tester.pump();
    expect(find.text('abc'), findsOneWidget);
    expect(find.text('isDialog:true'), findsOneWidget);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();

    expect(find.text('abc'), findsOneWidget);
    expect(find.text('isDialog:false'), findsOneWidget);
  });

  testWidgets('maxHeightFactor caps dialog height', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/x',
      routes: [
        GoRoute(
          path: '/x',
          pageBuilder: (context, state) => PricingSubroutePage<void>(
            key: state.pageKey,
            maxWidth: 640,
            maxHeightFactor: 0.92,
            child: const SizedBox.expand(
              key: Key('tall_box'),
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(const Key('tall_box'))).height,
      // T4-F3 review lần 1: % tính trên lớp phủ đã trừ đệm 16 hai đầu (shell.css:112).
      closeTo((800 - 32) * 0.92, 0.5),
    );
  });

  group('Q31 hideWhenCovered uses secondaryAnimation', () {
    testWidgets('dialog over subroute keeps it visible', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late BuildContext pageCtx;
      final router = GoRouter(
        initialLocation: '/a',
        routes: [
          GoRoute(
            path: '/a',
            pageBuilder: (context, state) => PricingSubroutePage<void>(
              key: state.pageKey,
              maxWidth: 640,
              hideWhenCovered: true,
              child: Builder(
                builder: (ctx) {
                  pageCtx = ctx;
                  return const Material(child: Text('A'));
                },
              ),
            ),
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();

      showDialog<void>(
        context: pageCtx,
        useRootNavigator: true,
        builder: (_) => const AlertDialog(content: Text('POPUP')),
      );
      await tester.pumpAndSettle();

      expect(find.text('POPUP'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
      final vis = tester.widget<Visibility>(find.byType(Visibility).first);
      expect(vis.visible, isTrue);

      Navigator.of(pageCtx, rootNavigator: true).pop();
      await tester.pumpAndSettle();
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('page over subroute hides it', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var initCount = 0;
      final router = GoRouter(
        initialLocation: '/a',
        routes: [
          GoRoute(
            path: '/a',
            pageBuilder: (context, state) => PricingSubroutePage<void>(
              key: state.pageKey,
              maxWidth: 640,
              hideWhenCovered: true,
              child: _CountingChild(
                label: 'A',
                onInit: () => initCount++,
              ),
            ),
            routes: [
              GoRoute(
                path: 'b',
                pageBuilder: (context, state) => PricingSubroutePage<void>(
                  key: state.pageKey,
                  maxWidth: 760,
                  child: const Material(child: Text('B')),
                ),
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();
      expect(initCount, 1);

      router.push('/a/b');
      await tester.pumpAndSettle();
      expect(find.text('B'), findsOneWidget);
      expect(find.text('A'), findsNothing);
      expect(find.text('A', skipOffstage: false), findsOneWidget);
      expect(initCount, 1);

      router.pop();
      await tester.pump();
      // Hiện lại ngay khi route trên bắt đầu đóng (reverse)
      expect(find.text('A'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(initCount, 1);
    });

    testWidgets('narrow ignores hideWhenCovered', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/a',
        routes: [
          GoRoute(
            path: '/a',
            pageBuilder: (context, state) => PricingSubroutePage<void>(
              key: state.pageKey,
              maxWidth: 640,
              hideWhenCovered: true,
              child: const Material(child: Text('A')),
            ),
            routes: [
              GoRoute(
                path: 'b',
                pageBuilder: (context, state) => PricingSubroutePage<void>(
                  key: state.pageKey,
                  maxWidth: 760,
                  child: const Material(child: Text('B')),
                ),
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Visibility), findsNothing);
    });
  });
}

class _CountingChild extends StatefulWidget {
  const _CountingChild({required this.label, required this.onInit});

  final String label;
  final VoidCallback onInit;

  @override
  State<_CountingChild> createState() => _CountingChildState();
}

class _CountingChildState extends State<_CountingChild> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => Material(child: Text(widget.label));
}
