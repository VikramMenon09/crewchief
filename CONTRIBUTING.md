# Contributing to Crew Chief

Small, specific changes get merged fastest: a rule that gets ignored, an agent prompt that wanders, a doc line that's wrong.

## Layout

The repo is a marketplace with three plugins under `plugins/`.

| Path | What it is |
|---|---|
| `plugins/crewchief` | The core: 11 agents, the `playbook` skill, the hooks and the rules text |
| `plugins/crewchief-extras` | Optional skills: `web-research`, `anti-ai-writing`, `write-like-me` |
| `plugins/agent-board` | Optional mod: a live pane of running subagents |
| `.claude-plugin/marketplace.json` | The marketplace listing |
| `tests/` | Shell tests, run by `bash tests/run.sh` |
| `docs/` | The static site for GitHub Pages |
| `launch/` | Product Hunt copy and assets |

## The dev loop

Load one plugin straight from its folder:

```bash
claude --plugin-dir plugins/crewchief
```

Point `--plugin-dir` at `plugins/<name>`, not at the repo root. Pointing it at the marketplace root does not load the plugins under `plugins/`.

After you edit a file, run `/reload-plugins` in the session instead of restarting.

Then run the tests and the validator:

```bash
bash tests/run.sh
claude plugin validate plugins/crewchief --strict --profile directory
```

CI runs the same checks on Node 22 with Claude Code pinned to 2.1.337, plus shellcheck and jq. It needs no login. If CI is red on your PR, that's the first thing to fix.

## Where the rules live

The rules text is split into small markdown files in `plugins/crewchief/scripts/context/`:

- `session.md`, `gate-on.md` and `gate-off.md` make up what the SessionStart hook injects. Keep the total under 7,000 characters.
- `reminder-full.md`, `reminder-short.md`, `reminder-gate-on.md` and `reminder-gate-off.md` feed the per-prompt reminder, depending on the `reminder` and `gate` options.
- `plugins/crewchief/scripts/crewchief-context.sh` picks which files to print. It writes plain text to stdout, not JSON, and options reach it as `CLAUDE_PLUGIN_OPTION_<KEY>` environment variables.

The longer how-to is the skill at `plugins/crewchief/skills/playbook/SKILL.md`. It loads on demand, so it can run long. The hook text can't, because you pay for it on every session.

Agents are in `plugins/crewchief/agents/`. The `model:` line in the front matter sets the tier (`haiku`, `sonnet` or `opus`, never a version), and `description:` decides when Claude picks that agent. If you change the roster, the tiers or the gate, change the rules text to match, or the two will drift.

## Ground rules

- Keep it small. A new agent has to earn its place against the cost of a longer roster.
- Rules name tiers, never model versions.
- No "official" claims, and no Anthropic or Claude logos or marks. "For Claude Code" in a description is fine.
- Any number in the docs is either measured or labelled as an estimate.

## Pull requests

One change per PR. Say what you ran. If you changed the rules text, paste a short transcript of a session that behaves differently now.

## Releasing (maintainer)

Each plugin versions on its own. `version` lives only in that plugin's `plugin.json`, never in the marketplace entry.

1. Bump `version` in `plugins/<p>/.claude-plugin/plugin.json`.
2. Add an entry to `CHANGELOG.md`.
3. Run `bash tests/run.sh` and the validator.
4. Tag it with `claude plugin tag plugins/<p>`. That creates a local annotated git tag named `<name>--v<version>` (for example `crewchief--v1.0.0`). Adding `--push` pushes it, and that is the outward step, so only do it from merged code.
