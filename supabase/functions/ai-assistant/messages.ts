// Câu cố định — nguyên văn AI-0 mục 6, 8.
export const MESSAGES: Record<
  | 'ngoai_pham_vi'
  | 'chua_ho_tro'
  | 'tu_choi'
  | 'khong_quyen'
  | 'het_luot'
  | 'ban'
  | 'cham'
  | 'loi'
  | 'qua_phuc_tap',
  string
> = {
  ngoai_pham_vi:
    'Mình chỉ trả lời được câu hỏi về số liệu cửa hàng như doanh thu, tồn kho, đơn hàng. Bạn thử hỏi "Hôm nay bán được bao nhiêu?" hoặc "Hàng nào sắp hết?" nhé.',
  chua_ho_tro:
    'Mình chưa có số liệu để trả lời câu này. Mình xem được doanh thu, đơn hàng, tồn kho, công nợ khách và dự báo nhập hàng. Bạn thử hỏi "Hàng nào sắp hết?" nhé.',
  tu_choi: 'Mình chỉ xem được số liệu của cửa hàng này, không sửa hay xoá.',
  khong_quyen: 'Bạn không có quyền xem số liệu này. Hãy nhờ chủ cửa hàng.',
  het_luot: 'Cửa hàng đã dùng hết 100 câu hỏi hôm nay. Mai bạn quay lại nhé.',
  ban: 'Trợ lý đang bận, thử lại sau ít phút.',
  cham: 'Trợ lý phản hồi chậm, bạn thử lại nhé.',
  loi: 'Có lỗi khi trả lời. Bạn thử lại nhé.',
  qua_phuc_tap: 'Câu này phức tạp quá, bạn hỏi tách ra nhé.',
}

/** Lý do chưa hỗ trợ (tham số `ly_do` của bao_khong_ho_tro) ⇒ câu nói rõ lý do và câu hỏi thay thế. */
export const UNSUPPORTED_REASONS = {
  no_nha_cung_cap:
    'Mình chỉ xem được nợ của khách hàng, chưa xem được nợ với nhà cung cấp. Bạn thử hỏi "Khách nào đang nợ?" nhé.',
  no_ngay_da_qua:
    'Mình chỉ xem được số nợ hiện tại, chưa xem được nợ ở một ngày đã qua. Bạn thử hỏi "Khách nào đang nợ?" nhé.',
  lai_rong:
    'Mình chưa tính được lãi ròng vì app không ghi các chi phí như tiền điện, tiền thuê, tiền lương. Mình chỉ xem được lãi gộp, bạn thử hỏi "Lãi gộp tháng này bao nhiêu?" nhé.',
  cach_dung_app:
    'Mình chỉ xem số liệu cửa hàng, chưa hướng dẫn được cách dùng app. Bạn thử hỏi "Hôm nay bán được bao nhiêu?" nhé.',
  khac: MESSAGES.chua_ho_tro,
} as const

export type UnsupportedReason = keyof typeof UNSUPPORTED_REASONS
