import 'dart:typed_data';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:erp/features/catalog/logic/product_images_maintenance_cubit.dart';
import 'package:erp/features/catalog/presentation/widgets/image_picker/product_image_add_sheet.dart';
import 'package:erp/features/catalog/presentation/widgets/image_picker/product_image_grid_item.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 1x1 transparent PNG
  final png1x1 = Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
    0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
    0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
  ]);

  Widget wrap(Widget child) => MaterialApp(
        home: Scaffold(body: child),
      );

  testWidgets('hẹp: CupertinoActionSheet 3 dòng + Hủy, không dòng phụ', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => ProductImageAddSheet.show(context),
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoActionSheet), findsOneWidget);
    expect(find.text('Thêm ảnh sản phẩm'), findsOneWidget);
    expect(find.text('Chụp ảnh'), findsOneWidget);
    expect(find.text('Chọn từ thư viện'), findsOneWidget);
    expect(find.text('Chọn tệp'), findsOneWidget);
    expect(find.text('Hủy'), findsOneWidget);
    expect(find.text('Dùng camera của thiết bị'), findsNothing);
  });

  testWidgets('hẹp: chạm Chọn tệp trả Pick(file)', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    ProductImageAddChoice? result;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await ProductImageAddSheet.show(context);
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn tệp'));
    await tester.pumpAndSettle();

    expect(result, isA<ProductImageAddPick>());
    expect((result! as ProductImageAddPick).source, ProductImageSource.file);
  });

  testWidgets('rộng: hộp thoại "Kéo thả ảnh vào đây", Chọn ảnh từ máy → Pick(gallery)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    ProductImageAddChoice? result;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await ProductImageAddSheet.show(context, acceptsDrop: true);
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Kéo thả ảnh vào đây'), findsOneWidget);
    expect(find.byType(DropTarget), findsOneWidget);
    await tester.tap(find.text('Chọn ảnh từ máy'));
    await tester.pumpAndSettle();

    expect(result, isA<ProductImageAddPick>());
    expect((result! as ProductImageAddPick).source, ProductImageSource.gallery);
  });

  testWidgets('rộng: Chụp ảnh bằng camera → Pick(camera); Hủy → null', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    ProductImageAddChoice? result;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await ProductImageAddSheet.show(context, acceptsDrop: true);
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chụp ảnh bằng camera'));
    await tester.pumpAndSettle();
    expect((result! as ProductImageAddPick).source, ProductImageSource.camera);

    result = const ProductImageAddPick(ProductImageSource.camera);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('rộng không acceptsDrop: "Thêm ảnh từ máy", không DropTarget', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => ProductImageAddSheet.show(context, acceptsDrop: false),
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Thêm ảnh từ máy'), findsOneWidget);
    expect(find.byType(DropTarget), findsNothing);
  });

  testWidgets('ô ảnh có previewBytes vẽ Image.memory (Q27)', (tester) async {
    await tester.pumpWidget(
      wrap(
        SizedBox(
          width: 100,
          height: 100,
          child: ProductImageGridItem(
            localPath: 'blob:http://localhost/abc',
            previewBytes: png1x1,
            isUploading: true,
            onSetPrimary: () {},
            onRemove: () {},
          ),
        ),
      ),
    );

    expect(find.byType(Image), findsOneWidget);
    final img = tester.widget<Image>(find.byType(Image));
    expect(img.image, isA<MemoryImage>());
  });
}
