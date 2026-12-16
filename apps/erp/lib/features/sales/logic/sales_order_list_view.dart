import 'dart:ui';

import 'package:c45_design_system/design_system.dart';
import 'package:equatable/equatable.dart';
import 'package:erp/features/sales/data/models.dart';

import 'sales_order_list_item_vm.dart';
import 'sales_order_list_state.dart';

/// Q1: Bảng web chỉ dùng khi có thanh bên (`>= 1024`).
bool ordersUseWebLayout(Size size) => size.width >= VBreakpoints.desktop;

/// Q15: Cùng ngày ICT → `HH:mm`; cùng năm → `HH:mm dd/MM`; khác năm → `HH:mm dd/MM/yyyy`.
String orderTimeLabel(DateTime completedAt, {required DateTime now}) {
  final valueIct = VDateTime.toIct(completedAt);
  final nowIct = VDateTime.toIct(now);
  final hh = valueIct.hour.toString().padLeft(2, '0');
  final mm = valueIct.minute.toString().padLeft(2, '0');
  final time = '$hh:$mm';
  final sameYear = valueIct.year == nowIct.year;
  final sameDay = sameYear && valueIct.month == nowIct.month && valueIct.day == nowIct.day;
  if (sameDay) return time;
  final dd = valueIct.day.toString().padLeft(2, '0');
  final mo = valueIct.month.toString().padLeft(2, '0');
  if (sameYear) return '$time $dd/$mo';
  return '$time $dd/$mo/${valueIct.year}';
}

enum SalesOrderTagTone { success, warning, danger, muted }

final class SalesOrderSettlementTag extends Equatable {
  const SalesOrderSettlementTag({
    required this.label,
    required this.tone,
  });

  final String label;
  final SalesOrderTagTone tone;

  @override
  List<Object?> get props => [label, tone];
}

/// Q16: Nhãn cột "Thanh toán" trên bảng web.
SalesOrderSettlementTag? orderSettlementTag(SalesOrderListItemVm item) {
  if (item.isCancelled) {
    return const SalesOrderSettlementTag(label: '—', tone: SalesOrderTagTone.muted);
  }
  return switch (item.settlementStatus) {
    SalesSettlementStatus.paid || SalesSettlementStatus.noBalance =>
      const SalesOrderSettlementTag(label: 'Đã thanh toán', tone: SalesOrderTagTone.success),
    SalesSettlementStatus.partiallyPaid || SalesSettlementStatus.partiallyRefunded =>
      const SalesOrderSettlementTag(label: 'Còn phải thu', tone: SalesOrderTagTone.warning),
    SalesSettlementStatus.unpaid =>
      const SalesOrderSettlementTag(label: 'Chưa thu', tone: SalesOrderTagTone.warning),
    SalesSettlementStatus.refunded =>
      const SalesOrderSettlementTag(label: 'Đã hoàn tiền', tone: SalesOrderTagTone.muted),
  };
}

/// Q16: Nhãn viên thanh toán trên dòng iPhone.
SalesOrderSettlementTag? orderRowTag(SalesOrderListItemVm item) {
  if (item.isCancelled) {
    return const SalesOrderSettlementTag(label: 'Đã hủy', tone: SalesOrderTagTone.danger);
  }
  return switch (item.settlementStatus) {
    SalesSettlementStatus.unpaid =>
      const SalesOrderSettlementTag(label: 'Chưa thu', tone: SalesOrderTagTone.warning),
    SalesSettlementStatus.partiallyPaid || SalesSettlementStatus.partiallyRefunded =>
      const SalesOrderSettlementTag(label: 'Còn phải thu', tone: SalesOrderTagTone.warning),
    SalesSettlementStatus.paid ||
    SalesSettlementStatus.refunded ||
    SalesSettlementStatus.noBalance => null,
  };
}

enum SalesOrderListBodyBranch {
  skeleton,
  blocked,
  error,
  empty,
  noResultQuery,
  noResultFilter,
  list,
}

/// Q10: Nhánh thân dùng chung cho hai khổ.
SalesOrderListBodyBranch orderListBodyBranch(SalesOrderListState state) {
  return switch (state) {
    SalesOrderListInitial() || SalesOrderListLoading() => SalesOrderListBodyBranch.skeleton,
    SalesOrderListBlocked() => SalesOrderListBodyBranch.blocked,
    SalesOrderListError() => SalesOrderListBodyBranch.error,
    SalesOrderListLoaded(:final items, :final isDefaultScopeEmpty, :final query) =>
      items.isNotEmpty
          ? SalesOrderListBodyBranch.list
          : isDefaultScopeEmpty
          ? SalesOrderListBodyBranch.empty
          : (query != null && query.trim().isNotEmpty)
          ? SalesOrderListBodyBranch.noResultQuery
          : SalesOrderListBodyBranch.noResultFilter,
  };
}

/// Q11: Mô tả trạng thái không kết quả.
String noResultDescription(String? query, {required bool lineBreak}) {
  final q = (query ?? '').trim();
  if (q.isEmpty) return 'Không có đơn phù hợp trong phạm vi hiện tại.';
  final sep = lineBreak ? '\n' : ' ';
  return 'Không có đơn phù hợp với “$q”${sep}trong phạm vi hiện tại.';
}
