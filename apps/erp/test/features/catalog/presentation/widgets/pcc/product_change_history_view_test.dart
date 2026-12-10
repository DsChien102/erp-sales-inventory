import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/logic/product_change_history_state.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_change_history_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:erp/features/catalog/data/models.dart';

void main() {
  Widget buildList(List<ProductChangeHistoryEntryDto> entries, {bool compact = true}) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: ProductChangeHistoryView(
          state: ProductChangeHistoryState(
            status: ProductChangeHistoryStatus.success,
            items: entries,
            hasReachedMax: true,
          ),
          controller: ScrollController(),
          onRetry: () {},
          compact: compact,
        ),
      ),
    );
  }

  Widget buildSubject(ProductChangeHistoryEntryDto entry) => buildList([entry]);

  ProductChangeHistoryEntryDto plain({
    ProductChangeHistoryAction type = ProductChangeHistoryAction.profileUpdated,
    String? before,
    String? after,
  }) => ProductChangeHistoryEntryDto(
    id: 'h-plain',
    occurredAt: DateTime.utc(2026, 11, 20, 8, 42),
    actorDisplayName: 'Lan Anh',
    changeType: type,
    summary: '',
    valueBefore: before,
    valueAfter: after,
  );

  final band = ProductChangeHistoryEntryDto(
    id: 'h-band',
    occurredAt: DateTime.utc(2026, 11, 20, 8, 42),
    actorDisplayName: 'Lan Anh',
    changeType: ProductChangeHistoryAction.priceBandUpdated,
    summary: 'x',
    priceBandChange: const ProductPriceBandHistoryChangeDto(
      productUnitId: 'u',
      unitName: 'hộp',
      currency: 'VND',
      trigger: ProductPriceBandHistoryTrigger.direct,
      before: ProductPriceBandHistorySnapshotDto(
        sourceType: PriceBandSourceType.manual,
        listPrice: 1,
      ),
      after: ProductPriceBandHistorySnapshotDto(
        sourceType: PriceBandSourceType.manual,
        listPrice: 2,
      ),
    ),
  );

  testWidgets('narrow groups by day with time and actor', (tester) async {
    await tester.pumpWidget(buildList([band, plain()]));

    expect(find.text('20/11/2026'), findsOneWidget);
    expect(find.text('15:42'), findsNWidgets(2));
    expect(find.text('Cập nhật khung giá — hộp'), findsOneWidget);
    expect(find.text('Cách tính'), findsOneWidget);
    expect(find.text('Nguyên nhân: Thao tác trực tiếp'), findsOneWidget);
    expect(find.text('bởi Lan Anh'), findsNWidgets(2));
  });

  testWidgets('wide table columns', (tester) async {
    tester.view.physicalSize = const Size(880, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildList([plain()], compact: false));

    for (final head in ['Thời gian', 'Thay đổi', 'Chi tiết', 'Người làm']) {
      expect(find.text(head), findsOneWidget);
    }
    expect(find.text('2026-11-20 15:42'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Lan Anh'), findsOneWidget);
  });

  testWidgets('status values in words', (tester) async {
    await tester.pumpWidget(
      buildList([
        plain(
          type: ProductChangeHistoryAction.reactivated,
          before: 'inactive',
          after: 'active',
        ),
      ]),
    );

    expect(find.text('Ngừng kinh doanh — Đang kinh doanh'), findsOneWidget);
  });

  testWidgets('shows price-band update before and after without ratios', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(
        ProductChangeHistoryEntryDto(
          id: 'history-update',
          occurredAt: DateTime.utc(2026, 7, 15, 10),
          actorDisplayName: 'Nguyễn Văn A',
          changeType: ProductChangeHistoryAction.priceBandUpdated,
          summary: 'Cập nhật khung giá — Lọ',
          changeCategory: ProductChangeCategory.pricing,
          priceBandChange: const ProductPriceBandHistoryChangeDto(
            productUnitId: 'unit-lo',
            unitName: 'Lọ',
            currency: 'VND',
            trigger: ProductPriceBandHistoryTrigger.direct,
            before: ProductPriceBandHistorySnapshotDto(
              sourceType: PriceBandSourceType.ruleBased,
              listPrice: 52500,
              floorPrice: 52000,
            ),
            after: ProductPriceBandHistorySnapshotDto(
              sourceType: PriceBandSourceType.manual,
              listPrice: 55000,
              floorPrice: 53000,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Cập nhật khung giá — Lọ'), findsOneWidget);
    expect(
      find.text('Theo khung giá cửa hàng → Nhập thủ công'),
      findsOneWidget,
    );
    expect(find.text('52.500 đ → 55.000 đ'), findsOneWidget);
    expect(find.text('52.000 đ → 53.000 đ'), findsOneWidget);
    expect(find.text('Nguyên nhân: Thao tác trực tiếp'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
  });

  testWidgets('shows price-band creation with an empty before snapshot', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(
        ProductChangeHistoryEntryDto(
          id: 'history-create',
          occurredAt: DateTime.utc(2026, 7, 15, 9),
          actorDisplayName: 'Nguyễn Văn A',
          changeType: ProductChangeHistoryAction.priceBandUpdated,
          summary: 'Tạo khung giá — Lọ',
          changeCategory: ProductChangeCategory.pricing,
          priceBandChange: const ProductPriceBandHistoryChangeDto(
            productUnitId: 'unit-lo',
            unitName: 'Lọ',
            currency: 'VND',
            trigger: ProductPriceBandHistoryTrigger.direct,
            after: ProductPriceBandHistorySnapshotDto(
              sourceType: PriceBandSourceType.manual,
              listPrice: 55000,
              floorPrice: 53000,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Tạo khung giá — Lọ'), findsOneWidget);
    expect(find.text('Chưa có khung giá → Nhập thủ công'), findsOneWidget);
    expect(find.text('— → 55.000 đ'), findsOneWidget);
    expect(find.text('— → 53.000 đ'), findsOneWidget);
  });

  testWidgets('shows missing floor prices as dashes', (tester) async {
    await tester.pumpWidget(
      buildSubject(
        ProductChangeHistoryEntryDto(
          id: 'history-null-floor',
          occurredAt: DateTime.utc(2026, 7, 15, 8),
          actorDisplayName: 'Hệ thống',
          changeType: ProductChangeHistoryAction.priceBandUpdated,
          summary: 'Cập nhật khung giá — Hộp',
          changeCategory: ProductChangeCategory.pricing,
          source: 'system',
          priceBandChange: const ProductPriceBandHistoryChangeDto(
            productUnitId: 'unit-hop',
            unitName: 'Hộp',
            currency: 'VND',
            trigger: ProductPriceBandHistoryTrigger.basePriceChanged,
            before: ProductPriceBandHistorySnapshotDto(
              sourceType: PriceBandSourceType.customConfig,
              listPrice: 100000,
            ),
            after: ProductPriceBandHistorySnapshotDto(
              sourceType: PriceBandSourceType.customConfig,
              listPrice: 110000,
            ),
          ),
        ),
      ),
    );

    expect(find.text('— → —'), findsOneWidget);
    expect(
      find.text('Nguyên nhân: Tự động do Giá cơ sở thay đổi'),
      findsOneWidget,
    );
  });

  testWidgets('masked pricing history does not reveal structured values', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(
        ProductChangeHistoryEntryDto(
          id: 'history-masked',
          occurredAt: DateTime.utc(2026, 7, 15, 7),
          actorDisplayName: 'Nguyễn Văn A',
          changeType: ProductChangeHistoryAction.priceBandUpdated,
          summary: 'Thay đổi giá (ẩn)',
          changeCategory: ProductChangeCategory.pricing,
          isSensitiveMasked: true,
          priceBandChange: const ProductPriceBandHistoryChangeDto(
            productUnitId: 'unit-lo',
            unitName: 'Lọ',
            currency: 'VND',
            trigger: ProductPriceBandHistoryTrigger.direct,
            after: ProductPriceBandHistorySnapshotDto(
              sourceType: PriceBandSourceType.manual,
              listPrice: 55000,
              floorPrice: 53000,
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('55.000'), findsNothing);
    expect(find.textContaining('Nhập thủ công'), findsNothing);
    expect(find.textContaining('Thao tác trực tiếp'), findsNothing);
  });
}
