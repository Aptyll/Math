// Reads content/, checks every page and turns it into HTML. `npm run build` and `npm run check` both start here.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { makeRenderer } from './markdown.mjs';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
export const at = (...p) => path.join(root, ...p);
export const read = (...p) => fs.readFileSync(at(...p), 'utf8');
export const { shelves, statuses, verdicts, folds } = JSON.parse(read('site/shelves.json'));

// Every mistake found is added here, so one run can show them all.
export const errors = [];
export function stopIfWrong() {
  if (!errors.length) return;
  const all = [...new Set(errors)];
  console.error(`${all.length} problem(s):\n` + all.map(e => `  ${e}`).join('\n'));
  process.exit(1);
}

// Addresses on the site that are not pages from content/. Every shelf has one too, #shelf-<id>.
const places = ['home', 'main', 'everything', 'workflow'];
const KEYS = ['title', 'summary', 'date', 'by', 'status', 'tags', 'link', 'image', 'alt', 'video', 'skeptic', 'step', 'plain'];
// A page starts with plain `key: value` lines between two `---` lines. The rest is Markdown.
function parse(file, shelf) {
  const fail = m => errors.push(`${file}: ${m}`);
  const id = path.basename(file, '.md');
  if (!/^[a-z][a-z0-9]*(-[a-z0-9]+)*$/.test(id)) fail('file name must be lowercase words joined by hyphens');
  if (/^shelf-/.test(id) || places.includes(id)) fail('the site uses this name for something else, pick another');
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
  if (e.video && !(/^videos\/[\w-]+\.mp4$/.test(e.video) && fs.existsSync(at('content', e.video)))) fail(`no video at content/${e.video}; put an .mp4 in content/videos/ and write videos/<name>.mp4`);
  if (e.video && !e.image) fail('"video" needs an "image" too, the still that shows before it plays');
  e.tags = (e.tags || '').split(',').map(t => t.trim()).filter(Boolean);
  return e;
}

export const entries = shelves.flatMap(s => {
  const dir = at('content', s.id);
  if (!fs.existsSync(dir)) return [];
  return fs.readdirSync(dir).filter(f => f.endsWith('.md')).sort().map(f => parse(`content/${s.id}/${f}`, s));
}).filter(Boolean);
export const byId = new Map();
for (const e of entries) {
  if (byId.has(e.id)) errors.push(`${e.file}: same name as ${byId.get(e.id).file}; names must be unique across shelves`);
  byId.set(e.id, e);
}

// The dictionary is the page notes/words-we-use.md, one "- **Word, other word.** Meaning" per line.
const dictionary = byId.get('words-we-use');
const found = [...(dictionary?.body || '').matchAll(/^- \*\*([^*\n]+?)\.\*\* (.+)$/gm)].map(m => ({
  names: m[1].split(',').map(w => w.trim()).filter(Boolean),
  text: m[2],
  page: m[2].match(/\[\[([^\]|]+)/)?.[1], // the page about this word, where it needs no explaining
}));

// A link may lead to the web, to a page or shelf, or to a file in this repo on GitHub.
function leadsNowhere(href) {
  const file = href.match(/^https:\/\/github\.com\/aptyll\/math\/(?:blob|tree)\/main\/([^#?]+)/i)?.[1], id = href.slice(1);
  if (file) return !fs.existsSync(at(file));
  if (href[0] === '#') return !byId.has(id) && !places.includes(id) && !shelves.some(s => id === `shelf-${s.id}`);
  return !/^(https?:\/\/|mailto:)/.test(href);
}

const render = makeRenderer({
  byId, folds, words: found, leadsNowhere,
  hasPicture: src => src.startsWith('images/') && fs.existsSync(at('content', src)),
  mistake: m => errors.push(m),
});
for (const e of entries) e.back = new Set(); // pages that link here
for (const e of entries) {
  e.html = render.page(e, w => e === dictionary || w.page === e.id);
  const seen = e.html.replace(/<details[\s\S]*?<\/details>/g, ' ').replace(/<annotation[\s\S]*?<\/annotation>/g, ' ').replace(/<[^>]+>/g, ' ');
  e.minutes = Math.max(1, Math.round(seen.split(/\s+/).length / 200));
}
export const words = found.map(w => ({ word: w.names[0], html: render.line(w.text, dictionary) }));

export const status = JSON.parse(read('content/status.json'));
for (const id of status.tour) if (!byId.has(id)) errors.push(`content/status.json: tour stop "${id}" does not match any page`);
if (status.watch && !byId.get(status.watch)?.video) errors.push(`content/status.json: "watch" must name a page with a video, and "${status.watch}" is not one`);
for (const s of status.parts) if (!byId.has(s.entry)) errors.push(`content/status.json: "${s.entry}" does not match any page`);

// The Workflow tab: checks content/workflow.json, the record of which agents worked when.
export const flow = JSON.parse(read('content/workflow.json'));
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
