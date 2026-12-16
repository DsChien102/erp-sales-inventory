import 'package:equatable/equatable.dart';

/// Filters inside SG-08 "Bộ lọc đơn hàng".
enum SalesOrderListTimeFilter { all, today, last7Days, last30Days }

enum SalesOrderListLifecycleFilter { all, completed, cancelled }

enum SalesOrderListSettlementFilter {
  all,
  paid,
  outstandingReceivable,
  unpaid,
}

enum SalesOrderListPostSaleFilter { all, hasReturnExchange }

enum SalesOrderListEInvoiceFilter { all, pending, issued }

/// 5 nhóm bộ lọc của sheet / bảng lọc đơn hàng (không tính tab nhanh).
final class SalesOrderListFilters extends Equatable {
  const SalesOrderListFilters({
    this.time = SalesOrderListTimeFilter.all,
    this.lifecycle = SalesOrderListLifecycleFilter.all,
    this.settlement = SalesOrderListSettlementFilter.all,
    this.postSale = SalesOrderListPostSaleFilter.all,
    this.eInvoice = SalesOrderListEInvoiceFilter.all,
  });

  const SalesOrderListFilters.none() : this();

  final SalesOrderListTimeFilter time;
  final SalesOrderListLifecycleFilter lifecycle;
  final SalesOrderListSettlementFilter settlement;
  final SalesOrderListPostSaleFilter postSale;
  final SalesOrderListEInvoiceFilter eInvoice;

  int get activeCount =>
      (time != SalesOrderListTimeFilter.all ? 1 : 0) +
      (lifecycle != SalesOrderListLifecycleFilter.all ? 1 : 0) +
      (settlement != SalesOrderListSettlementFilter.all ? 1 : 0) +
      (postSale != SalesOrderListPostSaleFilter.all ? 1 : 0) +
      (eInvoice != SalesOrderListEInvoiceFilter.all ? 1 : 0);

  SalesOrderListFilters copyWith({
    SalesOrderListTimeFilter? time,
    SalesOrderListLifecycleFilter? lifecycle,
    SalesOrderListSettlementFilter? settlement,
    SalesOrderListPostSaleFilter? postSale,
    SalesOrderListEInvoiceFilter? eInvoice,
  }) {
    return SalesOrderListFilters(
      time: time ?? this.time,
      lifecycle: lifecycle ?? this.lifecycle,
      settlement: settlement ?? this.settlement,
      postSale: postSale ?? this.postSale,
      eInvoice: eInvoice ?? this.eInvoice,
    );
  }

  @override
  List<Object?> get props => [time, lifecycle, settlement, postSale, eInvoice];
}
