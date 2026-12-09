/** How one agent's run stands. `unknown` is a run left `running` by an earlier session. */
export type AgentStatus = 'running' | 'completed' | 'failed' | 'stopped' | 'unknown'

/** One row of the board. Never holds the agent's prompt. */
export type AgentRow = {
  /** The row's own id (stable; the button key). */
  id: string
  /** The id `agent.spawn`'s `next(e)` answered; `agent.report` carries the same. */
  agentId?: string
  parentAgentId?: string
  subagentType: string
  model: string
  /** The Agent tool's short description, never the prompt. */
  description: string
  status: AgentStatus
  /** ms since the epoch ($.clock.now()). */
  startedAt: number
  endedAt?: number
  /** The report text (live: whole; in $.store: first 4,000 chars). */
  report?: string
  /** The session that dispatched it. */
  sessionId: string
}

/** The session the board is drawing for. */
export type BoardSession = { id: string; cwd: string }

declare module 'claude-code' {
  interface PluginState {
    'agent-board': {
      /** This project's rows, newest last, at most 50. */
      rows: Shaped<AgentRow[]>
      /** Current session id and working directory; null until first init. */
      session: BoardSession | null
      /** Row ids whose full report is shown. */
      expanded: string[]
      /** Session id the pane was auto-opened for (once per session). */
      autoOpenedFor: string
      /** Clock tick for live elapsed times while an agent runs. */
      now: number
    }
  }
}
