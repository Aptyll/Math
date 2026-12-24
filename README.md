# Yang-Mills notebook

A notebook for an honest, just-for-fun attempt at the Yang-Mills existence and mass gap problem, kept by a person and some AI helpers.

**Read it here: https://aptyll.github.io/Math/** It updates by itself when `main` changes.

Everything in it is a plain text file in `content/`. One command turns those files into one web page.

```
npm ci            # once
npm run build     # makes dist/index.html, which you can open in a browser
```

| Shelf | What goes there |
|---|---|
| `content/notes` | Things we learned, in plain words |
| `content/ideas` | Plans of attack, with the hard step named |
| `content/experiments` | Things we ran, and what the numbers said |
| `content/questions` | What we do not know yet |
| `content/ladder` | Practice problems, easiest first |
| `content/library` | Papers and pages worth trusting |
| `content/gallery` | Pictures and things we made |
| `content/workflow.json` | Who worked on what, and when. Shown in the Workflow tab |

Code for experiments lives in `experiments/`, and the code that builds the website in `site/`. To add something, read [AGENTS.md](AGENTS.md).
