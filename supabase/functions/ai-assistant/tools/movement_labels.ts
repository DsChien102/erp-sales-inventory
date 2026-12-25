/**
 * Nhãn dòng biến động kho, cùng chữ với màn Thẻ kho
 * (`apps/erp/lib/features/inventory/logic/reports/reports_rules.dart`, `movementLabel`).
 */
export function movementLabel(kind: string, intentType: string | null, reason: string | null): string {
  switch (kind) {
    case 'SALE':
      return intentType === 'RETURN_EXCHANGE' ? 'Đổi hàng' : 'Bán hàng'
    case 'SALE_REVERSAL':
      return intentType === 'SALES_CANCELLATION' ? 'Huỷ đơn' : 'Trả hàng'
    case 'COUNT_LOSS':
    case 'WRITE_OFF':
      switch (reason) {
        case 'DAMAGED':
          return 'Hỏng'
        case 'EXPIRED':
          return 'Hết hạn'
        case 'LOSS':
          return 'Thất thoát'
        default:
          return 'Kiểm kê thiếu'
      }
    default:
      return KIND_LABELS[kind] ?? 'Biến động kho'
  }
}

/** Nhãn khi chỉ có `movement_kind` (view `ai_read.bien_dong_kho`, không có loại chứng từ và lý do). */
export const KIND_LABELS: Record<string, string> = {
  OPENING: 'Tồn đầu',
  RECEIPT: 'Nhận hàng',
  SALE: 'Bán hàng',
  SALE_REVERSAL: 'Huỷ / trả hàng',
  RETURN_IN: 'Trả hàng',
  COUNT_GAIN: 'Kiểm kê thừa',
  COUNT_LOSS: 'Kiểm kê thiếu',
  WRITE_OFF: 'Huỷ hàng',
}
