// npm run check: says exactly what is wrong, if anything. Writes nothing.
// pages.mjs checks every page. The rules below cover the whole repo, one short section each.
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import MarkdownIt from 'markdown-it';
import { at, read, errors, stopIfWrong, shelves, entries, byId } from './pages.mjs';

// Every file git would keep, so node_modules/ and dist/ are left out.
const files = execFileSync('git', ['ls-files', '-co', '--exclude-standard', '-z'], { cwd: at(), encoding: 'utf8' })
  .split('\0').filter(f => f && fs.statSync(at(f), { throwIfNoEntry: false })?.isFile());
const exists = p => files.some(f => f === p || f.startsWith(p.replace(/\/*$/, '/')));
const foldersIn = dir => new Set(files.filter(f => f.startsWith(`${dir}/`)).map(f => f.slice(dir.length + 1)).filter(f => f.includes('/')).map(f => f.split('/')[0]));
const texts = files.filter(f => f !== 'package-lock.json').map(f => ({ f, text: read(f) })).filter(({ text }) => !text.includes('\0'));
const guides = texts.filter(({ f }) => f.endsWith('.md'));
const eachLine = (text, visit) => text.split('\n').forEach((line, i) => visit(line, i + 1));

// Nothing huge: git keeps a file forever, even after someone deletes it.
for (const f of files) {
  const mb = fs.statSync(at(f)).size / 1e6, limit = f.startsWith('content/images/') ? 1 : 5;
  if (mb > limit) errors.push(`${f}: ${mb.toFixed(1)} MB is too big (limit ${limit} MB). Keep a smaller version, or the code that makes it`);
}

// Nothing private, because the repo and the site are public. And no em dashes.
const banned = [
  [/\b(?!git@)[\w.+-]+@([a-z0-9-]+\.)+(com|org|net|edu|gov|io|ai|[a-z]{2})\b(?!\()/, 'an email address. This repo is public, so leave it out'],
  [/claude\.ai\/(code|chat|artifact|project)s?\//, 'a claude.ai link that only some people can open. Put the content on a page here'],
  [/\b(cmsg|chan|cse|session|user)_0[0-9A-Za-z]{10,}/, 'a private thread or session id. This repo is public, so leave it out'],
  [/\u2014/, 'an em dash. Use a comma, a colon or a new sentence'],
];
for (const { f, text } of texts) eachLine(text, (line, n) => {
  for (const [pattern, what] of banned) if (pattern.test(line)) errors.push(`${f}:${n}: has ${what}`);
});

// Every path of ours written as `code` exists. For an example that does not, write lean/proofs/<name>/.
const ours = /(?<=^|[\s`'"(=])(content|experiments|ideas|ladder-answers|lean|site|\.github)\/[\w./-]*(?![\w./<*{$-])/g;
for (const { f, text } of guides) {
  let block = false;
  eachLine(text, (line, n) => {
    if (/^\s*```/.test(line)) { block = !block; return; }
    const code = block ? line : (line.match(/`[^`]+`/g) || []).join(' ');
    for (const [p] of code.matchAll(ours)) if (!exists(p)) errors.push(`${f}:${n}: there is no ${p}`);
  });
}

// Every link between the guides works, down to the heading. pages.mjs does the same for the pages.
const md = new MarkdownIt();
const blank = math => math.replace(/[^\n]/g, ' '); // $f[x](y)$ is math, not a link
const parse = text => md.parse(text.replace(/\$\$[\s\S]*?\$\$|\$[^$\n]*\$/g, blank), {});
const anchor = title => title.toLowerCase().replace(/[^\p{L}\p{N}\s_-]/gu, '').replace(/\s/g, '-');
const headings = file => parse(read(file)).flatMap((t, i, all) => t.type === 'heading_open' ? [anchor(all[i + 1].content)] : []);
for (const { f, text } of guides.filter(({ f }) => !f.startsWith('content/'))) for (const t of parse(text)) for (const c of t.children || []) {
  const href = c.attrGet('href') || c.attrGet('src');
  if (!href || /^\w+:/.test(href)) continue;
  const [to, spot] = href.split('#'), file = to ? path.posix.join(path.posix.dirname(f), to) : f;
  if (!exists(file)) errors.push(`${f}:${t.map[0] + 1}: the link to ${href} leads nowhere`);
  else if (spot && !headings(file).includes(spot)) errors.push(`${f}:${t.map[0] + 1}: ${file} has no heading for #${spot}`);
}

// Everything in its place. Work that no page mentions is work that nobody finds.
for (const name of foldersIn('experiments')) {
  if (!exists(`experiments/${name}/README.md`)) errors.push(`experiments/${name}/: needs a README.md that says how to run it`);
  if (!byId.has(name)) errors.push(`experiments/${name}/: needs a page with the same name that says what came out. Start one with: npm run new -- experiments "The title"`);
}
for (const name of foldersIn('lean/proofs')) {
  if (!byId.has(name)) errors.push(`lean/proofs/${name}/: needs a page with the same name that says what it proves. Start one with: npm run new -- proofs "The title"`);
}
for (const e of entries) if (e.shelf === 'ladder' && e.status === 'proven' && !exists(`ladder-answers/${e.id}.md`)) {
  errors.push(`${e.file}: its answer is known, so write the key in ladder-answers/${e.id}.md`);
}
for (const [f, name] of files.map(f => f.match(/^ladder-answers\/([^/]+)\.md$/) || [])) {
  if (f && name !== 'README' && byId.get(name)?.shelf !== 'ladder') errors.push(`${f}: no practice puzzle has this name`);
}

stopIfWrong();
console.log(`${entries.length} pages are fine, and so is the rest of the repo.`);
for (const name of foldersIn('experiments')) if (!files.some(f => f.startsWith(`experiments/${name}/`) && f.endsWith('.out'))) {
  console.log(`  Tip: experiments/${name}/ has no saved output, so nobody will notice if its numbers change. See experiments/README.md.`);
}
for (const s of shelves.filter(s => s.plain)) for (const e of entries) {
  if (e.shelf === s.id && !e.plain) console.log(`  Tip: ${e.file} has no "plain" line, the two-sentence version for people who do not do math.`);
}
