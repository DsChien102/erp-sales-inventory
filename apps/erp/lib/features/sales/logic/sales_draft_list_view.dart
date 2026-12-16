import 'package:c45_design_system/design_system.dart';

import 'sales_draft_list_item_vm.dart';
import 'sales_draft_list_state.dart';

/// Mốc giờ hiển thị theo giờ ICT (T5-F1 Q14).
/// - Cùng ngày: `HH:mm`
/// - Hôm trước: `Hôm qua`
/// - Còn lại: `dd/MM`
String draftTimestampLabel(DateTime value, {required DateTime now}) {
  final nowIct = VDateTime.toIct(now);
  final valueIct = VDateTime.toIct(value);
  final today = DateTime.utc(nowIct.year, nowIct.month, nowIct.day);
  final day = DateTime.utc(valueIct.year, valueIct.month, valueIct.day);
  if (day == today) return VDateTime.time(value);
  if (day == today.subtract(const Duration(days: 1))) return 'Hôm qua';
  final d = valueIct.day.toString().padLeft(2, '0');
  final m = valueIct.month.toString().padLeft(2, '0');
  return '$d/$m';
}

/// Dòng mô tả dưới tên khách: SĐT (hoặc "Không có số điện thoại") + " · Tạo bởi: …" ở tab "Tất cả đơn nháp".
String draftPhoneLine(SalesDraftListItemVm item, {required bool showCreatedBy}) {
  final creator = item.creatorLabel;
  return showCreatedBy && creator != null
      ? '${item.phoneLabel} · Tạo bởi: $creator'
      : item.phoneLabel;
}

/// Chữ viết tắt avatar (giống `ds.js:129-134`).
String draftInitials(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  final words = trimmed.split(RegExp(r'\s+'));
  if (words.isEmpty || words.first.isEmpty) return '?';
  if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
  return '${words.first.substring(0, 1)}${words.last.substring(0, 1)}'.toUpperCase();
}

/// Dòng 2 trên iPhone: `<phoneLine> · N mặt hàng`.
String draftSummaryLine(SalesDraftListItemVm item, {required bool showCreatedBy}) {
  return '${draftPhoneLine(item, showCreatedBy: showCreatedBy)} · ${item.lineCount} mặt hàng';
}

/// Số hiển thị ở đầu trang ("n đơn nháp", T5-F1 Q7).
/// Trả `null` khi ẩn (thiếu `counts`, `Blocked`, lỗi lần đầu, hoặc `n == 0`).
int? draftHeaderCount(SalesDraftListState state) {
  if (state is SalesDraftListBlocked || state is SalesDraftListError) return null;
  final counts = state.counts;
  if (counts == null) return null;
  final n = state.scope == SalesDraftScopeFilter.all ? counts.all : counts.mine;
  return n == 0 ? null : n;
}

enum SalesDraftListBodyBranch { skeleton, blocked, error, empty, noResult, list }

/// Chọn nhánh thân cho cả iPhone và web (T5-F1 Q15).
SalesDraftListBodyBranch draftListBodyBranch(SalesDraftListState state) {
  if (state is SalesDraftListInitial ||
      (state is SalesDraftListLoading && state.isFirstLoad)) {
    return SalesDraftListBodyBranch.skeleton;
  }
  if (state is SalesDraftListBlocked) return SalesDraftListBodyBranch.blocked;
  if (state is SalesDraftListError) return SalesDraftListBodyBranch.error;
  final items = switch (state) {
    SalesDraftListLoaded(:final items) => items,
    SalesDraftListLoading(:final items) => items,
    _ => const <SalesDraftListItemVm>[],
  };
  if (items.isEmpty) {
    return (state.query ?? '').isNotEmpty
        ? SalesDraftListBodyBranch.noResult
        : SalesDraftListBodyBranch.empty;
  }
  return SalesDraftListBodyBranch.list;
}

final class SalesDraftTableLayout {
  const SalesDraftTableLayout({
    required this.showNote,
    required this.customerWidth,
    required this.noteWidth,
  });

  final bool showNote;
  final double customerWidth;
  final double noteWidth;
}

/// Tính bề rộng hai cột co giãn của bảng nháp web (T5-F1 Q24).
///
/// Các cột cố định: Mặt hàng (96) + Tổng tiền (136) + Cập nhật (104) + thao tác (64) = 400.
/// Khe cột (5 khe × 16) = 80.
SalesDraftTableLayout salesDraftTableLayout(double rowWidth) {
  final avail = rowWidth - 400 - 80;
  if (avail >= 480) {
    var customer = avail * (1.3 / 3.0);
    var note = avail - customer;
    if (customer < 240) {
      customer = 240;
      note = avail - 240;
    } else if (note < 240) {
      note = 240;
      customer = avail - 240;
    }
    return SalesDraftTableLayout(showNote: true, customerWidth: customer, noteWidth: note);
  }
  if (avail >= 360) {
    final customer = avail * (1.3 / 3.0);
    return SalesDraftTableLayout(
      showNote: true,
      customerWidth: customer,
      noteWidth: avail - customer,
    );
  }
  // Ẩn cột Ghi chú → bỏ 1 khe cột 16.
  return SalesDraftTableLayout(
    showNote: false,
    customerWidth: (avail + 16).clamp(0.0, double.infinity),
    noteWidth: 0,
  );
}
