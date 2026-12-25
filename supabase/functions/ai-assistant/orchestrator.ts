import { MESSAGES, UNSUPPORTED_REASONS } from './messages.ts'
import type { ModelClient, ModelTurn, Usage } from './model/model_client.ts'
import { findTool } from './tools/registry.ts'
import { RpcError, type Tool, type ToolContext } from './tools/tool.ts'
import type { Status, TableBlock, Turn } from './types.ts'

export const MAX_TOOL_CALLS = 5

/** Nhắc một lần khi trợ lý trả lời có số mà chưa tra dữ liệu (thường là chép số từ lượt trước). */
const NUDGE_USE_TOOL =
  'Câu trả lời vừa rồi có số nhưng bạn chưa gọi công cụ. Hãy gọi công cụ phù hợp để lấy số hiện tại rồi trả lời lại câu hỏi. Đừng nhắc tới lời nhắc này.'

/** Công cụ tra tên ra id; bảng của nó chỉ là bước trung gian nếu id được dùng tiếp. */
const LOOKUP_TOOL = 'tim_kiem'

export type OrchestratorResult = {
  status: Status
  answer: string
  blocks: TableBlock[]
  toolCalls: { name: string; args: Record<string, unknown>; ok: boolean }[]
  usage: Usage
}

export async function answerQuestion(i: {
  question: string
  history: Turn[]
  system: string
  model: ModelClient
  tools: Tool[]
  ctx: ToolContext
  signal?: AbortSignal
}): Promise<OrchestratorResult> {
  const turns: ModelTurn[] = i.history.map((t): ModelTurn =>
    t.role === 'user' ? { role: 'user', text: t.text } : { role: 'model_text', text: t.text }
  )
  turns.push({ role: 'user', text: i.question })

  await Promise.all(i.tools.map((t) => t.prepare?.(i.ctx)))
  const declarations = i.tools.map((t) => t.declaration)
  let blocks: { tool: string; block: TableBlock }[] = []
  const toolCalls: OrchestratorResult['toolCalls'] = []
  const usage: Usage = { inputTokens: 0, outputTokens: 0 }
  let dataCount = 0
  let nudged = false

  const finish = (
    status: Status,
    answer: string,
    withBlocks = true,
  ): OrchestratorResult => ({
    status,
    answer,
    blocks: withBlocks ? blocks.map((b) => b.block) : [],
    toolCalls,
    usage,
  })

  while (true) {
    const result = await i.model.generate({
      system: i.system,
      turns,
      tools: declarations,
      signal: i.signal,
    })
    usage.inputTokens += result.usage.inputTokens
    usage.outputTokens += result.usage.outputTokens

    if (result.kind === 'text') {
      const answer = result.text.trim()
      if (answer === '') return finish('loi', MESSAGES.loi)
      if (dataCount > 0) return finish('ok', answer)
      // Không có số liệu nào từ công cụ: câu trả lời có chữ số là bịa số ⇒ chặn.
      // Tên sản phẩm "Mosaic Retail" có chữ số nhưng không phải số liệu ⇒ bỏ ra trước khi dò.
      if (/\d/.test(answer.replace(/Mosaic Retail/gi, ''))) {
        if (!nudged && toolCalls.length === 0) {
          nudged = true
          turns.push({ role: 'model', raw: result.raw }, { role: 'user', text: NUDGE_USE_TOOL })
          continue
        }
        return finish('chua_ho_tro', MESSAGES.chua_ho_tro, false)
      }
      // Tự viết "chưa hỗ trợ" thay vì gọi bao_khong_ho_tro ⇒ vẫn là câu chưa hỗ trợ (nền vàng).
      if (/chưa hỗ trợ/i.test(answer)) return finish('chua_ho_tro', MESSAGES.chua_ho_tro, false)
      return finish(
        toolCalls.length === 0 ? 'tro_chuyen' : 'chua_ho_tro',
        answer,
        false,
      )
    }

    turns.push({ role: 'model', raw: result.raw })
    const results: { name: string; response: unknown }[] = []

    for (const call of result.calls) {
      if (toolCalls.length >= MAX_TOOL_CALLS) {
        return dataCount > 0 ? finish('ok', MESSAGES.qua_phuc_tap) : finish('chua_ho_tro', MESSAGES.chua_ho_tro, false)
      }

      const tool = findTool(i.tools, call.name)
      if (!tool) {
        toolCalls.push({ name: call.name, args: call.args, ok: false })
        results.push({
          name: call.name,
          response: { loi: 'khong_co_cong_cu' },
        })
        continue
      }

      try {
        const outcome = await tool.run(call.args, i.ctx)
        if (outcome.kind === 'unsupported') {
          toolCalls.push({ name: call.name, args: call.args, ok: true })
          const answer = outcome.reason ? UNSUPPORTED_REASONS[outcome.reason] : MESSAGES[outcome.status]
          return finish(outcome.status, answer, false)
        }
        if (outcome.kind === 'bad_args') {
          toolCalls.push({ name: call.name, args: call.args, ok: false })
          results.push({
            name: call.name,
            response: { loi: 'tham_so_sai', chi_tiet: outcome.chi_tiet },
          })
          continue
        }
        toolCalls.push({ name: call.name, args: call.args, ok: true })
        dataCount++
        if (outcome.block) {
          if (call.name !== LOOKUP_TOOL) {
            const args = JSON.stringify(call.args)
            blocks = blocks.filter((b) =>
              b.tool !== LOOKUP_TOOL || !b.block.dong.some((d) => d.mo && args.includes(d.mo.id))
            )
          }
          blocks.push({ tool: call.name, block: outcome.block })
        }
        results.push({ name: call.name, response: outcome.forModel })
      } catch (e) {
        toolCalls.push({ name: call.name, args: call.args, ok: false })
        if (e instanceof RpcError) {
          if (e.code === 'PERMISSION_DENIED') {
            return finish('khong_quyen', MESSAGES.khong_quyen, false)
          }
          results.push({
            name: call.name,
            response: { loi: 'khong_doc_duoc_du_lieu' },
          })
          continue
        }
        throw e
      }
    }

    turns.push({ role: 'tool_results', results })
  }
}
