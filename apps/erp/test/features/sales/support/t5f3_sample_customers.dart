import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/presentation.dart';

/// Dữ liệu mẫu CUSTOMERS từ `app/data.js:85-106`.
const t5f3SampleCustomers = <SalesCustomerListItemVm>[
  SalesCustomerListItemVm(
    partnerId: 'c1',
    displayName: 'Công ty TNHH Thú y An Phát',
    phone: '0283 822 4567',
    subtitle: 'Khách hàng · MST 0312345678',
    isOrganization: true,
    taxCode: '0312345678',
    buyerType: 'organization',
  ),
  SalesCustomerListItemVm(
    partnerId: 'c2',
    displayName: 'Nguyễn Văn Hùng',
    phone: '0912345678',
    subtitle: 'Khách hàng',
    buyerType: 'individual',
  ),
  SalesCustomerListItemVm(
    partnerId: 'c3',
    displayName: 'Đại lý Thuốc thú y Minh Tâm',
    phone: '0905112233',
    subtitle: 'Khách hàng · MST 0401234567',
    isOrganization: true,
    taxCode: '0401234567',
    buyerType: 'organization',
  ),
  SalesCustomerListItemVm(
    partnerId: 'c4',
    displayName: 'Trần Thị Mai',
    phone: '0987654321',
    subtitle: 'Khách hàng',
    buyerType: 'individual',
  ),
  SalesCustomerListItemVm(
    partnerId: 'c5',
    displayName: 'Phòng khám thú y Bình An',
    isOrganization: true,
    buyerType: 'organization',
  ),
  SalesCustomerListItemVm(
    partnerId: 'c6',
    displayName: 'Lê Hoàng Phúc',
    phone: '0933445566',
    subtitle: 'Khách hàng · Không hoạt động',
    isBlocked: true,
    buyerType: 'individual',
  ),
];

/// Dòng pate mẫu cho SG-05 — BẮT BUỘC ghim `sourceCode: 'CUSTOMER_PRIVATE_RULE'`,
/// giá áp 16000, niêm yết 18000, sàn 15000 (Q17).
SalesComposeLineVm t5f3PateLine({bool privateRule = true}) =>
    SalesComposeLineVm.composed(
      identity: const ComposeLineIdentity(
        lineId: 'l2',
        productId: 'p-l2',
        productUnitId: 'u-l2',
        productName: 'Pate cho mèo vị cá ngừ 85g',
        unitLabel: 'Lon',
        catalogUnitPrice: MoneyDto(amountMinor: 18000, currencyCode: 'VND'),
      ),
      input: const ComposeLineUserInput(quantity: 6),
      pricing: ComposeLinePricingReady(
        contextVersion: 1,
        amounts: const ComposePricedAmounts(
          listUnitPrice: MoneyDto(amountMinor: 18000, currencyCode: 'VND'),
          appliedUnitPrice: MoneyDto(amountMinor: 16000, currencyCode: 'VND'),
          unitDiscount: MoneyDto(amountMinor: 2000, currencyCode: 'VND'),
          lineTotal: MoneyDto(amountMinor: 96000, currencyCode: 'VND'),
          floorUnitPrice: MoneyDto(amountMinor: 15000, currencyCode: 'VND'),
        ),
        meta: ComposePricingMeta(
          sourceCode: privateRule ? 'CUSTOMER_PRIVATE_RULE' : 'LIST',
        ),
      ),
      stock: const ComposeLineStockHint(availableQuantity: 120),
    );
