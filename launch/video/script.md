# Crew Chief launch film: script and storyboard

**Logline:** An agent starts editing before you said go; Crew Chief makes it plan, stop for your OK, then send each piece to the right tier.

**Length:** 52 s, 26 bars. **Grid:** 120 BPM, 4/4. 1 beat = 0.5 s = 30 frames at 60 fps. 1 bar = 2 s = 120 frames. Bar 1 starts at 0.0 s. Frame for any point: `((bar-1)*4 + (beat-1)) * 30`. Beats are written bar.beat, so 12.3 is bar 12, beat 3 (frame 1380, 23.0 s).

**Look:** white background, near-black ink, system sans, monospace for commands. Tier colours only where a tier is named: Haiku green `#2fa36b`, Sonnet blue `#3b82f6`, Opus coral `#f0654a`. No voiceover.

## Shot table

| Shot | Bars | Start s | End s | On screen (exact text) | Motion | Sound cue |
|---|---|---|---|---|---|---|
| 1 | 1-3 | 0.0 | 6.0 | Mono, small, top left: `> fix the login bug`. Then a column of mono lines: `editing...` repeated. Then large sans, centred: "Already editing." | Prompt types on from 1.1, cursor stops on 1.4. `editing...` lines start stacking from 2.1, one per beat, then one per half beat from 3.1, scrolling up. At 3.3 the column cuts to white and "Already editing." is hard-cut in, no easing. | Dry closed-hat tick on every beat from 1.1. Ticks double to eighths at 3.1. No kick. |
| 2 | 4-6 | 6.0 | 12.0 | Large sans, centred: "You never said go." Held alone. | Hard cut in on 4.1. Text holds still for 4.1 to 5.4 (the only motion is a slow 2 percent scale-up). On 6.1 the text drops 40 px and fades out over 2 beats, leaving white. | Low sub note enters at 4.1 and holds. Ticks drop out at 6.3. Tape-stop pitch fall on 6.4 into the cut. |
| 3 | 7-8 | 12.0 | 16.0 | Large sans, centred: "Plan first." | Types on from 7.1, one word per beat, no cursor. Holds through bar 8. On 8.4 the text slides up and left into the top-left corner at 40 percent size, ready for the plan card. | One kick on 7.1 only. Sub drops out. From 8.1 a noise riser starts, rising for one bar into bar 9. |
| 4 | 9-10 | 16.0 | 20.0 | A plan card, white with a thin ink border. Header row, small: "Agent", "Files", "Done". Three rows: `scout`, `builder`, `reviewer`, each with grey bars standing in for the files and the check. | Rows draw in on 9.1, 9.3 and 10.1. Grey bars wipe left to right across 2 beats each. On 10.3 a last line writes in under the table, in ink: "Then it stops." Everything holds still on 10.4. | Riser continues. One soft click per row on 9.1, 9.3, 10.1. Click on 10.3 for the last line. Riser cuts dead on the end of 10.4 (a hard stop, not a fade). |
| 5 | 11-12 | 20.0 | 24.0 | Bar 11: the plan card dims to 15 percent. Centred, large sans: "Waiting for your OK." Below it, mono: `> _`. Bar 12: the cursor line reads `> OK`. | Bar 11 is stillness: the only movement is the cursor blinking on beats 1 and 3 (on for one beat, off for one). On 12.1 "O" types, on 12.2 "K" types. On 12.3 the Enter lands: the whole frame flashes ink for 2 frames, then the plan card snaps back to 100 percent. 12.4 holds. | Total silence for all of bar 11, 2 full seconds, no tail, no room tone. Only keyboard clicks on 12.1 and 12.2. On 12.3 a kick and sub hit together, the drop. |
| 6 | 13-18 | 24.0 | 36.0 | Three tier words, large sans, each in its own colour: "Haiku" (green) with "Lookups." beneath it in ink. Then "Sonnet" (blue) with "Building." Then "Opus" (coral) with "Design. Hard bugs." The three words end stacked on screen together. | "Haiku" slides in from the left on 13.1 and holds to 15.1. "Sonnet" arrives below it on 15.1 and the pair hold to 17.1. "Opus" arrives below on 17.1 and the stack holds to 18.4. Each word slides in over 3 frames and stops, no bounce. On 18.4 the stack cuts to white. | Four-on-the-floor kick from 13.1, hats on the off beats. Three rising chimes for haiku/sonnet/opus: low on 13.1, middle on 15.1, high on 17.1. One-beat snare roll on 18.4. |
| 7 | 19-22 | 36.0 | 44.0 | One short card per bar, large sans, centred: bar 19 "11 agents." Bar 20 "3 tiers." Bar 21 "1 stop for your OK." Bar 22 "Every report checked." The numerals 11, 3 and 1 are set larger than the words. | Each card hard-cuts in on beat 1 of its bar and holds the full bar. The numeral lands first and the words follow on beat 2. On 22.4 the last card cuts to white. | Bass enters on 19.1. One clap per card on 19.1, 20.1, 21.1, 22.1. On 21.1 the kick drops out for one beat (a small echo of the stop) and returns on 21.2. Snare fill on 22.4. |
| 8 | 23-24 | 44.0 | 48.0 | The logo builds, then the wordmark. Logo: one tall rounded bar, then three dots growing in size. Wordmark in sans, below: "Crew Chief". Beneath it, small: "An open-source plugin for Claude Code." | The bar draws up from the baseline on 23.1. Dot 1 pops in on 23.2, dot 2 (larger) on 23.3, dot 3 (largest) on 23.4. Each pop scales from 0 to full in 4 frames. The wordmark fades up on 24.1 over 1 beat. The small line fades up on 24.3. | Drums drop out on 23.1, sub only. Four rising plucks, one per element, on 23.1, 23.2, 23.3, 23.4. A soft chord on 24.1. |
| 9 | 25-26 | 48.0 | 52.0 | The logo and wordmark move up and scale down. Below them, mono, two lines: `/plugin marketplace add VikramMenon09/crewchief` and `/plugin install crewchief@crewchief`. Then sans: "Free. MIT licensed." Then the URL in mono: `crewchief-bay.vercel.app`. | Command 1 appears on 25.1 and command 2 on 25.3, each as a full-line fade over 2 frames (no type-on, they are too long to type in a beat). "Free. MIT licensed." fades in on 26.1. The URL fades in on 26.2. Everything holds still to 52.0, then cuts to white on the last frame. | Soft click on 25.1 and 25.3. Kick returns on 26.1 for a single hit. Chord rings from 26.1 and decays to silence at 52.0. |

Coverage check: bars 1-3, 4-6, 7-8, 9-10, 11-12, 13-18, 19-22, 23-24, 25-26 = 3+3+2+2+2+6+4+2+2 = 26 bars. Each shot starts on the bar the last one ended. 0.0 to 52.0 s with no gaps and no overlaps.

## Music brief

Minimal, percussive, modern. No melody until the logo builds. Sounds are dry and close: ticks, clicks, a sub sine, a kick, claps, a few plucked notes. The one deliberate moment of silence is the approval gate, and the film is built around it.

| Section | Bars | Seconds | What plays |
|---|---|---|---|
| Intro | 1-6 | 0.0-12.0 | Tension. A dry closed-hat tick on every beat, doubling to eighths in bar 3. A low sub note joins at 4.1 and holds. Ticks fall away at 6.3 and the sub bends down on 6.4. No kick. It should feel like something running without you. |
| Build | 7-10 | 12.0-20.0 | One kick on 7.1 and nothing else. A noise riser rises through bar 8 and into bar 9. Soft clicks mark each row of the plan (9.1, 9.3, 10.1, 10.3). The riser is cut dead at the end of 10.4, not faded. |
| The stop | 11 (and 12.1-12.2) | 20.0-22.0 | Silence. All of bar 11, 2 full seconds, nothing at all. Only the on-screen cursor moves. Two keyboard clicks on 12.1 and 12.2 type "OK", and these are the only sounds before the hit. This is the emotional hook, so do not fill it with a pad or a reverse cymbal. |
| Drop | 12.3-22 | 23.0-44.0 | Kick and sub land together on 12.3 when Enter is pressed. Four-on-the-floor kick with off-beat hats from 13.1. Three rising chimes (low, middle, high) on 13.1, 15.1 and 17.1 for Haiku, Sonnet and Opus. Bass from 19.1. A clap on each card in bars 19-22. The kick drops out for one beat on 21.1, then returns. Snare fills on 18.4 and 22.4. |
| Outro | 23-26 | 44.0-52.0 | Drums stop on 23.1; sub only. Four rising plucks build the logo, one per element, on 23.1 to 23.4. A soft chord on 24.1. Soft clicks on the two install lines (25.1, 25.3). One kick on 26.1, and the chord rings out and decays to silence at 52.0. |

Mix notes: the stop only works if the bar before it is loud. Keep the riser and the build at full level until the hard cut on 10.4. Leave no reverb tail running into bar 11.

## Claims list

Every factual claim on screen, with the file and line it comes from. Lines are from the files as read on 2026-12-08.

| # | Claim on screen | Shot | Source (file:line) |
|---|---|---|---|
| C1 | Crew Chief plans first and stops for your OK ("Plan first.", "Then it stops.", "Waiting for your OK.") | 3, 4, 5 | README.md:3; README.md:5; docs/index.html:38; plugins/crewchief/.claude-plugin/plugin.json:5 |
| C2 | The plan lists who does what, which files each agent may touch, and what "done" looks like (plan card: "Agent", "Files", "Done") | 4 | README.md:5; README.md:36 |
| C3 | Agent names `scout`, `builder`, `reviewer` exist (plan card rows) | 4 | README.md:48, 51, 54; plugins/crewchief/agents/scout.md, builder.md, reviewer.md (listing: `ls plugins/crewchief/agents/`) |
| C4 | Nothing is edited and no agents start until you say OK ("Waiting for your OK.", "> OK") | 5 | README.md:5; docs/index.html:70 |
| C5 | Haiku does lookups ("Haiku / Lookups.") | 6 | README.md:5; docs/index.html:71; agents/scout.md:4 and agents/fact-checker.md:4 (`model: haiku`) |
| C6 | Sonnet builds ("Sonnet / Building.") | 6 | README.md:5; docs/index.html:71; agents/builder.md:4 and 5 others (`model: sonnet`) |
| C7 | Opus gets design calls and hard bugs ("Opus / Design. Hard bugs.") | 6 | README.md:5; docs/index.html:71; agents/architect.md:4, debugger.md:4, specialist.md:4 (`model: opus`) |
| C8 | There are 11 agents ("11 agents.") | 7 | README.md:7; docs/index.html:57; plugin.json:5; marketplace.json:6; `ls plugins/crewchief/agents/` returns 11 files |
| C9 | They run on 3 model tiers ("3 tiers.") | 7 | docs/index.html:58; agent files line 4: 2 haiku (scout, fact-checker), 6 sonnet (builder, frontend, researcher, reviewer, tester, writer), 3 opus (architect, debugger, specialist) = 11 |
| C10 | One stop for your OK ("1 stop for your OK.") | 7 | docs/index.html:59 |
| C11 | The Manager checks every report ("Every report checked.") | 7 | README.md:3; README.md:5 |
| C12 | It is an open-source plugin for Claude Code ("An open-source plugin for Claude Code.") | 8 | docs/index.html:40; launch/product-hunt.md:21 |
| C13 | Install command 1: `/plugin marketplace add VikramMenon09/crewchief` (copied verbatim) | 9 | launch/product-hunt.md:61; README.md:16; docs/index.html:44 |
| C14 | Install command 2: `/plugin install crewchief@crewchief` (copied verbatim) | 9 | launch/product-hunt.md:62; README.md:17; docs/index.html:48 |
| C15 | Free ("Free. MIT licensed.") | 9 | launch/product-hunt.md:29; docs/index.html:146 |
| C16 | MIT licensed | 9 | plugin.json:9; README.md:161; docs/index.html:146 |
| C17 | URL `crewchief-bay.vercel.app` | 9 | **Not found in any file read.** Taken from the brief only. See risks. |

Not claims, shown as illustration only: the prompt `> fix the login bug` and the repeated `editing...` lines (shot 1), "You never said go." (shot 2), and the grey placeholder bars in the plan card (shot 4). They describe the problem and the shape of a plan. They state no number, speed or user.

## Risks and notes for the edit

- **URL conflict (C17).** The brief gives `crewchief-bay.vercel.app`. Every file read gives a different site: `https://vikrammenon09.github.io/crewchief/` (plugin.json:7, launch/product-hunt.md:28). A search of the repo for "crewchief-bay" found nothing. Confirm which URL is live before the final render. The shot 9 URL line is the only text that changes.
- **The stop is an instruction, not a lock.** README.md:112 and docs/index.html:133 say the gate is a rule in Claude's context and can be ignored. The film says "stops for your OK" and never says "blocks" or "can't edit". Keep it that way. Product Hunt's own page is honest about this, and the film should not oversell it.
- **No speed, cost or user claims.** README.md:120 says there are no benchmarks. The film says nothing about saving money or time. "Cheapest" is left off the screen for that reason, even though the README uses it.
- **Real capture.** launch/product-hunt.md:37 says gallery images must be real captures and the Claude Code interface must not be mocked. Shots 1, 4 and 5 are stylised type cards, not a mock of the Claude Code UI. If a real recording is wanted for shot 4 or 5, swap it in on the same bars.
- **URL read time.** The URL appears on 26.2 (50.5 s) and holds 1.5 s. The commands hold 4 s and 3 s. If the URL is too brief to read on a phone, drop "Free. MIT licensed." and bring the URL in on 26.1.
- **Colour use.** In shot 4 the plan card rows are neutral ink on purpose, so the first tier colour in the film is the "Haiku" word in shot 6.
