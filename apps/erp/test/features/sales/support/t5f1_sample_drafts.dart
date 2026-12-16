import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/models/sales_draft_list_page.dart';
import 'package:erp/features/sales/logic/sales_draft_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_draft_list_state.dart';

/// 22/11/2026 10:30 ICT (UTC+7).
final DateTime t5f1Now = DateTime.utc(2026, 11, 22, 3, 30);

const SalesDraftCounts t5f1Counts = SalesDraftCounts(mine: 4, all: 6, filtered: 4);

/// 6 nháp mẫu chép từ `specs/themes/theme-05/03.design/prototype/html/app/data.js:40-45`.
List<SalesDraftListItemVm> t5f1SampleDrafts() => [
  SalesDraftListItemVm(
    draftId: 'd1',
    version: 1,
    updatedAt: DateTime.utc(2026, 11, 22, 3, 24), // 10:24 ICT
    customerLabel: 'Nguyễn Văn Hùng',
    phone: '0912345678',
    note: 'Giao trước 16:00, gọi trước khi tới',
    lineCount: 3,
    total: const MoneyDto(amountMinor: 437000, currencyCode: 'VND'),
    uiStatus: SalesDraftUiStatus.composing,
    createdByName: 'Phạm Thu Hà',
    isOwnedByMe: true,
  ),
  SalesDraftListItemVm(
    draftId: 'd2',
    version: 1,
    updatedAt: DateTime.utc(2026, 11, 22, 2, 5), // 09:05 ICT
    customerLabel: 'Khách lẻ',
    phone: null,
    note: '',
    lineCount: 1,
    total: const MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
    uiStatus: SalesDraftUiStatus.composing,
    createdByName: 'Phạm Thu Hà',
    isOwnedByMe: true,
  ),
  SalesDraftListItemVm(
    draftId: 'd3',
    version: 1,
    updatedAt: DateTime.utc(2026, 11, 21, 10, 40), // 17:40 ICT Hôm qua
    customerLabel: 'Công ty TNHH Thú y An Phát',
    phone: '0283 822 4567',
    note: 'Báo giá lại pate trước khi chốt',
    lineCount: 5,
    total: const MoneyDto(amountMinor: 2350000, currencyCode: 'VND'),
    uiStatus: SalesDraftUiStatus.needsCheck,
    createdByName: 'Phạm Thu Hà',
    isOwnedByMe: true,
  ),
  SalesDraftListItemVm(
    draftId: 'd4',
    version: 1,
    updatedAt: DateTime.utc(2026, 11, 18, 8, 12), // 15:12 ICT 18/11
    customerLabel: 'Trần Thị Mai',
    phone: '0987654321',
    note: '',
    lineCount: 2,
    total: const MoneyDto(amountMinor: 36000, currencyCode: 'VND'),
    uiStatus: SalesDraftUiStatus.composing,
    createdByName: 'Phạm Thu Hà',
    isOwnedByMe: true,
  ),
  SalesDraftListItemVm(
    draftId: 'd5',
    version: 1,
    updatedAt: DateTime.utc(2026, 11, 21, 1, 30), // 08:30 ICT Hôm qua
    customerLabel: 'Đại lý Thuốc thú y Minh Tâm',
    phone: '0905112233',
    note: 'Chờ khách xác nhận số lượng',
    lineCount: 8,
    total: const MoneyDto(amountMinor: 6840000, currencyCode: 'VND'),
    uiStatus: SalesDraftUiStatus.composing,
    createdByName: 'Lê Quốc Bảo',
    isOwnedByMe: false,
  ),
  SalesDraftListItemVm(
    draftId: 'd6',
    version: 1,
    updatedAt: DateTime.utc(2026, 11, 12, 4, 2), // 11:02 ICT 12/11
    customerLabel: 'Khách lẻ',
    phone: null,
    note: '',
    lineCount: 2,
    total: const MoneyDto(amountMinor: 307000, currencyCode: 'VND'),
    uiStatus: SalesDraftUiStatus.composing,
    createdByName: '0909123456',
    isOwnedByMe: false,
  ),
];

List<SalesDraftListItemVm> t5f1MineDrafts() =>
    t5f1SampleDrafts().where((d) => d.isOwnedByMe).toList();

List<SalesDraftListEntry> t5f1SampleEntries() => t5f1SampleDrafts()
    .map(
      (vm) => SalesDraftListEntry(
        draft: SalesOrderDraftDto(
          draftId: vm.draftId,
          version: vm.version,
          status: SalesDraftStatus.active,
          storeId: 'store-demo',
          savedAt: vm.updatedAt,
          savedByActorId: vm.isOwnedByMe ? 'user-demo' : 'user-other',
          customer: vm.customerLabel == 'Khách lẻ'
              ? null
              : CustomerSnapshotDto(
                  customerId: 'cust-${vm.draftId}',
                  displayName: vm.customerLabel,
                  phoneNumber: vm.phone,
                ),
          orderNote: vm.note,
          pricingPreviewToken: null,
          needsRevalidation: vm.needsCheck,
          lines: List.generate(
            vm.lineCount,
            (i) => SalesOrderDraftLineDto(
              lineId: '${vm.draftId}-l$i',
              productId: 'p-$i',
              productSku: 'SKU-$i',
              productName: 'SP $i',
              productUnitId: 'u-$i',
              unitCode: 'CAI',
              unitName: 'Cái',
              quantity: const QuantityDto(quantityMicros: QuantityDto.scale),
              appliedUnitPrice: MoneyDto(
                amountMinor: vm.total.amountMinor ~/ vm.lineCount,
                currencyCode: 'VND',
              ),
              lineTotal: MoneyDto(
                amountMinor: vm.total.amountMinor ~/ vm.lineCount,
                currencyCode: 'VND',
              ),
              listUnitPrice: MoneyDto(
                amountMinor: vm.total.amountMinor ~/ vm.lineCount,
                currencyCode: 'VND',
              ),
              needsRevalidation: false,
            ),
          ),
          total: vm.total,
        ),
        createdByUserId: vm.isOwnedByMe ? 'user-demo' : 'user-other',
        createdByName: vm.createdByName,
      ),
    )
    .toList();
