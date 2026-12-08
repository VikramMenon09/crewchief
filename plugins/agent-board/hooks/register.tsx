import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register } from 'claude-code'

import type { AgentRow, AgentStatus, BoardSession } from '../types'

const PANE = 'agent-board'
const TITLE = 'Agent board'
const MAX_AGENTS = 50
const MAX_PROJECTS = 30
const MAX_REPORT = 4000
const MAX_DESCRIPTION = 200
const INDEX_KEY = 'projects'
const projectKey = (cwd: string) => `project:${cwd}`

type ProjectIndexEntry = { cwd: string; updatedAt: number }

// Bump the shape tag when AgentRow changes: an older value is then read as [].
const rows = atom({ plugin: 'agent-board', key: 'rows' } as const, [] as AgentRow[], {
  shape: 'rows-1',
})
const session = atom({ plugin: 'agent-board', key: 'session' } as const, null as BoardSession | null)
const expanded = atom({ plugin: 'agent-board', key: 'expanded' } as const, [] as string[])
const autoOpenedFor = atom({ plugin: 'agent-board', key: 'autoOpenedFor' } as const, '')
const now = atom({ plugin: 'agent-board', key: 'now' } as const, 0)

// Module variables: lost on a hot reload, and rebuilt lazily by the hooks.
let initing: Promise<BoardSession> | null = null
let ticker: { cancel: () => void } | null = null
let persisting: Promise<void> = Promise.resolve()

const oneLine = (text: string) => text.replace(/\s+/g, ' ').trim()
const firstLine = (text: string) =>
  oneLine(text.split('\n').find(line => line.trim() !== '') ?? '').slice(0, 160)

const newId = (at: number) => `a${at.toString(36)}${Math.random().toString(36).slice(2, 8)}`

function isRow(value: unknown): value is AgentRow {
  const r = value as AgentRow
  return (
    typeof r === 'object' && r !== null &&
    typeof r.id === 'string' && typeof r.subagentType === 'string' &&
    typeof r.model === 'string' && typeof r.description === 'string' &&
    typeof r.status === 'string' && typeof r.startedAt === 'number' &&
    typeof r.sessionId === 'string'
  )
}

const sessionPrefix = (cwd: string) => `session:${encodeURIComponent(cwd)}:`

async function sessionKeys($: EngineInterface, cwd: string): Promise<string[]> {
  const prefix = sessionPrefix(cwd)
  return (await $.store.keys()).filter(key => key.startsWith(prefix))
}

async function loadProject($: EngineInterface, cwd: string): Promise<AgentRow[]> {
  const keys = [projectKey(cwd), ...await sessionKeys($, cwd)]
  const entries = await Promise.all(keys.map(key => $.store.get(key)))
  const byId = new Map<string, AgentRow>()
  for (const entry of entries) {
    const agents = (entry as { agents?: unknown } | undefined)?.agents
    if (!Array.isArray(agents)) continue
    for (const row of agents.filter(isRow)) {
      const previous = byId.get(row.id)
      if (!previous || (row.endedAt ?? row.startedAt) >= (previous.endedAt ?? previous.startedAt)) {
        byId.set(row.id, row)
      }
    }
  }
  return [...byId.values()].sort((a, b) => a.startedAt - b.startedAt).slice(-MAX_AGENTS)
}

async function deleteProject($: EngineInterface, cwd: string): Promise<void> {
  for (const key of await sessionKeys($, cwd)) await $.store.delete(key)
  await $.store.delete(projectKey(cwd))
}

async function loadIndex($: EngineInterface): Promise<ProjectIndexEntry[]> {
  const index = await $.store.get(INDEX_KEY)
  return Array.isArray(index)
    ? index.filter(
        (p): p is ProjectIndexEntry =>
          typeof p?.cwd === 'string' && typeof p?.updatedAt === 'number',
      )
    : []
}

/** Loads (or reloads) this project's history into $.state. */
async function init($: EngineInterface, isSessionStart: boolean): Promise<BoardSession> {
  const [cwd, id] = await Promise.all([$.session.cwd(), $.session.id()])
  const past = await loadProject($, cwd)
  // At session start nothing of ours runs yet; mid-session, only this session's runs can.
  const settled = past.map(r =>
    r.status === 'running' && (isSessionStart || r.sessionId !== id)
      ? { ...r, status: 'unknown' as AgentStatus }
      : r,
  )
  await update($, rows, live => {
    const known = new Set(settled.map(r => r.id))
    return [...settled, ...live.filter(r => !known.has(r.id))].slice(-MAX_AGENTS)
  })
  const current = { id, cwd }
  await update($, session, () => current)
  return current
}

async function ensureInit($: EngineInterface): Promise<BoardSession> {
  const held = await read($, session)
  if (held !== null) return held
  initing ??= init($, false).catch(err => {
    initing = null
    throw err
  })
  return initing
}

/** Writes this project's rows to $.store, capped, without the prompt and with reports cut. */
function persist($: EngineInterface): Promise<void> {
  persisting = persisting.then(async () => {
    const current = await read($, session)
    if (current === null) return
    const owned = (await read($, rows)).filter(row => row.sessionId === current.id)
    const agents = owned.slice(-MAX_AGENTS).map(row => ({
      ...row,
      description: row.description.slice(0, MAX_DESCRIPTION),
      report: row.report === undefined ? undefined : row.report.slice(0, MAX_REPORT),
    }))
    const at = await $.clock.now()
    // A session owns its own key. A simultaneous save to the legacy project summary
    // can be reconstructed from these independent records on the next load.
    const prefix = sessionPrefix(current.cwd)
    const oldKeys = await sessionKeys($, current.cwd)
    // Version keys are immutable, so cleanup cannot delete a concurrent writer's newer snapshot.
    const sessionId = encodeURIComponent(current.id)
    const key = `${prefix}${sessionId}:${newId(at)}`
    const index = (await loadIndex($)).filter(entry => entry.cwd !== current.cwd)
    index.unshift({ cwd: current.cwd, updatedAt: at })
    index.sort((a, b) => b.updatedAt - a.updatedAt)

    for (;;) {
      try {
        await $.store.set(key, { agents, updatedAt: at })
        const combined = await loadProject($, current.cwd)
        await $.store.set(projectKey(current.cwd), { cwd: current.cwd, updatedAt: at, agents: combined })
        await $.store.set(INDEX_KEY, index.slice(0, MAX_PROJECTS))
        const visible = new Set(combined.map(row => encodeURIComponent(row.sessionId)))
        for (const oldKey of oldKeys) {
          const owner = oldKey.slice(prefix.length).split(':')[0] ?? ''
          if (owner === sessionId || !visible.has(owner)) await $.store.delete(oldKey)
        }
        break
      } catch (err) {
        // The engine distinguishes total-store capacity from I/O errors and oversized values.
        const full = /\$\.store\.set: the store would be \d+ characters, over the \d+ limit/.test(String(err))
        const oldest = index[index.length - 1]
        if (!full || !oldest || oldest.cwd === current.cwd) throw err
        await deleteProject($, oldest.cwd)
        index.pop()
      }
    }
    for (const dropped of index.slice(MAX_PROJECTS)) await deleteProject($, dropped.cwd)
  }).catch(err => {
    $.ui.log(`agent-board: could not save history (${String(err)})`, { to: 'debug' })
  })
  return persisting
}

async function refreshStatus($: EngineInterface): Promise<void> {
  const current = await read($, session)
  const mine = (await read($, rows)).filter(r => r.sessionId === current?.id)
  if (mine.length === 0) {
    $.ui.status(undefined)
    return
  }
  const running = mine.filter(r => r.status === 'running').length
  const done = mine.filter(r => r.status === 'completed').length
  const failed = mine.filter(r => r.status === 'failed' || r.status === 'stopped').length
  const parts = [`${running} running`, `${done} done`]
  if (failed > 0) parts.push(`${failed} failed`)
  $.ui.status(`agents: ${parts.join(' · ')}`)
}

/** A 1 s tick while any agent runs, so elapsed times stay live; stops itself. */
function ensureTicker($: EngineInterface): void {
  if (ticker !== null) return
  ticker = $.clock.every(1000, () => {
    void (async () => {
      const list = await read($, rows)
      if (!list.some(r => r.status === 'running')) {
        ticker?.cancel()
        ticker = null
        return
      }
      const at = await $.clock.now()
      await update($, now, () => at)
    })().catch(() => undefined)
  })
}

/** After any change: tick the clock, save, refresh the status line. */
async function changed($: EngineInterface): Promise<void> {
  const at = await $.clock.now()
  await update($, now, () => at)
  await refreshStatus($)
  if ((await read($, rows)).some(r => r.status === 'running')) ensureTicker($)
  void persist($)
}

async function openPane($: EngineInterface) {
  return $.ui.open({ id: PANE, title: TITLE })
}

function elapsed(row: AgentRow, at: number): string {
  if (row.status === 'unknown' && row.endedAt === undefined) return '-'
  const ms = Math.max(0, (row.endedAt ?? Math.max(at, row.startedAt)) - row.startedAt)
  const s = Math.floor(ms / 1000)
  if (s < 60) return `${s}s`
  if (s < 3600) return `${Math.floor(s / 60)}m ${String(s % 60).padStart(2, '0')}s`
  return `${Math.floor(s / 3600)}h ${String(Math.floor((s % 3600) / 60)).padStart(2, '0')}m`
}

const STATUS_LABEL: Record<AgentStatus, string> = {
  running: 'running',
  completed: 'done',
  failed: 'failed',
  stopped: 'stopped',
  unknown: 'unknown (session ended)',
}
const STATUS_COLOR = {
  running: 'warning',
  completed: 'success',
  failed: 'error',
  stopped: 'error',
  unknown: 'inactive',
} as const

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    try {
      await $.command.register({
        name: 'board',
        description: 'Open the agent board (/board clear wipes this project’s history)',
        argumentHint: '[clear]',
      })
      // Same reset as ensureInit: a failed init must not be cached for the session.
      initing = init($, true).catch(err => {
        initing = null
        throw err
      })
      await initing
      await refreshStatus($)
    } catch (err) {
      $.ui.log(`agent-board: start failed (${String(err)})`, { to: 'debug' })
    }
    return next(e)
  })

  // Spawn: record a running row, let the spawn through untouched, then attach the agentId.
  on('agent.spawn', async ($, e, next) => {
    // Workflow agents and teammates never raise agent.report, so they would stay "running".
    if (e.workflow !== undefined || e.isTeammate === true) return next(e)

    let rowId: string | undefined
    // The resumed row as it stood before this spawn, restored if a lower hook denies the wake.
    let previous: AgentRow | undefined
    try {
      const current = await ensureInit($)
      const at = await $.clock.now()
      const resumed = e.resume?.agentId
      const existing = resumed === undefined
        ? undefined
        : (await read($, rows)).find(r => r.agentId === resumed)
      previous = existing === undefined ? undefined : { ...existing }
      rowId = existing?.id ?? newId(at)
      const fresh: AgentRow = {
        id: rowId,
        agentId: resumed,
        parentAgentId: e.parentAgentId,
        subagentType: e.subagentType,
        model: e.model ?? 'inherit',
        description: oneLine(e.description).slice(0, MAX_DESCRIPTION),
        status: 'running',
        startedAt: at,
        sessionId: current.id,
      }
      await update($, rows, list =>
        existing !== undefined
          ? list.map(r => (r.id === rowId ? { ...r, ...fresh, report: undefined, endedAt: undefined } : r))
          : [...list, fresh].slice(-MAX_AGENTS),
      )
      if ((await read($, autoOpenedFor)) !== current.id) {
        await update($, autoOpenedFor, () => current.id)
        void openPane($).catch(() => undefined)
      }
      await changed($)
    } catch {
      rowId = undefined
      previous = undefined
    }

    let result: Awaited<ReturnType<typeof next>>
    try {
      result = await next(e)
    } catch (err) {
      // A lower hook threw: end the row so it cannot run (and tick) forever, then rethrow as is.
      if (rowId !== undefined) {
        const id = rowId
        try {
          const at = await $.clock.now()
          const why = err instanceof Error ? err.message : String(err)
          await update($, rows, list =>
            list.map(r =>
              r.id === id ? { ...r, status: 'failed', endedAt: at, report: `Spawn failed: ${why}` } : r,
            ),
          )
          await changed($)
        } catch {
          // Bookkeeping only; the original error is what propagates.
        }
      }
      throw err
    }

    if (rowId !== undefined) {
      const id = rowId
      const before = previous
      try {
        const at = await $.clock.now()
        await update($, rows, list =>
          list.map(r => {
            if (r.id !== id) return r
            if (result.deny !== undefined) {
              // A denied wake leaves the agent parked: put its earlier result back.
              if (before !== undefined) return before
              return { ...r, status: 'failed', endedAt: at, report: `Spawn refused: ${result.deny}` }
            }
            return { ...r, agentId: result.agentId ?? r.agentId, model: result.model || r.model }
          }),
        )
        await changed($)
      } catch {
        // Bookkeeping only; the spawn's result stands either way.
      }
    }
    return result
  })

  // Report: match by agentId (the id agent.spawn's next(e) answered), then deliver untouched.
  on('agent.report', async ($, e, next) => {
    try {
      const current = await ensureInit($)
      const at = await $.clock.now()
      await update($, rows, list => {
        // The newest row for this agent (a resumed agent reuses its row).
        const hit = [...list].reverse().find(r => r.agentId === e.agentId)
        if (hit === undefined) {
          const orphan: AgentRow = {
            id: newId(at),
            agentId: e.agentId,
            parentAgentId: e.parentAgentId,
            subagentType: e.subagentType,
            model: '?',
            description: '(started before agent-board was watching)',
            status: e.status,
            startedAt: at,
            endedAt: at,
            report: e.text,
            sessionId: current.id,
          }
          return [...list, orphan].slice(-MAX_AGENTS)
        }
        return list.map(r =>
          r.id === hit.id ? { ...r, status: e.status, endedAt: at, report: e.text } : r,
        )
      })
      await changed($)
    } catch {
      // Never block or change a report.
    }
    return next(e)
  })

  on('command.run', { command: 'board' }, async ($, e) => {
    const current = await ensureInit($)
    if (e.args.trim() === 'clear') {
      await update($, rows, () => [])
      await update($, expanded, () => [])
      await persisting
      await deleteProject($, current.cwd)
      await $.store.set(INDEX_KEY, (await loadIndex($)).filter(p => p.cwd !== current.cwd))
      $.ui.status(undefined)
      return { text: 'Agent board cleared for this project.' }
    }
    const opened = await openPane($)
    return {
      text: opened.isPlaced ? 'Agent board opened.' : `Agent board waiting to open (${opened.reason ?? 'not placed'}).`,
    }
  })

  on('ui.render', { component: 'Pane', requestId: PANE }, async ($, e) => {
    const { Box, Button, Text } = $.ui.resolve(e)
    const list = await read($, rows)
    const current = await read($, session)
    const open = await read($, expanded)
    const at = await read($, now)

    if (list.length === 0) {
      return (
        <Box flexDirection="column">
          <Text dimColor>No agents dispatched yet in this project.</Text>
        </Box>
      )
    }

    const count = (...s: AgentStatus[]) => list.filter(r => s.includes(r.status)).length
    const unknown = count('unknown')
    const header =
      `${count('running')} running · ${count('completed')} done · ${count('failed', 'stopped')} failed` +
      (unknown > 0 ? ` · ${unknown} unknown` : '')
    const toggle = (id: string) =>
      update($, expanded, ids => (ids.includes(id) ? ids.filter(x => x !== id) : [...ids, id]))

    return (
      <Box flexDirection="column">
        <Text bold>{header}</Text>
        {[...list].reverse().map(row => {
          const isOpen = open.includes(row.id)
          const isEarlier = row.sessionId !== current?.id
          const report = row.report ?? ''
          return (
            <Box key={`row-${row.id}`} flexDirection="column" marginTop={1}>
              <Button key={row.id} plain onPress={() => toggle(row.id)}>
                <Text color={STATUS_COLOR[row.status]}>{STATUS_LABEL[row.status]}</Text>
                {` ${row.subagentType} · ${row.model} · ${elapsed(row, at)}`}
                {isEarlier ? <Text dimColor> · earlier session</Text> : ''}
              </Button>
              <Text wrap="truncate-end">{row.description || '(no description)'}</Text>
              {report !== '' && !isOpen && <Text dimColor wrap="truncate-end">{firstLine(report)}</Text>}
              {report !== '' && isOpen && <Text>{report}</Text>}
            </Box>
          )
        })}
      </Box>
    )
  })
}
