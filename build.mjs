// Turns content/ into one self-contained page, dist/index.html, plus dist/images/.
// `--check` reads and validates everything but writes nothing.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import MarkdownIt from 'markdown-it';
import katex from 'katex';

const root = path.dirname(fileURLToPath(import.meta.url));
const at = (...p) => path.join(root, ...p);
const read = (...p) => fs.readFileSync(at(...p), 'utf8');
const { shelves, statuses } = JSON.parse(read('shelves.json'));
const errors = [];
const KEYS = ['title', 'summary', 'date', 'by', 'status', 'tags', 'link', 'image', 'alt', 'skeptic', 'step'];
const esc = s => String(s).replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);

// Entries: front matter is plain `key: value` lines between two `---` lines.
function parse(file, shelf) {
  const fail = m => errors.push(`${file}: ${m}`);
  const id = path.basename(file, '.md');
  if (!/^[a-z][a-z0-9]*(-[a-z0-9]+)*$/.test(id)) fail('file name must be lowercase words joined by hyphens');
  if (/^(shelf|comment)-|^(home|settings|sidebar|customize|upgrade|downloads)$/.test(id)) fail('this file name is reserved, pick another');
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

for (const e of entries) e.back = new Set();
for (const e of entries) {
  current = e;
  if (e.image) needImage(e.image);
  try { e.html = md.render(e.body); } catch (err) { errors.push(`${e.file}: ${err.message}`); }
}

const status = JSON.parse(read('content/status.json'));
for (const s of status.parts) if (!byId.has(s.entry)) errors.push(`content/status.json: "${s.entry}" does not match any entry`);

if (errors.length) {
  console.error(`${errors.length} problem(s):\n` + errors.map(e => `  ${e}`).join('\n'));
  process.exit(1);
}
console.log(`${entries.length} entries are fine.`);
if (process.argv.includes('--check')) process.exit(0);

const data = {
  shelves, statuses, status,
  entries: entries
    .map(({ body, back, ...e }) => ({ ...e, back: [...back], text: body.toLowerCase() }))
    .sort((a, b) => b.date.localeCompare(a.date) || a.title.localeCompare(b.title)),
};
const parts = {
  STYLE: read('src/style.css'),
  SCRIPT: read('src/app.js'),
  DATA: JSON.stringify(data).replace(/</g, '\\u003c'),
  NAV: shelves.map(s => `<a href="#shelf-${s.id}">${esc(s.name)}</a>`).join(''),
};
fs.rmSync(at('dist'), { recursive: true, force: true });
fs.mkdirSync(at('dist'));
fs.cpSync(at('content/images'), at('dist/images'), { recursive: true });
fs.writeFileSync(at('dist/index.html'), read('src/page.html').replace(/\{\{(\w+)\}\}/g, (_, k) => parts[k]));
console.log('Wrote dist/index.html');
