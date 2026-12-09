# Crew Chief: contributor guide

This repo is a Claude Code plugin marketplace named `crewchief`. It holds three plugins under `plugins/`:

- `plugins/crewchief`: the core. 11 agents (`agents/`), the `playbook` skill (`skills/playbook/`), and two hooks (`hooks/hooks.json`) that run `scripts/crewchief-context.sh` to inject the rules text.
- `plugins/crewchief-extras`: optional skills (`web-research`, `anti-ai-writing`, `write-like-me`).
- `plugins/agent-board`: an optional mod (a live pane of running subagents). Experimental.

The marketplace manifest is `.claude-plugin/marketplace.json`. Each plugin has its own `.claude-plugin/plugin.json`; versions live only there.

## Where the rules live

- Injected text: `plugins/crewchief/scripts/context/*.md` (session rules, the approval-gate paragraphs, the per-prompt reminders). Keep each file inside its size budget; the tests check it.
- Depth: `plugins/crewchief/skills/playbook/SKILL.md`.
- If you change one, check the other still agrees, then run `bash tests/run.sh`.
- Agent ids are always the full `crewchief:<name>`. Agents use the model aliases `haiku`, `sonnet`, `opus`, never version numbers.

## Dev loop

- `claude --plugin-dir plugins/crewchief` loads a plugin from source. Pointing `--plugin-dir` at the repo root does not load plugins under `plugins/`.
- `/reload-plugins` picks up edits in a running session.
- `claude plugin validate . --strict` checks the marketplace; run `claude plugin validate plugins/<name> --strict` for each plugin.

## Rules for this file

No personal rules here. This file loads for every contributor, so keep it about the repo, not about one person's preferences.
