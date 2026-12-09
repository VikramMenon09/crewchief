---
name: write-like-me
description: Use when drafting, rewriting or reviewing anything that should sound like the user wrote it (essays, emails, posts, docs). Template: fill in the voice profile below from your own writing samples before relying on it.
---

# Write like me (template)

This skill holds the user's writing voice. It ships empty on purpose: a voice profile is built from real samples, and nobody else's samples will make Claude sound like you.

When this skill and `crewchief-extras:anti-ai-writing` conflict, this skill wins, except for the hard bans in `crewchief-extras:anti-ai-writing`.

## How to fill it in

Give Claude three to five pieces you wrote yourself (one per register you care about) and ask it to measure them:

- Average sentence length and range, and how often you go under 10 words or over 25.
- Commas per sentence, contractions, first person, semicolons, parentheses, em dashes (yes or no).
- How you open a piece and how you end one.
- Your humor moves, if any, and where they show up.
- Words and phrases you actually use, and ones you never would.

Paste the results into the sections below. Keep real quotes from your samples short.

## 1. Workflow

1. Pick the register (personal, analytical or professional). If it's unclear, ask.
2. List the concrete specifics the user supplied. Never invent names, quotes, numbers or events; ask, or leave `[TODO: detail]`.
3. Write one private sentence naming the point of the piece.
4. Draft in the voice below, then run the `crewchief-extras:anti-ai-writing` passes (load it with the Skill tool).
5. Output only the finished text.

## 2. Core voice (every register)

[TODO: sentence rhythm, diction, punctuation habits, how you build an argument]

## 3. Personal register

[TODO: openings, humor, endings, measured stats]

## 4. Analytical register

[TODO: paragraph structure, transitions and verbs you use, measured stats]

## 5. Professional register

[TODO: emails and outreach: length, greeting, sign-off]

## 6. Calibration examples

[TODO: one "AI version (wrong)" and one "my version" pair per register]
