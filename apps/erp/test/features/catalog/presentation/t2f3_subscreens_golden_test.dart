// T2-F3 Task 6 — ảnh SP-05…08 để đối chiếu prototype (docs/refactor/plans/T2/img/T2-F3).
// Mỗi ca dựng trang con trong khung thật của ProductSubroutePage (web: nền mờ + hộp thoại giữa;
// iPhone: toàn màn). Không vẽ khu Sản phẩm phía sau (khác prototype, ghi ở Kết quả).
// Cập nhật: flutter test test/features/catalog/presentation/t2f3_subscreens_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/catalog/data/custom_field_repository.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/product_images_maintenance_cubit.dart';
import 'package:erp/features/catalog/logic/product_profile_maintenance_cubit.dart';
import 'package:erp/features/catalog/presentation/models/product_list_item_model.dart';
import 'package:erp/features/catalog/presentation/models/product_readiness_status.dart';
import 'package:erp/features/catalog/presentation/pages/product_custom_field_group_edit_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_images_maintenance_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_note_edit_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_profile_maintenance_page.dart';
import 'package:erp/features/catalog/presentation/routing/product_subroute_page.dart';
import 'package:erp/features/catalog/presentation/widgets/image_picker/product_image_delete_dialog.dart';
import 'package:erp/features/catalog/presentation/widgets/unsaved_changes_confirm_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../receivable/presentation/receivable_test_harness.dart' show loadInterFont, repoRoot;
import '../support/catalog_test_registry.dart';
import '../support/fake_catalog_scenario.dart';

const _name = 'Amoxicillin 500mg';

const _product = ProductListItemModel(
  id: 'p1',
  name: _name,
  tradeName: 'Amoxi-Vet 500',
  sku: 'AMX500',
  barcode: '8936012345678',
  notes: 'Hàng nhập từ NCC Thú y Sài Gòn.',
  version: 1,
  businessStatus: ProductBusinessStatus.active,
  readinessStatus: ProductReadinessStatus.ready,
);

class _CfRepo extends Fake implements CustomFieldRepository {
  _CfRepo({this.fail = false, this.active = true, this.hold = false});

  final bool fail;
  final bool active;
  final bool hold;

  @override
  Future<ProductCustomFieldValuesDto> getProductValues(
    String productId, {
    bool includeInactiveValues = false,
  }) async {
    if (hold) await Completer<void>().future;
    if (fail) throw Exception('boom');
    return ProductCustomFieldValuesDto(
      productId: productId,
      groups: [
        ProductCustomFieldValueGroupDto(
          groupId: 'g1',
          name: 'Thông tin dược',
          sortOrder: 0,
          fields: [
            ProductCustomFieldValueFieldDto(
              fieldId: 'f1',
              groupId: 'g1',
              name: 'Dạng bào chế',
              fieldType: 'singleSelect',
              isRequired: true,
              isActive: active,
              options: const [
                CustomFieldSelectOptionDto(optionId: 'o1', label: 'Viên nén'),
                CustomFieldSelectOptionDto(optionId: 'o2', label: 'Dung dịch'),
              ],
              optionId: 'o1',
            ),
            ProductCustomFieldValueFieldDto(
              fieldId: 'f2',
              groupId: 'g1',
              name: 'Hàm lượng (mg)',
              fieldType: 'number',
              isActive: active,
              numberValue: 500,
            ),
            ProductCustomFieldValueFieldDto(
              fieldId: 'f3',
              groupId: 'g1',
              name: 'Kê đơn',
              fieldType: 'boolean',
              isActive: active,
              booleanValue: true,
            ),
            ProductCustomFieldValueFieldDto(
              fieldId: 'f4',
              groupId: 'g1',
              name: 'Ngày được cấp phép',
              fieldType: 'date',
              isActive: active,
              dateValue: DateTime(2025, 3, 12),
            ),
          ],
        ),
      ],
    );
  }
}

/// Ảnh mẫu: ô màu đặc (prototype dùng ảnh minh hoạ theo hue).
Future<List<String>> _sampleImages(WidgetTester tester, int n) async {
  final dir = Directory.systemTemp.createTempSync('t2f3_img');
  addTearDown(() => dir.deleteSync(recursive: true));
  final paths = <String>[];
  await tester.runAsync(() async {
    for (var i = 0; i < n; i++) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 8, 8),
        Paint()..color = HSLColor.fromAHSL(1, (i * 47 + 32) % 360.0, 0.45, 0.7).toColor(),
      );
      final image = await recorder.endRecording().toImage(8, 8);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('${dir.path}/$i.png')..writeAsBytesSync(data!.buffer.asUint8List());
      paths.add(file.path);
    }
  });
  return paths;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _shoot(
  WidgetTester tester, {
  required String name,
  required int width,
  required Widget page,
  Future<void> Function()? act,
}) async {
  final height = width >= 840 ? 800.0 : 844.0;
  tester.view.physicalSize = Size(width.toDouble(), height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final key = GlobalKey();
  final wide = width >= 840;
  final navKey = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: VTheme.lightTheme,
      navigatorKey: navKey,
      builder: (context, child) => RepaintBoundary(key: key, child: child),
      home: Builder(
        builder: (context) => Scaffold(
          backgroundColor: context.vColors.background,
          body: const SizedBox.expand(),
        ),
      ),
    ),
  );
  navKey.currentState!.push(
    PageRouteBuilder<void>(
      opaque: false,
      pageBuilder: (context, _, _) => _Frame(wide: wide, child: page),
    ),
  );
  await _settle(tester);
  if (act != null) {
    await act();
    await _settle(tester);
  }
  await expectLater(
    find.byKey(key),
    matchesGoldenFile('${repoRoot()}/docs/refactor/plans/T2/img/T2-F3/flutter-$name-$width.png'),
  );
}

/// Khung giống `ProductSubroutePage`: web = nền mờ + hộp thoại giữa; iPhone = toàn màn.
class _Frame extends StatelessWidget {
  const _Frame({required this.wide, required this.child});

  final bool wide;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: wide ? Colors.transparent : context.vColors.background,
        resizeToAvoidBottomInset: false,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (wide) ColoredBox(color: VColors.neutral900.withValues(alpha: 0.48)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: wide ? VSpacing.space4 : 0),
              child: Center(
                child: ConstrainedBox(
                  constraints: wide
                      ? BoxConstraints(maxWidth: 560, maxHeight: size.height * 0.85)
                      : BoxConstraints.tight(size),
                  child: ProductSubrouteScope(isDialog: wide, maxWidth: 560, child: child),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  setUpAll(() async {
    await loadInterFont();
    await _loadIconFont();
  });

  setUp(() async {
    await getIt.reset();
    registerFakeCatalog(getIt, scenario: FakeCatalogScenario.guidedCreateOk);
  });
  tearDown(() async => getIt.reset());

  ProductProfileMaintenanceCubit profileCubit(WidgetTester t) =>
      t.element(find.byKey(const Key('wgt_e07_u01_fr01_01'))).read<ProductProfileMaintenanceCubit>();

  ProductImagesMaintenanceCubit imagesCubit(WidgetTester t) =>
      t.element(find.byKey(const Key('wgt_e07_u01_fr02_01'))).read<ProductImagesMaintenanceCubit>();

  for (final width in [390, 1280]) {
    // ---- Hồ sơ
    for (final state in ['default', 'lot-on', 'locked', 'sku-error', 'name-error', 'saving']) {
      testWidgets('profile__$state-$width', (tester) async {
        final product = state == 'locked'
            ? _product.copyWith(trackingMode: ProductTrackingMode.lot, hasInventoryMovements: true)
            : _product;
        await _shoot(
          tester,
          name: 'profile__$state',
          width: width,
          page: ProductProfileMaintenancePage(product: product),
          act: () async {
            final cubit = profileCubit(tester);
            switch (state) {
              case 'lot-on':
                cubit.trackingModeChanged(ProductTrackingMode.lot);
                cubit.expiryRequiredChanged(true);
              case 'sku-error':
                cubit.skuChanged('PATE85');
                // ignore: invalid_use_of_protected_member
                cubit.emit(
                  cubit.state.copyWith(
                    status: ProductProfileMaintenanceStatus.failure,
                    skuError: 'SKU "PATE85" đã được sử dụng',
                  ),
                );
              case 'name-error':
                cubit.nameChanged('');
                await cubit.submit();
              case 'saving':
                cubit.tradeNameChanged('Amoxi-Vet 500 (hộp 10 vỉ)');
                // ignore: invalid_use_of_protected_member
                cubit.emit(
                  cubit.state.copyWith(status: ProductProfileMaintenanceStatus.submitting),
                );
            }
          },
        );
      });
    }

    // ---- Ảnh
    for (final state in ['default', 'empty', 'uploading', 'max', 'delete-dialog', 'gallery']) {
      testWidgets('images__$state-$width', (tester) async {
        final count = switch (state) {
          'empty' => 0,
          'max' => 8,
          _ => 3,
        };
        final paths = await _sampleImages(tester, count);
        await _shoot(
          tester,
          name: 'images__$state',
          width: width,
          page: ProductImagesMaintenancePage(
            product: _product.copyWith(images: List.filled(state == 'empty' ? 0 : (state == 'max' ? 8 : 3), '')),
            acceptsDrop: true,
          ),
          act: () async {
            final cubit = imagesCubit(tester);
            // ignore: invalid_use_of_protected_member
            cubit.emit(
              cubit.state.copyWith(
                images: [
                  for (var i = 0; i < paths.length; i++)
                    ProductImageStateItem(
                      storageKey: '', // rỗng: hiện ảnh mẫu qua localPath, không gọi Supabase
                      localPath: paths[i],
                      isPrimary: i == 0,
                    ),
                ],
                status: state == 'uploading'
                    ? ProductImagesMaintenanceStatus.uploading
                    : ProductImagesMaintenanceStatus.initial,
              ),
            );
            for (final path in paths) {
              await tester.runAsync(
                () => precacheImage(
                  FileImage(File(path)),
                  tester.element(find.byKey(const Key('wgt_e07_u01_fr02_01'))),
                ),
              );
            }
            // Con trỏ chuột ngoài lưới: ✕ ẩn như prototype (rê chuột mới hiện).
            final mouse = await tester.createGesture(kind: ui.PointerDeviceKind.mouse);
            await mouse.addPointer(location: const Offset(2, 2));
            addTearDown(mouse.removePointer);
            await _settle(tester);
            if (state == 'delete-dialog') {
              unawaited(ProductImageDeleteDialog.show(tester.element(find.byKey(const Key('wgt_e07_u01_fr02_01')))));
            }
          },
        );
      });
    }

    // ---- Ghi chú
    for (final state in ['default', 'empty', 'dirty']) {
      testWidgets('note__$state-$width', (tester) async {
        await _shoot(
          tester,
          name: 'note__$state',
          width: width,
          page: ProductNoteEditPage(
            args: ProductNoteEditRouteArgs(
              product: _product,
              currentNote: state == 'empty' ? '' : 'Hàng nhập từ NCC Thú y Sài Gòn.',
            ),
          ),
          act: () async {
            if (state == 'dirty') {
              await tester.enterText(
                find.byKey(const Key('input_product_note')),
                'Hàng nhập từ NCC Thú y Sài Gòn. Khách hay hỏi tên cũ "Amoxi 500".',
              );
            }
          },
        );
      });
    }

    // ---- Nhóm bổ sung
    for (final state in ['default', 'dirty', 'error', 'loading', 'inactive', 'leave']) {
      testWidgets('custom-fields__$state-$width', (tester) async {
        await getIt.reset();
        getIt.registerSingleton<CustomFieldRepository>(
          _CfRepo(
            fail: state == 'error',
            active: state != 'inactive',
            hold: state == 'loading',
          ),
        );
        await _shoot(
          tester,
          name: 'custom-fields__$state',
          width: width,
          page: const ProductCustomFieldGroupEditPage(
            args: ProductCustomFieldGroupEditRouteArgs(
              productId: 'p1',
              productName: _name,
              groupId: 'g1',
            ),
          ),
          act: () async {
            if (state == 'dirty' || state == 'leave') {
              await tester.enterText(
                find
                    .descendant(
                      of: find.byType(ProductCustomFieldGroupEditPage),
                      matching: find.byType(TextField),
                    )
                    .first,
                '250',
              );
              await tester.pump();
            }
            if (state == 'leave') {
              unawaited(
                UnsavedChangesConfirmSheet.show(
                  tester.element(find.byType(ProductCustomFieldGroupEditPage)),
                ),
              );
            }
          },
        );
      });
    }
  }

  // Bề ngang 900: hộp thoại trên khu có ngăn đè.
  testWidgets('profile__default-900', (tester) async {
    await _shoot(
      tester,
      name: 'profile__default',
      width: 900,
      page: const ProductProfileMaintenancePage(product: _product),
    );
  });
  testWidgets('images__default-900', (tester) async {
    await _shoot(
      tester,
      name: 'images__default',
      width: 900,
      page: ProductImagesMaintenancePage(product: _product, acceptsDrop: true),
    );
  });
  testWidgets('custom-fields__dirty-900', (tester) async {
    await getIt.reset();
    getIt.registerSingleton<CustomFieldRepository>(_CfRepo());
    await _shoot(
      tester,
      name: 'custom-fields__dirty',
      width: 900,
      page: const ProductCustomFieldGroupEditPage(
        args: ProductCustomFieldGroupEditRouteArgs(
          productId: 'p1',
          productName: _name,
          groupId: 'g1',
        ),
      ),
      act: () async {
        await tester.enterText(
          find
              .descendant(
                of: find.byType(ProductCustomFieldGroupEditPage),
                matching: find.byType(TextField),
              )
              .first,
          '250',
        );
      },
    );
  });
}

/// Font icon Lucide của `VIcons` (`loadInterFont` chỉ nạp Inter).
Future<void> _loadIconFont() async {
  final configFile = File('${repoRoot()}/.dart_tool/package_config.json');
  final config = jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
  final entry = (config['packages'] as List).cast<Map<String, dynamic>>().firstWhere(
    (p) => p['name'] == 'lucide_icons_flutter',
  );
  final root = configFile.uri.resolve(entry['rootUri'] as String);
  final ttf = File.fromUri(
    Uri.parse(root.toString().endsWith('/') ? '$root' : '$root/').resolve('assets/lucide.ttf'),
  );
  final bytes = await ttf.readAsBytes();
  await (FontLoader('packages/lucide_icons_flutter/Lucide')
        ..addFont(Future.value(ByteData.view(bytes.buffer))))
      .load();
}
