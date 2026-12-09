# Crew Chief: Product Hunt launch kit

Limits below were checked against the Product Hunt help center (checked 2026-12-07). Counts are characters, spaces included.

## Name (limit 40)

Crew Chief (10)

## Tagline options (limit 60 each)

Pick one. The first is the safest; the third says the most.

1. Claude Code plans first and stops for your OK (45)
2. Plan, approve, then route work to the cheapest agent (52)
3. A Claude Code Manager that routes by cost and checks work (57)
4. Claude Code that asks before it edits anything (46)
5. Plan first, get your OK, then route by cost (43)

## Description (limit 500)

Crew Chief is an open-source plugin for Claude Code. On any non-trivial task, Claude writes a plan and stops until you say OK. Then a Manager routes each piece to the cheapest model tier that can do it well (Haiku for lookups, Sonnet for building, Opus for design and hard bugs) and reviews every report before trusting it. Free, MIT licensed. The approval gate is an instruction, not a hard block, and the README says so.

(422 characters)

## Product details

- **Link:** https://github.com/VikramMenon09/crewchief (a GitHub repo is an acceptable product link; mark it as open source and link the repo)
- **Website:** https://vikrammenon09.github.io/crewchief/
- **Pricing:** Free
- **Maker:** "I made this" (no hunter needed)
- **Launch tags (3):** Developer Tools, Artificial Intelligence, Open Source. [TODO: confirm these exact names in Product Hunt's topic picker; use the closest match if one is missing]
- **Logo:** `launch/assets/` PH thumbnail, 240x240 PNG or JPG (GIF animates only on hover; the first frame must work as a still). Max 2 MB.
- **Video:** [TODO: real capture] Link a YouTube upload; Product Hunt takes video by link and YouTube is the safest.

## Gallery (1270x760, at least 1 required, 3 or more recommended)

Every image must be a real screenshot or recording. Don't mock the Claude Code interface.

1. **The plan and the stop.** A real plan table from a real task, with the gate line at the bottom. Caption: "Before anything gets edited, Claude writes a per-agent plan and waits for your OK." [TODO: real capture]
2. **The routing.** The Manager dispatching a Haiku scout and a Sonnet builder in parallel. Caption: "Lookups go to Haiku, building to Sonnet, design and hard bugs to Opus." [TODO: real capture]
3. **The review.** The Manager rejecting or spot-checking an agent's report. Caption: "The Manager checks every report before it trusts one." [TODO: real capture]
4. **The install.** The two-line install in a terminal. Caption: "Two commands to install. Two options to tune: the gate and the reminder." [TODO: real capture]
5. **The board (optional).** The agent-board pane with agents running. Caption: "Optional: a live pane of the subagents at work (experimental)." [TODO: real capture]

## Maker first comment (limit 5,000)

Post this as the first comment on launch day. Edit the bracketed parts.

> Hi, I'm Vikram. I made Crew Chief, a plugin for Claude Code. [TODO: Vikram, one or two sentences on why you built it]
>
> What it does, in order:
>
> 1. On any task that isn't trivial, Claude writes a plan: which agent does what, which files each may touch, and what "done" looks like. Then it stops. Nothing gets edited until you say OK.
> 2. The main session acts as a Manager. It sends lookups to Haiku agents, building and writing to Sonnet agents, and design and hard bugs to Opus agents.
> 3. The Manager reads every report and spot-checks it before passing it on. If something fails, it goes up a tier.
>
> It's 11 agents, which is fewer than most of the agent collections out there. I went small on purpose: the point is control and cost, not a long roster.
>
> Installing is two commands:
>
> /plugin marketplace add VikramMenon09/crewchief
> /plugin install crewchief@crewchief
>
> Some things I'd rather you hear from me:
>
> - The gate is an instruction in Claude's context, not an enforced block. It can be ignored.
> - A plugin can't set your main model, so you need to run /model opus yourself to get the full effect.
> - I haven't benchmarked it. The token figures in the README are estimates, and I'm not claiming a speedup or a saving.
> - I've tested it on Claude Code 2.1.339 (CI runs 2.1.337). Windows is untested.
>
> What I'd like feedback on: does the gate stop at the right moments, or is it too eager? Which agent prompts wander? What would you cut from the roster? Bug reports and rough edges are welcome in the GitHub issues.
>
> I'll answer every comment today.

## FAQ

**Is this an official Anthropic product?**
No. It's an independent open-source plugin for Claude Code, made by one person.

**Does the approval gate actually block edits?**
No. It's an instruction, so Claude can ignore it. Claude Code's permission settings are what enforce anything. The gate makes the stop the default behaviour, and you can turn it off with the `gate` option.

**Does it save money?**
I don't know. The rules cost roughly 1,300 to 1,800 tokens per session, depending on the gate setting and about 100 per prompt on the default setting (estimates, not measurements), and the bet is that cheaper tiers on lookups and builds make up for it. I haven't benchmarked that, so I'm not claiming a saving.

**Do I need Opus?**
For the full effect, yes: run the main session on the Opus tier, and the architect, debugger and specialist run on the Opus tier. If you'd rather not use Opus for them, change `model:` in those agent files or ask the Manager to route around them. The plugin can't set your model for you.

**Why 11 agents and not 100?**
Each agent has a job, a model tier and a limit on what it may touch. A longer roster means more to route and more to review. If you can name an agent that earns its place, open an issue.

**Does it replace the built-in Explore agent?**
No. Plugin agents are namespaced (`crewchief:scout`), and only a user- or project-level agent named exactly `Explore` replaces the built-in one. Codebase searches go to `crewchief:scout`. The README has a snippet if you want Explore on Haiku too.

**Does it work on Windows?**
The hooks are bash, so it needs Git Bash. I haven't tested it.

**What are the optional plugins?**
`crewchief-extras` adds web research with Scrapling (it needs `uv tool install "scrapling[ai]"` and `scrapling install`, or it falls back to WebSearch and WebFetch), anti-AI-writing passes and a voice template. `agent-board` is an experimental mod that shows a live pane of running subagents. A mod runs code with your permissions, so read it first.

**I used the old claude-stack installer. Now what?**
Run `scripts/uninstall-legacy.sh` from a clone of the repo. It's a dry run by default, `--apply` moves the old files to a backup folder and edits `settings.json` (removing the old claude-stack prompt hook and the old agent-board `CLAUDE_CODE_PLUGIN_DIRS` entry, after saving a copy in the backup). It never deletes anything or touches your CLAUDE.md.

## Launch checklist

Before scheduling:

- [ ] GitHub repo renamed to `VikramMenon09/crewchief` (the install lines in the README and here assume it)
- [ ] GitHub Pages turned on for the `docs/` folder, and https://vikrammenon09.github.io/crewchief/ loads
- [ ] `crewchief--v1.0.0` tagged (`claude plugin tag plugins/crewchief` makes it locally; `--push` is the outward step, so do that yourself)
- [ ] CI green on the default branch
- [ ] Both install lines tested on a clean machine or an empty HOME
- [ ] Real demo recorded: plan, stop, OK, routing, review
- [ ] Real gallery screenshots captured at 1270x760, thumbnail at 240x240
- [ ] Every `[TODO]` in README.md, CHANGELOG.md and this file filled in or removed
- [ ] LICENSE file present (README says MIT)
- [ ] Launch scheduled for early January 2027 (the latest date you can schedule from 2026-12-07 is 2027-01-06; launch day starts 12:01 AM Pacific; avoid holidays)

On launch day:

- [ ] Post the maker first comment as soon as the page is live
- [ ] Reply to every comment, including the critical ones
- [ ] Ask for feedback, never for upvotes
- [ ] Watch GitHub issues, and fix any install problem the same day
