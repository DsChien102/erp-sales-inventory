import { assertEquals } from 'jsr:@std/assert@1'
import { unsupportedTool } from './unsupported.ts'
import { fakeRpc, makeCtx } from './test_util.ts'

Deno.test('loai hợp lệ ⇒ unsupported đúng loại', async () => {
  const { rpc } = fakeRpc({})
  for (const loai of ['ngoai_pham_vi', 'tu_choi'] as const) {
    assertEquals(await unsupportedTool.run({ loai }, makeCtx(rpc)), {
      kind: 'unsupported',
      status: loai,
    })
  }
})

Deno.test('chua_ho_tro kèm lý do; thiếu hoặc lạ ⇒ khac', async () => {
  const { rpc } = fakeRpc({})
  const cases = [['no_nha_cung_cap', 'no_nha_cung_cap'], [undefined, 'khac'], ['linh_tinh', 'khac']] as const
  for (const [ly_do, reason] of cases) {
    assertEquals(await unsupportedTool.run({ loai: 'chua_ho_tro', ly_do }, makeCtx(rpc)), {
      kind: 'unsupported',
      status: 'chua_ho_tro',
      reason,
    })
  }
})

Deno.test('loai lạ ⇒ bad_args', async () => {
  const { rpc } = fakeRpc({})
  assertEquals(
    (await unsupportedTool.run({ loai: 'khac' }, makeCtx(rpc))).kind,
    'bad_args',
  )
})
