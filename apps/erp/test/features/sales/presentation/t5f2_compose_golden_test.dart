// T5-F2 Task 5 — ảnh SG-02 Soạn đơn + SG-03 Chọn đơn vị để đối chiếu với prototype
// (apps/erp/test/goldens/T5/T5-F2).
// Cập nhật: cd apps/erp && flutter test test/features/sales/presentation/t5f2_compose_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:erp/features/sales/presentation/widgets/common/sales_toast.dart';
import 'package:erp/features/sales/presentation/widgets/compose/sales_compose_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/compose/sales_compose_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../support/t5f2_sample_compose.dart';

Future<void> _loadExtraFonts() async {
  final rootDir = repoRoot();

  final monoDir = Directory(
    '$rootDir/packages/c45_design_system/assets/fonts/ttf_JetBrainsMono',
  );
  if (monoDir.existsSync()) {
    final loader = FontLoader('packages/c45_design_system/JetBrains Mono');
    for (final f in monoDir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.ttf')) continue;
      final bytes = await f.readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  final configFile = File('$rootDir/.dart_tool/package_config.json');
  final config =
      jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
  final entry = (config['packages'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((p) => p['name'] == 'lucide_icons_flutter');
  final pkgRoot = configFile.uri.resolve(entry['rootUri'] as String);
  final ttf = File.fromUri(
    Uri.parse(
      pkgRoot.toString().endsWith('/') ? '$pkgRoot' : '$pkgRoot/',
    ).resolve('assets/lucide.ttf'),
  );
  final lucideBytes = await ttf.readAsBytes();
  await (FontLoader(
    'packages/lucide_icons_flutter/Lucide',
  )..addFont(Future.value(ByteData.view(lucideBytes.buffer))))
      .load();

  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null) return;
  final matFile = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (matFile.existsSync()) {
    final matBytes = await matFile.readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(matBytes.buffer))))
        .load();
  }
}

Future<void> _pump(WidgetTester tester, {int ticks = 4}) async {
  for (var i = 0; i < ticks; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

SalesComposeState _composeState({
  SalesComposeCustomerVm? customer,
  List<SalesComposeLineVm>? lines,
  String? orderNote,
  SalesComposePricingStatus pricingStatus = SalesComposePricingStatus.ready,
  String? pricingMessage,
}) {
  return SalesComposeLoaded(
    draftId: SalesComposeDraftRef.newDraft,
    customer: customer ?? t5f2CustomerHung,
    lines: lines ?? t5f2FilledLines(),
    orderNote: orderNote,
    pricing: SalesComposePricingSlice(
      status: pricingStatus,
      message: pricingMessage,
      pricedContextVersion: 0, // = contextVersion mặc định → canCheckout đúng
      previewToken:
          pricingStatus == SalesComposePricingStatus.ready ? 'tok-preview' : null,
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadExtraFonts();
  });

  final outDir = '${repoRoot()}/apps/erp/test/goldens/T5/T5-F2';

  Future<void> shoot(
    WidgetTester tester, {
    required String caseName,
    required Size size,
    required SalesComposeState state,
    int? draftCount = 4,
    bool isLoading = false,
    SalesProductSearchFn? searchProducts,
    Future<void> Function(WidgetTester tester, BuildContext ctx)? afterPump,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final useWeb = size.width >= 1024;
    late BuildContext ctx;
    final Widget page = isLoading
        ? (useWeb
            ? SalesComposeLoadingWide(onBack: () {})
            : SalesComposeLoadingNarrow(onBack: () {}))
        : (useWeb
            ? SalesComposeWide(
                state: state,
                draftCount: draftCount,
                onBack: () {},
                onOpenDrafts: () {},
                onSelectCustomer: () {},
                onCreateCustomer: () {},
                onSelectProduct: (_) {},
                onQuantityChanged: (_, _) => null,
                onDiscount: (_) {},
                onDeleteLine: (_) {},
                onChangeUnit: (_) {},
                onStockExceeded: () {},
                onNoteChanged: (_) {},
                onSaveDraft: () {},
                onCheckout: () {},
                searchProducts: searchProducts ?? (_, {limit = 4}) async => t5f2Products,
                resolveBarcode: (_) async => const [],
              )
            : SalesComposeNarrow(
                state: state,
                draftCount: draftCount,
                onBack: () {},
                onOpenDrafts: () {},
                onSelectCustomer: () {},
                onCreateCustomer: () {},
                onSelectProduct: (_) {},
                onQuantityChanged: (_, _) => null,
                onDiscount: (_) {},
                onDeleteLine: (_) {},
                onChangeUnit: (_) {},
                onStockExceeded: () {},
                onNoteChanged: (_) {},
                onSaveDraft: () {},
                onCheckout: () {},
                searchProducts: searchProducts ?? (_, {limit = 4}) async => t5f2Products,
                resolveBarcode: (_) async => const [],
              ));

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: VTheme.lightTheme,
        home: Builder(
          builder: (context) {
            ctx = context;
            return page;
          },
        ),
      ),
    );
    await _pump(tester);
    if (afterPump != null) {
      await afterPump(tester, ctx);
    }

    final fileName = 'flutter-$caseName-${size.width.toInt()}.png';
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$outDir/$fileName'),
    );
  }

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    final w = size.width.toInt();

    testWidgets('compose__new $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__new',
        size: size,
        state: _composeState(customer: t5f2CustomerWalkIn, lines: const []),
      );
    });

    testWidgets('compose__count-loading $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__count-loading',
        size: size,
        draftCount: null,
        state: _composeState(customer: t5f2CustomerWalkIn, lines: const []),
      );
    });

    testWidgets('compose__filled $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__filled',
        size: size,
        state: _composeState(),
      );
    });

    testWidgets('compose__walk-in $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__walk-in',
        size: size,
        state: _composeState(
          customer: t5f2CustomerWalkIn,
          lines: t5f2FilledLines().take(1).toList(),
        ),
      );
    });

    testWidgets('compose__stock $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__stock',
        size: size,
        state: _composeState(lines: t5f2StockLines()),
      );
    });

    testWidgets('compose__many $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__many',
        size: size,
        state: _composeState(lines: t5f2ManyLines()),
      );
    });

    testWidgets('compose__org-refreshing $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__org-refreshing',
        size: size,
        state: _composeState(
          customer: t5f2CustomerOrgNoTax,
          pricingStatus: SalesComposePricingStatus.refreshing,
          pricingMessage: 'Đã đổi khách — đang làm mới giá',
        ),
      );
    });

    testWidgets('compose__note-filled $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__note-filled',
        size: size,
        state: _composeState(orderNote: 'Giao trước 16:00, gọi trước khi tới'),
      );
    });

    testWidgets('compose__note-open $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__note-open',
        size: size,
        state: _composeState(orderNote: 'Giao trước 16:00, gọi trước khi tới'),
        afterPump: (tester, _) async {
          await tester.tap(find.byKey(const Key('btn_compose_order_note')));
          await _pump(tester);
        },
      );
    });

    testWidgets('compose__search-results $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__search-results',
        size: size,
        state: _composeState(),
        searchProducts: (_, {limit = 4}) async => t5f2Products,
        afterPump: (tester, _) async {
          await tester.tap(find.byKey(const Key('input_compose_product_search')));
          await tester.pump(const Duration(milliseconds: 300));
          await _pump(tester);
        },
      );
    });

    testWidgets('compose__search-loading $w', (tester) async {
      final completer = Completer<List<SalesSellableProductVm>>();
      await shoot(
        tester,
        caseName: 'compose__search-loading',
        size: size,
        state: _composeState(),
        searchProducts: (_, {limit = 4}) => completer.future,
        afterPump: (tester, _) async {
          await tester.enterText(
            find.byKey(const Key('input_compose_product_search')),
            'amox',
          );
          await tester.pump(const Duration(milliseconds: 300));
          await _pump(tester, ticks: 2);
        },
      );
    });

    testWidgets('compose__search-empty $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__search-empty',
        size: size,
        state: _composeState(),
        searchProducts: (_, {limit = 4}) async => const [],
        afterPump: (tester, _) async {
          await tester.enterText(
            find.byKey(const Key('input_compose_product_search')),
            'xyz',
          );
          await tester.pump(const Duration(milliseconds: 300));
          await _pump(tester);
        },
      );
    });

    testWidgets('compose__search-error $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__search-error',
        size: size,
        state: _composeState(),
        searchProducts: (_, {limit = 4}) async =>
            throw const SalesExternalOperationException('boom'),
        afterPump: (tester, _) async {
          await tester.enterText(
            find.byKey(const Key('input_compose_product_search')),
            'pate',
          );
          await tester.pump(const Duration(milliseconds: 300));
          await _pump(tester);
        },
      );
    });

    testWidgets('compose__loading $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__loading',
        size: size,
        isLoading: true,
        state: _composeState(),
      );
    });

    testWidgets('compose__toast-saved $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__toast-saved',
        size: size,
        draftCount: 5,
        state: _composeState(customer: t5f2CustomerWalkIn, lines: const []),
        afterPump: (tester, _) async {
          final pageCtx = tester.element(find.byKey(const Key('wgt_sg02_compose_page')));
          showSalesToast(
            pageCtx,
            title: 'Đã lưu đơn nháp.',
            message: '',
            type: VToastType.success,
          );
          await _pump(tester);
        },
      );
    });

    testWidgets('compose__toast-stock $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__toast-stock',
        size: size,
        state: _composeState(),
        afterPump: (tester, _) async {
          final pageCtx = tester.element(find.byKey(const Key('wgt_sg02_compose_page')));
          showSalesToast(
            pageCtx,
            title: 'Số lượng vượt quá tồn khả dụng',
            message: '',
            type: VToastType.warning,
          );
          await _pump(tester);
        },
      );
    });

    testWidgets('compose__toast-blocked $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__toast-blocked',
        size: size,
        state: _composeState(),
        afterPump: (tester, _) async {
          final pageCtx = tester.element(find.byKey(const Key('wgt_sg02_compose_page')));
          showSalesToast(
            pageCtx,
            title: 'Chưa thể thanh toán',
            message: 'Sản phẩm đã ngừng bán. Vui lòng quay lại đơn.',
            type: VToastType.warning,
          );
          await _pump(tester);
        },
      );
    });

    testWidgets('compose__toast-price $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__toast-price',
        size: size,
        state: _composeState(),
        afterPump: (tester, _) async {
          final pageCtx = tester.element(find.byKey(const Key('wgt_sg02_compose_page')));
          showSalesToast(
            pageCtx,
            title: 'Đã lưu và áp dụng giá riêng',
            message: '',
            type: VToastType.success,
          );
          await _pump(tester);
        },
      );
    });

    testWidgets('compose__toast-draft-gone $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__toast-draft-gone',
        size: size,
        state: _composeState(customer: t5f2CustomerWalkIn, lines: const []),
        afterPump: (tester, _) async {
          final pageCtx = tester.element(find.byKey(const Key('wgt_sg02_compose_page')));
          showSalesToast(
            pageCtx,
            title: 'Đơn nháp không còn',
            message:
                'Đơn nháp này đã bị xoá hoặc thay đổi ở nơi khác. Đã chuyển sang đơn mới.',
            type: VToastType.warning,
          );
          await _pump(tester);
        },
      );
    });

    testWidgets('compose-sheet__leave $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose-sheet__leave',
        size: size,
        state: _composeState(),
        afterPump: (tester, _) async {
          final pageCtx = tester.element(find.byKey(const Key('wgt_sg02_compose_page')));
          unawaited(showSalesComposeLeaveSheet(pageCtx));
          await _pump(tester);
        },
      );
    });

    testWidgets('compose-sheet__qty-keypad $w', (tester) async {
      await shoot(
        tester,
        caseName: 'compose-sheet__qty-keypad',
        size: size,
        state: _composeState(),
        afterPump: (tester, _) async {
          if (w >= 1024) {
            await tester.tap(find.byKey(const Key('input_compose_qty_l2')));
            await _pump(tester);
          } else {
            final pageCtx = tester.element(find.byKey(const Key('wgt_sg02_compose_page')));
            unawaited(
              showVNumericKeypadSheet(
                context: pageCtx,
                mode: VNumericKeypadMode.quantity,
                title: 'Nhập số lượng',
                unitLabel: 'Đơn vị: Lon',
                initialRaw: '6',
                allowDecimal: false,
              ),
            );
            await _pump(tester);
          }
        },
      );
    });

    testWidgets('unit__default $w', (tester) async {
      await shoot(
        tester,
        caseName: 'unit__default',
        size: size,
        state: _composeState(),
        afterPump: (tester, _) async {
          final pageCtx = tester.element(find.byKey(const Key('wgt_sg02_compose_page')));
          unawaited(
            SalesProductUnitSheet.show(
              pageCtx,
              product: t5f2Products[3],
              initialUnitId: 'u4',
            ),
          );
          await _pump(tester);
        },
      );
    });

    testWidgets('unit__other $w', (tester) async {
      await shoot(
        tester,
        caseName: 'unit__other',
        size: size,
        state: _composeState(),
        afterPump: (tester, _) async {
          final pageCtx = tester.element(find.byKey(const Key('wgt_sg02_compose_page')));
          unawaited(
            SalesProductUnitSheet.show(
              pageCtx,
              product: t5f2Products[3],
              initialUnitId: 'u4',
            ),
          );
          await _pump(tester);
          await tester.ensureVisible(find.byKey(const Key('action_sg03_unit_u5')));
          await tester.tap(find.byKey(const Key('action_sg03_unit_u5')));
          await _pump(tester);
        },
      );
    });
  }

  testWidgets('compose__swipe 390', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: VTheme.lightTheme,
        home: SalesComposeNarrow(
          state: _composeState(),
          draftCount: 4,
          onBack: () {},
          onOpenDrafts: () {},
          onSelectCustomer: () {},
          onCreateCustomer: () {},
          onSelectProduct: (_) {},
          onQuantityChanged: (_, _) => null,
          onDiscount: (_) {},
          onDeleteLine: (_) {},
          onChangeUnit: (_) {},
          onStockExceeded: () {},
          onNoteChanged: (_) {},
          onSaveDraft: () {},
          onCheckout: () {},
          searchProducts: (_, {limit = 4}) async => t5f2Products,
          resolveBarcode: (_) async => const [],
        ),
      ),
    );
    await _pump(tester);
    await tester.drag(
      find.byKey(const Key('row_compose_line_l2')),
      const Offset(-140, 0),
    );
    await _pump(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('$outDir/flutter-compose__swipe-390.png'),
    );
  });

  for (final w in const [1180.0, 1024.0, 840.0]) {
    testWidgets('compose__filled ${w.toInt()}', (tester) async {
      await shoot(
        tester,
        caseName: 'compose__filled',
        size: Size(w, 800),
        state: _composeState(),
      );
    });
  }
}
