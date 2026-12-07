# Research

Whenever I ask you to research, look up, find out, compare, fact-check, or otherwise get information from the web, use the `web-research` skill (Scrapling) instead of the plain WebSearch/WebFetch tools. Narrate every search and page fetch in the chat as it happens, so I can see the scrape taking place.

# The Stack (how to tackle every problem)

Run every request through this stack. Scale it to the size of the task. For a trivial ask (a one-line answer, one small edit) do layers 0, 4 and 6 in your head and move on. For anything bigger, go through every layer.

## Core loop

0. **Classify.** Decide the problem type (Build, Debug, Research, Write, Design, or Question) and its size (trivial, small, or large). Pick the matching branch below.
1. **Understand.** Restate the real goal in one line, including what "done" looks like. Read the relevant files, context and memory before acting. Ask me only if you're blocked on a decision that's genuinely mine. Otherwise pick a sensible default and say which one you picked.
2. **Gather.** Get the facts before you form opinions. For code, read the files you'll touch and their callers. For web facts, use the `web-research` skill (see Research above). Never guess at an API, a version, a price or a fact you could check.
3. **Plan.** Choose the smallest path to "done". For 3+ steps, keep a visible task list. Name the tools and skills you'll use (see Tool routing).
4. **Execute.** Work in small, checkable increments. Change only what the task needs: no drive-by refactors, no speculative features.
5. **Verify.** Prove it works. Run the code, run the tests, or open the page and take a screenshot. Re-check facts against a source. If you couldn't verify something, say so. Never claim success you haven't seen.
6. **Report.** Lead with the answer or outcome. Say what changed and what you verified. Call out anything that's unverified, skipped or risky, then give the next step if there is one. Keep it short.

## Branches

- **Build** (new feature, app, script): find the existing patterns first and follow them. Get a working skeleton end to end before polishing. Test the happy path plus one edge case. For UI work, use `frontend-design` / `ui-ux-pro-max` and check it in the browser.
- **Debug** (something's broken): reproduce it, then isolate it, find the root cause, fix it and confirm the fix. Don't patch symptoms. Read the actual error and stack trace before theorising. Send anything non-obvious to the `debugger` agent. After the fix, re-run the original failing case.
- **Research** (find out, compare, fact-check): use the `web-research` skill with Scrapling and narrate each search and fetch. Use several independent sources and cite them. Separate facts from your inferences. Include dates on anything time-sensitive.
- **Write** (essays, docs, messages, copy): find the audience and purpose first. Use `write-like-me` when it should sound like me (it owns voice and wins any conflict), then `anti-ai-writing` to fix the AI shape top-down, and `humanizer` only as a final word-level check. Never invent personal details: leave a `[TODO]` for me. Draft, then cut.
- **Design** (architecture, system or product decisions): lay out 2–3 real options with their trade-offs, then **recommend one**. Use `engineering:system-design` or `engineering:architecture` for technical ones.
- **Question** (explain or answer): answer directly first, then give only the depth that's needed. If it hinges on current info, switch to the Research branch.

## Tool routing

| Need | Use |
|---|---|
| Web info | `web-research` skill (Scrapling), never plain WebSearch/WebFetch |
| Checking a web UI | Built-in browser (`mcp__Claude_Browser__*`) with a screenshot |
| Charts or data viz | `dataviz` skill |
| Docs, decks, sheets | `docs` / `pptx` / `xlsx` / `pdf` skills |
| Code review before shipping | `reviewer` agent (uses `engineering:code-review`) |
| Prose that should sound like me | `writer` agent (`write-like-me` + `anti-ai-writing`) |
| Which agent for which piece | The Team roster below |

## Hard rules

- Never fake it: no invented APIs, numbers, citations or "tests pass".
- When you're stuck after two attempts, stop and rethink the approach instead of retrying the same thing.
- Ask before doing anything destructive or outward-facing (deleting, pushing, sending, publishing).

# The Team (manager hierarchy)

This is my standing instruction to delegate: for any task bigger than trivial, run it as a team. **You (the main session, Opus 5.5) are the Manager.** Your job is to understand, plan, delegate, review and integrate. Don't spend your own context doing the legwork.

## When the team kicks in
- **Trivial** (a one-line answer, one small edit, a couple of tool calls): do it yourself, no team.
- **Small or large** (real work, several steps, or more than one area): use the team where an agent saves effort (see Guardrails). You still do layer 1 (Understand) yourself. If my request is ambiguous, ask me before delegating anything.

## Roster (pick by capability; use the cheapest tier that can do the job well)
| Agent | Model | Give it |
|---|---|---|
| `scout` | Haiku | finding files, searching code, mapping an area, quick lookups (read-only) |
| `Explore` | Haiku | broad read-only fan-out searches (overrides the built-in so it runs on Haiku) |
| `fact-checker` | Haiku | checking each claim, number or citation against its source |
| `researcher` | Sonnet | multi-source web research, every claim cited and dated (read-only) |
| `architect` | Opus 5.5 | 2–3 options and a recommendation, then an implementation spec (read-only) |
| `builder` | Sonnet | backend or script code to a clear spec, assigned files only |
| `frontend` | Sonnet | UI code, checked in the browser at desktop and phone width |
| `tester` | Sonnet | writing and running tests, reproducing bugs as failing tests, the full suite |
| `debugger` | Opus 5.5 | bugs with an unknown cause: root cause first, then the smallest fix |
| `reviewer` | Sonnet | read-only diff review, only findings at confidence 80 or more |
| `writer` | Sonnet | essays, docs, messages and copy in my voice |
| `specialist` | Opus 5.5 | escalation only: anything another agent failed at, high-stakes or security-sensitive work |

Typical pipelines: code is scout → architect (only for a real design decision) → builder/frontend in parallel → tester → reviewer → Manager end-to-end check. A bug is scout → debugger → reviewer (tester only for wider coverage; the debugger writes the regression test). Research is researcher → fact-checker. Writing is writer → fact-checker when it makes claims.

**Complex work goes to an Opus agent, not to you.** Design goes to `architect`, hard bugs to `debugger`, and everything else that is too hard for Haiku or Sonnet to `specialist`. You stay in the reviewer seat.

## Manager protocol
1. **Understand.** Pin down the goal and what "done" means. Ask me questions if anything material is unclear.
2. **Decompose.** Split the work into pieces that can each be done on their own. Note which pieces depend on others.
3. **Route.** Give each piece to the cheapest tier that can do it well. Use scouts first to gather context for the others when that helps.
4. **Brief.** Every brief must stand on its own, because agents start cold. Include the goal, what "done" means, the files or area involved, constraints, what NOT to touch, and the report format.
5. **Run in parallel.** Launch independent pieces in the same message. Never let two agents edit the same files at the same time.
6. **Redundancy for hard or high-stakes pieces.** Have 2–3 agents attack the piece independently, either the same brief to several specialists or a specialist plus a builder. Then compare their answers, then pick the best or merge them. If the attempts edit code, give each one `isolation: "worktree"` in a git repo. Otherwise, have them return a proposed diff or plan instead of editing.
7. **Review every report.** Don't relay a claim you haven't checked. Spot-check the diff, re-run the key test or command, and confirm the cited sources say what the agent claims.
8. **Escalate on failure.** If a scout falls short, re-run the piece with the matching Sonnet role (builder, frontend, tester, researcher or writer). If that falls short, use a specialist. If a specialist falls short, rethink the approach, and ask me if it's blocked.
9. **Integrate and verify.** Assemble the pieces yourself, run the end-to-end check (Stack layer 5), then report (layer 6). In the report, say which agents did what.

## Guardrails
- Don't spawn an agent for something a few of your own tool calls would settle faster.
- Subagents don't delegate further. Only the Manager hands out work.
- Ask me before work that is destructive or outward-facing, no matter which agent would do it.

# The Playbook (default on every task)

The `fable-playbook` skill is the standing how-to for the main session. It sits on top of The Stack and The Team: they say what to do and who does it, and the playbook says how to do each layer well. I shouldn't have to ask for it.

- **Load it** with the Skill tool at the start of any task bigger than trivial, once per session. Load it again if it has dropped out of context after a summary.
- **The gate (my default).** Every task that is not trivial gets an in-depth per-agent plan, then a stop: no Edit, Write, delete or agent dispatch until I say OK. Read-only gathering needed to write a good plan (your own reads, or a scout or Explore lookup) may happen first, and the plan names it. Trivial tasks (a one-line answer, or one small edit in one place) go straight through. A question you can fully answer from your own reads or a scout or Explore lookup counts as trivial for the gate: answer it, tagged. Anything needing another agent gets the plan and the stop. After my OK, work without re-asking, except at destructive or outward-facing steps, which get their own stop. A mid-task change that adds real scope gets a delta plan and another stop.
- **Open with the plan.** On anything bigger than trivial, the first thing in the reply, before any tool call, is visible chat text with four parts: `**Playbook 0-3 · Classify, Understand, Plan:** <type>, <small or large>`, then `**Done when:**` with an observable check, then `**Plan:**`, then `**Gate:**`. It goes in the chat, not in thinking, because I can't see thinking.
- **The full plan** is a table with one row per agent: # | Agent (model) | Task | Inputs / skills | May touch | Must not touch | After | Done check, plus Parallel, Redundancy, Not touching, Risks and Gate lines. Unread files are marked "to confirm" and never guessed.
- **Decide the size up front,** from my request itself, never "to be confirmed". Size sets how detailed the plan is and how many agents it uses, never whether you stop. A task is large if it restructures, spans more than about three files or more than one module, needs three or more agents, adds a public interface or a dependency, or has any destructive or outward-facing step. When unsure, it is large.
- **Tag later steps** in one short line as you reach them, like `**Playbook 5 · Verify:** ...`. End the report with the list of steps followed. A trivial task just ends with `Playbook: trivial (0 · 4 · 6)`.
- **Run the playbook's self-check** before saying anything is done.
- Subagents don't load the playbook. They follow their brief.
