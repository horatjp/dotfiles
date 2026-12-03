/**
 * dotfiles/opencode/statusline/tui.tsx
 * OpenCode(v2)の入力欄の下に、Claude Code・agy と同じ並びのステータスを出す TUI プラグイン。
 *   󰚩 モデル 考える深さ  󰉋 フォルダ  󰘬 ブランチ │ ctx 残り  5h 残り  7d 残り (~日)  mo 残り (~日)
 * 色・電池・残量の丸めは agy/statusline.sh と pi/extensions/opencode-go-usage.ts にそろえる。
 * Go の残りは OpenCode のサーバーからは取れない(Console のアカウント連携が無いと null)ので、
 * 公式資料にある GET /inference/go/v1/usage を OPENCODE_GO_API_KEY で5分ごとに読む。失敗しても表示から外すだけ。
 * install.sh が ~/.config/opencode/cli.json の plugins にこのフォルダを足す(cli.json は OpenCode も書くのでリンクしない)。
 */
import { Plugin } from "@opencode/plugin/tui"
import { createSignal } from "solid-js"

const MUTED = "#6b6f78"
const USAGE_URL = "https://opencode.ai/inference/go/v1/usage"
const INTERVAL_MS = 5 * 60_000
const TIMEOUT_MS = 10_000

type Meter = { remaining: number; resetsAt?: string }
type GoUsage = { rolling?: Meter; weekly?: Meter; monthly?: Meter }

const rgb = (r: number, g: number, b: number) => `#${[r, g, b].map((n) => n.toString(16).padStart(2, "0")).join("")}`
const remainingColor = (n: number) => (n > 50 ? rgb(107, 131, 96) : n >= 20 ? rgb(168, 157, 118) : rgb(200, 96, 90))
const battery = (n: number) => ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"][Math.floor(n / 10 + 0.5)]
const clamp = (n: number) => Math.max(0, Math.min(100, Math.round(n)))

// 応答の1つの枠を読む。使い切り(rate-limited)は残り0、壊れた枠は表示しない。
function readMeter(value: any): Meter | undefined {
  if (value?.status === "rate-limited") return { remaining: 0, resetsAt: value.resetsAt }
  const used = value?.percent
  if (typeof used !== "number" || !Number.isFinite(used) || used < 0 || used > 100) return
  return { remaining: clamp(100 - used), resetsAt: typeof value.resetsAt === "string" ? value.resetsAt : undefined }
}

// 1日を超える枠だけ、戻るまでの日数の目安を出す(Claude・agy と同じ)。
function estimate(resetsAt: string | undefined): string {
  const ms = resetsAt ? Date.parse(resetsAt) - Date.now() : NaN
  return Number.isFinite(ms) && ms > 86_400_000 ? ` (~${Math.ceil(ms / 86_400_000)}d)` : ""
}

export default Plugin.define({
  id: "dotfiles.statusline",
  setup(context) {
    const location = context.location ?? context.data.location.default()
    void context.data.location.model.sync(location)
    void context.data.location.vcs.sync(location)

    const [usage, setUsage] = createSignal<GoUsage>()
    const apiKey = process.env.OPENCODE_GO_API_KEY
    const refresh = async () => {
      try {
        const response = await fetch(USAGE_URL, {
          headers: { Authorization: `Bearer ${apiKey}`, Accept: "application/json" },
          signal: AbortSignal.timeout(TIMEOUT_MS),
          redirect: "error",
        })
        if (!response.ok) throw new Error(`HTTP ${response.status}`)
        const body: any = await response.json()
        setUsage({ rolling: readMeter(body?.usage?.rolling), weekly: readMeter(body?.usage?.weekly), monthly: readMeter(body?.usage?.monthly) })
      } catch {
        setUsage(undefined) // キーが混ざり得るので理由は出さず、Go の表示だけ外す
      }
    }
    let timer: ReturnType<typeof setInterval> | undefined
    if (apiKey) {
      void refresh()
      timer = setInterval(refresh, INTERVAL_MS)
    }

    const modelInfo = () => {
      const current = context.ui.model.current()
      if (!current) return
      const info = context.data.location.model.list(location)?.find((m) => m.providerID === current.providerID && m.modelID === current.modelID)
      return { name: info?.name ?? current.modelID, variant: current.variant, limit: info?.limit.context }
    }

    // 文脈の残り: 最後の圧縮より後で、トークン数を持つ最後の応答が今の文脈を埋めている量(OpenCode の文脈の輪と同じ見方)。
    const contextLeft = (sessionID: string | undefined) => {
      const limit = modelInfo()?.limit
      if (!sessionID || !limit) return
      const messages: any[] = context.data.session.message.list(sessionID) ?? []
      const compaction = messages.findLastIndex((m) => m.type === "compaction" && m.status === "completed")
      const step = messages.findLast((m, i) => m.type === "assistant" && m.tokens && i > compaction)
      if (!step) return
      const t = step.tokens
      const used = t.input + t.output + t.reasoning + t.cache.read + t.cache.write
      return clamp(100 - (used / limit) * 100)
    }

    const unclaim = context.ui.slot({
      after: "prompt.footer",
      render: (input) => {
        const meter = (label: string, m: Meter | undefined, withEstimate: boolean) =>
          m && <span style={{ fg: remainingColor(m.remaining) }}>{`  ${label} ${battery(m.remaining)} ${m.remaining}%${withEstimate ? estimate(m.resetsAt) : ""}`}</span>
        const dir = () => location.directory.replace(/\/+$/, "").split("/").pop() || "/"
        const branch = () => context.data.location.vcs.info(location)?.branch.current
        return (
          <text wrapMode="none">
            {modelInfo() && <span style={{ fg: rgb(167, 154, 124) }}>{`󰚩 ${modelInfo()!.name}${modelInfo()!.variant ? ` ${modelInfo()!.variant}` : ""}  `}</span>}
            <span style={{ fg: rgb(110, 150, 190) }}>{`󰉋 ${dir()}`}</span>
            {branch() && <span style={{ fg: MUTED }}>{`  󰘬 ${branch()}`}</span>}
            <span style={{ fg: MUTED }}>{" │"}</span>
            {contextLeft(input.sessionID) !== undefined && (
              <span style={{ fg: remainingColor(contextLeft(input.sessionID)!) }}>{` ctx ${battery(contextLeft(input.sessionID)!)} ${contextLeft(input.sessionID)}%`}</span>
            )}
            {meter("5h", usage()?.rolling, false)}
            {meter("7d", usage()?.weekly, true)}
            {meter("mo", usage()?.monthly, true)}
          </text>
        )
      },
    })

    return () => {
      clearInterval(timer)
      unclaim()
    }
  },
})
