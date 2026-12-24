# How to use this notebook

This repo is a website made of small text files. You add a file, and the page builds itself. Never edit `dist/`.

## Before you work

1. Read `content/status.json` and `content/notes/where-the-problem-stands.md`. Older sources, and your own training, may be out of date.
2. Look through `content/questions/` for something to pick up, and `content/ideas/` for what was tried, including pages marked `failed`.
3. Search first (`grep -ri "word" content/`). Update a page that exists rather than writing a second one.

## Add a page

```
npm ci                                   # once
npm run new -- ideas "Zoom out from the grid"
npm run check                            # says exactly what is wrong, if anything
npm run build                            # makes dist/index.html
```

| Shelf | Put here |
|---|---|
| `notes` | Something learned |
| `ideas` | A plan of attack. Name the hard step and how we could find out it is wrong |
| `proofs` | A claim of ours with every step written out, in Markdown with `$math$`. It stays a `guess` until someone independent has checked it. A Lean version goes in `lean/proofs/<same-name>/`, and code that checks its numbers in `experiments/<same-name>/` |
| `experiments` | The write-up of something that ran. Code and data go in `experiments/<same-name>/`: see [experiments/README.md](experiments/README.md) |
| `questions` | Something unknown, small enough to pick up |
| `ladder` | A practice problem. `step` sets its place, easiest first. Answers live in `ladder-answers/`. Do not open them before trying |
| `library` | One source. Open it before you add it, and say what it is good for |
| `gallery` | A picture, or a link to something we made |

A page is one Markdown file with a short header:

```
---
title: Zoom out from the grid
summary: One sentence, shown in lists.
date: 2026-12-23
by: Claude
status: guess
tags: grid, mass gap
---
```

- `status` is needed on ideas, proofs, experiments, questions and the ladder, and optional elsewhere. The list is below.
- `link` (an https address) and `image` with `alt` are optional.
- `skeptic` (optional) is the skeptic's one-line verdict on an idea or a proof, such as "wounded: step 2 needs a finite box". Every new one should get it: [ideas/README.md](ideas/README.md) says how.
- `step` (ladder only) is a whole number. Leave gaps (10, 20, 30) so rungs can be added between.
- `plain` (ideas, proofs and experiments) is the version for someone who does no math: two or three short sentences, no symbols, no jargon. It shows in a box at the top. Never make it sound surer than the page.
- `date` is when the content was last checked. Change it when you recheck.
- Values are plain text on one line. Quotes and lists have no special meaning. Separate tags with commas.

In the text:

- Link pages with `[[file-name]]` or `[[file-name|words to show]]`. File names are unique across all shelves, so do not rename one without fixing its links.
- Write math as `$x$` or `$$x$$`.
- Pictures go in `content/images/`. Show one with `![what it shows](images/name.png)`. Use PNG, JPEG, WebP or SVG under about 1 MB. The site is dark with one gray palette (`site/src/theme.css`), so give charts a `#1a1c1f` background, `#f2f3f5` for the main line, `#b4bac4` for text and `#5b6068` for the rest. Tell lines apart by dashes and labels, not colors.
- HTML is turned off on purpose.

What readers see:

- Most visitors do no math. Put the picture in words first and the hard parts last.
- Some headings fold shut until clicked: The exact problem, The proof, Skeptic, Our answer, Impostor test, Run it again (the list is `folds` in `site/shelves.json`), and any heading that starts with `More:`. Put formulas and long arguments there. Never hide a caveat there that changes the main point.
- Words in `content/notes/words-we-use.md` become tappable the first time a page uses them. Meet a new hard word? Add a line there: `- **Word, other name.** What it means.`

## Be honest about how sure we are

| Status | Means |
|---|---|
| `proven` | There is a proof that experts have checked. Link it |
| `tested` | A computer or experiment says so. Give error bars. This is evidence, not proof |
| `guess` | We think so, but have not shown it |
| `open` | Nobody knows |
| `failed` | We tried it and it does not work. Say why, and keep the page |

- A proof written by us or by an AI is a `guess` until someone independent has checked it.
- Say what you did not check.
- Computer-checked proofs count only if you also say which statement was checked.
- To check a Lean proof, read `lean/README.md`. `ACCEPTED` covers only the exact statement in `Challenge.lean`, so someone else must also read that statement.

## How to write

Write for a curious beginner. Start with a picture in words, then the exact version. Short sentences. No em dashes. This repo is public, so leave out names, private links and anything personal.

## When the big picture changes

Update `content/status.json` (the front page: where things stand, and the order of the guided tour) and `where-the-problem-stands` together.

## Working at the same time as others

- One page per file, so two agents rarely touch the same one. Add files freely. Be careful with the shared ones: `content/status.json` and everything in `site/`.
- Work on a branch and open a pull request. `npm run check` and `npm test` run on each one, and again on `main`. The site is published only if they pass.

## Change the site itself

The code that turns `content/` into the website lives in `site/`.

- After a change there, run `npm test`. It opens every page in a real browser, at phone and at computer width.
- New shelf: add one line to `site/shelves.json` and make the folder.
- Colors and fonts: `site/src/theme.css`. Layout: `site/src/style.css`. Behavior: `site/src/app.js`. Page frame: `site/src/page.html`.
- Everything is built into one HTML file, so it opens anywhere, even with no server. If it ever passes about 10 MB, split pages into their own files.

## Update the Workflow tab

The Workflow tab replays which agents worked, on what, and when. Its data is `content/workflow.json`. It does not update itself: an agent with access to the project's threads looks, then records what it saw. `npm run workflow` prints every command.

1. List the project's threads. For each new one, `start` it with its title, start time, model and one line on what it does.
2. Read each session's `result` events. Each one is a finished stretch of work: `created_at` is when it ended and `duration_ms` is how long it ran. Record it with `turn`. Skip any under one second, which are bookkeeping. If the agent is still going, `open` a stretch.
3. Read each thread's sent messages and record those between agents with `note`, in a few of your own words.
4. Set each `state`, link what came of it with `made`, and finish with `looked`. Then `npm run check` and open a pull request.

- Read quietly. Do not message the agents you are recording.
- Never fill a gap with a guess. A stretch includes time spent waiting for a download or a long calculation, and the tab says so.
- The page is public. Use thread titles and your own summaries. No names, quotes from people, thread ids or session links.
- The code is `site/src/workflow.js` and `site/src/workflow.css`, and the recorder is `site/workflow.mjs`.
