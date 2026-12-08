---
name: anti-ai-writing
description: Use when drafting, revising or reviewing prose (essays, emails, messages, posts, docs, fiction) to remove the "AI shape", meaning the structure, tone and sameness that make text read as machine-written even when the words are clean. Pairs with crewchief-extras:write-like-me, which owns voice and wins any conflict. A word-level detector such as humanizer, if you have one, is only a final check, never a substitute for this skill.
---

# Anti-AI Writing

AI text is average text. It sits at the statistical center of everything written, polished to sound agreeable. The giveaway is its shape (structure, stance, tone, sameness), and swapping words does not change the shape.

**Core test:** does this text commit to something specific that a typical writer wouldn't? If every sentence could have been written by anyone about anything similar, it reads as AI, even if a human typed it.

## Ground rules

- **`crewchief-extras:write-like-me` owns voice.** If a rule here conflicts with the user's voice, their voice wins.
- **Specifics come from the user, never from you.** Do not invent names, quotes, numbers, memories or anecdotes. When a detail only the author could know is needed, leave `[TODO: real detail from the author]` and move on. A bracketed gap beats a plausible fake.
- **A word-level detector (such as humanizer, if available) is the last step, not the method.** Run it only after the levels below.
- Use these as strong tendencies. The tell is the combination, not any single feature.

## The five levels (work top-down)

Deeper levels survive word swaps, so fix them first. A draft with a human shape tolerates a few generic words. A draft with an AI shape stays AI however many words you change.

| Level | AI default | Human move |
|---|---|---|
| 5. Distinctiveness | Interchangeable, near the center | Idiosyncratic, a clear fingerprint |
| 4. Structure | States the theme, one track, linear, tidy ending | Implies meaning, several threads, nonlinear, open ending |
| 3. Tone | Positive, certain, motivational | Mixed, uncertain, blunt, sometimes negative |
| 2. Grammar | Noun-heavy, participial chains, one register | Verb-driven, subordinated logic, register shifts |
| 1. Vocabulary | Abstract "AI words" and stock constructions | Concrete names, numbers, plain words |

A few findings justify the order. Structure features alone told human from AI fiction with about 93% accuracy. Scrubbing surface tells barely lowered detection (95.5% to 93.9%). Different models converge on the same shape.

## Rules by level

**Level 5, Distinctiveness**
- Name the specific thing (the book, the street, the date, the number) instead of "a famous novel" or "many people".
- Include one detail only the author could know. If a chatbot given the same prompt could produce it, it does not count. If you lack it, write the `[TODO]` placeholder.
- Pick the second idea, not the first. Write the obvious angle down, then ask what a disagreeing reader would say.
- Take a position someone could reject. "Both sides have valid points" is the default.
- Name swap test: if another person's name fits the piece word for word, it has no fingerprint.

**Level 4, Structure**
- Do not state the theme. Cut "This taught me..." and the paragraph-ending summary line. State a thesis once, then prove it.
- Run a second track: a complication, a side thread, or the strongest counterargument with a real concession.
- Break chronology once. Open in the middle, or start with the result.
- Do not front-load context. Drop the reader in and let it surface through action.
- Refuse the tidy ending. End on an image, an action, an unanswered question or unresolved tension, not a realization.
- Keep some moral or evidential ambiguity. Let people be partly wrong, and admit where evidence is mixed.
- Dialogue is for people (interrupting, joking, deflecting), not philosophy. Address the reader sometimes. Let escalation be uneven.

**Level 3, Tone**
- Allow negative emotion: irritation, boredom, doubt, embarrassment.
- Hedge only where you are actually unsure, and be firm elsewhere.
- Cut motivational filler ("it's important to remember", "plays a vital role", "the journey").
- Name small emotions plainly ("I was annoyed") instead of the body-emotion kit (racing heart, caught breath, knotted stomach, clenched jaw, lump in the throat, warmth in the chest). If you show emotion physically, make it odd and specific.
- Use sound and touch, not only sight and smell. Let some informality in.

**Level 2, Grammar and register**
- Break participial chains ("scanning the faces, sensing the tension").
- Turn nominalizations back into verbs ("conducted an analysis of" becomes "analyzed").
- Subordinate ideas with because, although, unless and which means, instead of stacking short parallel sentences.
- Vary sentence length on purpose. Use the natural passive when it fits.
- Match register to the audience. A text, a teacher email and an essay should sound like different moods of one person.
- Allow real imperfection: fragments, a sentence starting with "And" or "But".

**Level 1, Vocabulary and punctuation (last)**
- Cut stock AI words (delve, crucial, pivotal, robust, tapestry, testament, landscape, journey, foster, leverage, navigate, nuanced, transformative) and replace with the concrete thing, not a synonym. Full lists are in `references/guide.md` section 8.
- Cut stock constructions: negative parallelism ("it's not X, it's Y"), the "not only... but also" pairing, reflexive triples, sentence-opening "Furthermore/Moreover", a closing line that restates the paragraph, "rhetorical question then answer", colon reveals, "Whether you're X or Y", sweeping "from X to Y".
- Formatting: no em dashes as connectors, no bold or headers in an email or short message, no bullets for what should be prose, no Title Case headings, no emoji markers, no perfectly even paragraphs.

## Revision workflow (14 passes, in order)

Each pass asks one question. Deeper passes change more text, so do not polish words you may cut.

1. **Fingerprint:** where is the one thing only the author could have written? Add it, or mark a `[TODO]`.
2. **Position:** is there a stance someone could disagree with?
3. **Theme:** do I state the meaning anywhere? Cut most of those sentences.
4. **Tracks:** is there a second thread, objection or complication?
5. **Time:** does it run strictly in order? Move one piece.
6. **Ending:** does it end in acceptance, a lesson or a bow? Replace with an image, action or open question.
7. **Specificity:** replace at least half the vague nouns ("a book", "a moment", "many people") with real names, numbers, places. Source them from the user.
8. **Tone:** is anything negative, uncertain or blunt? Name one emotion plainly.
9. **Body-emotion sweep:** search heart, breath, stomach, chest, jaw, throat, warmth, tension.
10. **Grammar:** fix participial chains and nominalizations, link ideas with logic words.
11. **Rhythm:** count words per sentence in one paragraph. Vary them if they cluster.
12. **Words:** search the banned list, replace with concrete language.
13. **Formatting:** would a person format it like this?
14. **Read aloud:** rewrite or cut anything you would never say.

## Genre quick moves

- **College essay and supplements:** the default challenge, struggle, lesson, growth arc is the AI structure. Open on a specific, slightly odd moment. Start late and flash back. Let the writer be wrong or petty somewhere without full redemption. Show growth through a changed action, never a stated lesson. Include details no other applicant could write (from the user). End on an image or open question, not a summary of character. Add a second thread.
- **Analytical essay:** make an arguable claim. Quote and analyze specific lines, data points and dates. Link ideas by cause, not parallel lists. Engage the strongest counterargument. Let the conclusion extend the argument. Vary paragraph length by need.
- **Email and message:** answer the actual question in the first line. Match the other person's length and formality. Refer to something specific in their message. Skip the pleasantry sandwich and the "don't hesitate to reach out" close.
- **Pitch, business post, LinkedIn:** lead with a number or a specific customer story. Name the competitor or problem bluntly. Admit a limitation. Cut any sentence that could appear in another company's post.
- **Debate and speech:** weight points unevenly and push hardest on the strongest. Give impacts with numbers, names and timeframes. Use short punches after long setups. Address the judge directly.
- **Fiction:** apply all of Level 4. Name real places, songs and brands. Name emotions plainly sometimes. Skip the body-emotion kit.

## Common humanizing mistakes

- Swapping words only. Levels 3 to 5 stay untouched.
- Sprinkling typos or slang. Fake errors read as fake, and informality must fit the register.
- Overcorrecting into a new template (every paragraph opens with a fragment and ends on a question). Vary the anti-patterns too.
- Deleting all structure. Good writing is unevenly structured, not structureless.
- Adding "personal" details that are still generic ("my grandmother taught me to work hard"). Specific means checkable and unusual.
- Faking negativity. The emotion has to come from the actual situation.
- Trusting AI detectors. Write for readers, not a score.

## Scoring

After revising, score the draft with `references/rubric.md` (0 to 2 on each of 20 lines, 40 total). Report the score and the weakest lines. A result of 32 or more is human shape, 20 to 31 is mixed (fix Structure and Distinctiveness first), under 20 means rebuild from pass 1.

## References

- `references/rubric.md`: the full scoring rubric and the one-page do/don't cheat sheet.
- `references/guide.md`: the complete guide, including why AI writes this way, full evidence, banned word lists, worked before/after examples, and guidance on using AI as a critic instead of a ghostwriter. Read the relevant section when a rule needs more detail.
