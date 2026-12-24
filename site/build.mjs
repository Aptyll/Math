// npm run build: writes the website into dist/, as one self-contained page plus its pictures and videos.
import fs from 'node:fs';
import { esc } from './markdown.mjs';
import { at, read, stopIfWrong, shelves, statuses, verdicts, status, flow, words, entries } from './pages.mjs';

stopIfWrong();
const data = {
  shelves, statuses, verdicts, status, flow, words,
  entries: entries
    .map(({ body, back, ...e }) => ({ ...e, back: [...back], text: body.toLowerCase() }))
    .sort((a, b) => b.date.localeCompare(a.date) || a.title.localeCompare(b.title)),
};
const parts = {
  STYLE: ['theme', 'style', 'workflow'].map(f => read(`site/src/${f}.css`)).join(''),
  SCRIPT: read('site/src/workflow.js') + read('site/src/app.js'),
  DATA: JSON.stringify(data).replace(/</g, '\\u003c'),
  NAV: `<a href="#${status.tour[0]}">Start here</a>${shelves.filter(s => s.menu && entries.some(e => e.shelf === s.id)).map(s => `<a href="#shelf-${s.id}">${esc(s.menu)}</a>`).join('')}<a href="#workflow">Workflow</a><a href="#everything">Search and browse</a>`,
};
fs.rmSync(at('dist'), { recursive: true, force: true });
fs.mkdirSync(at('dist'));
for (const kind of ['images', 'videos']) if (fs.existsSync(at('content', kind))) fs.cpSync(at('content', kind), at('dist', kind), { recursive: true });
fs.writeFileSync(at('dist/index.html'), read('site/src/page.html').replace(/\{\{(\w+)\}\}/g, (_, k) => parts[k]));
console.log(`Wrote dist/index.html, ${entries.length} pages.`);
