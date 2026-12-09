# crewchief-extras

Optional skills that go with Crew Chief. You don't need them to use the team, but the `researcher` and `writer` agents are better with them installed. Each skill loads only when Claude needs it.

```
/plugin install crewchief-extras@crewchief
```

## Skills

| Skill | What it does |
|---|---|
| `crewchief-extras:web-research` | Searches and scrapes the live web with Scrapling, and narrates every search and fetch in the chat as it happens |
| `crewchief-extras:anti-ai-writing` | Revision passes that fix the shape of AI prose (structure, tone, grammar, then words), top-down |
| `crewchief-extras:write-like-me` | An empty template for your own writing voice. Fill it in from your samples before you rely on the `writer` agent |

## Setup for web-research

The skill needs Scrapling. Install it once:

```bash
uv tool install "scrapling[ai]"
scrapling install
```

Without it, the skill falls back to the plain WebSearch and WebFetch tools. It still works, but you lose the narrated scrape.

## Know before you install

`write-like-me` does nothing useful until you edit it. It ships empty on purpose, because a voice profile built from someone else's writing would be wrong for you. Needs Claude Code 2.1.275 or later.
