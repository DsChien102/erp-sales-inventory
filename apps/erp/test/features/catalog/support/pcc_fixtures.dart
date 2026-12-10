// Dữ liệu PCC cho test widget / golden (theo `app/pcc.js` PCC.sp1…sp8).
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/product_control_center_state.dart';

final pccHistoryPreview = [
  ProductChangeHistoryEntryDto(
    id: 'h1',
    occurredAt: DateTime.utc(2026, 11, 20, 8, 42),
    actorDisplayName: 'Lan Anh',
    changeType: ProductChangeHistoryAction.priceBandUpdated,
    summary: 'set_product_unit_price_band',
  ),
];

const pccBand = ProductPriceBandCardDto(
  listAfterVat: 125000,
  floorAfterVat: 110000,
  unitName: 'hộp',
  sourceType: PriceBandSourceType.ruleBased,
  storePriceRuleName: 'Khung giá mặc định',
);

CustomFieldGroupCardDto pccGroup({int filled = 4, int total = 4, bool missing = false}) =>
    CustomFieldGroupCardDto(
      groupId: 'g-duoc',
      name: 'Thông tin dược',
      iconKey: '💊',
      hasRequiredMissing: missing,
      fields: [
        for (var i = 0; i < total; i++)
          CustomFieldCardFieldDto(
            fieldId: 'f$i',
            name: 'F$i',
            fieldType: 'text',
            displayValue: i < filled ? 'x' : null,
          ),
      ],
    );

ProductControlCenterDto pccDto({
  String name = 'Amoxicillin 500mg',
  String? sku = 'AMX500',
  String? barcode = '8936012345678',
  String? baseUnit = 'hộp',
  int images = 3,
  String? note = 'Giữ nơi khô ráo',
  int stock = 24,
  double? basePrice = 80000,
  ProductPriceBandCardDto? band = pccBand,
  ProductBusinessStatus status = ProductBusinessStatus.active,
  List<String> blockers = const [],
  List<CustomFieldGroupCardDto>? groups,
  List<ProductChangeHistoryEntryDto>? history,
  int version = 1,
}) {
  final required = blockers.where((c) => c != 'missing_image');
  return ProductControlCenterDto(
    profile: ProductProfileSummaryDto(
      productId: 'p1',
      name: name,
      sku: sku,
      barcode: barcode,
      businessStatus: status,
      images: [for (var i = 0; i < images; i++) 'img$i'],
      note: note,
      version: version,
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
      canEdit: true,
      isMissing: basePrice == null,
      missingMessage: basePrice == null ? 'Thiếu Giá cơ sở định giá' : null,
    ),
    priceBand:
        band ??
        const ProductPriceBandCardDto(isMissing: true, missingMessage: 'Thiếu khung giá bán'),
    customFieldGroupCards: groups ?? [pccGroup()],
    readinessSummary: ReadinessSummaryDto(
      status: required.isEmpty ? ReadinessStatus.readyToSell : ReadinessStatus.incomplete,
      blockers: [for (final c in blockers) ReadinessBlockerDto(code: c, message: c)],
    ),
    changeHistoryPreview: history ?? pccHistoryPreview,
  );
}

ProductControlCenterState pccLoaded(ProductControlCenterDto dto) => ProductControlCenterState(
  status: ProductControlCenterStatus.success,
  controlCenter: dto,
);
