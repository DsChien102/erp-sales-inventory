/// "20" / "2.5" (bỏ ".0"). (trước đây ở ProductConversionUnitItem).
String formatConversionRate(double r) =>
    r == r.roundToDouble() ? r.toInt().toString() : r.toString();

/// `persisted`: phiên này đã lưu / đổi được gì.
/// Chân "Lưu thay đổi" của màn đơn vị bật khi còn thứ chưa lưu (← `unitsSaveEnabled`
/// của prototype, thêm "đang thêm quy đổi đã gõ tên").
bool unitsFooterSaveEnabled({
  required bool persisted,
  required bool editingBase,
  required String baseInput,
  required String baseName,
  required bool adding,
  required String convName,
}) {
  if (persisted) return true;
  if (adding && convName.trim().isNotEmpty) return true;
  if (!editingBase) return false;
  return baseInput.trim().toLowerCase() != baseName.trim().toLowerCase();
}
