# claude-stack

A reusable Claude Code configuration: a global `CLAUDE.md`, a 12-agent team, a hook that re-injects a short reminder on every prompt, five skills, a `settings.json`, and one mod. Together they make Claude classify each task, plan it, stop for the user's OK, then hand the work to the cheapest agent that can do it well.

You can install it as is or pull out the parts you like. One skill, `write-like-me`, ships as an empty template for your own writing voice. Fill it in before you rely on the `writer` agent. Read the rest of this file before you install.

## How it works

Three layers, all defined in `CLAUDE.md`. The hook in `hooks/claude-stack.sh` repeats a condensed version of them on every prompt, so they survive a long session.

**The Stack.** A seven-step loop that every request goes through, scaled to its size. Trivial asks skip most of it.

| Step | Name | What it means |
|---|---|---|
| 0 | Classify | Build, Debug, Research, Write, Design or Question, and trivial, small or large |
| 1 | Understand | Restate the goal and what "done" looks like |
| 2 | Gather | Read the files or sources before forming an opinion |
| 3 | Plan | Smallest path to done, with a visible task list for 3+ steps |
| 4 | Execute | Small, checkable increments, no drive-by refactors |
| 5 | Verify | Run it, test it, or screenshot it. Say what was not verified |
| 6 | Report | Lead with the outcome, then what changed and what is risky |

**The Team.** The main session is the Manager, on Opus. It understands, plans, delegates, reviews and integrates. Agents run on the cheapest tier that can do the job: Haiku for lookups, Sonnet for implementation and writing, Opus for design, hard bugs and escalation. Subagents never delegate further, and the Manager reviews every report before trusting it.

**The Playbook.** The `fable-playbook` skill is the how-to on top of the other two. Its core rule is the gate: any task that is not trivial gets a per-agent plan, then Claude stops. No edits, no deletes and no agent dispatch until the user says OK. Trivial tasks (a one-line answer, one small edit) go straight through.

## What's in the repo

| Path | What it does |
|---|---|
| `CLAUDE.md` | Global instructions: research rules, The Stack, The Team, The Playbook |
| `settings.json` | Model, the prompt hook, the `impeccable` plugin, and the mod path |
| `agents/*.md` | The 12 agents (see below) |
| `hooks/claude-stack.sh` | `UserPromptSubmit` hook. Prints a short reminder of the three layers on every prompt |
| `skills/write-like-me/` | Template for your own writing voice. Fill it in from your samples before relying on the writer agent |
| `skills/anti-ai-writing/` | Revision passes that fix the shape of AI prose, top-down |
| `skills/fable-playbook/` | The Manager's playbook, including the gate and the plan template |
| `skills/web-research/` | Live web research with Scrapling, narrated in chat. Includes `scripts/scrape.py` |
| `skills/trip-planner/` | Researches a trip and builds a one-page plan from `assets/trip-template.html` (a sample trip page) |
| `mods/agent-board/` | A mod: "Live board of the subagents working in this project" |
| `install.sh` | The installer (see Install) |

## The team

`CLAUDE.md` says to pick the cheapest tier that can do the job well. Complex work goes to an Opus agent, not to the Manager.

| Agent | Model | Job |
|---|---|---|
| `scout` | Haiku | Read-only finder. Locates files, symbols and call sites, returns `file:line` references |
| `Explore` | Haiku | Broad read-only fan-out search. Overrides the built-in Explore so it runs on Haiku |
| `fact-checker` | Haiku | Checks each claim, number or citation against its source, one verdict per claim |
| `researcher` | Sonnet | Multi-source web research, every claim cited and dated. Read-only |
| `builder` | Sonnet | Implements a clear spec in assigned files |
| `frontend` | Sonnet | Builds UI, then checks it in a browser at desktop and 375px width |
| `tester` | Sonnet | Writes and runs tests, reproduces bugs as failing tests. Edits test files only |
| `reviewer` | Sonnet | Read-only diff review, only findings at confidence 80 or more |
| `writer` | Sonnet | Prose, using `write-like-me` (your voice) and `anti-ai-writing` |
| `architect` | Opus | Read-only designer. Weighs 2-3 options, recommends one, writes an implementation spec |
| `debugger` | Opus | Root cause first, then the smallest fix plus a regression test |
| `specialist` | Opus | Escalation only: work another agent failed at, high-stakes or security-sensitive changes |

Typical pipelines: code goes scout, architect (only for a real design decision), builder and frontend in parallel, tester, reviewer, then the Manager checks it end to end. A bug goes scout, debugger, reviewer. Research goes researcher, then fact-checker.

## Install

```bash
git clone https://github.com/VikramMenon09/claude-stack.git
cd claude-stack
./install.sh --dry-run
./install.sh
```

`--dry-run` prints what would change and writes nothing. Run it first.

The installer:

- copies the files into `~/.claude`
- backs up any existing file that differs into `~/.claude/backups/claude-stack-<timestamp>/`
- fills in a `__HOME__` placeholder in `settings.json` and in the shebang of the web-research `scrape.py`
- installs somewhere else if you set `CLAUDE_DIR` (for testing only: the installed `settings.json` still points the hook and the mod at `~/.claude`)

```bash
CLAUDE_DIR=/some/other/dir ./install.sh --dry-run
```

`settings.json` is replaced, not merged. Your old one goes into the backup folder, so merge any personal settings (permissions, other plugins, env vars) back by hand.

## Dependencies not in this repo

**Scrapling, as a uv tool.** The web-research skill runs `scrape.py`, and its shebang points at the uv tool's Python: `~/.local/share/uv/tools/scrapling/bin/python`. Without the tool installed, the script won't run.

```bash
uv tool install scrapling
```

**The `impeccable` plugin.** Already declared in `settings.json` (marketplace `pbakaus/impeccable`, enabled as `impeccable@impeccable`). Claude Code should pick it up on the next start.

**Skills that `CLAUDE.md` references but this repo does not copy.** They come from claude.ai or from plugins, so install them from there:

| Skill | Used for |
|---|---|
| `humanizer` | Final word-level check on prose |
| `ui-ux-pro-max`, `frontend-design` | UI work |
| `research-paper-writer` | Research papers |
| `engineering:code-review` | The `reviewer` agent |
| `engineering:system-design`, `engineering:architecture` | Design decisions and the `architect` agent |
| docx, pptx, xlsx, pdf, dataviz | Anthropic's built-in document and chart skills |

## What's left out on purpose

Memory files, conversation history and sessions, per-project data, local permission allowlists (`settings.local.json`), backups, caches and telemetry. All of it is personal or specific to one machine, so it doesn't belong in a shared repo.

## Customising

- **Make it yours:** fill in `skills/write-like-me/SKILL.md` with your own voice profile. `CLAUDE.md` is written in the first person, so edit it to match how you work.
- **Rules:** edit `CLAUDE.md`. Everything in The Stack, The Team and The Playbook lives there.
- **Models and roles:** edit `agents/*.md`. The `model:` line in the front-matter sets the tier, and the `description:` decides when Claude picks that agent.
- **The reminder:** `hooks/claude-stack.sh` is the short version of `CLAUDE.md` injected on every prompt. If you change the roster, the gate or the steps in `CLAUDE.md`, change the hook to match, or the two will drift.
- **Settings:** `settings.json` sets the model (`opus[1m]`), the fullscreen TUI, push notifications for agents, and the hook. Change the model there if you don't want Opus as the Manager.
