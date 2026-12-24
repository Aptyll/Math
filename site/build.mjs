// Turns content/ into one self-contained page, dist/index.html, plus dist/images/.
// `--check` reads and validates everything but writes nothing.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import MarkdownIt from 'markdown-it';
import katex from 'katex';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const at = (...p) => path.join(root, ...p);
const read = (...p) => fs.readFileSync(at(...p), 'utf8');
const { shelves, statuses, verdicts, folds } = JSON.parse(read('site/shelves.json'));
const errors = [];
const KEYS = ['title', 'summary', 'date', 'by', 'status', 'tags', 'link', 'image', 'alt', 'skeptic', 'step', 'plain'];
const esc = s => String(s).replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);

// Entries: front matter is plain `key: value` lines between two `---` lines.
function parse(file, shelf) {
  const fail = m => errors.push(`${file}: ${m}`);
  const id = path.basename(file, '.md');
  if (!/^[a-z][a-z0-9]*(-[a-z0-9]+)*$/.test(id)) fail('file name must be lowercase words joined by hyphens');
  if (/^(shelf|comment)-|^(home|main|everything|settings|workflow|sidebar|customize|upgrade|downloads)$/.test(id)) fail('this file name is reserved, pick another');
  const m = read(file).replace(/\r\n/g, '\n').match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/);
  if (!m) { fail('must start with a front matter block between --- lines'); return null; }
  const e = { id, shelf: shelf.id, file, body: m[2].trim() };
  for (const line of m[1].split('\n').filter(l => l.trim())) {
    const kv = line.match(/^(\w+):\s*(.*)$/);
    if (!kv) { fail(`cannot read front matter line "${line}"`); continue; }
    if (!KEYS.includes(kv[1])) { fail(`unknown key "${kv[1]}" (allowed: ${KEYS.join(', ')})`); continue; }
    if (kv[1] in e) fail(`"${kv[1]}" appears twice`);
    e[kv[1]] = kv[2].trim();
  }
  for (const k of ['title', 'summary', 'date', 'by']) if (!e[k]) fail(`missing "${k}"`);
  const day = new Date(`${e.date}T00:00:00Z`);
  if (e.date && (isNaN(day) || day.toISOString().slice(0, 10) !== e.date)) fail('"date" must be a real date like 2026-12-23');
  if (shelf.status && !e.status) fail(`missing "status" (one of: ${Object.keys(statuses).join(', ')})`);
  if (shelf.steps && !/^[1-9]\d*$/.test(e.step || '')) fail('missing "step", a whole number that sets its place on the ladder');
  if (e.step && !shelf.steps) fail(`"step" is only for ${shelves.filter(s => s.steps).map(s => s.id).join(', ')}`);
  if (e.status && !Object.hasOwn(statuses, e.status)) fail(`unknown status "${e.status}"`);
  if (e.link && !/^https:\/\//.test(e.link)) fail('"link" must start with https://');
  if (e.skeptic && shelf.skeptic && !Object.hasOwn(verdicts, e.skeptic.split(':')[0].trim())) fail(`"skeptic" must start with ${Object.keys(verdicts).join(', ')}, then a colon`);
  if (e.image && !e.alt) fail('"image" needs an "alt" that says what the picture shows');
  e.tags = (e.tags || '').split(',').map(t => t.trim()).filter(Boolean);
  return e;
}

const entries = shelves.flatMap(s => {
  const dir = at('content', s.id);
  if (!fs.existsSync(dir)) return [];
  return fs.readdirSync(dir).filter(f => f.endsWith('.md')).sort().map(f => parse(`content/${s.id}/${f}`, s));
}).filter(Boolean);
const byId = new Map();
for (const e of entries) {
  if (byId.has(e.id)) errors.push(`${e.file}: same name as ${byId.get(e.id).file}; names must be unique across shelves`);
  byId.set(e.id, e);
}

// Markdown, with $math$ rendered to MathML so the page needs no math fonts or scripts.
const md = new MarkdownIt({ html: false, linkify: true, typographer: false });
let current; // the file being rendered, for error messages
const math = (tex, displayMode) => {
  try { return katex.renderToString(tex, { output: 'mathml', displayMode, throwOnError: true }); }
  catch (err) { errors.push(`${current.file}: math "${tex.trim()}": ${err.message}`); return ''; }
};
// $$ ... $$ on lines of its own.
md.block.ruler.before('fence', 'math', (state, start, end, silent) => {
  const line = n => state.src.slice(state.bMarks[n] + state.tShift[n], state.eMarks[n]).trim();
  if (!line(start).startsWith('$$')) return false;
  let last = start, text = line(start).slice(2);
  while (!text.endsWith('$$')) {
    if (++last >= end) return false;
    text += `\n${line(last)}`;
  }
  if (!silent) state.push('html_block', '', 0).content = `<div class="scroll">${math(text.slice(0, -2), true)}</div>`;
  state.line = last + 1;
  return true;
}, { alt: ['paragraph', 'list'] });
// $ ... $ inside a sentence. "$5 and $6" stays as money.
md.inline.ruler.before('escape', 'math', (state, silent) => {
  const m = state.src.slice(state.pos).match(/^\$(?![\s$])((?:\\.|[^$\\])*?)(?<!\s)\$(?!\d)/);
  if (!m) return false;
  if (!silent) state.push('html_inline', '', 0).content = math(m[1], false);
  state.pos += m[0].length;
  return true;
});
const needImage = src => {
  const name = src.replace(/^images\//, '');
  if (!src.startsWith('images/') || !fs.existsSync(at('content/images', name)))
    errors.push(`${current.file}: no picture at content/${src}; put it in content/images/ and write images/<name>`);
};
// [[entry-name]] or [[entry-name|words to show]] links to another entry.
md.inline.ruler.before('link', 'wiki', (state, silent) => {
  const m = state.src.slice(state.pos).match(/^\[\[([^\]|\n]+)(?:\|([^\]\n]+))?\]\]/);
  if (!m) return false;
  if (!silent) {
    const target = byId.get(m[1]);
    if (!target) errors.push(`${current.file}: [[${m[1]}]] does not match any entry`);
    else target.back.add(current.id);
    state.push('link_open', 'a', 1).attrs = [['href', `#${m[1]}`]];
    state.push('text', '', 0).content = m[2] || target?.title || m[1];
    state.push('link_close', 'a', -1);
  }
  state.pos += m[0].length;
  return true;
});
const image = md.renderer.rules.image;
md.renderer.rules.image = (tokens, i, ...rest) => {
  needImage(tokens[i].attrGet('src'));
  if (!tokens[i].content) errors.push(`${current.file}: a picture has no description, write ![what it shows](images/...)`);
  return image(tokens, i, ...rest);
};
md.renderer.rules.table_open = () => '<div class="scroll"><table>';
md.renderer.rules.table_close = () => '</table></div>';

// Headings named in "folds" (site/shelves.json), or starting with "More:", become sections that open on a click.
const foldName = Object.fromEntries(Object.entries(folds).map(([k, v]) => [k.toLowerCase(), v]));
function fold(tokens) {
  const out = [];
  let open = null;
  const close = () => {
    if (!open) return;
    const inner = md.renderer.render(open.tokens, md.options, {});
    const block = new tokens[0].constructor('html_block', '', 0);
    const note = open.note || (inner.includes('<math') ? 'Has formulas' : '');
    block.content = `<details class="more"><summary><h2>${esc(open.title)}</h2>${note ? `<span>${esc(note)}</span>` : ''}</summary>${inner}</details>`;
    out.push(block);
    open = null;
  };
  for (let i = 0; i < tokens.length; i++) {
    const t = tokens[i];
    if (t.type === 'heading_open' && t.level === 0 && Number(t.tag[1]) <= 2) {
      close();
      const title = tokens[i + 1].content.trim(), more = title.match(/^more:\s*(.+)$/i);
      if (more || Object.hasOwn(foldName, title.toLowerCase())) {
        open = { title: more ? more[1] : title, note: foldName[title.toLowerCase()], tokens: [] };
        i += 2;
        continue;
      }
    }
    (open ? open.tokens : out).push(t);
  }
  close();
  return out;
}

// The dictionary is the page notes/words-we-use.md, one "- **Word, other word.** Meaning" per line.
const words = [];
const dictionary = byId.get('words-we-use');
for (const m of (dictionary?.body || '').matchAll(/^- \*\*([^*\n]+?)\.\*\* (.+)$/gm)) {
  const names = m[1].split(',').map(w => w.trim()).filter(Boolean);
  words.push({ names, text: m[2], page: m[2].match(/\[\[([^\]|]+)/)?.[1] });
}
// Marks the first use of each dictionary word on a page, so readers can tap it.
function markWords(tokens, skip) {
  const left = new Set(words.map((_, i) => i).filter(i => !skip(words[i])));
  const all = words.flatMap((w, i) => w.names.map(n => [n, i])).sort((a, b) => b[0].length - a[0].length);
  if (!all.length) return;
  const safe = s => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  const find = new RegExp(`(?<![\\w-])(${all.map(([n]) => safe(n)).join('|')})(s?)(?![\\w-])`, 'gi');
  const index = new Map(all.map(([n, i]) => [n.toLowerCase(), i]));
  tokens.forEach((t, k) => {
    if (t.type !== 'inline' || tokens[k - 1]?.type === 'heading_open') return;
    let inLink = 0;
    t.children = t.children.flatMap(c => {
      if (c.type === 'link_open') inLink++;
      if (c.type === 'link_close') inLink--;
      if (c.type !== 'text' || inLink) return [c];
      const out = [];
      const add = (type, content) => { const n = new c.constructor(type, '', 0); n.content = content; out.push(n); };
      let from = 0;
      for (const m of c.content.matchAll(find)) {
        const i = index.get(m[1].toLowerCase());
        if (!left.delete(i)) continue;
        add('text', c.content.slice(from, m.index));
        add('html_inline', `<button type="button" class="word" data-w="${i}">${esc(m[0])}</button>`);
        from = m.index + m[0].length;
      }
      if (!out.length) return [c];
      add('text', c.content.slice(from));
      return out;
    });
  });
}

for (const e of entries) e.back = new Set();
for (const e of entries) {
  current = e;
  if (e.image) needImage(e.image);
  try {
    const tokens = md.parse(e.body, {});
    markWords(tokens, w => e === dictionary || w.page === e.id);
    e.html = md.renderer.render(fold(tokens), md.options, {});
    const seen = e.html.replace(/<details[\s\S]*?<\/details>/g, ' ').replace(/<annotation[\s\S]*?<\/annotation>/g, ' ').replace(/<[^>]+>/g, ' ');
    e.minutes = Math.max(1, Math.round(seen.split(/\s+/).length / 200));
  } catch (err) { errors.push(`${e.file}: ${err.message}`); }
}

const status = JSON.parse(read('content/status.json'));
for (const id of status.tour) if (!byId.has(id)) errors.push(`content/status.json: tour stop "${id}" does not match any entry`);
for (const s of status.parts) if (!byId.has(s.entry)) errors.push(`content/status.json: "${s.entry}" does not match any entry`);

// The Workflow tab: checks content/workflow.json, the record of which agents worked when.
const flow = JSON.parse(read('content/workflow.json'));
{
  const bad = m => errors.push(`content/workflow.json: ${m}`);
  const time = s => typeof s === 'string' && /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$/.test(s) ? Date.parse(s) : NaN;
  const looked = time(flow.looked), ids = new Set();
  if (isNaN(looked)) bad('"looked" must be a UTC time like 2026-12-24T00:10:00Z');
  for (const t of flow.threads) {
    if (ids.has(t.id)) bad(`"${t.id}" appears twice`);
    ids.add(t.id);
    for (const k of ['id', 'title', 'model', 'did']) if (!t[k]) bad(`"${t.id}" has no "${k}"`);
    if (!['working', 'waiting', 'done'].includes(t.state)) bad(`"${t.id}" needs a state: working, waiting or done`);
    if (!t.turns?.length) { bad(`"${t.id}" has no turns`); continue; }
    let before = time(t.start);
    if (isNaN(before)) bad(`"${t.id}" has a bad start time`);
    t.turns.forEach(([a, b], i) => {
      const end = b === null ? looked : time(b);
      if (b === null && (i < t.turns.length - 1 || t.state !== 'working')) bad(`"${t.id}": only the last turn of a working agent can be unfinished`);
      if (!(time(a) >= before && end >= time(a) && looked >= end)) bad(`"${t.id}": turn ${i + 1} is out of order or after "looked"`);
      before = end;
    });
    for (const m of t.made || []) if (m.page ? !byId.has(m.page) : !(m.label && /^https:\/\//.test(m.link))) bad(`"${t.id}": each "made" needs a page on this site, or a label and an https link`);
  }
  for (const [at, from, to, what] of flow.messages) if (!(time(at) <= looked) || !ids.has(from) || !ids.has(to) || !what) bad(`message at ${at} needs a time before "looked", two known agents and a few words`);
}

current = dictionary;
const meanings = words.map(w => ({ word: w.names[0], html: md.renderInline(w.text) }));

if (errors.length) {
  console.error(`${errors.length} problem(s):\n` + errors.map(e => `  ${e}`).join('\n'));
  process.exit(1);
}
console.log(`${entries.length} entries are fine.`);
for (const e of entries) if (['ideas', 'experiments'].includes(e.shelf) && !e.plain) console.log(`  Tip: ${e.file} has no "plain" line, the two-sentence version for people who do not do math.`);
if (process.argv.includes('--check')) process.exit(0);

const data = {
  shelves, statuses, verdicts, status, flow, words: meanings,
  entries: entries
    .map(({ body, back, ...e }) => ({ ...e, back: [...back], text: body.toLowerCase() }))
    .sort((a, b) => b.date.localeCompare(a.date) || a.title.localeCompare(b.title)),
};
const parts = {
  STYLE: ['theme', 'style', 'workflow'].map(f => read(`site/src/${f}.css`)).join(''),
  SCRIPT: read('site/src/workflow.js') + read('site/src/app.js'),
  DATA: JSON.stringify(data).replace(/</g, '\\u003c'),
  NAV: `<a href="#${status.tour[0]}">Start here</a>${shelves.filter(s => s.menu).map(s => `<a href="#shelf-${s.id}">${esc(s.menu)}</a>`).join('')}<a href="#workflow">Workflow</a><a href="#everything">Search and browse</a>`,
};
fs.rmSync(at('dist'), { recursive: true, force: true });
fs.mkdirSync(at('dist'));
fs.cpSync(at('content/images'), at('dist/images'), { recursive: true });
fs.writeFileSync(at('dist/index.html'), read('site/src/page.html').replace(/\{\{(\w+)\}\}/g, (_, k) => parts[k]));
console.log('Wrote dist/index.html');
