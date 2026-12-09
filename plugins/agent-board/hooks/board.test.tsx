import { expect, mock, test } from 'claude-code/testing'
import type { MockClock } from 'claude-code/testing'

const CWD = '/proj'
const SID = 'sess-now'
const KEY = `project:${CWD}`
const START = 1_000_000

const PANE = {
  plugin: 'agent-board',
  component: 'Pane',
  requestId: 'agent-board',
  props: {
    title: 'Agent board',
    isFocused: false,
    bodyColumns: 80,
    placement: 'dock',
    scroll: { offset: 0, bodyRows: 40 },
    view: {},
  },
} as const

const ORIGIN = { kind: 'composer' } as const
const PRESENTATION = { isFullscreen: false, columns: 80 } as const

type Harness = {
  clock: MockClock
  statuses: Array<string | undefined>
  opened: string[]
  spawned: Array<Record<string, unknown>>
  reported: Array<Record<string, unknown>>
  spawn: (over?: Record<string, unknown>) => Promise<Record<string, any>>
  report: (agentId: string, status: 'completed' | 'failed' | 'stopped', text: string) => Promise<Record<string, any>>
  run: (args?: string) => Promise<Record<string, any>>
  flush: () => Promise<void>
  rows: () => Promise<any[]>
  stored: () => Promise<any>
  storedIndex: () => Promise<any>
  store: Map<string, unknown>
}

/** Stands in for everything beneath the mod: clock, store, session ids, panes, status line. */
function harness(
  $: any,
  on: any,
  entries: Record<string, unknown> = {},
  opts: { deny?: string; placed?: { isPlaced: boolean; reason?: string }; failSave?: boolean } = {},
): Harness {
  const clock = mock.clock(on, { now: START })
  // The store sits beneath the mod and the `$` a test holds has no `store` noun, so the test
  // keeps its own in a Map (JSON-cloned, as the engine's store holds values) to read back.
  const store = new Map<string, unknown>(Object.entries(entries).map(([k, v]) => [k, structuredClone(v)]))
  on('store.get', (_: unknown, e: { key: string }) => ({ value: structuredClone(store.get(e.key)) }))
  on('store.set', (_: unknown, e: { key: string; value: unknown }) => {
    if (opts.failSave) throw new Error("storage temporarily unavailable")
    store.set(e.key, structuredClone(e.value))
    return { value: undefined }
  })
  on('store.delete', (_: unknown, e: { key: string }) => {
    store.delete(e.key)
    return { value: undefined }
  })
  on('store.keys', () => ({ value: [...store.keys()] }))
  // Every write the mod makes to its `rows` atom: the last one is the board's live rows.
  let liveRows: any[] = []
  on('state.set', (_: unknown, e: { key: string; value: unknown }, next: (e: unknown) => unknown) => {
    if (e.key === 'rows') {
      const v = e.value as { value?: any[] } | any[]
      liveRows = Array.isArray(v) ? v : (v.value ?? [])
    }
    return next(e)
  })
  const statuses: Array<string | undefined> = []
  const opened: string[] = []
  const spawned: Array<Record<string, unknown>> = []
  const reported: Array<Record<string, unknown>> = []
  let n = 0

  on('session.cwd', () => ({ value: CWD }))
  on('session.id', () => ({ value: SID }))
  on('command.register', () => ({ value: { command: 'board' } }))
  on('ui.open', (_: unknown, e: { id: string }) => {
    opened.push(e.id)
    return { value: opts.placed ?? { isPlaced: true } }
  })
  on('ui.status', (_: unknown, e: { text: string | undefined }) => {
    statuses.push(e.text)
    return { value: undefined }
  })
  on('ui.log', () => ({ value: undefined }))
  on('session.start', (_: unknown, e: { cwd: string }) => ({ cwd: e.cwd }))
  on('agent.spawn', (_: unknown, e: Record<string, unknown>) => {
    spawned.push(e)
    if (opts.deny !== undefined) return { deny: opts.deny }
    n += 1
    return { model: 'sonnet-resolved', agentId: `ag${n}` }
  })
  on('agent.report', (_: unknown, e: Record<string, unknown>) => {
    reported.push(e)
    return { text: `delivered:${String(e.text)}` }
  })

  const flush = async () => {
    // Persisting runs unawaited: let the mocked clock settle until the store stops changing.
    let last = ''
    for (let i = 0; i < 20; i++) {
      await clock.settle()
      const now = JSON.stringify([store.get(KEY), store.get('projects')])
      if (now === last) return
      last = now
    }
  }

  return {
    clock, statuses, opened, spawned, reported, flush,
    rows: async () => liveRows,
    stored: async () => store.get(KEY),
    storedIndex: async () => store.get('projects'),
    store,
    spawn: async (over = {}) =>
      $.agent.spawn({
        tool_use_id: `tu${spawned.length}`,
        prompt: 'SECRET-PROMPT do the thing',
        description: 'Scan the repo',
        subagentType: 'Explore',
        provider: { kind: 'core' },
        model: 'haiku',
        parentModel: 'opus',
        background: false,
        fork: false,
        ...over,
      }),
    report: async (agentId, status, text) =>
      $.agent.report({ agentId, subagentType: 'Explore', provider: { kind: 'core' }, status, text }),
    run: async (args = '') =>
      $.command.run({ command: 'board', args, origin: ORIGIN, presentation: PRESENTATION }),
  }
}

test('spawn adds a running row with type, model and description, and returns next unchanged', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  const result = await h.spawn({ description: 'Scan the repo', subagentType: 'Explore', model: 'haiku' })

  // next was called (the bottom hook saw the spawn) and its answer came back untouched.
  expect(h.spawned.length).toBe(1)
  expect(result).toEqual({ model: 'sonnet-resolved', agentId: 'ag1' })

  const rows = await h.rows()
  expect(rows.length).toBe(1)
  expect(rows[0]).toMatchObject({
    subagentType: 'Explore',
    description: 'Scan the repo',
    status: 'running',
    sessionId: SID,
    agentId: 'ag1',
    model: 'sonnet-resolved',
    startedAt: START,
  })
})

test('the prompt text is stored nowhere, in state or in the store', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  await h.spawn({ prompt: 'SECRET-PROMPT api key sk-123 do the thing' })
  await h.flush()

  expect(JSON.stringify(await h.rows())).not.toContain('SECRET-PROMPT')
  const stored = await h.stored()
  expect(stored).toBeDefined()
  expect(JSON.stringify(stored)).not.toContain('SECRET-PROMPT')
  expect(JSON.stringify(stored)).not.toContain('sk-123')
  expect(JSON.stringify(await h.storedIndex())).not.toContain('SECRET-PROMPT')
  // The row itself did reach the store, so the absence above means something.
  expect(stored.agents[0]).toMatchObject({ description: 'Scan the repo', status: 'running' })
})

test('a spawn the engine refuses is returned as is and its row is marked failed', async ($, on) => {
  const h = harness($, on, {}, { deny: 'no budget' })
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  const result = await h.spawn()

  expect(result).toEqual({ deny: 'no budget' })
  const rows = await h.rows()
  expect(rows.length).toBe(1)
  expect(rows[0]).toMatchObject({ status: 'failed', report: 'Spawn refused: no budget' })
})

test('a workflow agent and a teammate spawn pass through without a row', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  const wf = await h.spawn({ workflow: { runId: 'r1', agentIndex: 0 } })
  const mate = await h.spawn({ isTeammate: true })

  expect(h.spawned.length).toBe(2)
  expect(wf).toEqual({ model: 'sonnet-resolved', agentId: 'ag1' })
  expect(mate).toEqual({ model: 'sonnet-resolved', agentId: 'ag2' })
  expect((await h.rows()).length).toBe(0)
})

test('a multi-line description is collapsed to one line and cut to 200 chars', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  await h.spawn({ description: `  first\n\n  second\tthird ${'x'.repeat(300)}` })

  const [row] = await h.rows()
  expect(row.description.startsWith('first second third x')).toBe(true)
  expect(row.description.length).toBe(200)
})

test('resuming an agent reuses its row, resets it to running and clears the old report', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  await h.spawn()
  await h.report('ag1', 'completed', 'first report')
  expect((await h.rows())[0]).toMatchObject({ status: 'completed', report: 'first report' })

  await h.spawn({ resume: { agentId: 'ag1' }, description: 'Second pass' })

  const rows = await h.rows()
  expect(rows.length).toBe(1)
  expect(rows[0].status).toBe('running')
  expect(rows[0].description).toBe('Second pass')
  expect(rows[0].report).toBeUndefined()
  expect(rows[0].endedAt).toBeUndefined()
})

for (const status of ['completed', 'failed', 'stopped'] as const) {
  test(`a report with a matching agentId flips the row to ${status} and stores the text`, async ($, on) => {
    const h = harness($, on)
    await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
    await h.spawn()
    await h.clock.advance(5000)

    const delivered = await h.report('ag1', status, `the ${status} text`)

    // The report is delivered through next untouched.
    expect(h.reported.length).toBe(1)
    expect(delivered).toEqual({ text: `delivered:the ${status} text` })
    const rows = await h.rows()
    expect(rows.length).toBe(1)
    expect(rows[0]).toMatchObject({ status, report: `the ${status} text`, endedAt: START + 5000 })
  })
}

test('an unmatched report adds a row marked as started before the board was watching', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  await h.spawn()

  await h.report('ghost', 'failed', 'boom')

  const rows = await h.rows()
  expect(rows.length).toBe(2)
  expect(rows[1]).toMatchObject({
    agentId: 'ghost',
    status: 'failed',
    report: 'boom',
    model: '?',
    description: '(started before agent-board was watching)',
  })
  // The matched row is untouched.
  expect(rows[0].status).toBe('running')
})

test('the pane shows the empty state when no agent has been dispatched', async ($, on) => {
  harness($, on)
  for (const surface of ['terminal', 'desktop'] as const) {
    const ui = await $.ui.mount({ ...PANE, surface })
    expect((await ui.find({ type: 'Text' }))?.text).toBe('No agents dispatched yet in this project.')
    expect(await ui.find({ type: 'Button' })).toBeUndefined()
    await ui.unmount()
  }
})

test('the pane header counts running, done and failed agents, stopped included', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  for (let i = 0; i < 5; i++) await h.spawn({ description: `job ${i}` })
  await h.report('ag1', 'completed', 'ok one')
  await h.report('ag2', 'completed', 'ok two')
  await h.report('ag3', 'failed', 'bad')
  await h.report('ag4', 'stopped', 'halted')

  for (const surface of ['terminal', 'desktop'] as const) {
    const ui = await $.ui.mount({ ...PANE, surface })
    expect((await ui.find({ type: 'Text', text: /running/ }))?.text).toBe('1 running · 2 done · 2 failed')
    expect((await ui.findAll({ type: 'Button' })).length).toBe(5)
    await ui.unmount()
  }
})

test('clicking a row expands its full report and clicking again collapses it', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  await h.spawn()
  await h.report('ag1', 'completed', 'Summary line\nDETAIL-SECOND-LINE')

  for (const surface of ['terminal', 'desktop'] as const) {
    const ui = await $.ui.mount({ ...PANE, surface })
    const button = await ui.find({ type: 'Button' })
    expect(button).toBeDefined()
    const key = button!.key!

    // Collapsed: only the first line of the report.
    expect((await ui.find({ type: 'Text', text: /Summary line/ }))?.text).toBe('Summary line')
    expect(await ui.find({ type: 'Text', text: /DETAIL-SECOND-LINE/ })).toBeUndefined()

    await ui.press({ key })
    expect((await ui.find({ type: 'Text', text: /DETAIL-SECOND-LINE/ }))?.text).toBe(
      'Summary line\nDETAIL-SECOND-LINE',
    )

    await ui.press({ key })
    expect(await ui.find({ type: 'Text', text: /DETAIL-SECOND-LINE/ })).toBeUndefined()
    expect((await ui.find({ type: 'Text', text: /Summary line/ }))?.text).toBe('Summary line')
    await ui.unmount()
  }
})

test('the first spawn of a session opens the pane, once', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  await h.spawn()
  await h.spawn()
  await h.clock.settle()

  expect(h.opened).toEqual(['agent-board'])
})

test('/board opens the pane and answers with text', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  const out = await h.run('')

  expect(out).toEqual({ text: 'Agent board opened.' })
  expect(h.opened).toEqual(['agent-board'])
})

test('/board says the pane is waiting when the engine could not place it', async ($, on) => {
  const h = harness($, on, {}, { placed: { isPlaced: false, reason: 'no room' } })
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  const out = await h.run('')

  expect(out.text).toBe('Agent board waiting to open (no room).')
})

test('/board clear empties this project: state, store and status line', async ($, on) => {
  const h = harness($, on, { projects: [{ cwd: '/other', updatedAt: 5 }], 'project:/other': { agents: [] } })
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  await h.spawn()
  await h.report('ag1', 'completed', 'done')
  await h.flush()
  expect((await h.stored()).agents.length).toBe(1)

  const out = await h.run('clear')

  expect(out).toEqual({ text: 'Agent board cleared for this project.' })
  expect(await h.rows()).toEqual([])
  expect(await h.stored()).toBeUndefined()
  expect(h.statuses[h.statuses.length - 1]).toBeUndefined()
  // Only this project leaves the index; another project's history stays.
  expect(await h.storedIndex()).toEqual([{ cwd: '/other', updatedAt: 5 }])
  expect(h.store.get('project:/other')).toEqual({ agents: [] })

  const ui = await $.ui.mount({ ...PANE, surface: 'desktop' })
  expect((await ui.find({ type: 'Text' }))?.text).toBe('No agents dispatched yet in this project.')
  await ui.unmount()
})

test('/board clear tolerates surrounding whitespace in its argument', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  await h.spawn()

  const out = await h.run('  clear  ')

  expect(out.text).toBe('Agent board cleared for this project.')
  expect(await h.rows()).toEqual([])
})

test('the 51st agent drops the oldest: the board holds 50', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  for (let i = 1; i <= 51; i++) await h.spawn({ description: `job ${i}` })
  await h.flush()

  const rows = await h.rows()
  expect(rows.length).toBe(50)
  expect(rows[0].description).toBe('job 2')
  expect(rows[49].description).toBe('job 51')
  const stored = await h.stored()
  expect(stored.agents.length).toBe(50)
  expect(stored.agents[0].description).toBe('job 2')
})

test('a report is cut to 4000 chars in the store but kept whole live', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  await h.spawn()

  await h.report('ag1', 'completed', 'r'.repeat(5000))
  await h.flush()

  expect((await h.rows())[0].report.length).toBe(5000)
  expect((await h.stored()).agents[0].report.length).toBe(4000)
})

test('a report of exactly 4000 chars is stored whole', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  await h.spawn()

  await h.report('ag1', 'completed', 'r'.repeat(4000))
  await h.flush()

  expect((await h.stored()).agents[0].report.length).toBe(4000)
})

const oldRun = {
  id: 'aold1',
  agentId: 'agOld',
  subagentType: 'Explore',
  model: 'haiku',
  description: 'left running by an earlier session',
  status: 'running',
  startedAt: 100,
  sessionId: 'sess-earlier',
}

test('a running row from an earlier session shows as unknown (session ended) after session.start', async ($, on) => {
  const h = harness($, on, { [KEY]: { cwd: CWD, updatedAt: 1, agents: [oldRun] } })

  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  const rows = await h.rows()
  expect(rows.length).toBe(1)
  expect(rows[0]).toMatchObject({ id: 'aold1', status: 'unknown' })

  for (const surface of ['terminal', 'desktop'] as const) {
    const ui = await $.ui.mount({ ...PANE, surface })
    expect((await ui.find({ type: 'Text', text: /running/ }))?.text).toBe(
      '0 running · 0 done · 0 failed · 1 unknown',
    )
    expect((await ui.find({ type: 'Button' }))?.text).toContain('unknown (session ended)')
    expect((await ui.find({ type: 'Button' }))?.text).toContain('earlier session')
    await ui.unmount()
  }
  // Nothing of this session runs, so no status line is drawn for the earlier rows.
  expect(h.statuses[h.statuses.length - 1]).toBeUndefined()
})

test('a finished row from an earlier session keeps its status after session.start', async ($, on) => {
  const done = { ...oldRun, id: 'adone', status: 'completed', endedAt: 200, report: 'old report' }
  const h = harness($, on, { [KEY]: { cwd: CWD, updatedAt: 1, agents: [done] } })

  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  expect((await h.rows())[0]).toMatchObject({ status: 'completed', report: 'old report' })
})

test('malformed stored rows are dropped on load', async ($, on) => {
  const h = harness($, on, { [KEY]: { agents: [{ nope: true }, null, 'x', oldRun] } })

  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  expect((await h.rows()).map((r: { id: string }) => r.id)).toEqual(['aold1'])
})

test('the status line is set while agents exist and follows their progress', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  const last = () => h.statuses[h.statuses.length - 1]

  await h.spawn()
  expect(last()).toBe('agents: 1 running · 0 done')

  await h.spawn()
  expect(last()).toBe('agents: 2 running · 0 done')

  await h.report('ag1', 'completed', 'ok')
  expect(last()).toBe('agents: 1 running · 1 done')

  await h.report('ag2', 'failed', 'bad')
  expect(last()).toBe('agents: 0 running · 1 done · 1 failed')
})

test('the status line stays clear before any agent exists', async ($, on) => {
  const h = harness($, on)

  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  expect(h.statuses.length).toBeGreaterThan(0)
  expect(h.statuses.every(s => s === undefined)).toBe(true)
})

test('history is persisted and indexed under the project, and survives a fresh session', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  await h.spawn()
  await h.report('ag1', 'completed', 'kept')
  await h.flush()

  expect(await h.storedIndex()).toEqual([{ cwd: CWD, updatedAt: expect.any(Number) }])
  const stored = await h.stored()
  expect(stored).toMatchObject({ cwd: CWD })
  expect(stored.agents[0]).toMatchObject({ status: 'completed', report: 'kept' })
})

test('the index keeps 30 projects and deletes the oldest one\'s history', async ($, on) => {
  const index = Array.from({ length: 30 }, (_, i) => ({ cwd: `/p${i}`, updatedAt: 10 + i }))
  const entries: Record<string, unknown> = { projects: index }
  for (const p of index) entries[`project:${p.cwd}`] = { cwd: p.cwd, updatedAt: p.updatedAt, agents: [] }
  const h = harness($, on, entries)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  await h.spawn()
  await h.flush()

  const after = (await h.storedIndex()) as Array<{ cwd: string }>
  expect(after.length).toBe(30)
  expect(after[0]!.cwd).toBe(CWD)
  expect(after.some(p => p.cwd === '/p0')).toBe(false)
  expect(h.store.get('project:/p0')).toBeUndefined()
  expect(h.store.get('project:/p1')).toBeDefined()
})

// ---- Regression tests for review findings 1-3 ----
// One hook per event is allowed in a test, so these use their own stand-ins in place of
// harness(), with the spawn answer and session.cwd under the test's control.
function rig(
  $: any,
  on: any,
  opts: {
    spawn?: (e: Record<string, any>, n: number) => Record<string, unknown>
    cwd?: (call: number) => string
  } = {},
) {
  const clock = mock.clock(on, { now: START })
  const store = new Map<string, unknown>()
  on('store.get', (_: unknown, e: { key: string }) => ({ value: structuredClone(store.get(e.key)) }))
  on('store.set', (_: unknown, e: { key: string; value: unknown }) => {
    store.set(e.key, structuredClone(e.value))
    return { value: undefined }
  })
  on('store.delete', (_: unknown, e: { key: string }) => {
    store.delete(e.key)
    return { value: undefined }
  })
  on('store.keys', () => ({ value: [...store.keys()] }))
  let liveRows: any[] = []
  on('state.set', (_: unknown, e: { key: string; value: unknown }, next: (e: unknown) => unknown) => {
    if (e.key === 'rows') {
      const v = e.value as { value?: any[] } | any[]
      liveRows = Array.isArray(v) ? v : (v.value ?? [])
    }
    return next(e)
  })
  let cwdCalls = 0
  on('session.cwd', () => ({ value: (opts.cwd ?? (() => CWD))(++cwdCalls) }))
  on('session.id', () => ({ value: SID }))
  on('command.register', () => ({ value: { command: 'board' } }))
  on('ui.open', () => ({ value: { isPlaced: true } }))
  on('ui.status', () => ({ value: undefined }))
  on('ui.log', () => ({ value: undefined }))
  on('session.start', (_: unknown, e: { cwd: string }) => ({ cwd: e.cwd }))
  let n = 0
  on('agent.spawn', (_: unknown, e: Record<string, any>) => {
    n += 1
    return opts.spawn ? opts.spawn(e, n) : { model: 'sonnet-resolved', agentId: `ag${n}` }
  })
  on('agent.report', (_: unknown, e: Record<string, unknown>) => ({ text: String(e.text) }))
  return {
    clock,
    rows: () => liveRows,
    spawn: (over: Record<string, unknown> = {}) =>
      $.agent.spawn({
        tool_use_id: 'tu',
        prompt: 'p',
        description: 'Scan the repo',
        subagentType: 'Explore',
        provider: { kind: 'core' },
        model: 'haiku',
        parentModel: 'opus',
        background: false,
        fork: false,
        ...over,
      }),
    report: (agentId: string, status: 'completed' | 'failed' | 'stopped', text: string) =>
      $.agent.report({ agentId, subagentType: 'Explore', provider: { kind: 'core' }, status, text }),
  }
}

test('finding 1: a lower spawn hook that throws ends the row failed and the error still propagates', async ($, on) => {
  const r = rig($, on, {
    spawn: () => {
      throw new Error('engine exploded')
    },
  })
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })

  let caught: unknown
  try {
    await r.spawn()
  } catch (err) {
    caught = err
  }

  // The kit skips a test hook that throws and then has nothing beneath, so the mod's next(e)
  // rejects with the kit's "no implementation" error: still a throwing next(e). The mod must
  // rethrow that same error, and record its message on the row.
  expect(caught).toBeInstanceOf(Error)
  const message = (caught as Error).message
  expect(message).toContain('agent.spawn')
  const rows = r.rows()
  expect(rows.length).toBe(1)
  expect(rows[0].status).toBe('failed')
  expect(rows[0].endedAt).toBe(START)
  expect(rows[0].report).toBe(`Spawn failed: ${message}`)
  expect(rows.some((x: { status: string }) => x.status === 'running')).toBe(false)
})

test('finding 2: an init that fails during session.start is not cached; a later spawn still records', async ($, on) => {
  const r = rig($, on, {
    cwd: call => {
      if (call === 1) throw new Error('cwd unavailable')
      return CWD
    },
  })
  // session.start swallows the failure (and must still let the session start).
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  expect(r.rows()).toEqual([])

  const result = await r.spawn()

  expect(result).toEqual({ model: 'sonnet-resolved', agentId: 'ag1' })
  const rows = r.rows()
  expect(rows.length).toBe(1)
  expect(rows[0]).toMatchObject({ status: 'running', agentId: 'ag1', sessionId: SID })
})

test('finding 3: a denied resume leaves the completed row and its report as they were', async ($, on) => {
  const r = rig($, on, {
    spawn: (e, n) => (e.resume ? { deny: 'parked' } : { model: 'sonnet-resolved', agentId: `ag${n}` }),
  })
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  await r.spawn({ description: 'First pass' })
  await r.clock.advance(3000)
  await r.report('ag1', 'completed', 'original report')
  const before = r.rows()[0]
  expect(before).toMatchObject({ status: 'completed', report: 'original report', endedAt: START + 3000 })

  await r.clock.advance(2000)
  const result = await r.spawn({ resume: { agentId: 'ag1' }, description: 'Second pass' })

  expect(result).toEqual({ deny: 'parked' })
  const rows = r.rows()
  expect(rows.length).toBe(1)
  expect(rows[0]).toEqual(before)
})

test('a failed save preserves other projects', async ($, on) => {
  const history = { agents: [oldRun] }
  const h = harness($, on, {
    projects: [{ cwd: '/other', updatedAt: 1 }],
    'project:/other': history,
  }, { failSave: true })
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  await h.spawn()
  await h.flush()
  expect(h.store.get('project:/other')).toEqual(history)
  expect(await h.storedIndex()).toEqual([{ cwd: '/other', updatedAt: 1 }])
})

test('different sessions survive a stale concurrent project summary', async ($, on) => {
  const h = harness($, on)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  await h.spawn()
  await h.report('ag1', 'completed', 'this session')
  await h.flush()
  const other = { ...oldRun, status: 'completed', id: 'other-row', sessionId: 'other-session' }
  const external = { agents: [other], updatedAt: START }
  // Another writer won the last project-summary write after reading stale state.
  h.store.set(`session:${encodeURIComponent(CWD)}:other-session`, external)
  h.store.set(KEY, external)
  await $.session.start({ cwd: CWD, surface: 'desktop', isInteractive: true })
  const result = await h.rows()
  expect(result.map(row => row.id)).toContain('other-row')
  expect(result.find(row => row.agentId === 'ag1')?.report).toBe('this session')
})
