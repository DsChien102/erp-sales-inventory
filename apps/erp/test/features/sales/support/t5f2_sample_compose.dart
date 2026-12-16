import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/presentation.dart';

const t5f2CustomerHung = SalesComposeCustomerVm(
  partnerId: 'c1',
  displayName: 'Nguyễn Văn Hùng',
  phone: '0912345678',
);

final t5f2CustomerWalkIn = SalesComposeCustomerVm.walkIn();

const t5f2CustomerOrgNoTax = SalesComposeCustomerVm(
  partnerId: 'c-org',
  displayName: 'Công ty CP Dược Thú y Sài Gòn',
  isOrganization: true,
);

const t5f2Products = [
  SalesSellableProductVm(
    productId: 'p1',
    sku: 'AMOX-500',
    displayName: 'Amoxicillin 500mg',
    tradeName: 'Amoxinject',
    stockQuantity: 42,
    units: [
      SalesProductUnitVm(
        productUnitId: 'u1',
        unitCode: 'HOP',
        unitName: 'Hộp',
        unitPrice: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
        isDefault: true,
        stockQuantity: 42,
      ),
      SalesProductUnitVm(
        productUnitId: 'u2',
        unitCode: 'VI',
        unitName: 'Vỉ',
        unitPrice: MoneyDto(amountMinor: 13000, currencyCode: 'VND'),
        stockQuantity: 420,
      ),
    ],
  ),
  SalesSellableProductVm(
    productId: 'p2',
    sku: 'SHAMP-250',
    displayName: 'Dầu tắm trị ve rận cho chó mèo 250ml',
    stockQuantity: 2,
    units: [
      SalesProductUnitVm(
        productUnitId: 'u-shamp',
        unitCode: 'CHAI',
        unitName: 'Chai',
        unitPrice: MoneyDto(amountMinor: 95000, currencyCode: 'VND'),
        isDefault: true,
        stockQuantity: 2,
      ),
    ],
  ),
  SalesSellableProductVm(
    productId: 'p3',
    sku: 'PUPPY-1.5',
    displayName: 'Thức ăn hạt cho chó con 1,5kg',
    tradeName: 'Puppy Gold',
    stockQuantity: 15,
    units: [
      SalesProductUnitVm(
        productUnitId: 'u-puppy',
        unitCode: 'TUI',
        unitName: 'Túi',
        unitPrice: MoneyDto(amountMinor: 289000, currencyCode: 'VND'),
        isDefault: true,
        stockQuantity: 15,
      ),
    ],
  ),
  SalesSellableProductVm(
    productId: 'p4',
    sku: 'PATE-85',
    displayName: 'Pate cho mèo vị cá ngừ 85g',
    stockQuantity: 120,
    units: [
      SalesProductUnitVm(
        productUnitId: 'u4',
        unitCode: 'LON',
        unitName: 'Lon',
        unitPrice: MoneyDto(amountMinor: 18000, currencyCode: 'VND'),
        floorUnitPrice: MoneyDto(amountMinor: 15000, currencyCode: 'VND'),
        isDefault: true,
        stockQuantity: 120,
      ),
      SalesProductUnitVm(
        productUnitId: 'u5',
        unitCode: 'LOC6',
        unitName: 'Lốc 6 lon',
        unitPrice: MoneyDto(amountMinor: 102000, currencyCode: 'VND'),
        floorUnitPrice: MoneyDto(amountMinor: 90000, currencyCode: 'VND'),
        stockQuantity: 20,
      ),
      SalesProductUnitVm(
        productUnitId: 'u6',
        unitCode: 'THUNG24',
        unitName: 'Thùng 24 lon',
        unitPrice: MoneyDto(amountMinor: 410000, currencyCode: 'VND'),
        floorUnitPrice: MoneyDto(amountMinor: 380000, currencyCode: 'VND'),
        stockQuantity: 5,
      ),
    ],
  ),
];

SalesComposeLineVm t5f2Line({
  required String id,
  required String name,
  required String unit,
  required int price,
  required int list,
  required int qty,
  required int stock,
  int floor = 10000,
  bool special = false,
}) {
  return SalesComposeLineVm.composed(
    identity: ComposeLineIdentity(
      lineId: id,
      productId: 'p-$id',
      productUnitId: 'u-$id',
      productName: name,
      unitLabel: unit,
      catalogUnitPrice: MoneyDto(amountMinor: list, currencyCode: 'VND'),
    ),
    input: ComposeLineUserInput(quantity: qty),
    pricing: ComposeLinePricingReady(
      contextVersion: 1,
      amounts: ComposePricedAmounts(
        listUnitPrice: MoneyDto(amountMinor: list, currencyCode: 'VND'),
        appliedUnitPrice: MoneyDto(amountMinor: price, currencyCode: 'VND'),
        unitDiscount: MoneyDto(amountMinor: list - price, currencyCode: 'VND'),
        lineTotal: MoneyDto(amountMinor: price * qty, currencyCode: 'VND'),
        floorUnitPrice: MoneyDto(amountMinor: floor, currencyCode: 'VND'),
      ),
      meta: ComposePricingMeta(
        sourceCode: special ? 'CUSTOMER_PRIVATE_RULE' : 'LIST',
      ),
    ),
    stock: ComposeLineStockHint(availableQuantity: stock),
  );
}

List<SalesComposeLineVm> t5f2FilledLines() => [
      t5f2Line(
        id: 'l1',
        name: 'Amoxicillin 500mg',
        unit: 'Hộp',
        price: 125000,
        list: 125000,
        qty: 2,
        stock: 42,
        floor: 98000,
      ),
      t5f2Line(
        id: 'l2',
        name: 'Pate cho mèo vị cá ngừ 85g',
        unit: 'Lon',
        price: 16000,
        list: 18000,
        qty: 6,
        stock: 120,
        floor: 15000,
        special: true,
      ),
      t5f2Line(
        id: 'l3',
        name: 'Dầu tắm trị ve rận cho chó mèo 250ml',
        unit: 'Chai',
        price: 95000,
        list: 95000,
        qty: 1,
        stock: 2,
        floor: 82000,
      ),
    ];

List<SalesComposeLineVm> t5f2StockLines() => [
      t5f2Line(
        id: 'l1',
        name: 'Vắc-xin 5 bệnh cho chó',
        unit: 'Hộp',
        price: 125000,
        list: 125000,
        qty: 1,
        stock: 0,
      ),
      t5f2Line(
        id: 'l3',
        name: 'Dầu tắm trị ve rận cho chó mèo 250ml',
        unit: 'Chai',
        price: 95000,
        list: 95000,
        qty: 1,
        stock: 1,
      ),
      t5f2Line(
        id: 'l7',
        name: 'Frontline Plus cho chó 10–20kg',
        unit: 'Tuýp',
        price: 148000,
        list: 148000,
        qty: 1,
        stock: 2,
      ),
    ];

List<SalesComposeLineVm> t5f2ManyLines() => [
      ...t5f2FilledLines(),
      t5f2Line(
        id: 'l4',
        name: 'Thức ăn hạt cho chó con 1,5kg',
        unit: 'Túi',
        price: 289000,
        list: 289000,
        qty: 1,
        stock: 15,
      ),
      t5f2Line(
        id: 'l5',
        name: 'Cát vệ sinh cho mèo 10L',
        unit: 'Bao',
        price: 132000,
        list: 145000,
        qty: 3,
        stock: 30,
        special: true,
      ),
      t5f2Line(
        id: 'l6',
        name: 'Amoxicillin 500mg',
        unit: 'Vỉ',
        price: 13000,
        list: 13000,
        qty: 10,
        stock: 400,
      ),
    ];
