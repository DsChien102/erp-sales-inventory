import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_order_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_order_list_mapper.dart';

/// 22/11/2026 10:30 ICT (`data.js:120`).
final t5f5NowUtc = DateTime.utc(2026, 11, 22, 3, 30);

const t5f5DefaultTabCounts = SalesOrderTabCounts(
  all: 128,
  outstanding: 7,
  eInvoicePending: 12,
);

/// 7 đơn mẫu khớp `specs/themes/theme-05/03.design/prototype/html/app/data.js:126-133`.
List<SalesOrderListItemVm> t5f5SampleOrders() => [
  SalesOrderListItemVm(
    salesOrderId: 'o1',
    orderNumber: 'DH-000130',
    sourceVersion: 1,
    completedAt: DateTime.utc(2026, 11, 22, 3, 32), // 10:32 ICT
    customerLabel: 'Nguyễn Văn Hùng',
    customerPhone: '0912345678',
    storeLabel: 'CN Quận 1',
    total: const MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
    lifecycleStatus: SalesOrderLifecycleStatus.completed,
    lockStatus: SalesOrderLockStatus.unlocked,
    settlementStatus: SalesSettlementStatus.paid,
  ),
  SalesOrderListItemVm(
    salesOrderId: 'o2',
    orderNumber: 'DH-000129',
    sourceVersion: 1,
    completedAt: DateTime.utc(2026, 11, 22, 2, 48), // 09:48 ICT
    customerLabel: 'Trần Thị Mai',
    customerPhone: '0987654321',
    storeLabel: 'CN Quận 1',
    total: const MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
    lifecycleStatus: SalesOrderLifecycleStatus.completed,
    lockStatus: SalesOrderLockStatus.unlocked,
    settlementStatus: SalesSettlementStatus.unpaid,
  ),
  SalesOrderListItemVm(
    salesOrderId: 'o3',
    orderNumber: 'DH-000128',
    sourceVersion: 1,
    completedAt: DateTime.utc(2026, 11, 21, 10, 40), // 17:40 21/11 ICT
    customerLabel: 'Công ty TNHH Thú y An Phát',
    customerPhone: '0283 822 4567',
    storeLabel: 'CN Quận 1',
    total: const MoneyDto(amountMinor: 2350000, currencyCode: 'VND'),
    lifecycleStatus: SalesOrderLifecycleStatus.completed,
    lockStatus: SalesOrderLockStatus.unlocked,
    settlementStatus: SalesSettlementStatus.partiallyPaid,
  ),
  SalesOrderListItemVm(
    salesOrderId: 'o4',
    orderNumber: 'DH-000127',
    sourceVersion: 1,
    completedAt: DateTime.utc(2026, 11, 21, 9, 5), // 16:05 21/11 ICT
    customerLabel: 'Khách Lẻ',
    customerPhone: null,
    storeLabel: 'CN Quận 1',
    total: const MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
    lifecycleStatus: SalesOrderLifecycleStatus.completed,
    lockStatus: SalesOrderLockStatus.unlocked,
    settlementStatus: SalesSettlementStatus.paid,
  ),
  SalesOrderListItemVm(
    salesOrderId: 'o5',
    orderNumber: 'DH-000126',
    sourceVersion: 1,
    completedAt: DateTime.utc(2026, 11, 21, 4, 20), // 11:20 21/11 ICT
    customerLabel: 'Đại lý Thuốc thú y Minh Tâm',
    customerPhone: '0905112233',
    storeLabel: 'CN Quận 1',
    total: const MoneyDto(amountMinor: 6840000, currencyCode: 'VND'),
    lifecycleStatus: SalesOrderLifecycleStatus.cancelled,
    lockStatus: SalesOrderLockStatus.unlocked,
    settlementStatus: SalesSettlementStatus.unpaid,
  ),
  SalesOrderListItemVm(
    salesOrderId: 'o6',
    orderNumber: 'DH-000125',
    sourceVersion: 1,
    completedAt: DateTime.utc(2026, 11, 21, 1, 15), // 08:15 21/11 ICT
    customerLabel: 'Lê Hoàng Phúc',
    customerPhone: '0933445566',
    storeLabel: 'CN Quận 1',
    total: const MoneyDto(amountMinor: 289000, currencyCode: 'VND'),
    lifecycleStatus: SalesOrderLifecycleStatus.completed,
    lockStatus: SalesOrderLockStatus.unlocked,
    settlementStatus: SalesSettlementStatus.paid,
  ),
  SalesOrderListItemVm(
    salesOrderId: 'o7',
    orderNumber: 'DH-000124',
    sourceVersion: 1,
    completedAt: DateTime.utc(2026, 11, 20, 8, 12), // 15:12 20/11 ICT
    customerLabel: 'Trần Thị Mai',
    customerPhone: '0987654321',
    storeLabel: 'CN Quận 1',
    total: const MoneyDto(amountMinor: 36000, currencyCode: 'VND'),
    lifecycleStatus: SalesOrderLifecycleStatus.completed,
    lockStatus: SalesOrderLockStatus.unlocked,
    settlementStatus: SalesSettlementStatus.paid,
  ),
];
