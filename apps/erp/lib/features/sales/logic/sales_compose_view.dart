import 'dart:ui';

import 'package:erp/core/config/wide_layout.dart';

import 'sales_draft_list_state.dart';

/// Ngưỡng rẽ bố cục SG-02 và mọi lớp phủ mở từ SG-02 (T5-F2 Q1):
/// web chỉ dùng khi `isWideSize` (rộng ≥ 840 và cao ≥ 480) **và** rộng ≥ 1024.
const double composeWebMinWidth = 1024;

bool composeUsesWebLayout(Size size) =>
    isWideSize(size) && size.width >= composeWebMinWidth;

/// Kết quả tính độ rộng cột bảng giỏ hàng web theo bề ngang cửa sổ (T5-F2 Q2).
final class SalesComposeWebLayout {
  const SalesComposeWebLayout({
    required this.sideWidth,
    required this.showAmount,
    required this.productWidth,
  });

  final double sideWidth;
  final bool showAmount;
  final double productWidth;
}

SalesComposeWebLayout salesComposeWebLayout(double width) {
  final sideWidth = width >= 1240 ? 380.0 : 320.0;
  // rowWidth = width - 64 (lề trang) - 16 (khe cột) - side - 2 (viền) - 28 (đệm dòng 16 + 12)
  final rowWidth = width - 64 - 16 - sideWidth - 2 - 28;
  // 526 = 150 + 120 + 120 + 72 + 4 * 16
  if (rowWidth - 526 >= 220) {
    return SalesComposeWebLayout(
      sideWidth: sideWidth,
      showAmount: true,
      productWidth: rowWidth - 526,
    );
  }
  return SalesComposeWebLayout(
    sideWidth: sideWidth,
    showAmount: false,
    productWidth: rowWidth - 390,
  );
}

/// "Đơn nháp (N)" = nháp của tôi (`counts.mine`), fallback `totalCount` (T5-F2 Q3).
/// Trả `null` khi đang ở trạng thái khởi tạo hoặc tải lần đầu để hiện khung chờ.
int? composeDraftCount(SalesDraftListState state) {
  if (state is SalesDraftListInitial) return null;
  if (state is SalesDraftListLoading && state.isFirstLoad) return null;
  return state.counts?.mine ?? state.totalCount;
}

/// Phụ đề dòng khách hàng trên SG-02 (T5-F2 Q20).
String composeCustomerSubtitle({
  required bool isWalkIn,
  String? phone,
}) {
  if (isWalkIn) return 'Không bắt buộc thông tin';
  final trimmed = (phone ?? '').trim();
  return trimmed.isEmpty ? 'Chưa có số điện thoại' : trimmed;
}

/// Web: chỉ gạch ngang giá niêm yết khi giá áp dụng thấp hơn giá niêm yết (T5-F2 Q15).
bool composeShowsStrikePrice({
  required int appliedMinor,
  required int? listMinor,
}) {
  return listMinor != null && appliedMinor < listMinor;
}

sealed class ComposeQtyCommit {
  const ComposeQtyCommit();
}

final class ComposeQtyKeep extends ComposeQtyCommit {
  const ComposeQtyKeep();
}

final class ComposeQtySet extends ComposeQtyCommit {
  const ComposeQtySet(this.quantity);

  final int quantity;
}

/// Parse ô số lượng gõ thẳng trên web (T5-F2 Q13).
ComposeQtyCommit parseComposeQuantityInput(
  String raw, {
  required int current,
}) {
  final parsed = int.tryParse(raw.trim());
  if (parsed == null || parsed <= 0 || parsed == current) {
    return const ComposeQtyKeep();
  }
  return ComposeQtySet(parsed);
}
