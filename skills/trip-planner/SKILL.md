---
name: trip-planner
description: Use whenever the user asks for a trip, vacation, getaway, holiday, travel plan, itinerary or weekend away ("plan a trip to X", "let's go to Y", "give me a 5-day plan for Z", "which of these places should we visit", "how much would a trip to X cost"). Runs the full workflow - a few questions, live research on flights from every nearby airport, a place to stay, the cheapest local transport, activities and day trips, then a published one-page plan with an Easy plan vs a Cheapest plan, a day-by-day itinerary and a full cost breakdown in USD. Never books, signs in or enters personal details.
---

# Trip planner

When the user asks for a trip, give them one shareable page that answers: how do we get there, where do we stay, how do we get around, what do we do each day, and what does it all cost per person. Build it with the same process every time. The reference result is `assets/trip-template.html` (a sample Lisbon trip for 4 from New York). Copy its layout, styles and cost-table code, and replace all its data.

This skill sits under `fable-playbook` and `~/.claude/CLAUDE.md`. The gate still applies: the research is agent work, so show a per-agent plan and stop for the user's OK before dispatching anything. Web research goes through the `web-research` skill (Scrapling), narrated in chat. If Scrapling's browser sessions fail to start or its helper script is missing, don't stall. Fall back to WebSearch for discovery only, then read each page in the built-in browser (`mcp__Claude_Browser__*`), each agent in its own tab, with `get_page_text`. Say in chat that the fallback was used. Subagents can't post to chat, so they report every query and URL back, and the Manager narrates them.

## 0. If they haven't picked a destination

If there is no destination yet ("spring break trip ideas"), or the user is choosing between places ("which of A, B, C is most fun"), answer in chat first. Offer up to 3 options tied to who is going (ages, group, season, budget), with a clear pick and two or three reasons. Don't build a page until they pick one.

## 1. Ask once

Ask everything you can't infer in a single AskUserQuestion call (up to 4 questions, recommended option first). Cover what is missing from:

- **Leaving from:** a city or region. Treat it as every commercial airport that serves it: the Bay Area is SFO, OAK and SJC; LA is LAX, BUR, LGB, SNA and ONT.
- **Dates:** exact dates, and whether they include travel days. If they give a length only ("7 days"), suggest dates and say so.
- **Who:** group size and ages. Ages matter: under 21 or under 25 changes car rental, hotel check-in, bars and drinking age.
- **Budget style:** for example cheap eats vs nice dinners, hostel vs apartment vs hotel, whether paid activities are fine.
- **Passports:** the citizenship of everyone going, because entry rules (visas, ETAs, ETIAS) and the Must-know items depend on it. Default: US passports, and say so.

Defaults if they don't say: all prices in USD, cheap eats, one apartment or Airbnb for the whole group, a mix of free and paid activities. State every default you picked in one line.

## 2. Plan and gate

Show the per-agent plan (the playbook template), then stop. The usual rows:

| # | Agent | Task |
|---|---|---|
| 1 | researcher | Flights: 4-5 ranked options from every nearby origin airport, nonstop vs cheapest, fare plus bag fees as an all-in per-person price, times, and where to book each (airline direct vs Google Flights or another site) with a link |
| 2 | researcher | Stay: 4-6 ranked options that sleep the whole group for all nights (Airbnb or Vrbo apartments, a hotel, a hostel private room), total with taxes and fees, per person, where to book each with a link, plus local short-term rental rules and minimum age to book |
| 3 | researcher | Getting around: airport transfer, the cheapest pass combination for the trip length, bikes, day-trip transport |
| 4 | researcher | Things to do: activities with prices including tax, free stuff, and festivals or events on the exact dates |
| 5 | fact-checker | Check every price, time and rule against its cited page |
| 6 | Manager or frontend | Build the page from the template, verify in the browser, publish |

Rows 1-4 run in parallel. Each researcher needs its own browser tab or its own Scrapling session, never a shared tab. Give each the dates, group size, ages, origin, currency (USD) and the rule: "every number needs a source URL and the date you saw it; label anything you could not confirm as an estimate". Subagents don't load skills, so put the tool rules in each brief: use Scrapling, or the browser-plus-WebSearch fallback above if it fails; one browser tab per agent; report each query and URL.

## 3. Research rules

- **Flights.** Search every origin airport and every reasonable destination airport. Compare the easiest option (nonstop, decent times) with the cheapest (stops, red-eyes, personal-item-only fares). Always add bag fees. A cheap basic fare plus a checked bag often costs more than the next fare up. Price all seats in one search, because fares jump when seats run out. Note awkward times, like a 6am departure that needs a 4am bus.
- **Stay.** Use real listings with real links and the price for the full group and all nights. Add local lodging taxes if the listing doesn't show them, and say it's an estimate. Check the minimum age to book and any registration or licence rule for short-term rentals.
- **Transport.** Find the cheapest combination of passes for the actual days. Include the airport transfer both ways. For day trips, compare bus, train and carpool or rideshare boards, and give a departure stop and time.
- **Activities.** Prices include tax. Put each one on a specific day, and check opening days and hours. Look for events on the exact dates (holidays, festivals, free concerts). Mark group rates and "reserve ahead" items.
- **Money.** Convert to USD with an official rate (the central bank's daily rate), and print the rate and its date on the page. Leave no foreign-currency amounts on the page, unless one is labelled as cash-only on site.
- **Future fares.** Prices for dates far ahead are often not published yet. Use today's price for the same route as a snapshot and label it "estimate, checked <date>".

## 4. Build the page

Start from `assets/trip-template.html` and keep its structure:

1. **Header:** a title with the destination, group and dates; a one-line summary; two cards, **Easy plan** and **Cheapest plan**, each with the per-person total and a one-line description.
2. **Cost table:** data lives in a JS `rows` array in the form `[label, easy description, cheap description, easyUSD, cheapUSD]`, with these rows: flights, bags, stay, any day trip, local transport, activities, food. Compute the subtotal, a 10% buffer, the per-person total and the group total in JS. Never type totals by hand. Then make the header cards match the computed numbers exactly.
3. **Day by day:** one entry per date: what to do, where, how to get there, and that day's paid costs.
4. **Activities list:** name, day, price in USD, and whether it's confirmed or an estimate.
5. **Where to book:** two ranked lists, **Flights** and **Places to stay**, sorted by all-in cost per person, cheapest first.
   - **Each flight:** airline and route, times, stops, bag rule, all-in price per person (fare plus the bags a normal traveler needs), which site to book on, and a "Book on ___" button linking to the airline's booking page or a prefilled Google Flights search.
   - **Each stay:** name and type, neighbourhood and nearest transit, how it sleeps the group, total for all nights including taxes and fees, per person, minimum booking age, which site to book on, and a button linking to the listing.
   - One option per list gets a **Best value** tag, weighing cost against pain (red-eyes, extra stops, a far-out location). Mark each price as confirmed or an estimate, with the date checked.
   - Underneath, add short booking tips that are true for this trip. For example: search all seats at once; booking direct with the airline makes changes easier; Airbnb shows its fees at checkout; book the cheapest fares first because they sell out.
   - Research needs 3-6 real options per list, not just the two plans. The Easy and Cheapest plans in the cost table must each match an option in these lists.
6. **Must know:** passport or ID, age rules (drinking, renting, booking), bag rules, taxes and tipping, rental registration, anything date-specific (holiday closures).
7. **Sources:** every URL, grouped by topic, inside a collapsed `<details>`.

Style: keep the template's simple, quiet look: a serif headline, sans body, a warm off-white background, one accent colour, a single centred column about 760px wide, light and dark themes, readable on a phone. No emoji in headings. Keep the wording plain and short.

Code: data goes in JS arrays rendered through the template's `esc()` helper. Single-quoted JS strings break on apostrophes ("it's", "you'll"), so escape them as `\'` or use double quotes.

- `rows` (cost table): `[label, easyDesc, cheapDesc, easyUSD, cheapUSD]`.
- `flightOpts` and `stayOpts` (Where to book): each item is `{name, detail, price, total, fine?, skip?, muted?, tags, status, date, site, url}`. `price` is a number in USD per person, all-in. `total` is a short string. `tags` must always be present (it can be `[]`) and holds `[label, 'acc' or '']` pairs: `['Best value','acc']`, `['Easy plan','']`, `['Cheapest plan','']`. `status` is `'ok'` (confirmed) or `'est'` (estimate). `skip` shows a warning line; add `muted:1` when the option is still a real choice. Sort each array by `price` ascending.
- `flightTips` and `stayTips`: arrays of short strings.

Some text is hardcoded in the template outside those arrays. Edit all of it by hand for the new trip:
- the `<title>`, h1, lede and both header cards
- the notes under Cost breakdown and under the Flights and Places to stay headings
- the exchange-rate note
- the sources note and the footer
- the trip dates in the days renderer
- the group size `N` in the cost-table script

Delete any "N of M claims confirmed" sentence unless this trip's fact-check produced those counts. Replace the Must-know cards and tips with this trip's facts (entry rules for the travellers' passports, local taxes, rental rules). Never carry over the sample trip's Lisbon or Portugal text.

## 5. Verify before publishing

- Extract the script and syntax-check it: `python3 -c "import re,sys;open(sys.argv[2],'w').write(re.findall(r'<script>(.*?)</script>',open(sys.argv[1]).read(),re.S)[0])" page.html <scratchpad>/page.js && node --check <scratchpad>/page.js`. No output means it passed.
- Open the file in the built-in browser with `navigate` to its `file://` URL (spaces as `%20`). This works and renders a static snapshot; Google Fonts may not load there, which is fine. Read the rendered totals with `javascript_exec` and confirm the header cards match them.
- Check every activity price adds up to the table's activities row.
- `grep` the file for foreign-currency markers (`C$`, `€`, `£`, `CAD`, `EUR` and so on). Only a labelled exchange-rate line or a cash-only note should match.
- Take a screenshot at desktop width and at 375px. Read the console for errors.
- Re-read the user's original request and tick off each ask (group size, dates, budget style, any must-include place).

## 6. Publish and report

- Publishing is outward-facing, so it gets its own stop. The plan names it as a row, and you only publish once the user has OKed that row, or the user says go after seeing the built page. Republishing an artifact that is already shared with others always needs that OK. Then publish with the artifacts tools: `guide` (topic `pages`) first in the session, then `publish_files` with the file as `index.html`, a title like "<City> Trip <Month Year>" and `icon: "map"`. It starts private.
- Give the link. Say that only the user can change who sees it (Share in the artifact view); this tool can't.
- On later edits to an artifact that is already shared, republish with `shared_live` set to its read mode (and `artifact_title` when public). Then confirm with `get_artifact` that the version changed.
- Report: the per-person totals for both plans and for the group, what is confirmed vs estimated, and the top things to book first.

## Changes after the first version

Handle these by editing the same page and republishing to the same artifact, never a new one:

- **Group size change:** update the stay split, the group total and any group rates, and re-check that the listings sleep the new number.
- **"Make X cheaper":** look for the next cheapest real option (another airport, a red-eye, a personal-item-only fare, a different pass combination, carpool boards) and show the before and after.
- **Adding a place:** a day trip with transport both ways and times, or extra nights. Ask which, with the recommended option first.
- **Restyle:** keep the content and change only the CSS.

## Never

- Book, reserve, buy, sign in, or enter names, emails, passport or card details anywhere. Give links, and the user books.
- Make up a price, time, listing or rule. If you can't confirm it, label it an estimate or leave it out.
- Bypass CAPTCHAs. If a site blocks the scrape, try another source.
