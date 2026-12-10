# Changelog

All notable changes are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and each plugin is versioned on its own.

## [1.1.0] - 2026-12-10

Changes from Product Hunt launch feedback.

### crewchief 1.1.0

#### Added
- A `block` option (default off): a hook refuses file edits and agent launches until your reply starts with an OK. Shell commands and MCP tools are not blocked.
- Plan tables say why each task got its tier and its relative cost.
- A routing log (`.claude/crewchief-routing.md`) records tasks that had to move up a tier.

#### Changed
- The "Not touching" line now comes before the plan table.

## [1.0.0] - 2026-12-08

First release as Crew Chief. The project was called claude-stack, and it was a set of files you copied into `~/.claude`. It is now a Claude Code plugin marketplace with three plugins.

### crewchief 1.0.0

#### Added
- Marketplace at the repo root. Install with `/plugin marketplace add VikramMenon09/crewchief`, then `/plugin install crewchief@crewchief`.
- A SessionStart hook that injects the rules on startup, resume, clear, compact and fork.
- A per-prompt reminder, set by the `reminder` option (`full`, `short`, `off`; default `short`).
- A `gate` option (default on) that turns the stop-for-approval step off.
- Tests (`tests/run.sh`) and a GitHub Actions workflow that runs them.

#### Changed
- The 12 agents are now 11, under the `crewchief:` prefix. Rules use full ids such as `crewchief:scout`.
- Agents use the tier aliases `haiku`, `sonnet` and `opus`. The rules name tiers, never model versions.
- `fable-playbook` is now `crewchief:playbook`.
- The rules moved out of a global `CLAUDE.md` and into the hook. The root `CLAUDE.md` is now a short contributor guide.
- The old per-prompt hook repeated about 750 tokens (estimate). The default reminder is about 100 (estimate).

#### Removed
- `agents/Explore.md`. Plugin agents are namespaced (`crewchief:scout`), and only a user- or project-level agent named exactly `Explore` replaces the built-in one, so a plugin can't override it. Codebase search goes to `crewchief:scout`, which takes over the quick, medium and very thorough breadth levels. An optional user-level override is in the README.
- `install.sh` and `settings.json`. Install through `/plugin` instead.
- The `trip-planner` skill.

#### Migrating
- If you ran the old installer, run `scripts/uninstall-legacy.sh` (dry run by default). With `--apply` it moves the old files to a backup folder, removes the old claude-stack prompt hook and the old agent-board `CLAUDE_CODE_PLUGIN_DIRS` entry from `settings.json` (after saving a copy of it in the same folder), and never deletes anything or touches `CLAUDE.md`.

### crewchief-extras 1.0.0

#### Added
- Packaged as its own plugin: `web-research`, `anti-ai-writing` and `write-like-me`.

#### Changed
- `write-like-me` ships as an empty template for your own voice.

### agent-board 0.2.0

#### Changed
- Packaged as a plugin in the marketplace (it was `mods/agent-board`). Experimental. Declares Claude Code 2.1.299 or later.
