# crewchief

The core of Crew Chief: the rules, the approval gate and an 11-agent team routed by cost. On any non-trivial task Claude writes a per-agent plan and stops for your OK. Then the Manager (your main session) sends lookups to Haiku, building to Sonnet, and design and hard bugs to Opus, and reviews every report before trusting it.

```
/plugin marketplace add VikramMenon09/crewchief
/plugin install crewchief@crewchief
```

## What you get

- **11 agents** under the `crewchief:` prefix: `scout`, `fact-checker` (Haiku); `researcher`, `builder`, `frontend`, `tester`, `reviewer`, `writer` (Sonnet); `architect`, `debugger`, `specialist` (Opus).
- **One skill**, `crewchief:playbook`, with the long how-to: the plan template, the self-check and the common mistakes. It loads on demand.
- **Hooks.** SessionStart injects the rules. UserPromptSubmit adds a short reminder on each prompt. With `block` on, a PreToolUse hook refuses edits and agent launches until your OK.

## Options

| Option | Values | Default |
|---|---|---|
| `reminder` | `full`, `short`, `off` | `short` |
| `gate` | `true`, `false` | `true` |
| `block` | `true`, `false` | `false` |

Change them with `/plugin configure crewchief@crewchief`.

## Know before you install

Set your main model to the Opus tier yourself (`/model opus`); a plugin can't. The gate is an instruction in Claude's context. Turn on `block` to have a hook refuse edits and agent launches until your reply starts with an OK; shell commands and MCP tools are not blocked. Needs Claude Code 2.1.275 or later. The hooks are bash, so Windows needs Git Bash and is untested. Token costs and the rest of the limits are in the [main README](../../README.md).
