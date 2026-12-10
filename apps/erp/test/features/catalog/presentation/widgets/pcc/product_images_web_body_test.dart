// T2-F3 Task 4 — thân hộp thoại Ảnh (web): vùng thả + lưới 4 cột.
import 'package:c45_design_system/design_system.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:erp/features/catalog/logic/product_images_maintenance_cubit.dart';
import 'package:erp/features/catalog/presentation/widgets/catalog_storage_image.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_images_web_body.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ProductImagesMaintenanceState _state(
  int n, {
  ProductImagesMaintenanceStatus status = ProductImagesMaintenanceStatus.initial,
}) => ProductImagesMaintenanceState(
  status: status,
  images: [
    for (var i = 0; i < n; i++)
      ProductImageStateItem(storageKey: 'key-$i', isPrimary: i == 0),
  ],
);

class _Calls {
  int pick = 0;
  int preview = 0;
  int? primary;
  int? removed;
}

Future<_Calls> _pump(
  WidgetTester tester,
  ProductImagesMaintenanceState state, {
  bool acceptsDrop = true,
}) async {
  final calls = _Calls();
  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 512,
            child: SingleChildScrollView(
              child: ProductImagesWebBody(
                state: state,
                acceptsDrop: acceptsDrop,
                onPick: () => calls.pick++,
                onDrop: (_) {},
                onSetPrimary: (i) => calls.primary = i,
                onRemove: (i) => calls.removed = i,
                onPreview: () => calls.preview++,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return calls;
}

Finder get _xFinder => find.bySemanticsLabel('Xóa ảnh');

double _xOpacity(WidgetTester tester, int index) {
  final opacity = find.ancestor(of: _xFinder.at(index), matching: find.byType(AnimatedOpacity));
  return tester.widget<AnimatedOpacity>(opacity.first).opacity;
}

void main() {
  testWidgets('drop zone and grid of 4', (tester) async {
    await _pump(tester, _state(3));

    expect(find.text('Kéo thả ảnh vào đây'), findsOneWidget);
    expect(find.text('Tối đa 8 ảnh cho mỗi sản phẩm.'), findsOneWidget);
    expect(find.text('Chọn ảnh từ máy'), findsOneWidget);
    expect(find.byType(DropTarget), findsOneWidget);
    final tiles = find.byType(MouseRegion).evaluate().length;
    expect(tiles, greaterThanOrEqualTo(3));
    final grid = tester.getSize(find.byType(GridView));
    expect(grid.width, 512);
  });

  testWidgets('cover tag', (tester) async {
    await _pump(tester, _state(2));
    expect(find.text('Mặc định'), findsOneWidget);
  });

  testWidgets('full disables drop', (tester) async {
    final calls = await _pump(tester, _state(8));
    expect(find.text('Đã đạt tối đa 8 ảnh. '), findsNothing); // nằm trong RichText
    expect(find.textContaining('Đã đạt tối đa 8 ảnh.', findRichText: true), findsOneWidget);
    expect(find.textContaining('Xóa bớt ảnh nếu muốn thêm ảnh mới.', findRichText: true), findsOneWidget);
    final button = tester.widget<VButton>(find.widgetWithText(VButton, 'Chọn ảnh từ máy'));
    expect(button.onPressed, isNull);
    await tester.tap(find.text('Chọn ảnh từ máy'), warnIfMissed: false);
    expect(calls.pick, 0);
    expect(
      find.byWidgetPredicate((w) => w is Opacity && w.opacity == VOpacity.disabled),
      findsWidgets,
    );
  });

  testWidgets('uploading tile', (tester) async {
    await _pump(tester, _state(2, status: ProductImagesMaintenanceStatus.uploading));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<VButton>(find.widgetWithText(VButton, 'Chọn ảnh từ máy'));
    expect(button.onPressed, isNull);
  });

  testWidgets('no drop target without acceptsDrop', (tester) async {
    final calls = await _pump(tester, _state(1), acceptsDrop: false);
    expect(find.byType(DropTarget), findsNothing);
    expect(find.text('Thêm ảnh từ máy'), findsOneWidget);
    await tester.tap(find.widgetWithText(VButton, 'Thêm ảnh'));
    expect(calls.pick, 1);
  });

  testWidgets('x_visible_without_mouse', (tester) async {
    await _pump(tester, _state(2));
    // Test binding không có chuột: ✕ hiện ở mọi ô.
    expect(_xFinder, findsNWidgets(2));
    expect(_xOpacity(tester, 0), 1);
    expect(_xOpacity(tester, 1), 1);
  });

  testWidgets('x on hover', (tester) async {
    final calls = await _pump(tester, _state(2));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 1));
    addTearDown(mouse.removePointer);
    await tester.pump();

    expect(_xOpacity(tester, 0), 0);
    expect(_xOpacity(tester, 1), 0);

    await mouse.moveTo(tester.getCenter(_tileFinder.first));
    await tester.pumpAndSettle();
    expect(_xOpacity(tester, 0), 1);
    expect(_xOpacity(tester, 1), 0);

    await tester.tap(_xFinder.first);
    expect(calls.removed, 0);
  });

  testWidgets('tap tile sets primary', (tester) async {
    final calls = await _pump(tester, _state(3));
    await tester.tap(_tileFinder.at(1), warnIfMissed: false);
    expect(calls.primary, 1);
  });

  testWidgets('preview link', (tester) async {
    final calls = await _pump(tester, _state(1));
    await tester.tap(find.text('Xem trước ảnh'));
    expect(calls.preview, 1);

    await _pump(tester, _state(0));
    expect(find.text('Xem trước ảnh'), findsNothing);
  });

  testWidgets('empty', (tester) async {
    await _pump(tester, _state(0));
    expect(find.byType(GridView), findsNothing);
    expect(find.text('Kéo thả ảnh vào đây'), findsOneWidget);
    expect(find.text('Chạm vào ảnh để đặt làm ảnh mặc định. Tối đa 8 ảnh.'), findsOneWidget);
  });
}

Finder get _tileFinder => find.descendant(
  of: find.byType(GridView),
  matching: find.byType(CatalogStorageImage),
);
