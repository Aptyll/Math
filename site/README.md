# The website's code

`content/` goes in, and one page comes out: `dist/index.html`. It holds everything, so it opens anywhere, even with no server and no internet.

| File | What it does |
|---|---|
| `pages.mjs` | Reads every page and checks it |
| `markdown.mjs` | Turns Markdown into HTML: math, links between pages, folded sections, dictionary words |
| `build.mjs` | `npm run build`. Writes `dist/` |
| `check.mjs` | `npm run check`. Adds the rules for the whole repo: working links, nothing private, nothing huge, everything in its place |
| `new.mjs` | `npm run new`. Starts a page |
| `workflow.mjs` | `npm run workflow`. Records which agents worked when |
| `shelves.json` | The shelves, the labels, and the headings that fold shut |
| `src/` | What runs in the reader's browser. `page.html` is the frame, `theme.css` the colors and fonts, `style.css` the layout and `app.js` the behavior. The Workflow tab has its own `workflow.js` and `workflow.css` |
| `browser.test.mjs` | `npm test`. Uses the built page the way a reader does, on a small phone and on a computer |
| `check.test.mjs` | `npm test`. Plants mistakes in a pretend notebook, and makes sure `npm run check` finds each one |

## Change it

- Run `npm test` after every change. It checks that things work, not how they look, so also open `dist/index.html` and look.
- **New shelf:** add one line to `shelves.json` and make the folder in `content/`.
- **New rule for the repo:** add it to `check.mjs`, and plant a mistake for it in `check.test.mjs`. Say what is wrong, where, and what to do instead.
- **Look:** calm and dark, with one gray palette. Labels differ by shape and word, never by color.
- If the page ever passes about 10 MB, split the pages into their own files.
- **Video:** put the .mp4 in `content/videos/` (under 5 MB) and name it in a page's header as `video`, with an `image` as its cover. The front page shows the page that `watch` in `content/status.json` names. How ours was made: [film/README.md](../film/README.md).
- **Not there yet:** a 3D scene that moves live on the page.

`.github/workflows/site.yml` runs the checks on every pull request. On `main` it runs them again, and publishes only if they pass. To publish again by hand, run "Site" from the Actions tab on GitHub.

## Update the Workflow tab

The Workflow tab replays which agents worked, on what, and when. Its data is `content/workflow.json`. It does not update itself: an agent with access to the project's threads looks, then records what it saw. `npm run workflow` prints every command.

1. List the project's threads. For each new one, `start` it with its title, start time, model and one line on what it does.
2. Read each session's `result` events. Each one is a finished stretch of work: `created_at` is when it ended and `duration_ms` is how long it ran. Record it with `turn`. Skip any under one second, which are bookkeeping. If the agent is still going, `open` a stretch.
3. Read each thread's sent messages and record those between agents with `note`, in a few of your own words.
4. Set each `state`, link what came of it with `made`, and finish with `looked`. Then `npm run check` and open a pull request.

- Read quietly. Do not message the agents you are recording.
- Never fill a gap with a guess. A stretch includes time spent waiting for a download or a long calculation, and the tab says so.
- The page is public. Use thread titles and your own summaries. No names, quotes from people, thread ids or session links.
