import { vnDate } from '../period.ts'
import type { TableBlock } from '../types.ts'
import { redactPersonal } from './redact.ts'
import {
  asArray,
  clampInt,
  isRecord,
  pickEnum,
  RpcError,
  type Tool,
  type ToolContext,
  type ToolOutcome,
  UUID_RE,
} from './tool.ts'

const LOC = ['tat_ca', 'qua_han'] as const
const SAP_XEP = ['muc_khan', 'so_no'] as const
type Loc = (typeof LOC)[number]
type SapXep = (typeof SAP_XEP)[number]

/** RPC chỉ xếp theo mức khẩn; hỏi "nợ nhiều nhất" thì xét ngần này khách rồi tự xếp. */
const SORT_SCOPE = 50

const FIND_CUSTOMER = 'hãy gọi tim_kiem (loai = khach_hang) để lấy id'

function num(v: unknown): number {
  const n = Number(v ?? 0)
  return Number.isFinite(n) ? n : 0
}

function dateOrNull(v: unknown): string | null {
  return typeof v === 'string' ? v : null
}

/** Chữ tình trạng theo TH-06 BR-30. */
export function dueLabel(overdueDays: number, dueDate: string | null, today: string): string {
  if (overdueDays > 0) return `Quá hạn ${overdueDays} ngày`
  if (!dueDate) return 'Không có hẹn'
  if (dueDate === today) return 'Đến hạn hôm nay'
  const [, m, d] = dueDate.split('-')
  return `Hẹn ${d}/${m}`
}

/**
 * Khách chỉ quá hạn một phần: kèm số tiền quá hạn ("Quá hạn 3 ngày · 300.000đ", chữ như TH-06
 * US-01.2 FR-04), để không hiểu nhầm cả số còn nợ đã quá hạn.
 */
export function customerDueLabel(due: string, overdueMinor: number, outstandingMinor: number): string {
  if (overdueMinor <= 0 || overdueMinor >= outstandingMinor) return due
  return `${due} · ${String(overdueMinor).replace(/\B(?=(\d{3})+$)/g, '.')}đ`
}

async function listCustomers(loc: Loc, sapXep: SapXep, topN: number, ctx: ToolContext): Promise<ToolOutcome> {
  const byAmount = sapXep === 'so_no'
  const overdueOnly = loc === 'qua_han'
  const res = await ctx.rpc('receivable', 'list_customer_receivables', {
    p_tenant_id: ctx.tenantId,
    p_actor_id: ctx.actorId,
    p_filter: overdueOnly ? 'overdue' : 'all',
    p_search: null,
    p_cursor: null,
    p_page_size: byAmount ? SORT_SCOPE : topN,
  })
  const page = isRecord(res) ? res : {}
  const summary = isRecord(page.summary) ? page.summary : {}
  const partial = byAmount && typeof page.nextCursor === 'string'

  const customers = asArray(page.items).map((r) => {
    const due = dueLabel(num(r.maxOverdueDays), dateOrNull(r.nextDueDate), ctx.today)
    const no_qua_han = num(r.overdueAmountMinor)
    const con_no = num(r.outstandingMinor)
    return {
      id: r.customerId,
      due,
      khach: String(r.displayName ?? ''),
      tinh_trang: customerDueLabel(due, no_qua_han, con_no),
      no_qua_han,
      con_no,
    }
  })
  if (byAmount) customers.sort((a, b) => b.con_no - a.con_no || a.khach.localeCompare(b.khach, 'vi'))
  const top = customers.slice(0, topN)

  // "Còn nợ" phải đứng cuối: iPhone lấy cột số cuối cùng làm số lớn bên phải.
  const block: TableBlock = {
    loai: 'bang',
    tieu_de: (overdueOnly ? 'Khách nợ quá hạn' : 'Công nợ khách') +
      (partial ? ` (xét ${SORT_SCOPE} khách khẩn nhất)` : ''),
    cot: [
      { khoa: 'khach', ten: 'Khách', kieu: 'chu' },
      { khoa: 'tinh_trang', ten: 'Tình trạng', kieu: 'chu' },
      ...(overdueOnly ? [{ khoa: 'no_qua_han', ten: 'Nợ quá hạn', kieu: 'tien' as const }] : []),
      { khoa: 'con_no', ten: 'Còn nợ', kieu: 'tien' },
    ],
    dong: top.map(({ id, due, no_qua_han, ...o }) => ({
      // Bảng quá hạn đã có cột "Nợ quá hạn" nên nhãn không cần lặp lại số tiền.
      o: overdueOnly ? { ...o, tinh_trang: due, no_qua_han } : o,
      ...(typeof id === 'string' ? { mo: { loai: 'khach_hang' as const, id } } : {}),
    })),
  }

  return {
    kind: 'data',
    forModel: redactPersonal({
      tong_no: num(summary.totalOutstandingMinor),
      so_khach_no: num(summary.customerCount),
      tong_no_qua_han: num(summary.overdueAmountMinor),
      so_khach_qua_han: num(summary.overdueCustomerCount),
      ...(partial ? { ghi_chu: `Chỉ xét ${SORT_SCOPE} khách có nợ khẩn nhất, có thể còn khách nợ nhiều hơn.` } : {}),
      dong: top.map(({ id: _id, due: _due, ...r }) => r),
    }),
    ...(top.length > 0 ? { block } : {}),
  }
}

async function listOrders(customerId: string, loc: Loc, topN: number, ctx: ToolContext): Promise<ToolOutcome> {
  let res: unknown
  try {
    res = await ctx.rpc('receivable', 'get_customer_receivable', {
      p_tenant_id: ctx.tenantId,
      p_actor_id: ctx.actorId,
      p_customer_partner_id: customerId,
    })
  } catch (e) {
    if (e instanceof RpcError && e.code === 'NOT_FOUND') {
      return { kind: 'bad_args', chi_tiet: `không có khách này; ${FIND_CUSTOMER}` }
    }
    throw e
  }
  const detail = isRecord(res) ? res : {}
  const customer = isRecord(detail.customer) ? detail.customer : {}
  const name = String(customer.displayName ?? '')

  const orders = asArray(detail.openOrders).map((o) => ({
    id: o.salesOrderId,
    overdue: num(o.overdueDays) > 0,
    o: {
      ma_don: String(o.orderCode ?? ''),
      ngay_mua: vnDate(o.completedAt),
      tinh_trang: dueLabel(num(o.overdueDays), dateOrNull(o.dueDate), ctx.today),
      con_no: num(o.outstandingMinor),
    },
  }))
  const overdue = orders.filter((o) => o.overdue)
  const top = (loc === 'qua_han' ? overdue : orders).slice(0, topN)

  const block: TableBlock = {
    loai: 'bang',
    tieu_de: `Đơn còn nợ — ${name}`,
    cot: [
      { khoa: 'ma_don', ten: 'Mã đơn', kieu: 'chu' },
      { khoa: 'ngay_mua', ten: 'Ngày mua', kieu: 'ngay' },
      { khoa: 'tinh_trang', ten: 'Tình trạng', kieu: 'chu' },
      { khoa: 'con_no', ten: 'Còn nợ', kieu: 'tien' },
    ],
    dong: top.map(({ id, o }) => ({
      o,
      ...(typeof id === 'string' ? { mo: { loai: 'don_ban' as const, id } } : {}),
    })),
  }

  return {
    kind: 'data',
    forModel: redactPersonal({
      khach: name,
      tong_no: num(detail.outstandingMinor),
      so_don_no: num(detail.openOrderCount),
      // Chỉ phần của các đơn đã quá hạn, không phải cả số nợ của khách (BR-11)
      tong_no_qua_han: overdue.reduce((sum, { o }) => sum + o.con_no, 0),
      so_don_qua_han: num(detail.overdueOrderCount),
      dong: top.map(({ o }) => o),
    }),
    ...(top.length > 0 ? { block } : {}),
  }
}

export const receivableTool: Tool = {
  declaration: {
    name: 'cong_no_phai_thu',
    description:
      'Xem công nợ phải thu của khách TẠI LÚC HỎI: khách nào đang nợ, ai nợ nhiều nhất (sap_xep = so_no), tổng nợ, nợ quá hạn (loc = qua_han), hoặc các đơn còn nợ của MỘT khách (khach_hang_id, lấy từ tim_kiem loai = khach_hang). Không có số nợ ở ngày trong quá khứ và không có số tiền đã thu nợ theo kỳ.',
    parameters: {
      type: 'object',
      properties: {
        loc: {
          type: 'string',
          enum: [...LOC],
          description: 'tat_ca (mặc định) hoặc qua_han: chỉ khách / đơn đã quá hạn',
        },
        sap_xep: {
          type: 'string',
          enum: [...SAP_XEP],
          description: 'muc_khan (mặc định): quá hạn lâu nhất trước; so_no: nợ nhiều nhất trước',
        },
        khach_hang_id: {
          type: 'string',
          description: 'id khách lấy từ tim_kiem; có thì trả các đơn còn nợ của khách đó, bỏ qua sap_xep',
        },
        top_n: {
          type: 'integer',
          description: 'Số dòng tối đa (1-20, mặc định 10)',
        },
      },
    },
  },

  async run(args, ctx) {
    const loc = pickEnum(args.loc, LOC, 'loc', 'tat_ca')
    if (!loc.ok) return { kind: 'bad_args', chi_tiet: loc.chi_tiet }
    const sapXep = pickEnum(args.sap_xep, SAP_XEP, 'sap_xep', 'muc_khan')
    if (!sapXep.ok) return { kind: 'bad_args', chi_tiet: sapXep.chi_tiet }
    const topN = clampInt(args.top_n, 1, 20, 10)

    const id = args.khach_hang_id
    if (id === undefined || id === null) return await listCustomers(loc.value, sapXep.value, topN, ctx)
    if (typeof id !== 'string' || !UUID_RE.test(id)) {
      return { kind: 'bad_args', chi_tiet: `khach_hang_id không hợp lệ; ${FIND_CUSTOMER}` }
    }
    return await listOrders(id, loc.value, topN, ctx)
  },
}
