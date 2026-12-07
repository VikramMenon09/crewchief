# Anti-AI Writing: A Detailed Guide Based on the Shape of Writing

## Contents

1. [The Core Idea](#1-the-core-idea)
2. [Why AI Writes the Way It Does](#2-why-ai-writes-the-way-it-does)
3. [The Five Levels of the AI Shape](#3-the-five-levels-of-the-ai-shape)
4. [Level 5: Distinctiveness](#4-level-5-distinctiveness)
5. [Level 4: Structure](#5-level-4-structure)
6. [Level 3: Tone and Emotion](#6-level-3-tone-and-emotion)
7. [Level 2: Grammar and Register](#7-level-2-grammar-and-register)
8. [Level 1: Vocabulary and Punctuation](#8-level-1-vocabulary-and-punctuation)
9. [Genre Playbooks](#9-genre-playbooks)
10. [The Revision Workflow](#10-the-revision-workflow)
11. [Full Before and After Examples](#11-full-before-and-after-examples)
12. [Scoring Rubric](#12-scoring-rubric)
13. [Using AI Without Getting the AI Shape](#13-using-ai-without-getting-the-ai-shape)
14. [Model Fingerprints](#14-model-fingerprints)
15. [Common Mistakes When "Humanizing"](#15-common-mistakes-when-humanizing)
16. [Caveats and Limits of the Research](#16-caveats-and-limits-of-the-research)
17. [One-Page Cheat Sheet](#17-one-page-cheat-sheet)
18. [Sources](#18-sources)

---

## 1. The Core Idea

AI writing is not bad writing. It is **average** writing. A language model picks the most probable next move, and then gets trained to be clear, positive, safe, and helpful. The result is text that sits at the statistical center of everything ever written, polished to sound agreeable.

The research behind this guide shows that this averageness is not just a matter of words. It has a **shape**: a recognizable pattern in how a piece is built, what it commits to, how it handles emotion, and what it leaves for the reader.

Three findings make this concrete:

- **Structure alone gives it away.** The StoryScope study (University of Maryland and Google DeepMind, 2026) generated 61,608 stories of about 5,000 words each from 10,272 prompts, one human and five AI versions per prompt. Using only narrative structure features, with no word-level or style signals, a classifier told human from AI with **93.2% macro-F1**.
- **Fixing the words barely helps.** When an editing tool scrubbed surface AI tells (cliché, purple prose, redundant exposition) from 278 AI stories, narrative detection only fell from **95.5% to 93.9%**. The shape survived the edit.
- **Different AIs converge.** Claude, GPT, Gemini, DeepSeek, and Kimi, built by different companies, all landed in one cluster. Human stories spread across a much wider area. Human stories had a mean "rarity percentile" of **0.71**, and AI stories **0.49**, right at the middle.

So the goal of anti-AI writing is not "avoid the word *delve*." The goal is:

> **Make choices a typical writer would not make, and commit to them.**

The one-sentence test for any draft:

> **Does this text commit to something specific that a typical writer wouldn't?**

If every sentence could have been written by anyone about anything similar, it reads as AI, even if a human wrote every word.

---

## 2. Why AI Writes the Way It Does

If you understand the causes, you can predict the tells, including ones not listed in this guide.

### Cause 1: Probability pulls toward the middle
A model generates the likeliest continuation. Likely means common, and common means generic. Specific details (a named book, a street, a date, an odd fact) are low-probability. They are also risky, because a model that invents specifics gets caught making things up. So it swaps "*Moby-Dick*" for "an old novel," and "the Philz on Stevens Creek" for "a cozy local café."

**Predicts:** vague allusions, few proper nouns, low variance in length and structure, the "safe" angle on every topic.

### Cause 2: Human feedback rewards the familiar
After pretraining, models are tuned on human preference ratings. Zhang et al. (ICML 2026) found **typicality bias** in that preference data: annotators systematically favor familiar-sounding text. Training on those ratings amplifies the bias into **mode collapse**, where the model keeps producing the same narrow kind of answer. Even the feedback meant to improve models pushes them toward the center, which is why rival models end up sounding alike.

**Predicts:** convergence across models, conventional structure, "reverence for literary convention," the textbook version of every genre.

### Cause 3: The assistant role
Chat models are trained to be clear, helpful, and harmless.
- **Clear** becomes stating the theme, summarizing each paragraph, and explaining what everything means.
- **Helpful** becomes resolution, positivity, takeaways, and lessons.
- **Harmless** becomes no anger, no moral mess, no cruelty, and no unresolved discomfort.

These are virtues in a chatbot answer and vices in literature, essays, and journalism.

**Predicts:** stated themes, moralizing, tidy endings, high positive emotion, high certainty, low anger and sadness, motivational language.

### Cause 4: One locked register
The CMU study found instruction-tuned models write in a noun-heavy, information-dense style **even when told to write informally**, and the gap is **larger for instruction-tuned models than for base models**. The chatbot training itself creates the voice. Humans shift register by situation; models mostly do not.

**Predicts:** formal tone in casual contexts, nominalizations, participial clauses, and the same voice across texts, emails, and essays.

### Cause 5: No self, no memory, no stakes
A human writes from somewhere: a timeline, a grudge, an audience they want to impress or annoy. Flashbacks exist because memory works that way. Addressing the reader exists because there is a real reader. The model has no "I" to remember from and nothing to lose.

**Predicts:** linear chronology, single-track plots, little reader address, emotion described through generic body sensations rather than particular experience.

### Cause 6: Overlearned craft advice
Writing advice ("show, don't tell," "use sensory detail," "vary your sentences") is everywhere in training data. The model follows these rules more strictly than skilled humans, who break them on purpose.

**Predicts:** emotion shown through physical sensation 81% of the time, smell imagery in 82% of AI stories (57% for humans), and "show, don't tell" applied even where telling would be better.

---

## 3. The Five Levels of the AI Shape

| Level | What AI does | What humans do | Difficulty to fix | Survives "humanizing"? |
|---|---|---|---|---|
| 5. Distinctiveness | Lands near the center; interchangeable | Spread out; idiosyncratic | Hardest | Yes |
| 4. Structure | States the theme, single track, linear, tidy ending | Implies meaning, multiple threads, nonlinear, open | Hard | Yes |
| 3. Tone | Positive, certain, formal, motivational | Mixed, uncertain, blunt, sometimes negative | Medium | Mostly |
| 2. Grammar | Noun-heavy, participial chains, one register | Verb-driven, subordinated logic, register shifts | Medium | Partly |
| 1. Vocabulary | Abstract, evaluative "AI words" | Concrete referents, names, numbers | Easy | No |

**Work top-down: start at Level 5 and finish at Level 1.** A draft with a human shape survives a few generic words. A draft with an AI shape stays AI no matter how many words you swap.

---

## 4. Level 5: Distinctiveness

The deepest tell is that AI text is **interchangeable**. Human text has a fingerprint.

### Evidence
- StoryScope: the human story was the rarest in its six-version group **57.8%** of the time (chance is 16.7%). Humans made up **24.7%** of the rarest 10% of stories; AI made up 7.1%.
- Humans named specific texts or authors **47%** of the time; AI **24%**. AI used vague allusions **72%** of the time; humans **50%**.
- Portuguese news study: the words most distinctive of human writing were **dates, weekdays, named officials, and places** ("November," "Thursday," "president of the republic," "Florida"). The most distinctive AI words were connectives and framing ("but also," "furthermore," "importance," "to ensure," "it's crucial").
- Doshi and Hauser: AI-assisted stories rated **more creative individually** but were **more similar to each other**. AI raises the floor and flattens the distribution.

### Rules

**5.1 Name the specific thing.**
| AI default | Human move |
|---|---|
| "a famous novel" | "*The Great Gatsby*, which I hated in 9th grade" |
| "a local café" | "the Philz on Stevens Creek" |
| "a major tech company" | "Apple, two miles from my house" |
| "studies show" | "a 2025 CMU study of Llama 3 and GPT-4o" |
| "many people" | "about forty kids in my grade" |

**5.2 Use numbers, dates, and proper nouns.** These are the strongest single marker of human writing in the news study. A paragraph with zero proper nouns and zero numbers is a warning sign.

**5.3 Include one detail only you could know.** Something someone actually said, a specific failure, a strange fact you noticed. Test it: could a chatbot with the same prompt produce this detail? If yes, it does not count.

**5.4 Pick the second idea, not the first.** The first angle that comes to mind is the most common one, which is exactly what a model would choose. Write the obvious version down, then ask:
- What would someone who disagrees say?
- What is the boring practical detail everyone skips?
- What is the uncomfortable part of this story?
- What surprised me that would not surprise anyone else?

**5.5 Take a position someone could disagree with.** AI hedges toward consensus. A claim that a reasonable person could reject is a human signal. "Both sides have valid points" is the AI default.

**5.6 Let your interests leak in.** Humans connect topics through their own obsessions (a basketball analogy in an econ essay, a reference to a book only you read). AI connects topics through generic analogies ("like a well-oiled machine," "like a symphony").

### Self-checks
- **Name swap test:** replace your name with a stranger's. Does the piece still work word for word? If yes, it has no fingerprint.
- **Prompt test:** imagine the one-sentence prompt that would generate this piece. If a chatbot given that prompt would write roughly the same thing, rewrite.
- **Proper noun count:** count proper nouns and numbers per paragraph. Zero in several paragraphs in a row is an AI signal.

---

## 5. Level 4: Structure

These are the StoryScope findings, translated into rules that apply to essays, analysis, and messages, not just fiction.

### 4.1 Do not state the theme
**Evidence:** AI narrators state the theme **77%** of the time (humans **52%**) and score about **20% higher** on a moralizing scale.

**Why AI does it:** "be clear" plus "be helpful" equals explaining what everything means.

**Rules**
- **Fiction:** cut any sentence that explains what the story means.
- **Personal essays:** cut "This experience taught me that..." If the reader cannot infer the lesson from the events, the events are too thin, and a summary line will not save them.
- **Analysis:** state your thesis once, clearly, then prove it. Do not restate it as a moral at the end.
- **Paragraphs:** delete the last sentence of a paragraph if it only summarizes the paragraph.

| AI default | Human move |
|---|---|
| "I realized that true leadership means listening." | "The next meeting, I talked for maybe two minutes total." |
| "This shows that persistence pays off." | (cut; the story already showed it) |

### 4.2 Run more than one track
**Evidence:** **79%** of AI stories have no subplot (humans **57%**). AI narrative is less diverse, with fewer scenes and less dialogue.

**Rules**
- Add a second thread that complicates the first: a side story, a parallel situation, a detail that does not fit.
- In arguments, include the **strongest** counterargument (not a strawman) and concede something real to it.
- In personal essays, let something else be going on at the same time: a family situation, a different obligation, a joke that keeps recurring.

### 4.3 Break chronology
**Evidence:** humans use significantly more time jumps, flashbacks, flash-forwards, and nonlinear structure. AI moves in order: setup, development, conclusion.

**Rules**
- **Open in the middle.** Start at the most interesting moment, then jump back.
- **Move the climax.** The most important moment does not have to come last.
- **Start with the result.** "I lost the election by four votes. Here's how I got to four."
- **Use memory naturally.** "That reminded me of..." is how people actually think.

### 4.4 Do not front-load everything
**Evidence:** DeepSeek's specific fingerprint is front-loading crucial context. More broadly, AI explains setup before action.

**Rule:** drop the reader in without full context and let it come out through the action. Trust them to catch up.

### 4.5 Refuse the tidy ending
**Evidence:** AI resolutions favor **internal acceptance 47%** of the time (humans **27%**). AI protagonists also resolve their own problems more often (**69%** vs **46%**). Gemini's fingerprint is tidy endings.

**Rules**
- End on a concrete image, an action, an unanswered question, or an unresolved tension.
- Do not end with a realization. Show what changed through what someone does.
- It is fine if outside forces, luck, or other people resolve the problem. Real life works that way.

| AI ending | Human ending |
|---|---|
| "Ultimately, I learned to embrace uncertainty and grow from failure." | "I still have the rejection email. I haven't deleted it, and I'm not sure why." |
| "In conclusion, AI presents both challenges and opportunities." | "The question isn't whether to use it. It's who gets to decide." |

### 4.6 Keep moral ambiguity
**Evidence:** morally ambivalent protagonists appear in **59%** of human stories and **38%** of AI stories.

**Rules**
- Let yourself or your characters be partly wrong, selfish, petty, or inconsistent, without apologizing in the text.
- In analysis, admit where the evidence is mixed or where your side has a weakness.
- Do not let everyone be reasonable. Some people in real situations are not.

### 4.7 Use dialogue for people, not philosophy
**Evidence:** AI uses dialogue for philosophical debate **59%** of the time (humans **34%**).

**Rules**
- Real people interrupt, deflect, joke, mishear, and talk past each other.
- Nobody explains their worldview in full paragraphs at the dinner table.
- Let dialogue reveal something the speaker did not intend to reveal.

| AI dialogue | Human dialogue |
|---|---|
| "Perhaps true freedom isn't the absence of constraints, but the choice of which constraints to accept." | "You're overthinking it." "I'm thinking the normal amount." |

### 4.8 Talk to the reader
**Evidence:** humans break the fourth wall **67%** of the time (AI **39%**) and address the reader directly **28%** of the time (AI **7%**).

**Rules**
- Use a direct "you" when it fits.
- Use asides: "(I know, I know.)"
- Make admissions: "I'll be honest, this part bored me."

These signal that a specific person is writing to another person.

### 4.9 Let escalation be uneven
**Evidence:** Claude's fingerprint is flat event escalation and restraint. AI stories rise smoothly and evenly.

**Rule:** real stakes spike, stall, and spike again. Let something small turn into something big without warning, or let a buildup fizzle.

---

## 6. Level 3: Tone and Emotion

### Evidence (Portuguese news study, GPT-4o, Mistral Large, Llama 3.3 vs. human)

| Category | Change in AI vs. human (factual news) |
|---|---|
| Positive emotion | **+114% to +133%** |
| Certainty | **+111% to +152%** |
| Achievement language | **+104% to +132%** |
| Reward language | about **+71% to +81%** |
| Informal language | **−54% to −72%** |
| Anger | consistently lower |
| Sadness | consistently lower |
| Auditory references ("hear") | **−19% to −50%** |

Two more findings:
- Human article length varied widely; AI length clustered tightly around the average.
- A fake-news detector scored **93%** on human texts but only **75%** on AI texts. Detectors learned that "sensational means fake." AI misinformation is calm, upbeat, and authoritative, so it passes as credible.

### Rules

**6.1 Allow negative emotion.** Frustration, boredom, irritation, envy, embarrassment, and doubt are human signals. AI sands them down because alignment training steers away from them.

**6.2 Hedge where you are actually unsure, and only there.** AI sounds equally certain about everything. Real confidence varies: firm on what you know, honest about what you do not.

| AI default | Human move |
|---|---|
| "This approach is highly effective." | "This worked for me twice. The third time it didn't, and I'm still not sure why." |

**6.3 Cut motivational filler.** These phrases are alignment habits, not content:
- "It's important to remember..."
- "plays a vital role"
- "a step forward"
- "a reminder that..."
- "empowers us to..."
- "unlock your potential"
- "the journey"

**6.4 Name emotions bluntly sometimes.** This is the most counterintuitive rule in the guide.

- AI conveys emotion through **physical sensations 81%** of the time (humans **38%**).
- AI **names emotions directly 8%** of the time (humans **29%**).

AI follows "show, don't tell" too strictly. "I was jealous" is often more human than "a tightness bloomed in my chest."

**6.5 Avoid the generic body-emotion kit.** These are the AI's stock "showing" phrases:
- heart pounding, racing, swelling, sinking
- breath catching, hitching
- stomach knotting, churning
- jaw clenching, tightening
- a lump in the throat
- warmth spreading through the chest
- shoulders relaxing, tension melting away

If you show emotion physically, make it specific and odd: "I kept re-tying my shoe that was already tied."

**6.6 Use all the senses, not just sight and smell.** AI leans visual, overuses smell, and underuses sound and touch. A sound detail is a cheap human signal.

**6.7 Let some informality in.** Contractions, fragments, a casual word in a formal piece. Humans used far more informal and "netspeak" language than every AI model tested.

### The inversion to remember

> AI **shows** the trivial (a clenched jaw) and **tells** the important (the theme).
> Humans **tell** small feelings plainly and leave the big meaning for the reader.

---

## 7. Level 2: Grammar and Register

### Evidence
- **CMU / PNAS (Reinhart et al., 2025):** LLMs use **present participial clauses** at **2 to 5 times** the human rate, **nominalizations** at **1.5 to 2 times**, and GPT-4o uses the **agentless passive** at about **half** the human rate. Instruction-tuned models keep a dense, noun-heavy style even when prompted to write informally.
- **PLOS One (Zou et al., 2026):** AI abstracts had higher lexical density (66.3% vs 63.7%) and lower lexical diversity (60.95% vs 63.7%). Expert reviewers found human abstracts **embed clauses and pack more information per sentence**, while AI splits the same information into **shorter sequential sentences**.
- **Earlier work cited in the Portuguese paper (Muñoz-Ortiz et al.):** human text shows greater variety in sentence length, vocabulary, and grammatical patterns.

### The key insight: lexically dense, propositionally thin
AI stacks heavy nouns ("the implementation of a comprehensive framework") into simple, sequential sentences. Each sentence carries one fact. Humans use plainer words but **subordinate ideas to each other**, and that subordination is where the reasoning lives.

> **A sentence can be full of nouns and still not say much.** Aim for plain words with tightly connected ideas.

### Rules

**7.1 Break participial chains.** The signature AI sentence is "X did Y, doing Z, sensing W."

| AI default | Human move |
|---|---|
| "She walked into the room, scanning the faces, sensing the tension." | "She walked in. Nobody looked up." |
| "Leveraging data analytics, the team optimized workflows, driving efficiency." | "The team used the data to cut two steps from the process." |

**7.2 Turn nouns back into verbs.**

| Nominalization | Verb form |
|---|---|
| "the implementation of the decision" | "when we decided" |
| "provides an explanation of" | "explains" |
| "conducted an analysis of" | "analyzed" |
| "made the determination that" | "decided" |
| "the facilitation of growth" | "helps it grow" |

**7.3 Subordinate ideas instead of stacking them.** Link claims with logic words so the reader sees how ideas depend on each other:
- because, since, so
- although, even though, despite
- unless, only if
- which means, so that

| Stacked (AI) | Subordinated (human) |
|---|---|
| "Prices rose. Demand fell. Profits declined." | "Profits fell, but not because prices rose: demand dropped first, which forced the price hike." |

**7.4 Vary sentence length on purpose.** Put a long, winding sentence with two clauses next to a four-word one. Then a medium one. AI sentence length clusters around the average.

**7.5 Use the passive voice when it is natural.** AI underuses the agentless passive ("the bill was passed," "mistakes were made"). Do not force it, but do not rewrite every passive into active either.

**7.6 Match the register to the situation.** A text to a friend, a school essay, and an investor pitch should sound like three different people. AI sounds the same in all three.

| Context | Human register |
|---|---|
| Text to a friend | "ok wait that's actually so funny" |
| Email to a teacher | "Thanks for the extension. I'll have it in by Friday." |
| Analytical essay | Full sentences, precise terms, but still verb-driven |

**7.7 Allow imperfect grammar where people actually use it.** Fragments. Starting a sentence with "And" or "But." A comma splice in a casual message. Perfect, uniform grammar everywhere is itself a signal.

---

## 8. Level 1: Vocabulary and Punctuation

These are the easiest tells to spot and the least important to fix. Fix them **last**. A draft with zero banned words can still have a pure AI shape.

### Evidence
- **Kobak et al. (Science Advances, 2025):** in more than 14 million PubMed abstracts, style words like "delves," "crucial," and "potential" spiked after ChatGPT's release. At least **13.5%** of 2024 abstracts were processed with LLMs.
- **CMU:** versions of ChatGPT used "camaraderie" and "tapestry" about **150 times** more often than humans. Llama used "unease" **60 to 100 times** more often. Both overused "palpable" and "intricate."

### Words to cut or replace on sight

**Verbs:** delve, embark, foster, underscore, showcase, leverage, navigate (used abstractly), harness, elevate, unlock, unveil, bolster, streamline, resonate, spearhead, empower

**Adjectives:** crucial, vital, pivotal, robust, seamless, nuanced, multifaceted, intricate, palpable, unwavering, comprehensive, profound, invaluable, meticulous, transformative, holistic, dynamic

**Nouns:** tapestry, testament, realm, landscape (used abstractly), journey (used abstractly), camaraderie, unease, interplay, cornerstone, beacon, symphony

**Phrases:**
- "It's important to note that..."
- "In today's fast-paced world..."
- "plays a key role in"
- "serves as a reminder"
- "a testament to"
- "in the realm of"
- "at the end of the day"
- "navigate the complexities of"
- "the ever-evolving landscape of"

### Constructions to cut
- **"Not only X but also Y."** One of the strongest AI connectives in the news study.
- **Negative parallelism:** "It's not X, it's Y." "This isn't just a tool. It's a revolution."
- **Reflexive triples:** three adjectives or three examples every time ("clear, concise, and compelling").
- **Sentence-opening transitions:** "Furthermore," "Moreover," "Additionally," "In addition," "Notably."
- **Paragraph-closing summaries:** a final line restating the paragraph's point.
- **Rhetorical question then answer:** "So what does this mean? It means..."
- **Colon reveals:** "The answer? Simple: consistency."
- **"Whether you're X or Y..."** openers.
- **"From X to Y"** ranges used to sound sweeping ("from boardrooms to classrooms").

### Punctuation and formatting tells
- **Em dashes used as all-purpose connectors.** Use commas, periods, colons, or parentheses instead.
- **Bold text and headers in places a person would not format** (an email, a short message).
- **Bulleted lists for things that should be prose.**
- **Title Case In Every Heading.**
- **Emojis as section markers** in professional writing.
- **Perfectly balanced paragraphs** of nearly identical length.

### Replacements
Do not just delete; replace with something concrete.

| AI word | Ask instead |
|---|---|
| crucial | Crucial for what? Say the consequence. |
| robust | What exactly does it survive? |
| transformative | What changed, from what to what? |
| navigate | What did you actually do? |
| landscape | Which companies, people, or rules? |
| journey | What happened, in order? |

---

## 9. Genre Playbooks

### 9.1 College application essays
College essays are the most AI-shaped genre because the default structure (challenge, struggle, lesson, growth) is the AI structure.

**AI shape to avoid**
- Opens with a sweeping statement or a quote.
- Linear: problem, then effort, then success.
- Ends with "This taught me..." or "I learned that..."
- Emotion shown through heart and breath.
- The writer is admirable throughout.
- No names, numbers, or places.

**Human moves**
- Open on a specific, slightly odd moment.
- Break chronology: start late, then flash back.
- Let yourself be wrong or petty somewhere, and do not fully redeem it.
- Show growth through a changed action, never a stated lesson.
- Include at least three details no other applicant could write.
- End on an image or open question, not a summary of your character.
- Run a second thread (a family detail, a running joke, a parallel interest).

### 9.2 Analytical essays (English, history, econ)
**AI shape:** thesis, three body paragraphs each with a topic sentence and summary, a "however, it is important to consider" paragraph, and a conclusion restating the thesis.

**Human moves**
- Make a claim someone could actually argue against.
- Quote and analyze specific lines, pages, data points, or dates.
- Connect ideas through causes ("because," "which explains") rather than parallel lists.
- Engage the strongest counterargument and concede something real.
- Let the conclusion extend the argument (an implication or open question) instead of repeating it.
- Vary paragraph length based on how much each point needs.

### 9.3 Emails and messages ("message slop")
The newsletter describes a conversation where one side was obviously running replies through a chatbot. It felt impersonal because messages have a strong register, and AI breaks it.

**AI shape:** "Thank you so much for reaching out! I really appreciate you taking the time to..." plus bullet points, balanced paragraphs, and a closing "Please don't hesitate to reach out if you have any questions."

**Human moves**
- Answer the actual question in the first line.
- Match the other person's length and formality.
- Refer to something specific from their message.
- Skip the pleasantry sandwich.
- Write like you talk to that person.

| AI email | Human email |
|---|---|
| "Thank you so much for your thoughtful message! I really appreciate you taking the time to share your feedback. I'd be more than happy to discuss this further at your earliest convenience." | "Thanks, that's helpful. Tuesday after 3 works for me." |

### 9.4 Fiction
Apply every rule in Level 4. In particular:
- Cut every sentence explaining the meaning.
- Add a subplot.
- Use at least one time jump.
- Make the protagonist morally mixed.
- Let dialogue be about something other than the theme.
- Name real places, songs, books, and brands.
- Name emotions plainly sometimes.
- Avoid the bodily-emotion kit and stock smell imagery.

### 9.5 Pitches, business writing, and LinkedIn posts
**AI shape:** "In today's rapidly evolving landscape," "We're excited to announce," triples of benefits, motivational close.

**Human moves**
- Lead with a specific number or a specific customer story.
- Name the competitor or the problem bluntly.
- Admit a limitation.
- Cut every sentence that could appear in any other company's post.

### 9.6 Debate and speech
**AI shape:** balanced, every point equally weighted, abstract impacts ("this could have devastating consequences").

**Human moves**
- Weight your points unevenly; push hardest on the strongest one.
- Use concrete impacts with numbers, names, and timeframes.
- Use rhythm: short punches after long setups.
- Address the judge or audience directly.

---

## 10. The Revision Workflow

Run these passes in order. Each pass asks one question. The order matters because deeper passes change more text, so there is no point polishing words you are about to cut.

### Pass 1: Fingerprint
*Where is the one thing only I could have written?*
- If it is missing, add it before anything else. This is the foundation.

### Pass 2: Position
*Does this take a stance someone could disagree with?*
- If everything is balanced and agreeable, sharpen the claim.

### Pass 3: Theme
*Do I state the meaning anywhere?*
- Highlight every sentence that explains what something means. Cut most of them.

### Pass 4: Tracks
*Is there a second thread, objection, or complication?*
- If the piece is one straight line, add a second line.

### Pass 5: Time
*Does it run strictly in order?*
- Move one piece. Start later, or flash back.

### Pass 6: Ending
*Does it end in acceptance, a lesson, or a bow?*
- Replace it with an image, an action, or an open question.

### Pass 7: Specificity
*How many vague nouns are there?*
- Highlight every "a book," "a company," "many people," "a moment." Replace at least half with names, numbers, or places.

### Pass 8: Tone
*Is anything negative, uncertain, or blunt?*
- If everything is upbeat and confident, add honesty. Name one emotion plainly.

### Pass 9: Body-emotion sweep
*Search for heart, breath, stomach, chest, jaw, throat, warmth, tension.*
- Cut or replace each one with a plain emotion word or a specific odd action.

### Pass 10: Grammar
*Where are the participial chains and nominalizations?*
- Turn nouns into verbs. Break "-ing" chains. Link ideas with "because" and "although."

### Pass 11: Rhythm
*Do sentences vary in length?*
- Read one paragraph and count words per sentence. If they are all within a few words of each other, vary them.

### Pass 12: Words
*Search for the banned list.*
- Replace with concrete language, not synonyms.

### Pass 13: Formatting
*Would a person format it like this?*
- Remove unnecessary bold, bullets, headers, and em dashes.

### Pass 14: Read aloud
*Would I actually say this?*
- Anything you would never say out loud, rewrite or cut.

---

## 11. Full Before and After Examples

### Example A: Personal essay paragraph

**AI shape**
> Volunteering at the food bank was a transformative experience that deepened my understanding of community. Navigating the challenges of food insecurity, I witnessed firsthand the resilience of those we served. My heart swelled with gratitude as I realized that small acts of kindness can create lasting change. This experience taught me the importance of empathy and service.

**Diagnosis**
- Theme stated twice ("deepened my understanding," "taught me the importance").
- Bodily emotion ("my heart swelled").
- Internal-acceptance ending ("I realized").
- Zero specifics: no names, numbers, items, or places.
- Participial opener ("Navigating the challenges...").
- AI words: transformative, navigating, resilience, firsthand.
- Narrator is purely admirable.

**Human shape**
> The guy in line asked if we had any more of the peanut butter with the red lid. We didn't. I said we had the generic kind, and he said his daughter wouldn't eat it, and then he took it anyway. I was annoyed, honestly, because I'd been there four hours and the red-lid one is the same peanut butter. I still think about why he asked.

**What changed**
- A specific detail only someone who was there would know (the red lid).
- A plainly named negative emotion ("I was annoyed").
- A morally mixed narrator.
- No stated lesson; the meaning is implied.
- An open ending.
- Plain verbs, varied sentence length, casual register.

### Example B: Analytical paragraph

**AI shape**
> Behavioral economics plays a crucial role in understanding consumer decision-making. Not only does it challenge traditional assumptions of rationality, but it also provides valuable insights into how individuals navigate complex choices. By leveraging concepts such as loss aversion and anchoring, policymakers can design more effective interventions. Ultimately, behavioral economics offers a nuanced framework for addressing real-world challenges.

**Diagnosis**
- "plays a crucial role," "not only... but also," "navigate," "leveraging," "nuanced," "ultimately."
- No specific study, number, or example.
- Four parallel sentences of similar length, each stating one fact.
- The conclusion restates the opening.

**Human shape**
> When one large U.S. company switched its 401(k) from opt-in to opt-out, participation among new hires jumped from about 37% to 86% (Madrian and Shea, 2001). Nothing about the plan changed. Only the default did. That's the uncomfortable part of behavioral economics: if a checkbox moves fifty points, then "consumer choice" is partly the designer's choice, which raises a question most nudge papers skip. Who gets to set the default?

**What changed**
- A specific study, policy, and numbers.
- Short punch sentences next to a long one.
- Ideas linked by cause ("if... then," "which raises").
- A position someone could argue with.
- Ends on a real question instead of a summary.

*(Check any statistic against its source before using it in your own work.)*

### Example C: Message

**AI shape**
> Hi! Thank you so much for getting back to me. I completely understand your concerns, and I really appreciate your transparency. I'd love to find a solution that works for everyone. Would you be open to discussing this further at your convenience?

**Human shape**
> Makes sense. Can we just push it to next week? Thursday works.

---

## 12. Scoring Rubric

Score a draft from 0 to 2 on each line: **0** = AI default, **1** = mixed, **2** = clearly human.

### Distinctiveness
- [ ] Contains names, numbers, or places a model would not guess
- [ ] Contains at least one detail only the author could know
- [ ] Takes a position someone could disagree with

### Structure
- [ ] Never states its own theme or lesson
- [ ] Has more than one thread or a real counterargument
- [ ] Breaks chronological order at least once
- [ ] Ending is not a resolution, realization, or summary
- [ ] Some moral or evidential ambiguity is left standing

### Tone
- [ ] Includes a negative or uncertain moment, stated plainly
- [ ] Names at least one emotion directly instead of through the body
- [ ] Contains no motivational filler

### Grammar
- [ ] Sentence lengths vary noticeably
- [ ] Ideas are linked by logic words, not just stacked
- [ ] Few nominalizations or participial chains
- [ ] Register fits this specific audience

### Vocabulary
- [ ] Fewer than two words from the banned list
- [ ] No "not only... but also," negative parallelism, or reflexive triples
- [ ] Formatting matches how a person would write this

### Gut check
- [ ] Contains one choice that feels slightly risky
- [ ] Passes the read-aloud test

**Total out of 40**
- **32 to 40:** human shape.
- **20 to 31:** mixed. Focus on Structure and Distinctiveness first.
- **Under 20:** AI shape. Rebuild from Pass 1 (Fingerprint).

---

## 13. Using AI Without Getting the AI Shape

AI is useful. The problem is accepting its defaults.

**13.1 Use AI for raw material, then write yourself.** Doshi and Hauser found AI ideas made individual stories better but made all the stories more similar. Treat AI suggestions as **the obvious version to move away from**.

**13.2 Edit heavily and re-prompt.** A 2026 randomized trial on AI-assisted creative writing found that people who actively edit and re-prompt end up much closer to the diversity of human-only writing. People with **more** AI experience leaned on it more and produced **more** homogeneous stories. Being good with AI is not the same as writing well with it.

**13.3 Ask for a spread, then pick the unlikely option.** Verbalized Sampling (Zhang et al.): ask the model for several options with rough probabilities attached. This increased creative diversity by about **1.6 to 2.1 times** over direct prompting. Then pick the least probable option, or none of them.
> Example prompt: "Give me 5 possible openings for this essay, each with an estimated probability that a typical writer would choose it."

**13.4 Never let AI write the ending or state the theme.** These are the two places the AI shape shows most.

**13.5 Do not let AI write your specifics.** It will invent plausible but generic details. The specifics have to come from you.

**13.6 Use AI as a critic, not a ghostwriter.** Ask it to point out where your draft is generic, where it states the theme, and where the chronology is flat. Then fix those spots yourself.

**13.7 Draft first, then consult.** If you see AI's version first, you will anchor on it. Write a rough draft before asking.

---

## 14. Model Fingerprints

Each model has its own "accent" inside the shared AI shape (from StoryScope). This helps you recognize which defaults you are fighting if you use a particular model.

| Model | Fingerprint |
|---|---|
| **Claude** | Flat event escalation and restraint. Most reverent toward literary convention (62% vs 39 to 56% for other sources). Favors epilogues; avoids dream sequences. The most distinct of the five AI models. |
| **GPT** | Gossip or rumor as a plot mechanism (64% vs 44 to 55%). Subverts expectations more often (41% vs 27 to 36%). |
| **Gemini** | Tidy endings and bleak settings (88%). Defaults to external character description. |
| **DeepSeek** | Front-loads crucial context. Most often confused with Gemini. |
| **Kimi** | Few distinctive features; sits near the generic center of the AI distribution. |

Even with these differences, all five cluster together and away from human writing. **The shared AI shape is much stronger than any one model's accent.**

---

## 15. Common Mistakes When "Humanizing"

**15.1 Only swapping words.** Synonym swaps leave Levels 3 to 5 untouched. The StoryScope editing experiment showed surface cleanup barely changes detectability.

**15.2 Adding random typos or slang.** Fake errors read as fake. Real informality is tied to register, not sprinkled on.

**15.3 Overcorrecting into a new pattern.** If every paragraph now starts with a fragment and ends with a question, you have built a different template. Vary the anti-patterns too.

**15.4 Deleting all structure.** Human writing is not structureless. It is unevenly structured. Keep a clear argument; just do not make it symmetrical.

**15.5 Adding "personal" details that are still generic.** "My grandmother always told me to work hard" is a generic detail wearing a personal costume. Specific means checkable and unusual.

**15.6 Faking negativity.** Tacked-on cynicism is as formulaic as tacked-on positivity. The emotion has to come from the actual situation.

**15.7 Trusting AI detectors.** Zero-shot detectors are unreliable (Binoculars scored only 55.9% on StoryScope's data). Write for human readers, not for a detector score. Experienced human readers are better detectors anyway: people who frequently use ChatGPT for writing were accurate and robust at spotting AI text without any training (Russell et al., 2025).

---

## 16. Caveats and Limits of the Research

Use these findings as strong tendencies, not laws.

- **StoryScope compares edited published fiction with one-shot AI drafts.** The human stories come from Books3 (published books), and prompts were reverse-engineered from them. Some of the gap is "professional and revised" vs. "first draft."
- **Revision closes part of the gap.** Human-AI co-writing with heavy editing moves output back toward human diversity. Much of the AI shape is a "nobody revised it" shape.
- **The Portuguese news study** covers Portuguese news only and uses LIWC, which counts word categories, not meaning. The authors note some patterns may reflect Portuguese journalism norms.
- **The PLOS abstracts study** used one model (Kimi 2.0), 150 abstract pairs, and one prompt, and its text contradicts its own tables on several significance results.
- **The CMU study** tested GPT-4o and Llama 3 variants. Newer models may shift the exact rates, though the direction has been consistent across studies.
- **Percentages are averages.** Plenty of humans state themes and write tidy endings; plenty of AI stories do not. A single feature proves nothing. **The tell is the combination.**
- **Models change.** Specific words like "delve" fade as companies tune them out. The structural causes (probability, typicality bias, assistant role) are slower to change, which is why this guide prioritizes shape over vocabulary.

---

## 17. One-Page Cheat Sheet

**The test:** Does this commit to something specific a typical writer wouldn't?

**Do**
- Name specific people, places, books, numbers, and dates
- Include one detail only you could know
- Take a stance someone could argue with
- Imply the meaning; never state it
- Run two threads or engage a real counterargument
- Break chronology once
- End on an image, action, or open question
- Leave some moral ambiguity
- Name emotions plainly; allow negative ones
- Hedge only where you are actually unsure
- Use verbs, not nominalizations
- Link ideas with because, although, unless
- Vary sentence length
- Match register to audience
- Address the reader sometimes

**Don't**
- State the theme or lesson
- End with "I learned," "I realized," or "ultimately"
- Write a single straight line from setup to resolution
- Use heart, breath, stomach, or chest as emotion shortcuts
- Make everything positive and certain
- Stack participial clauses
- Use "not only... but also" or "it's not X, it's Y"
- Default to triples
- Use crucial, delve, tapestry, navigate, foster, robust, transformative, testament
- Summarize each paragraph in its last sentence
- Use em dashes as connectors
- Let AI write your ending, your theme, or your specifics

**Revision order:** Fingerprint, Position, Theme, Tracks, Time, Ending, Specificity, Tone, Body-emotion sweep, Grammar, Rhythm, Words, Formatting, Read aloud.

---

## 18. Sources

- Russell, J., Rajendhran, R., Pham, C. M., Iyyer, M., Wieting, J. *StoryScope: Investigating idiosyncrasies in AI fiction.* University of Maryland and Google DeepMind, 2026. arXiv:2604.03136. https://arxiv.org/abs/2604.03136
- Reinhart, A., et al. *Do LLMs write like humans? Variation in grammatical and rhetorical styles.* PNAS, 2025. doi:10.1073/pnas.2422455122
- Rodrigues, F. A., Sturm, N. F., Pinheiro, F. L. *A linguistic comparison between human- and AI-generated content.* iScience 29, 114976, 2026. doi:10.1016/j.isci.2026.114976
- Zou, Y., Kuek, F., Ng, K. H., Cheng, X. *Comparative analysis of text readability and writing styles in AI-generated vs. human-written academic abstracts.* PLOS One 21(4): e0343163, 2026. https://pmc.ncbi.nlm.nih.gov/articles/PMC13061212/
- Kobak, D., González-Márquez, R., Horvát, E.-Á., Lause, J. *Delving into LLM-assisted writing in biomedical publications through excess vocabulary.* Science Advances 11(27), 2025.
- Doshi, A. R., Hauser, O. P. *Generative AI enhances individual creativity but reduces the collective diversity of novel content.* Science Advances 10(28), 2024.
- Zhang, J., et al. *Verbalized Sampling: How to Mitigate Mode Collapse and Unlock LLM Diversity.* ICML, 2026. arXiv:2510.01171
- Russell, J., Karpinska, M., Iyyer, M. *People who frequently use ChatGPT for writing tasks are accurate and robust detectors of AI-generated text.* ACL, 2025.
- arXiv:2604.03529. Pre-registered randomized trial on incentives, human editing, and homogenization in AI-assisted creative writing, 2026.
- Levesque, R. *The Shape of Enshittification.* The Digital Contrarian newsletter, June 16, 2026.
