# agent-board

An optional, experimental mod for Claude Code: a live pane that lists the subagents working in your project, with their status and reports. It is useful when the Crew Chief Manager has four agents running in parallel and you want to see which one is still going.

```
/plugin install agent-board@crewchief
```

It is a separate plugin, so you can install it without `crewchief`.

## Know before you install

- **A mod runs code with your permissions.** Read `hooks/register.tsx` before you enable it.
- **It is version 0.2.0 and experimental.** Expect rough edges.
- **Version floors.** The plugin declares Claude Code 2.1.299 or later. Mods need CLI 2.1.287, Desktop 2.1.286 or VS Code 2.1.299.
- **Where it doesn't run.** Mods don't run in Desktop WSL or SSH sessions.

Bug reports are welcome on the [issue tracker](https://github.com/VikramMenon09/crewchief/issues).
