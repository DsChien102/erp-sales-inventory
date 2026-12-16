// T5-F3 Task 6 — ảnh SG-04 (chọn / tạo nhanh khách) + SG-05 (điều chỉnh giá)
// để đối chiếu với prototype (apps/erp/test/goldens/T5/T5-F3).
// Cập nhật: cd apps/erp && flutter test test/features/sales/presentation/t5f3_sheets_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:erp/features/sales/presentation/widgets/compose/sales_compose_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/compose/sales_compose_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../support/t5f2_sample_compose.dart';
import '../support/t5f3_sample_customers.dart';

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

Future<void> _pump(WidgetTester tester, {int ticks = 5}) async {
  for (var i = 0; i < ticks; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

SalesComposeState _composeState({bool walkIn = false}) => SalesComposeLoaded(
      draftId: SalesComposeDraftRef.newDraft,
      customer: walkIn ? t5f2CustomerWalkIn : t5f2CustomerHung,
      lines: t5f2FilledLines(),
      pricing: const SalesComposePricingSlice(
        status: SalesComposePricingStatus.ready,
        pricedContextVersion: 0,
      ),
    );

Widget _backdrop({
  required bool wide,
  required bool walkIn,
  required void Function(BuildContext context) onReady,
}) {
  final state = _composeState(walkIn: walkIn);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: VTheme.lightTheme,
    home: Builder(
      builder: (context) => Stack(
        children: [
          if (wide)
            SalesComposeWide(
              state: state,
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
            )
          else
            SalesComposeNarrow(
              state: state,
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
            ),
          Positioned(
            left: -200,
            top: -200,
            child: TextButton(
              key: const Key('golden_trigger'),
              onPressed: () => onReady(context),
              child: const Text('T'),
            ),
          ),
        ],
      ),
    ),
  );
}

Future<void> _capture(
  WidgetTester tester, {
  required String name,
  required Size size,
  bool walkIn = false,
  required void Function(BuildContext context) open,
  Future<void> Function(WidgetTester tester)? interact,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final wide = size.width >= 1024;
  await tester.pumpWidget(
    _backdrop(wide: wide, walkIn: walkIn, onReady: open),
  );
  await _pump(tester, ticks: 2);
  tester.widget<TextButton>(find.byKey(const Key('golden_trigger'))).onPressed!();
  await _pump(tester, ticks: 6);
  if (interact != null) {
    await interact(tester);
    await _pump(tester, ticks: 6);
  }

  final outPath =
      '${repoRoot()}/apps/erp/test/goldens/T5/T5-F3/flutter-$name-${size.width.toInt()}.png';
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile(outPath),
  );
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadExtraFonts();
  });

  const sizes = [Size(390, 844), Size(1280, 800)];

  for (final size in sizes) {
    final wide = size.width >= 1024;
    final tag = size.width.toInt();

    group('customer ($tag)', () {
      testWidgets('customer__loaded', (tester) async {
        await _capture(
          tester,
          name: 'customer__loaded',
          size: size,
          open: (ctx) => showSalesCustomerSelectSheet(
            ctx,
            searchCustomers: (_) async => t5f3SampleCustomers,
            selectedWalkIn: true,
            onCreateCustomer: () {},
          ),
        );
      });

      testWidgets('customer__selected', (tester) async {
        await _capture(
          tester,
          name: 'customer__selected',
          size: size,
          open: (ctx) => showSalesCustomerSelectSheet(
            ctx,
            searchCustomers: (_) async => t5f3SampleCustomers,
            selectedPartnerId: 'c2',
            selectedWalkIn: false,
            onCreateCustomer: () {},
          ),
        );
      });

      testWidgets('customer__search', (tester) async {
        await _capture(
          tester,
          name: 'customer__search',
          size: size,
          open: (ctx) => showSalesCustomerSelectSheet(
            ctx,
            searchCustomers: (q) async => q.isEmpty
                ? t5f3SampleCustomers
                : t5f3SampleCustomers
                    .where((c) => c.partnerId == 'c1' || c.partnerId == 'c2')
                    .toList(),
            selectedWalkIn: true,
            onCreateCustomer: () {},
          ),
          interact: (tester) async {
            await tester.enterText(
              find.byKey(const Key('input_sg04_customer_search')),
              'an',
            );
            await tester.testTextInput.receiveAction(TextInputAction.search);
          },
        );
      });

      testWidgets('customer__loading', (tester) async {
        final pending = Completer<List<SalesCustomerListItemVm>>();
        await _capture(
          tester,
          name: 'customer__loading',
          size: size,
          open: (ctx) => showSalesCustomerSelectSheet(
            ctx,
            searchCustomers: (_) => pending.future,
            selectedWalkIn: true,
            onCreateCustomer: () {},
          ),
        );
      });

      testWidgets('customer__empty', (tester) async {
        await _capture(
          tester,
          name: 'customer__empty',
          size: size,
          open: (ctx) => showSalesCustomerSelectSheet(
            ctx,
            searchCustomers: (_) async => const [],
            selectedWalkIn: true,
            onCreateCustomer: () {},
          ),
        );
      });

      testWidgets('customer__no-result', (tester) async {
        await _capture(
          tester,
          name: 'customer__no-result',
          size: size,
          open: (ctx) => showSalesCustomerSelectSheet(
            ctx,
            searchCustomers: (q) async =>
                q.isEmpty ? t5f3SampleCustomers : const [],
            selectedWalkIn: true,
            onCreateCustomer: () {},
          ),
          interact: (tester) async {
            await tester.enterText(
              find.byKey(const Key('input_sg04_customer_search')),
              'xyz',
            );
            await tester.testTextInput.receiveAction(TextInputAction.search);
          },
        );
      });

      testWidgets('customer__error', (tester) async {
        await _capture(
          tester,
          name: 'customer__error',
          size: size,
          open: (ctx) => showSalesCustomerSelectSheet(
            ctx,
            searchCustomers: (_) => Future.error(Exception('offline')),
            selectedWalkIn: true,
            onCreateCustomer: () {},
          ),
        );
      });
    });

    group('quick-create ($tag)', () {
      testWidgets('quick-create__empty', (tester) async {
        await _capture(
          tester,
          name: 'quick-create__empty',
          size: size,
          open: (ctx) => SalesCustomerQuickCreateSheet.show(
            ctx,
            checkDuplicate: (_) async => null,
            createCustomer: (_, {required confirmDuplicate}) async =>
                SalesCustomerSelection.walkIn(),
          ),
        );
      });

      testWidgets('quick-create__invalid', (tester) async {
        await _capture(
          tester,
          name: 'quick-create__invalid',
          size: size,
          open: (ctx) => SalesCustomerQuickCreateSheet.show(
            ctx,
            checkDuplicate: (_) async => null,
            createCustomer: (_, {required confirmDuplicate}) async =>
                SalesCustomerSelection.walkIn(),
          ),
          interact: (tester) async {
            await tester.tap(find.byKey(const Key('btn_sg04_quick_create_submit')));
          },
        );
      });

      testWidgets('quick-create__org', (tester) async {
        await _capture(
          tester,
          name: 'quick-create__org',
          size: size,
          open: (ctx) => SalesCustomerQuickCreateSheet.show(
            ctx,
            checkDuplicate: (_) async => null,
            createCustomer: (_, {required confirmDuplicate}) async =>
                SalesCustomerSelection.walkIn(),
          ),
          interact: (tester) async {
            await tester.tap(find.text('Tổ chức'));
            await _pump(tester, ticks: 2);
            if (!wide) {
              await tester.tap(find.byKey(const Key('btn_sg04_quick_more')));
              await _pump(tester, ticks: 3);
            }
            await tester.enterText(
              find.byKey(const Key('input_sg04_quick_name')),
              'Công ty TNHH Thú y Hoà Bình',
            );
            await tester.enterText(
              find.byKey(const Key('input_sg04_quick_phone')),
              '0283 999 1234',
            );
            await tester.enterText(
              find.widgetWithText(TextField, 'Ví dụ: 0101234567'),
              '0315678901',
            );
            await tester.enterText(
              find.widgetWithText(
                TextField,
                'Ví dụ: 123 Đường ABC, Quận XYZ, TP. HCM',
              ),
              '25 Nguyễn Thị Minh Khai, Quận 1, TP. HCM',
            );
            FocusManager.instance.primaryFocus?.unfocus();
          },
        );
      });

      testWidgets('quick-create__submitting', (tester) async {
        final pending = Completer<SalesCustomerListItemVm?>();
        await _capture(
          tester,
          name: 'quick-create__submitting',
          size: size,
          open: (ctx) => SalesCustomerQuickCreateSheet.show(
            ctx,
            checkDuplicate: (_) => pending.future,
            createCustomer: (_, {required confirmDuplicate}) async =>
                SalesCustomerSelection.walkIn(),
          ),
          interact: (tester) async {
            await tester.enterText(
              find.byKey(const Key('input_sg04_quick_name')),
              'Phạm Minh Tuấn',
            );
            await tester.enterText(
              find.byKey(const Key('input_sg04_quick_phone')),
              '0978123456',
            );
            FocusManager.instance.primaryFocus?.unfocus();
            await _pump(tester, ticks: 2);
            await tester.tap(find.byKey(const Key('btn_sg04_quick_create_submit')));
          },
        );
      });

      testWidgets('quick-create__error', (tester) async {
        await _capture(
          tester,
          name: 'quick-create__error',
          size: size,
          open: (ctx) => SalesCustomerQuickCreateSheet.show(
            ctx,
            checkDuplicate: (_) async => null,
            createCustomer: (_, {required confirmDuplicate}) async {
              throw const SalesCustomerOperationException(
                'Không thể kết nối để tạo khách hàng. Vui lòng thử lại.',
              );
            },
          ),
          interact: (tester) async {
            await tester.enterText(
              find.byKey(const Key('input_sg04_quick_name')),
              'Phạm Minh Tuấn',
            );
            await tester.enterText(
              find.byKey(const Key('input_sg04_quick_phone')),
              '0978123456',
            );
            FocusManager.instance.primaryFocus?.unfocus();
            await _pump(tester, ticks: 2);
            await tester.tap(find.byKey(const Key('btn_sg04_quick_create_submit')));
          },
        );
      });

      testWidgets('quick-create__discard', (tester) async {
        await _capture(
          tester,
          name: 'quick-create__discard',
          size: size,
          open: (ctx) => SalesCustomerQuickCreateSheet.show(
            ctx,
            checkDuplicate: (_) async => null,
            createCustomer: (_, {required confirmDuplicate}) async =>
                SalesCustomerSelection.walkIn(),
          ),
          interact: (tester) async {
            await tester.enterText(
              find.byKey(const Key('input_sg04_quick_name')),
              'Phạm Minh Tuấn',
            );
            await tester.enterText(
              find.byKey(const Key('input_sg04_quick_phone')),
              '0978123456',
            );
            FocusManager.instance.primaryFocus?.unfocus();
            await _pump(tester, ticks: 2);
            await tester.tap(find.byKey(const Key('btn_sg04_quick_create_close')));
          },
        );
      });

      testWidgets('quick-create__duplicate', (tester) async {
        await _capture(
          tester,
          name: 'quick-create__duplicate',
          size: size,
          open: (ctx) => SalesCustomerQuickCreateSheet.show(
            ctx,
            checkDuplicate: (_) async => t5f3SampleCustomers[1],
            createCustomer: (_, {required confirmDuplicate}) async =>
                SalesCustomerSelection.walkIn(),
          ),
          interact: (tester) async {
            await tester.enterText(
              find.byKey(const Key('input_sg04_quick_name')),
              'Phạm Minh Tuấn',
            );
            await tester.enterText(
              find.byKey(const Key('input_sg04_quick_phone')),
              '0912345678',
            );
            FocusManager.instance.primaryFocus?.unfocus();
            await _pump(tester, ticks: 2);
            await tester.tap(find.byKey(const Key('btn_sg04_quick_create_submit')));
          },
        );
      });
    });

    group('price ($tag)', () {
      testWidgets('price__default', (tester) async {
        await _capture(
          tester,
          name: 'price__default',
          size: size,
          open: (ctx) => SalesComposePriceAdjustSheet.show(
            ctx,
            line: t5f3PateLine(),
            canSavePrivatePrice: true,
            onSubmit: (_, _) async => false,
          ),
        );
      });

      testWidgets('price__amount', (tester) async {
        await _capture(
          tester,
          name: 'price__amount',
          size: size,
          open: (ctx) => SalesComposePriceAdjustSheet.show(
            ctx,
            line: t5f3PateLine(),
            canSavePrivatePrice: true,
            onSubmit: (_, _) async => false,
          ),
          interact: (tester) async {
            await tester.tap(find.text('Giảm tiền'));
            await _pump(tester, ticks: 2);
            if (wide) {
              await tester.enterText(
                find.byKey(const Key('input_price_adjust_value')),
                '3000',
              );
              FocusManager.instance.primaryFocus?.unfocus();
            } else {
              await tester.tap(find.byKey(const Key('input_price_adjust_value')));
              await _pump(tester, ticks: 4);
              await tester.tap(find.text('3').last);
              await tester.tap(find.text('0').last);
              await tester.tap(find.text('0').last);
              await tester.tap(find.text('0').last);
              await tester.tap(find.text('Lưu'));
            }
          },
        );
      });

      testWidgets('price__percent', (tester) async {
        await _capture(
          tester,
          name: 'price__percent',
          size: size,
          open: (ctx) => SalesComposePriceAdjustSheet.show(
            ctx,
            line: t5f3PateLine(),
            canSavePrivatePrice: true,
            onSubmit: (_, _) async => false,
          ),
          interact: (tester) async {
            await tester.tap(find.text('Giảm %'));
            await _pump(tester, ticks: 2);
            if (wide) {
              await tester.enterText(
                find.byKey(const Key('input_price_adjust_value')),
                '10',
              );
              FocusManager.instance.primaryFocus?.unfocus();
            } else {
              await tester.tap(find.byKey(const Key('input_price_adjust_value')));
              await _pump(tester, ticks: 4);
              await tester.tap(find.text('1').last);
              await tester.tap(find.text('0').last);
              await tester.tap(find.text('Lưu'));
            }
          },
        );
      });

      testWidgets('price__below', (tester) async {
        await _capture(
          tester,
          name: 'price__below',
          size: size,
          open: (ctx) => SalesComposePriceAdjustSheet.show(
            ctx,
            line: t5f3PateLine(),
            canSavePrivatePrice: true,
            onSubmit: (_, _) async => false,
          ),
          interact: (tester) async {
            if (wide) {
              await tester.enterText(
                find.byKey(const Key('input_price_adjust_value')),
                '14000',
              );
              FocusManager.instance.primaryFocus?.unfocus();
            } else {
              await tester.tap(find.byKey(const Key('input_price_adjust_value')));
              await _pump(tester, ticks: 4);
              for (var i = 0; i < 6; i++) {
                await tester.tap(find.text('⌫'));
              }
              await tester.tap(find.text('1').last);
              await tester.tap(find.text('4').last);
              await tester.tap(find.text('0').last);
              await tester.tap(find.text('0').last);
              await tester.tap(find.text('0').last);
              await tester.tap(find.text('Lưu'));
            }
          },
        );
      });

      testWidgets('price__save-private', (tester) async {
        await _capture(
          tester,
          name: 'price__save-private',
          size: size,
          open: (ctx) => SalesComposePriceAdjustSheet.show(
            ctx,
            line: t5f3PateLine(),
            canSavePrivatePrice: true,
            onSubmit: (_, _) async => false,
          ),
          interact: (tester) async {
            if (wide) {
              await tester.enterText(
                find.byKey(const Key('input_price_adjust_value')),
                '15500',
              );
              FocusManager.instance.primaryFocus?.unfocus();
            } else {
              await tester.tap(find.byKey(const Key('input_price_adjust_value')));
              await _pump(tester, ticks: 4);
              for (var i = 0; i < 6; i++) {
                await tester.tap(find.text('⌫'));
              }
              await tester.tap(find.text('1').last);
              await tester.tap(find.text('5').last);
              await tester.tap(find.text('5').last);
              await tester.tap(find.text('0').last);
              await tester.tap(find.text('0').last);
              await tester.tap(find.text('Lưu'));
            }
            await _pump(tester, ticks: 3);
            await tester.tap(find.byKey(const Key('chk_save_private_price')));
          },
        );
      });

      testWidgets('price__walk-in', (tester) async {
        final walkInLine = t5f2Line(
          id: 'l2',
          name: 'Pate cho mèo vị cá ngừ 85g',
          unit: 'Lon',
          price: 18000,
          list: 18000,
          qty: 6,
          stock: 120,
          floor: 15000,
          special: false,
        );
        await _capture(
          tester,
          name: 'price__walk-in',
          size: size,
          walkIn: true,
          open: (ctx) => SalesComposePriceAdjustSheet.show(
            ctx,
            line: walkInLine,
            canSavePrivatePrice: false,
            onSubmit: (_, _) async => false,
          ),
        );
      });

      testWidgets('price__keypad', (tester) async {
        await _capture(
          tester,
          name: 'price__keypad',
          size: size,
          open: (ctx) => SalesComposePriceAdjustSheet.show(
            ctx,
            line: t5f3PateLine(),
            canSavePrivatePrice: true,
            onSubmit: (_, _) async => false,
          ),
          interact: (tester) async {
            await tester.tap(find.byKey(const Key('input_price_adjust_value')));
          },
        );
      });

      testWidgets('price__keypad-percent', (tester) async {
        await _capture(
          tester,
          name: 'price__keypad-percent',
          size: size,
          open: (ctx) => SalesComposePriceAdjustSheet.show(
            ctx,
            line: t5f3PateLine(),
            canSavePrivatePrice: true,
            onSubmit: (_, _) async => false,
          ),
          interact: (tester) async {
            await tester.tap(find.text('Giảm %'));
            await _pump(tester, ticks: 2);
            await tester.tap(find.byKey(const Key('input_price_adjust_value')));
          },
        );
      });

      testWidgets('price__confirm-below', (tester) async {
        await _capture(
          tester,
          name: 'price__confirm-below',
          size: size,
          open: (ctx) => SalesComposePriceAdjustSheet.show(
            ctx,
            line: t5f3PateLine(),
            canSavePrivatePrice: true,
            onSubmit: (sheetCtx, _) =>
                SalesComposePriceAdjustSheet.confirmBelowFloor(sheetCtx),
          ),
          interact: (tester) async {
            await tester.tap(find.byKey(const Key('btn_apply_price_adjust')));
          },
        );
      });

      testWidgets('price__confirm-overwrite', (tester) async {
        await _capture(
          tester,
          name: 'price__confirm-overwrite',
          size: size,
          open: (ctx) => SalesComposePriceAdjustSheet.show(
            ctx,
            line: t5f3PateLine(),
            canSavePrivatePrice: true,
            onSubmit: (sheetCtx, _) =>
                SalesComposePriceAdjustSheet.confirmOverwrite(sheetCtx),
          ),
          interact: (tester) async {
            await tester.tap(find.byKey(const Key('chk_save_private_price')));
            await _pump(tester, ticks: 2);
            await tester.tap(find.byKey(const Key('btn_apply_price_adjust')));
          },
        );
      });
    });
  }

  testWidgets('quick-create__org (1024)', (tester) async {
    await _capture(
      tester,
      name: 'quick-create__org',
      size: const Size(1024, 600),
      open: (ctx) => SalesCustomerQuickCreateSheet.show(
        ctx,
        checkDuplicate: (_) async => null,
        createCustomer: (_, {required confirmDuplicate}) async =>
            SalesCustomerSelection.walkIn(),
      ),
      interact: (tester) async {
        await tester.tap(find.text('Tổ chức'));
        await _pump(tester, ticks: 2);
        await tester.enterText(
          find.byKey(const Key('input_sg04_quick_name')),
          'Công ty TNHH Thú y Hoà Bình',
        );
        await tester.enterText(
          find.byKey(const Key('input_sg04_quick_phone')),
          '0283 999 1234',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Ví dụ: 0101234567'),
          '0315678901',
        );
        await tester.enterText(
          find.widgetWithText(
            TextField,
            'Ví dụ: 123 Đường ABC, Quận XYZ, TP. HCM',
          ),
          '25 Nguyễn Thị Minh Khai, Quận 1, TP. HCM',
        );
        FocusManager.instance.primaryFocus?.unfocus();
      },
    );
  });
}
