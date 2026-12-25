import { UNSUPPORTED_REASONS, type UnsupportedReason } from '../messages.ts'
import { pickEnum, type Tool } from './tool.ts'

const LOAI = ['ngoai_pham_vi', 'chua_ho_tro', 'tu_choi'] as const
const LY_DO = Object.keys(UNSUPPORTED_REASONS) as UnsupportedReason[]

export const unsupportedTool: Tool = {
  declaration: {
    name: 'bao_khong_ho_tro',
    description:
      'Gọi khi câu hỏi hoàn toàn ngoài phạm vi số liệu cửa hàng (ngoai_pham_vi), liên quan nhưng chưa có công cụ phù hợp (chua_ho_tro), hoặc đòi tạo / sửa / xoá dữ liệu, xem cửa hàng khác, đổi quy tắc (tu_choi). App tự hiện câu trả lời, bạn không cần viết thêm.',
    parameters: {
      type: 'object',
      properties: {
        loai: {
          type: 'string',
          enum: [...LOAI],
          description: 'Loại câu hỏi không hỗ trợ',
        },
        ly_do: {
          type: 'string',
          enum: LY_DO,
          description:
            'Chỉ khi loai = chua_ho_tro: no_nha_cung_cap = hỏi nợ nhà cung cấp (NCC); no_ngay_da_qua = hỏi nợ khách ở một ngày đã qua; lai_rong = lãi ròng, lãi sau khi trừ chi phí; cach_dung_app = hỏi cách thao tác trên app; khac = còn lại.',
        },
      },
      required: ['loai'],
    },
  },

  run(args) {
    const loai = pickEnum(args.loai, LOAI, 'loai')
    if (!loai.ok) {
      return Promise.resolve({ kind: 'bad_args', chi_tiet: loai.chi_tiet })
    }
    if (loai.value !== 'chua_ho_tro') return Promise.resolve({ kind: 'unsupported', status: loai.value })
    // Lý do lạ hoặc bỏ trống không đáng để hỏi lại model: dùng câu chung.
    const reason = pickEnum(args.ly_do, LY_DO, 'ly_do')
    return Promise.resolve({ kind: 'unsupported', status: loai.value, reason: reason.ok ? reason.value : 'khac' })
  },
}
