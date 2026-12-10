# Crew Chief

A plugin for Claude Code that plans first and stops for your OK. Then a Manager hands each piece of the work to the cheapest model tier that can do it well, and checks every report before it trusts one.

On any task that isn't trivial, Claude writes a plan: who does what, which files each agent may touch, and what "done" looks like. Then it stops. No edits, no deletes and no agents start until you say OK. After that, Haiku agents do the lookups, Sonnet agents build and write, and Opus agents get the design calls and the hard bugs. The Manager (your main session) reads each report and spot-checks it before passing anything on.

It is 11 agents, one playbook skill and a few small hooks. I kept finding Claude Code editing files before I'd agreed to the approach, so I wrote the stop in.

## Install

Inside a Claude Code session:

```
/plugin marketplace add VikramMenon09/crewchief
/plugin install crewchief@crewchief
```

Start a new session so the rules load. (`/reload-plugins` picks up file changes, but the session rules may not load until the next session.)

From a shell instead, with an option set on the way in (the shell command never prompts):

```bash
claude plugin marketplace add VikramMenon09/crewchief
claude plugin install crewchief@crewchief --config reminder=off
```

On Claude Code 2.1.275 or later you can do it in one step: `/plugin install crewchief --marketplace VikramMenon09/crewchief`.

Updates: `/plugin marketplace update crewchief`, or turn on auto-update for the marketplace in `/plugin` (it is off by default).

## What happens on a task

1. **Classify.** Build, Debug, Research, Write, Design or Question, and trivial, small or large.
2. **Plan.** For anything bigger than trivial, Claude posts a plan table with one row per agent: the task, the files it may touch, the files it must not touch, and the check that says it is done. The table says why each task got its tier and its relative cost (low, medium or high), and a "Not touching" line sits above it. Then it stops. This is the gate.
3. **You say OK.** Or you change the plan. Trivial work (a one-line answer, one small edit) skips the gate.
4. **Route.** The Manager gives each piece to the cheapest tier that can do it. Independent pieces run in parallel, and no two agents edit the same file. Hard or high-stakes pieces can get two or three independent attempts.
5. **Review.** The Manager reads every report, spot-checks the diff, re-runs the key command, and sends failures up a tier. Subagents never delegate further. When a task has to move up a tier, the Manager notes it in `.claude/crewchief-routing.md` in your project and reads that file next time.
6. **Report.** The outcome first, then what changed, what was verified and what wasn't.

The full loop has seven steps, numbered 0 to 6. Its text lives in the `crewchief:playbook` skill, which loads on demand.

## The team

| Agent | Tier | Job |
|---|---|---|
| `crewchief:scout` | Haiku | Read-only finder. Locates files, symbols and call sites, returns `file:line`. Takes quick, medium or very thorough as a breadth level |
| `crewchief:fact-checker` | Haiku | Checks each claim, number or citation against its source, one verdict per claim |
| `crewchief:researcher` | Sonnet | Multi-source web research, every claim cited and dated. Read-only |
| `crewchief:builder` | Sonnet | Implements a clear spec in assigned files |
| `crewchief:frontend` | Sonnet | Builds UI, then checks it in a browser at desktop and 375px width |
| `crewchief:tester` | Sonnet | Writes and runs tests, reproduces bugs as failing tests. Edits test files only |
| `crewchief:reviewer` | Sonnet | Read-only diff review, only findings at confidence 80 or more |
| `crewchief:writer` | Sonnet | Prose, using the voice and anti-AI-writing skills if you install them |
| `crewchief:architect` | Opus | Read-only. Weighs 2-3 options, recommends one, writes an implementation spec |
| `crewchief:debugger` | Opus | Root cause first, then the smallest fix plus a regression test |
| `crewchief:specialist` | Opus | Escalation only: work another agent failed at, high-stakes or security-sensitive changes |

The rules say: "Short names mean the `crewchief:` agent; always pass the full id as `subagent_type`." Typical pipelines: code goes scout, architect (only for a real design decision), builder and frontend in parallel, tester, reviewer, then the Manager checks it end to end. A bug goes scout, debugger, reviewer. Research goes researcher, then fact-checker.

## Options

Three options, set at install or later with `/plugin configure crewchief@crewchief` (or `/config` on 2.1.269 and later).

| Option | Values | Default | What it does |
|---|---|---|---|
| `reminder` | `full`, `short`, `off` | `short` | How much of the rules to repeat on every prompt. The full rules always load at session start and after compaction |
| `gate` | `true`, `false` | `true` | Whether Claude stops for your OK after the plan |

`block` (`true` or `false`, default `false`) turns the stop into a real block. A hook refuses Edit, Write, NotebookEdit and agent launches until your reply starts with an OK ("ok", "yes", "go", "approved", "lgtm" or "proceed"). Any other new message locks it again, and small edits wait too. Type the OK as a message: approving through a question card or plan mode does not unlock it. Read-only scouts still run. Shell commands and MCP tools are not blocked, so it is not a sandbox. A scheduled prompt that starts with an OK word would also unlock it.

If the gate gets in the way on a task you trust, turn it off. The routing and the review rules stay on.

## Put the Manager on Opus

A plugin can't set your main model, so you do it. The main session is the Manager, and it works best on the Opus tier. Run `/model opus` for one session, or set it for good in your settings:

```json
{ "model": "opus" }
```

On any other model the rules still apply, and design, hard bugs and escalation still go to the Opus-tier agents.

## Token cost

These are estimates at about four characters per token, not measurements.

| What | When | Estimate |
|---|---|---|
| Rules (SessionStart hook) | Once per session, and again after each compaction | about 1,300 to 1,800 tokens, depending on the gate setting |
| Short reminder (default) | Every prompt | about 100 tokens |
| Full reminder | Every prompt | about 300 tokens |
| Agent and skill descriptions | Every session | about 1,500 tokens (from `claude plugin details`) |

Each agent or skill also costs its full body when it runs: about 540 to 780 tokens per agent and about 4,600 for the playbook skill, according to `claude plugin details` for 1.0.0. That command lists the two hooks as "no model context cost", but these hooks do add text to the context, so add the first three rows to its figure. The per-prompt hook in the old claude-stack setup repeated about 750 tokens (an estimate).

The bet is that a plan costs less than the wrong edit it prevents, and that a Haiku lookup costs less than an Opus one. I haven't benchmarked it, so I'm not quoting a saving.

## Optional plugins

Both live in the same marketplace and both are optional.

```
/plugin install crewchief-extras@crewchief
/plugin install agent-board@crewchief
```

- **`crewchief-extras`** has three skills: `web-research` (live research with Scrapling, narrated as it runs), `anti-ai-writing` (revision passes that fix the shape of AI prose) and `write-like-me` (an empty template for your own writing voice). See [plugins/crewchief-extras](plugins/crewchief-extras/README.md).
- **`agent-board`** is a mod: a live pane listing the subagents working in the project. It is experimental (0.2.0) and it runs code with your permissions, so read it first. See [plugins/agent-board](plugins/agent-board/README.md).

## Honest limits

- **By default the gate is an instruction, not a block.** A rule in Claude's context can be ignored. Turn on `block` to have a hook refuse edits and agent launches until your OK. Even then, shell commands and MCP tools can still write; Claude Code's permission settings cover those.
- **It can't set your model.** See "Put the Manager on Opus" above.
- **It doesn't replace the built-in Explore agent.** Plugin agents are namespaced (`crewchief:scout`), and only a user- or project-level agent named exactly `Explore` replaces the built-in one. The rules send codebase searches to `crewchief:scout` instead. If you want Explore itself on Haiku, see the snippet below.
- **The architect, debugger and specialist run on the Opus tier.** If you'd rather not use Opus for them, change `model:` in those agent files or ask the Manager to route around them.
- **`web-research` needs Scrapling** (`uv tool install "scrapling[ai]"`, then `scrapling install`). Without it, the skill falls back to WebSearch and WebFetch.
- **The hooks are bash.** On Windows you need Git Bash. I haven't tested Windows.
- **Version floors.** The core plugin needs Claude Code 2.1.275 or later. Mods need CLI 2.1.287, Desktop 2.1.286 or VS Code 2.1.299, and don't run in Desktop WSL or SSH sessions. `agent-board` declares 2.1.299.
- **Tested on Claude Code 2.1.339; CI runs 2.1.337.** Not on anything else.
- **No benchmarks.** I have no numbers showing this finishes tasks faster or cheaper than plain Claude Code, and I won't make some up.

## Optional: put Explore on Haiku

Save this as `~/.claude/agents/Explore.md`. Plugin agents are namespaced, so only a user- or project-level agent named exactly `Explore` replaces the built-in one. This version keeps Bash but stays read-only.

```markdown
---
name: Explore
description: Read-only search agent for broad fan-out searches across many files. Runs on Haiku.
model: haiku
disallowedTools: Write, Edit, NotebookEdit
---
Search the codebase for what the caller asks for. Return file:line references and a short conclusion. Never edit anything.
```

## Uninstall

```bash
claude plugin uninstall crewchief@crewchief
```

## Migrating from claude-stack

Crew Chief is claude-stack, renamed and rebuilt as a plugin. If you ran the old `install.sh`, it copied files into `~/.claude`, and those will clash with the plugin. From a clone of this repo:

```bash
bash scripts/uninstall-legacy.sh            # dry run: prints what it would change
bash scripts/uninstall-legacy.sh --apply    # applies it, with a backup
```

With `--apply` it moves the old files into `~/.claude/backups/crewchief-migration-<timestamp>/` and never deletes anything or touches your `CLAUDE.md`. It also edits `settings.json`: it removes the old claude-stack prompt hook and the old agent-board `CLAUDE_CODE_PLUGIN_DIRS` entry, after saving a copy of `settings.json` in the same backup folder. A `CLAUDE_CODE_PLUGIN_DIRS` value that lists other folders is left alone, and the script tells you what to remove by hand. An `agents/Explore.md` that didn't come from claude-stack is skipped. Take the old rules out of that file yourself, since the plugin now supplies them.

`install.sh` and `settings.json` are gone from the repo, and so is the `trip-planner` skill. The `fable-playbook` skill is now `crewchief:playbook`.

## Contributing

Bug reports and agent prompts that misbehave are the most useful things you can send. The dev loop is in [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT. See [LICENSE](LICENSE).
