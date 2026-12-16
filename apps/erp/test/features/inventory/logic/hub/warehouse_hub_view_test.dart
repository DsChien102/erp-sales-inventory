import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_hub_view.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final activeSummary = WarehouseHubSummary(
    activated: true,
    warehouseName: 'Kho chính',
    productCount: 8,
    asOf: DateTime(2026, 12, 1, 9, 41),
    problems: const WarehouseAttention(
      count: 4,
      text: '1 hết hàng · 2 tồn thấp · 1 có lô hết hạn · 1 có lô cận hạn',
    ),
    openStocktakes: 2,
    programsReached: 1,
    costPeriodToClose: DateTime(2026, 11, 1),
    costRunsPending: 1,
    costRunsTodo: 1,
  );

  const notActivatedSummary = WarehouseHubSummary(
    activated: false,
    warehouseName: 'Kho chính',
    productCount: 0,
  );

  test('warehouseUsesWebLayout breakpoint at 1024', () {
    expect(warehouseUsesWebLayout(const Size(1024, 800)), isTrue);
    expect(warehouseUsesWebLayout(const Size(1280, 800)), isTrue);
    expect(warehouseUsesWebLayout(const Size(1023, 800)), isFalse);
    expect(warehouseUsesWebLayout(const Size(900, 800)), isFalse);
    expect(warehouseUsesWebLayout(const Size(390, 844)), isFalse);
  });

  test('tab_counts', () {
    expect(warehouseTabCount('stock', activeSummary), 4);
    expect(warehouseTabCount('receipts', activeSummary), 0);
    expect(warehouseTabCount('stocktakes', activeSummary), 2);
    expect(warehouseTabCount('valuation', activeSummary), 2);
    expect(warehouseTabCount('reports', activeSummary), 0);
    expect(warehouseTabCount('policy', activeSummary), 0);
  });

  test('tab_count_matches_tasks', () {
    const s = WarehouseHubSummary(
      activated: true,
      programsReached: 2,
      costRunsTodo: 2,
    );
    expect(warehouseTabCount('valuation', s), 4);
    expect(warehouseTabCount('valuation', activeSummary), 2);
  });

  test('tab_counts_not_activated_zero', () {
    for (final tab in [
      'stock',
      'receipts',
      'stocktakes',
      'valuation',
      'reports',
      'policy',
    ]) {
      expect(warehouseTabCount(tab, notActivatedSummary), 0);
    }
  });

  test('head_subtitle', () {
    expect(
      warehouseHeadSubtitle(activeSummary),
      'Kho chính · 8 sản phẩm · Dữ liệu đến 09:41, 01/12/2026',
    );
  });

  test('head_subtitle_not_activated', () {
    expect(
      warehouseHeadSubtitle(notActivatedSummary),
      'Kho chính · Chưa có biến động',
    );
  });

  test('head_subtitle_missing_optional_fields', () {
    const oldServer = WarehouseHubSummary(
      activated: true,
      warehouseName: 'Kho chính',
    );
    expect(warehouseHeadSubtitle(oldServer), 'Kho chính');
  });

  test('tile_subtitles', () {
    expect(
      warehouseHubTileSubtitle('stock', activeSummary),
      '8 sản phẩm · 4 cần chú ý',
    );
    expect(
      warehouseHubTileSubtitle('stock', notActivatedSummary),
      'Chưa có hàng trong kho',
    );
    expect(
      warehouseHubTileSubtitle('stocktakes', activeSummary),
      '2 phiên đang dở',
    );
    expect(
      warehouseHubTileSubtitle('valuation', activeSummary),
      '1 chương trình đạt mốc · 1 lần tính chờ công bố',
    );
    const onlyPrograms = WarehouseHubSummary(
      activated: true,
      programsReached: 1,
      costRunsPending: 0,
    );
    expect(
      warehouseHubTileSubtitle('valuation', onlyPrograms),
      '1 chương trình đạt mốc',
    );
    expect(
      warehouseHubTileSubtitle('reports', activeSummary),
      'Thẻ kho, biến động, lãi gộp, nhập hàng theo NCC',
    );
    expect(
      warehouseHubTileSubtitle('policy', activeSummary),
      'Ngưỡng tồn và số ngày cận hạn',
    );
  });
}
