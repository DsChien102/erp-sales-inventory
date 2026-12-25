import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/product_control_center_view.dart';
import 'package:flutter_test/flutter_test.dart';

ProductControlCenterDto _pcc({
  String? sku = 'AMX500',
  String? barcode = '8936012345678',
  String? baseUnit = 'hộp',
  int images = 3,
  String? note = 'Giữ nơi mát',
  int? stock = 24,
  double? basePrice = 80000,
  ProductPriceBandCardDto band = const ProductPriceBandCardDto(
    listAfterVat: 125000,
    floorAfterVat: 110000,
    unitName: 'hộp',
    sourceType: PriceBandSourceType.ruleBased,
    storePriceRuleName: 'Khung giá mặc định',
  ),
  List<ProductChangeHistoryEntryDto> history = const [],
}) {
  return ProductControlCenterDto(
    profile: ProductProfileSummaryDto(
      productId: 'p1',
      name: 'Amoxicillin 500mg',
      sku: sku,
      barcode: barcode,
      businessStatus: ProductBusinessStatus.active,
      images: [for (var i = 0; i < images; i++) 'img$i'],
      note: note,
    ),
    units: ProductUnitsCardDto(
      baseUnitName: baseUnit,
      isMissing: baseUnit == null,
      missingMessage: baseUnit == null ? 'Thiếu đơn vị cơ sở' : null,
    ),
    stock: ProductStockCardDto(
      mode: StockMode.advanced,
      source: StockDataSource.inventoryModule,
      sourceLabel: 'Tồn kho từ module Kho',
      quantity: stock,
      unitName: baseUnit,
      isOutOfStock: stock == 0,
    ),
    basePrice: ProductBasePriceCardDto(
      mode: BasePriceMode.manual,
      sourceLabel: 'Nhập thủ công',
      amount: basePrice,
      isMissing: basePrice == null,
      missingMessage: basePrice == null ? 'Thiếu Giá cơ sở định giá' : null,
    ),
    priceBand: band,
    readinessSummary: const ReadinessSummaryDto(status: ReadinessStatus.readyToSell),
    changeHistoryPreview: history,
  );
}

final _history = [
  ProductChangeHistoryEntryDto(
    id: 'h1',
    occurredAt: DateTime.utc(2026, 11, 20, 8, 42),
    actorDisplayName: 'Lan Anh',
    changeType: ProductChangeHistoryAction.priceBandUpdated,
    summary: 'set_product_unit_price_band',
  ),
];

CustomFieldGroupCardDto _group({bool missing = true}) => CustomFieldGroupCardDto(
  groupId: 'g1',
  name: 'Thông tin dược',
  hasRequiredMissing: missing,
  fields: const [
    CustomFieldCardFieldDto(fieldId: 'a', name: 'A', fieldType: 'text', displayValue: 'x'),
    CustomFieldCardFieldDto(fieldId: 'b', name: 'B', fieldType: 'text'),
    CustomFieldCardFieldDto(fieldId: 'c', name: 'C', fieldType: 'text', displayValue: ''),
    CustomFieldCardFieldDto(fieldId: 'd', name: 'D', fieldType: 'text'),
  ],
);

ReadinessSummaryDto _summary(List<String> codes) => ReadinessSummaryDto(
  status: ReadinessStatus.incomplete,
  blockers: [for (final c in codes) ReadinessBlockerDto(code: c, message: c)],
);

void main() {
  test('badge', () {
    expect(
      productStatusBadge(loaded: false, status: ProductBusinessStatus.active, ready: true),
      isNull,
    );
    expect(
      productStatusBadge(loaded: true, status: ProductBusinessStatus.inactive, ready: true),
      (label: 'Ngừng KD', tone: VComponentTone.neutral),
    );
    expect(
      productStatusBadge(loaded: true, status: ProductBusinessStatus.active, ready: true),
      (label: 'Sẵn sàng bán', tone: VComponentTone.success),
    );
    expect(
      productStatusBadge(loaded: true, status: ProductBusinessStatus.active, ready: false),
      (label: 'Thiếu dữ liệu', tone: VComponentTone.danger),
    );
  });

  test('required blocker count excludes image', () {
    expect(productRequiredBlockerCount(_summary(['missing_image'])), 0);
    expect(
      productRequiredBlockerCount(
        _summary(['missing_image', 'missing_price', 'missing_price_band']),
      ),
      2,
    );
  });

  test('danger subtitle', () {
    expect(
      productDangerSubtitle(ProductBusinessStatus.active),
      'Ngừng kinh doanh · Xoá sản phẩm',
    );
    expect(
      productDangerSubtitle(ProductBusinessStatus.inactive),
      'Kinh doanh lại · Xoá sản phẩm',
    );
  });

  test('head texts', () {
    final pcc = _pcc();
    expect(productListPriceText(pcc.priceBand), 'Giá niêm yết: 125,000 đ');
    expect(
      productListPriceText(const ProductPriceBandCardDto(isMissing: true)),
      'Giá niêm yết: --',
    );
    expect(productProfileStockText(pcc.stock), 'Tồn (hộp): 24');
    expect(productProfileStockText(_pcc(stock: 0).stock), 'Tồn (hộp): 0 (Hết hàng)');
    expect(productProfileStockText(_pcc(baseUnit: null).stock), 'Tồn (cơ sở): 24');
  });

  test('narrow row values', () {
    ProductRowValue v(ProductControlCenterDto p, ProductPccRow r) => productNarrowRowValue(p, r);
    final pcc = _pcc(history: _history);

    expect(v(pcc, ProductPccRow.profile), (value: 'AMX500', sub: null, missing: false));
    expect(
      v(_pcc(sku: null), ProductPccRow.profile),
      (value: 'Chưa có mã SKU', sub: null, missing: true),
    );
    expect(v(pcc, ProductPccRow.images).value, '3 ảnh');
    expect(v(pcc, ProductPccRow.units).value, 'hộp');
    expect(v(_pcc(baseUnit: null), ProductPccRow.units), (value: 'Thiếu', sub: null, missing: true));
    expect(v(pcc, ProductPccRow.note).value, 'Đã điền');
    expect(v(_pcc(note: ''), ProductPccRow.note).value, 'Chưa có');
    expect(v(pcc, ProductPccRow.basePrice).value, '80,000 đ');
    expect(v(_pcc(basePrice: null), ProductPccRow.basePrice).missing, isTrue);
    expect(
      v(pcc, ProductPccRow.priceBand),
      (value: '125,000 đ', sub: 'Sàn 110,000 đ · Khung giá mặc định', missing: false),
    );
    expect(
      v(
        _pcc(
          band: const ProductPriceBandCardDto(
            listAfterVat: 125000,
            floorAfterVat: 110000,
            isCustomOverride: true,
          ),
        ),
        ProductPccRow.priceBand,
      ).sub,
      'Sàn 110,000 đ · Giá riêng',
    );
    expect(
      v(
        _pcc(band: const ProductPriceBandCardDto(isPendingCalculation: true)),
        ProductPccRow.priceBand,
      ),
      (value: 'Chờ giá cơ sở', sub: 'Đã cấu hình', missing: false),
    );
    expect(
      v(_pcc(band: const ProductPriceBandCardDto(isMissing: true)), ProductPccRow.priceBand),
      (value: 'Thiếu', sub: null, missing: true),
    );
    expect(v(pcc, ProductPccRow.stock).value, '24 hộp');
    expect(v(_pcc(), ProductPccRow.history), (value: 'Chưa có', sub: null, missing: false));
    expect(
      v(pcc, ProductPccRow.history),
      (value: '20/11', sub: 'Cập nhật khung giá', missing: false),
    );
  });

  test('group value', () {
    expect(
      productNarrowGroupValue(_group()),
      (value: '1/4', sub: 'Thiếu thông tin bắt buộc', missing: true),
    );
    expect(productNarrowGroupValue(_group(missing: false)).sub, isNull);
    expect(productGroupFilledText(_group()), '1/4 trường đã điền');
  });

  test('web row subtitles keep current copy', () {
    String s(ProductControlCenterDto p, ProductPccRow r) => productWebRowSubtitle(p, r);
    final pcc = _pcc(history: _history);

    expect(s(pcc, ProductPccRow.profile), 'AMX500 · 8936012345678');
    expect(
      s(_pcc(sku: null, barcode: null), ProductPccRow.profile),
      'Chưa có mã SKU · Chưa có mã vạch',
    );
    expect(s(pcc, ProductPccRow.images), '3 ảnh');
    expect(s(pcc, ProductPccRow.units), 'hộp');
    expect(s(_pcc(baseUnit: null), ProductPccRow.units), 'Thiếu đơn vị cơ sở');
    expect(s(pcc, ProductPccRow.note), 'Đã điền ghi chú');
    expect(s(_pcc(note: null), ProductPccRow.note), 'Chưa có ghi chú');
    expect(s(_pcc(basePrice: null), ProductPccRow.basePrice), 'Thiếu Giá cơ sở định giá');
    expect(
      s(pcc, ProductPccRow.priceBand),
      'Niêm yết: 125,000 đ · Sàn: 110,000 đ · Đơn vị: hộp · Khung giá mặc định',
    );
    expect(
      s(
        _pcc(band: const ProductPriceBandCardDto(isPendingCalculation: true)),
        ProductPccRow.priceBand,
      ),
      'Đã cấu hình – chờ Giá cơ sở',
    );
    expect(
      s(
        _pcc(
          band: const ProductPriceBandCardDto(
            isPendingCalculation: true,
            isWaitingStoreRule: true,
          ),
        ),
        ProductPccRow.priceBand,
      ),
      'Chờ khung giá cửa hàng',
    );
    expect(s(pcc, ProductPccRow.stock), '24 hộp');
    expect(s(_pcc(stock: 0), ProductPccRow.stock), '0 hộp (Hết hàng)');
    expect(s(pcc, ProductPccRow.history), 'Cập nhật khung giá · 2026-11-20');
    expect(s(_pcc(), ProductPccRow.history), 'Chưa có lịch sử');
  });

  test('checklist cta', () {
    expect(productChecklistCta('missing_base_unit'), 'Thiết lập đơn vị');
    expect(productChecklistCta('missing_image'), 'Quản lý ảnh');
    expect(productChecklistCta('missing_price'), 'Thiết lập giá cơ sở');
    expect(productChecklistCta('missing_price_band'), 'Thiết lập giá');
    expect(productChecklistCta('missing_required_custom_fields'), 'Cập nhật trường');
    expect(productChecklistCta('khac'), isNull);
  });
}
