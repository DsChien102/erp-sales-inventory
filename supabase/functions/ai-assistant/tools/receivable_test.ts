import { assert, assertEquals, assertRejects } from 'jsr:@std/assert@1'
import { customerDueLabel, dueLabel, receivableTool } from './receivable.ts'
import { queryTool } from './query.ts'
import { buildTools, findTool } from './registry.ts'
import { fakeRpc, makeCtx } from './test_util.ts'
import { RpcError, type ToolOutcome } from './tool.ts'

const ID = '11111111-1111-4111-8111-111111111111'
const row = (o: Record<string, unknown>) => ({
  customerId: 'c',
  displayName: 'K',
  phone: '0901234567',
  isActive: true,
  outstandingMinor: 0,
  openOrderCount: 1,
  overdueOrderCount: 0,
  overdueAmountMinor: 0,
  maxOverdueDays: 0,
  nextDueDate: null,
  ...o,
})
const LAN = row({
  customerId: 'c1',
  displayName: 'Lan',
  outstandingMinor: 270000,
  overdueOrderCount: 1,
  overdueAmountMinor: 180000,
  maxOverdueDays: 12,
  nextDueDate: '2026-11-23',
})
const TUAN = row({ customerId: 'c2', displayName: 'Tuấn', outstandingMinor: 90000, nextDueDate: '2026-11-16' })
const HUNG = row({ customerId: 'c3', displayName: 'Hùng', outstandingMinor: 700000, nextDueDate: '2026-11-30' })
const SUMMARY = {
  totalOutstandingMinor: 1060000,
  customerCount: 3,
  overdueCustomerCount: 1,
  overdueAmountMinor: 180000,
  maxOverdueDays: 12,
}
const LIST = { summary: SUMMARY, items: [LAN, TUAN, HUNG], nextCursor: null }

const CUSTOMER = {
  customer: { customerId: ID, displayName: 'Lan', phone: '0901234567', isActive: true },
  outstandingMinor: 270000,
  openOrderCount: 2,
  overdueOrderCount: 1,
  maxOverdueDays: 12,
  openOrders: [
    {
      salesOrderId: 'o1',
      orderCode: 'DH-1',
      completedAt: '2026-10-16T18:30:00+00:00',
      payableMinor: 180000,
      outstandingMinor: 180000,
      dueDate: '2026-11-04',
      overdueDays: 12,
    },
    {
      salesOrderId: 'o2',
      orderCode: 'DH-2',
      completedAt: '2026-11-10T03:00:00+00:00',
      payableMinor: 90000,
      outstandingMinor: 90000,
      dueDate: '2026-11-23',
      overdueDays: 0,
    },
  ],
}

const listRpc = (res: unknown = LIST) => fakeRpc({ 'receivable.list_customer_receivables': res })
const customerRpc = (res: unknown = CUSTOMER) => fakeRpc({ 'receivable.get_customer_receivable': res })

function data(out: ToolOutcome) {
  if (out.kind !== 'data') throw new Error(`expected data, got ${JSON.stringify(out)}`)
  return { model: out.forModel as Record<string, unknown>, block: out.block }
}
const names = (out: ToolOutcome) => data(out).block?.dong.map((d) => d.o.khach)

Deno.test('dueLabel', () => {
  const t = '2026-11-16'
  assertEquals(dueLabel(12, '2026-11-04', t), 'Quá hạn 12 ngày')
  assertEquals(dueLabel(0, '2026-11-16', t), 'Đến hạn hôm nay')
  assertEquals(dueLabel(0, '2026-11-30', t), 'Hẹn 30/11')
  assertEquals(dueLabel(0, null, t), 'Không có hẹn')
})

Deno.test('customerDueLabel: chỉ kèm số tiền khi quá hạn một phần', () => {
  assertEquals(customerDueLabel('Quá hạn 3 ngày', 300000, 317000), 'Quá hạn 3 ngày · 300.000đ')
  assertEquals(customerDueLabel('Quá hạn 3 ngày', 12000000, 18000000), 'Quá hạn 3 ngày · 12.000.000đ')
  assertEquals(customerDueLabel('Quá hạn 3 ngày', 500, 900), 'Quá hạn 3 ngày · 500đ')
  assertEquals(customerDueLabel('Quá hạn 10 ngày', 600000, 600000), 'Quá hạn 10 ngày')
  assertEquals(customerDueLabel('Hẹn 31/01', 0, 1000000), 'Hẹn 31/01')
})

Deno.test('mặc định: mọi khách nợ, giữ thứ tự mức khẩn của RPC', async () => {
  const { rpc, calls } = listRpc()
  const out = await receivableTool.run({}, makeCtx(rpc))
  assertEquals(calls.length, 1)
  assertEquals(calls[0].args, {
    p_tenant_id: 'tenant-1',
    p_actor_id: 'actor-1',
    p_filter: 'all',
    p_search: null,
    p_cursor: null,
    p_page_size: 10,
  })
  assertEquals(names(out), ['Lan', 'Tuấn', 'Hùng'])
  const { block, model } = data(out)
  assertEquals(block?.tieu_de, 'Công nợ khách')
  assertEquals(block?.cot.map((c) => c.khoa), ['khach', 'tinh_trang', 'con_no'])
  assertEquals(block?.dong[0].mo, { loai: 'khach_hang', id: 'c1' })
  assertEquals(block?.dong[0].o, { khach: 'Lan', tinh_trang: 'Quá hạn 12 ngày · 180.000đ', con_no: 270000 })
  assertEquals(model.dong, [
    { khach: 'Lan', tinh_trang: 'Quá hạn 12 ngày · 180.000đ', no_qua_han: 180000, con_no: 270000 },
    { khach: 'Tuấn', tinh_trang: 'Đến hạn hôm nay', no_qua_han: 0, con_no: 90000 },
    { khach: 'Hùng', tinh_trang: 'Hẹn 30/11', no_qua_han: 0, con_no: 700000 },
  ])
})

Deno.test('tổng lấy từ summary, không cộng các dòng đang hiện', async () => {
  const { rpc } = listRpc({ ...LIST, items: [LAN], nextCursor: 'x' })
  const { model } = data(await receivableTool.run({ top_n: 1 }, makeCtx(rpc)))
  assertEquals(model.tong_no, 1060000)
  assertEquals(model.so_khach_no, 3)
  assertEquals(model.tong_no_qua_han, 180000)
  assertEquals(model.so_khach_qua_han, 1)
  assertEquals((model.dong as unknown[]).length, 1)
})

Deno.test('qua_han: thêm cột nợ quá hạn, còn nợ vẫn đứng cuối', async () => {
  const { rpc, calls } = listRpc({ ...LIST, items: [LAN] })
  const { block } = data(await receivableTool.run({ loc: 'qua_han' }, makeCtx(rpc)))
  assertEquals(calls[0].args.p_filter, 'overdue')
  assertEquals(block?.tieu_de, 'Khách nợ quá hạn')
  assertEquals(block?.dong[0].o.tinh_trang, 'Quá hạn 12 ngày')
  assertEquals(block?.dong[0].o.no_qua_han, 180000)
  assertEquals(block?.dong[0].o.con_no, 270000)
  assertEquals(block?.cot.map((c) => c.khoa), ['khach', 'tinh_trang', 'no_qua_han', 'con_no'])
})

Deno.test('so_no: đọc một lần 50 khách, xếp theo số nợ rồi cắt top_n', async () => {
  const { rpc, calls } = listRpc()
  const out = await receivableTool.run({ sap_xep: 'so_no' }, makeCtx(rpc))
  assertEquals(calls.length, 1)
  assertEquals(calls[0].args.p_page_size, 50)
  assertEquals(calls[0].args.p_cursor, null)
  assertEquals(names(out), ['Hùng', 'Lan', 'Tuấn'])
  assertEquals('ghi_chu' in data(out).model, false)
  assertEquals(data(out).block?.tieu_de, 'Công nợ khách')
  assertEquals(names(await receivableTool.run({ sap_xep: 'so_no', top_n: 1 }, makeCtx(rpc))), ['Hùng'])
})

Deno.test('so_no: bằng số nợ thì xếp theo tên', async () => {
  const items = ['Bình', 'Đào', 'An', 'Cúc'].map((displayName) => row({ displayName, outstandingMinor: 1000 }))
  const { rpc } = listRpc({ ...LIST, items })
  assertEquals(names(await receivableTool.run({ sap_xep: 'so_no' }, makeCtx(rpc))), ['An', 'Bình', 'Cúc', 'Đào'])
})

Deno.test('so_no + qua_han: vẫn xếp theo tổng còn nợ', async () => {
  const a = row({ displayName: 'A', outstandingMinor: 500000, overdueAmountMinor: 10000, maxOverdueDays: 1 })
  const b = row({ displayName: 'B', outstandingMinor: 200000, overdueAmountMinor: 150000, maxOverdueDays: 9 })
  const { rpc } = listRpc({ ...LIST, items: [b, a] })
  assertEquals(names(await receivableTool.run({ loc: 'qua_han', sap_xep: 'so_no' }, makeCtx(rpc))), ['A', 'B'])
})

Deno.test('so_no, hơn 50 khách: không đọc thêm, nói rõ phạm vi', async () => {
  const { rpc, calls } = listRpc({ ...LIST, nextCursor: 'x' })
  const { model, block } = data(await receivableTool.run({ sap_xep: 'so_no' }, makeCtx(rpc)))
  assertEquals(calls.length, 1)
  assertEquals(model.ghi_chu, 'Chỉ xét 50 khách có nợ khẩn nhất, có thể còn khách nợ nhiều hơn.')
  assertEquals(block?.tieu_de, 'Công nợ khách (xét 50 khách khẩn nhất)')
})

Deno.test('muc_khan còn trang sau: không cần ghi chú', async () => {
  const { rpc } = listRpc({ ...LIST, nextCursor: 'x' })
  const { model, block } = data(await receivableTool.run({}, makeCtx(rpc)))
  assertEquals('ghi_chu' in model, false)
  assertEquals(block?.tieu_de, 'Công nợ khách')
})

Deno.test('không ai nợ: tổng 0, không có bảng', async () => {
  const summary = Object.fromEntries(Object.keys(SUMMARY).map((k) => [k, 0]))
  const { rpc } = listRpc({ summary, items: [], nextCursor: null })
  const { model, block } = data(await receivableTool.run({}, makeCtx(rpc)))
  assertEquals(model.tong_no, 0)
  assertEquals(block, undefined)
})

Deno.test('một khách: các đơn còn nợ, cũ trước', async () => {
  const { rpc, calls } = customerRpc()
  const { model, block } = data(await receivableTool.run({ khach_hang_id: ID }, makeCtx(rpc)))
  assertEquals(calls.length, 1)
  assertEquals(calls[0].args, { p_tenant_id: 'tenant-1', p_actor_id: 'actor-1', p_customer_partner_id: ID })
  assertEquals(block?.tieu_de, 'Đơn còn nợ — Lan')
  assertEquals(block?.cot.map((c) => c.khoa), ['ma_don', 'ngay_mua', 'tinh_trang', 'con_no'])
  assertEquals(block?.dong.map((d) => d.o), [
    { ma_don: 'DH-1', ngay_mua: '2026-10-17', tinh_trang: 'Quá hạn 12 ngày', con_no: 180000 },
    { ma_don: 'DH-2', ngay_mua: '2026-11-10', tinh_trang: 'Hẹn 23/11', con_no: 90000 },
  ])
  assertEquals(block?.dong[0].mo, { loai: 'don_ban', id: 'o1' })
  assertEquals(model.khach, 'Lan')
  assertEquals(model.tong_no, 270000)
  assertEquals(model.so_don_no, 2)
  assertEquals(model.tong_no_qua_han, 180000)
  assertEquals(model.so_don_qua_han, 1)
})

Deno.test('một khách: nợ quá hạn tính trước khi cắt top_n', async () => {
  const late = { ...CUSTOMER.openOrders[0], salesOrderId: 'o3', orderCode: 'DH-3', outstandingMinor: 50000 }
  const { rpc } = customerRpc({
    ...CUSTOMER,
    outstandingMinor: 320000,
    openOrderCount: 3,
    overdueOrderCount: 2,
    openOrders: [...CUSTOMER.openOrders, late],
  })
  const { model, block } = data(await receivableTool.run({ khach_hang_id: ID, top_n: 1 }, makeCtx(rpc)))
  assertEquals(block?.dong.length, 1)
  assertEquals(model.tong_no, 320000)
  assertEquals(model.so_don_no, 3)
  assertEquals(model.tong_no_qua_han, 230000)
})

Deno.test('một khách + qua_han: bảng chỉ còn đơn quá hạn, tổng giữ nguyên', async () => {
  const { rpc } = customerRpc()
  const { model, block } = data(await receivableTool.run({ khach_hang_id: ID, loc: 'qua_han' }, makeCtx(rpc)))
  assertEquals(block?.dong.map((d) => d.o.ma_don), ['DH-1'])
  assertEquals(model.tong_no, 270000)
})

Deno.test('khách đã hết nợ: tổng 0, không có bảng', async () => {
  const { rpc } = customerRpc({
    ...CUSTOMER,
    outstandingMinor: 0,
    openOrderCount: 0,
    overdueOrderCount: 0,
    maxOverdueDays: 0,
    openOrders: [],
  })
  const { model, block } = data(await receivableTool.run({ khach_hang_id: ID }, makeCtx(rpc)))
  assertEquals(model.tong_no, 0)
  assertEquals(block, undefined)
})

Deno.test('tham số sai ⇒ bad_args, không gọi RPC', async () => {
  const { rpc, calls } = fakeRpc({})
  for (const args of [{ khach_hang_id: 'Lan' }, { loc: 'sap_toi' }, { sap_xep: 'ten' }]) {
    assertEquals((await receivableTool.run(args, makeCtx(rpc))).kind, 'bad_args', JSON.stringify(args))
  }
  assertEquals(calls.length, 0)
})

Deno.test('khách không tồn tại ⇒ bad_args, bảo tìm lại', async () => {
  const { rpc } = customerRpc(new RpcError('NOT_FOUND', 'Customer was not found.'))
  const out = await receivableTool.run({ khach_hang_id: ID }, makeCtx(rpc))
  if (out.kind !== 'bad_args') throw new Error('expected bad_args')
  assert(out.chi_tiet.includes('tim_kiem'))
})

Deno.test('PERMISSION_DENIED được ném tiếp', async () => {
  const denied = new RpcError('PERMISSION_DENIED', 'x')
  await assertRejects(() => receivableTool.run({}, makeCtx(listRpc(denied).rpc)), RpcError)
  await assertRejects(() => receivableTool.run({ khach_hang_id: ID }, makeCtx(customerRpc(denied).rpc)), RpcError)
})

Deno.test('không lộ số điện thoại', async () => {
  const list = await receivableTool.run({}, makeCtx(listRpc().rpc))
  const one = await receivableTool.run({ khach_hang_id: ID }, makeCtx(customerRpc().rpc))
  assertEquals(JSON.stringify(list).includes('0901234567'), false)
  assertEquals(JSON.stringify(one).includes('0901234567'), false)
})

Deno.test('đã đăng ký', () => {
  assert(findTool(buildTools(), 'cong_no_phai_thu') === receivableTool)
})

Deno.test('truy_van chỉ sang cong_no_phai_thu', () => {
  assert(queryTool.declaration.description.includes('cong_no_phai_thu'))
})
