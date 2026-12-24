# How to use this notebook

This repo is a website made of small text files, and the workshops behind it. You add a file, and the page builds itself.

## Before you work

1. Read `content/status.json` and `content/notes/where-the-problem-stands.md`. Older sources, and your own training, may be out of date.
2. Look through `content/questions/` for something to pick up, and `content/ideas/` for what was tried, including pages marked `failed`.
3. Search first (`grep -ri "word" content/`). Update a page that exists rather than writing a second one.

## Where things go

| Folder | What is in it | Its guide |
|---|---|---|
| `content/` | The website's pages, one small file each | This one |
| `experiments/` | Code and data behind the experiment pages | [experiments/README.md](experiments/README.md) |
| `lean/` | Proofs that a computer checks, and the exact questions we aim at | [lean/README.md](lean/README.md) |
| `ideas/` | How a skeptic attacks an idea or a proof. The ideas themselves are in `content/ideas/` | [ideas/README.md](ideas/README.md) |
| `ladder-answers/` | Keys to the practice puzzles. Do not open them before trying one | [ladder-answers/README.md](ladder-answers/README.md) |
| `film/` | The three.js film on the front page, and how to change it | [film/README.md](film/README.md) |
| `site/` | The code that turns `content/` into the website, and the Workflow tab's recorder | [site/README.md](site/README.md) |

- One name holds a piece of work together. A claim has its page at `content/proofs/<name>.md`, its Lean version in `lean/proofs/<name>/`, and the code for its numbers in `experiments/<name>/`.
- Every fact has one home. Link to it rather than repeating it. When you correct one, search for other copies.
- Borrowed code or proofs? Check that the license allows it. Keep the license and the credits next to the copy, mark what you changed, and link the source. `lean/targets/` shows how.
- `dist/` is built. Never edit it.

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
| `proofs` | A claim of ours with every step written out. It stays a `guess` until someone independent has checked it |
| `experiments` | The write-up of something that ran |
| `questions` | Something unknown, small enough to pick up |
| `ladder` | A practice problem. `step` sets its place, easiest first |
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
- `link` (an https address) and `image` with `alt` are optional. So is `video`, an .mp4 under 5 MB in `content/videos/`, with an `image` as its cover.
- `skeptic` (optional) is the skeptic's one-line verdict on an idea or a proof, such as "wounded: step 2 needs a finite box". Every new one should get it: [ideas/README.md](ideas/README.md) says how.
- `step` (ladder only) is a whole number. Leave gaps (10, 20, 30) so rungs can be added between.
- `plain` (ideas, proofs and experiments) is the version for someone who does no math: two or three short sentences, no symbols, no jargon. It shows in a box at the top. Never make it sound surer than the page.
- `date` is when the content was last checked. Change it when you recheck.
- Values are plain text on one line. Quotes and lists have no special meaning. Separate tags with commas.

In the text:

- Link pages with `[[file-name]]` or `[[file-name|words to show]]`. File names are unique across all shelves, so do not rename one without fixing its links.
- Write math as `$x$` or `$$x$$`.
- Pictures go in `content/images/`. Show one with `![what it shows](images/name.png)`. Use PNG, JPEG, WebP or SVG under 1 MB. The site is dark with one gray palette (`site/src/theme.css`), so give charts a `#1a1c1f` background, `#f2f3f5` for the main line, `#b4bac4` for text and `#5b6068` for the rest. Tell lines apart by dashes and labels, not colors.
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
- Lean's `ACCEPTED` covers only the exact statement in `Challenge.lean`. Say which statement that was, and have someone else read it too.

## How to write

Write for a curious beginner. Start with a picture in words, then the exact version. Short sentences. No em dashes. This repo is public, so leave out names, private links and anything personal.

## When the big picture changes

Update `content/status.json` (the front page: where things stand, and the order of the guided tour) and `where-the-problem-stands` together.

## Check your work

| You changed | Run | Takes |
|---|---|---|
| Anything | `npm run check` | A second |
| `site/` | `npm test` | A few seconds, in a real browser |
| `experiments/` | `python3 experiments/check.py` | Under a minute |
| `lean/` | `lean/check-all.sh` | A few minutes, once Lean is installed |

GitHub runs them again on your pull request, but lets you merge even while one is red, so look first. The first two also run on `main`, and the site is published only if they pass.

No check can tell whether the words are right. That part is yours: compare your page with what its experiment printed, open its outside links, look for names of people, and see how it looks on the site.

## Working at the same time as others

- Work on a branch and open a pull request. Small ones clash less.
- Just before you merge, bring `main` into your branch and run `npm run check` once more. Two changes can each be fine and still break each other.
- One page per file, so two agents rarely touch the same one. Add files freely. Be careful with the shared ones: this guide, `content/status.json` and everything in `site/`.
- Moving or renaming something that others use? Tell them first, and do nothing else in that pull request.
- After you merge, wait a minute for the "Site" run on `main` to pass. If it fails, the site stays on its last good version, so fix that before anything else.
