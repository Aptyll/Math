// Part of npm test. Plants mistakes in a small pretend notebook, and makes sure npm run check
// complains about each one and about nothing else.
import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { after, test } from 'node:test';
import { fileURLToPath } from 'node:url';

const real = fileURLToPath(new URL('..', import.meta.url));
const pretend = fs.mkdtempSync(path.join(os.tmpdir(), 'notebook-'));
after(() => fs.rmSync(pretend, { recursive: true, force: true }));
const write = (file, text) => {
  fs.mkdirSync(path.dirname(path.join(pretend, file)), { recursive: true });
  fs.writeFileSync(path.join(pretend, file), text);
};
const run = (...args) => spawnSync('node', args, { cwd: pretend, encoding: 'utf8' });
const complaints = () => run('site/check.mjs').stderr.split('\n').slice(1).map(l => l.trim()).filter(Boolean);

const page = (body = 'Text.', more = '') => `---\ntitle: T\nsummary: S\ndate: 2026-12-23\nby: Claude\n${more ? `${more}\n` : ''}---\n\n${body}\n`;
execFileSync('git', ['init', '-q', pretend]);
fs.cpSync(path.join(real, 'site'), path.join(pretend, 'site'), { recursive: true, filter: f => !f.endsWith('.md') });
fs.symlinkSync(path.join(real, 'node_modules'), path.join(pretend, 'node_modules'));
write('.gitignore', 'node_modules\n__pycache__/\n');
write('content/status.json', '{ "tour": ["good"], "parts": [] }');
write('content/workflow.json', '{ "looked": "2026-12-24T00:00:00Z", "threads": [], "messages": [] }');
write('content/notes/good.md', page());

test('a good notebook passes', () => assert.deepEqual(complaints(), []));

test('npm run new makes a page that only needs its blanks filled in', () => {
  const { shelves } = JSON.parse(fs.readFileSync(path.join(real, 'site/shelves.json'), 'utf8'));
  const made = shelves.map(s => {
    const r = run('site/new.mjs', s.id, `What a ${s.id} page looks like?`);
    assert.equal(r.status, 0, r.stderr);
    return [`content/${s.id}/what-a-${s.id}-page-looks-like.md`, s];
  });
  const said = complaints();
  for (const [file, s] of made) {
    assert.deepEqual(said.filter(c => c.startsWith(file)), [`${file}: missing "summary"`, ...(s.steps ? [`${file}: missing "step", a whole number that sets its place on the ladder`] : [])]);
    fs.rmSync(path.join(pretend, file));
  }
});

// Broken into pieces, so that the check of the real repo does not trip over this file.
const mail = ['someone', 'gmail.com'].join('@'), claude = 'https://claude.ai', id = 'cmsg_' + '0123456789abcdef';
// A file, what is in it, and the complaints it should cause. None means that it is fine.
const planted = [
  ['content/notes/Bad_Name.md', page(), 'file name must be lowercase words'],
  ['content/notes/workflow.md', page(), 'the site uses this name for something else'],
  ['content/notes/no-header.md', 'Just text.\n', 'must start with a front matter block'],
  ['content/notes/empty-header.md', '---\nby: Claude\n---\nText.\n', 'missing "title"', 'missing "summary"', 'missing "date"'],
  ['content/notes/odd-header.md', page('', 'colour: red\nnonsense\nby: Again'), 'unknown key "colour"', 'cannot read front matter line "nonsense"', '"by" appears twice'],
  ['content/notes/bad-date.md', page().replace('12-23', '02-30'), '"date" must be a real date'],
  ['content/notes/bad-values.md', page('', 'step: 1\nstatus: sure\nlink: http://example.org\nimage: images/gone.png'), '"step" is only for ladder', 'unknown status "sure"', '"link" must start with https', '"image" needs an "alt"', 'no picture at content/images/gone.png'],
  ['content/ideas/no-status.md', page('', 'plain: P'), 'missing "status"'],
  ['content/ideas/bad-verdict.md', page('', 'plain: P\nstatus: guess\nskeptic: great'), '"skeptic" must start with'],
  ['content/ladder/no-step.md', page('', 'status: open'), 'missing "step"'],
  ['content/questions/twin.md', page('', 'status: open')],
  ['content/library/twin.md', page(), 'same name as content/questions/twin.md'],
  ['content/notes/bad-links.md', page('[[gone]] [a](#gone) [b](../ideas/x.md) [c](https://github.com/Aptyll/Math/blob/main/gone.md)'),
    '[[gone]] does not match any page', 'the link to #gone leads nowhere', 'the link to ../ideas/x.md leads nowhere', 'blob/main/gone.md leads nowhere'],
  ['content/notes/good-links.md', page('[[good]] [a](#good) [b](#shelf-ideas) [c](#everything) https://example.org [d](https://github.com/Aptyll/Math/blob/main/ideas/README.md#two-words) $F[U](x)$')],
  ['content/notes/bad-math.md', page('$\\nope$ and ![](images/gone.png)'), 'math "\\nope"', 'no picture at content/images/gone.png', 'a picture has no description'],
  ['content/notes/bad-video.md', page('', 'video: videos/gone.mp4'), 'no video at content/videos/gone.mp4', '"video" needs an "image" too'],
  ['content/images/big.png', Buffer.alloc(1.2e6), '1.2 MB is too big'],
  ['content/notes/private.md', page(`${mail}\n${claude}/code/x\n${claude}/artifact/x\n${id}`), ':8: has an email address', ':9: has a claude.ai link', ':10: has a claude.ai link', ':11: has a private thread or session id'],
  ['content/notes/dash.md', page('One \u2014 two'), ':8: has an em dash'],
  ['content/notes/bad-paths.md', page('`site/gone.css`\n\n```\npython3 experiments/gone/run.py\n```'), ':8: there is no site/gone.css', ':11: there is no experiments/gone/run.py'],
  ['content/notes/good-paths.md', page('`site/build.mjs`, `experiments/<name>/`, `lean/*.sh`, `/opt/lean/mathlib` and site/gone.css')],
  ['ideas/README.md', '# Two words\n\n[a](#two-words) [b](../content/notes/good.md) $G[V](y)$\n'],
  ['ideas/BROKEN.md', '[a](GONE.md)\n\n[b](README.md#gone) ![c](gone.png)\n', ':1: the link to GONE.md leads nowhere', ':3: ideas/README.md has no heading for #gone', ':3: the link to gone.png leads nowhere'],
  ['experiments/lost/run.py', 'print(1)\n', 'needs a README.md', 'needs a page with the same name'],
  ['experiments/good/README.md', 'Run `run.py`.\n'],
  ['experiments/good/run.py', 'a = U@v.conj().T + (a@b.dot(c)) + x@y.T\n'],
  ['experiments/good/__pycache__/run.pyc', mail],
  ['experiments/good/data.csv', Buffer.alloc(5.2e6, '1,2\n'), '5.2 MB is too big'],
  ['lean/proofs/lost/Challenge.lean', '| l@List.nil => 1\n', 'needs a page with the same name'],
  ['lean/proofs/good/Challenge.lean', '-- fine\n'],
  ['content/ladder/no-key.md', page('', 'step: 1\nstatus: proven'), 'write the key in ladder-answers/no-key.md'],
  ['ladder-answers/no-puzzle.md', 'Key.\n', 'no practice puzzle has this name'],
  ['ladder-answers/README.md', 'git clone git@github.com:Aptyll/Math.git\n'],
];
test(`it finds ${planted.flatMap(p => p.slice(2)).length} planted mistakes, and nothing that is fine`, () => {
  for (const [file, text] of planted) write(file, text);
  write('content/status.json', '{ "watch": "good", "tour": ["good", "gone"], "parts": [{ "entry": "gone" }] }');
  write('content/workflow.json', '{ "looked": "today", "threads": [{ "id": "a", "turns": [] }], "messages": [] }');
  const said = complaints(), missed = [];
  for (const [file, , ...wants] of [...planted,
    ['content/status.json', '', '"watch" must name a page with a video', 'tour stop "gone"', '"gone" does not match any page'],
    ['content/workflow.json', '', '"looked" must be a UTC time', 'has no "title"', 'has no "model"', 'has no "did"', 'needs a state', 'has no turns']]) {
    const place = file.replace(/^((?:experiments|lean\/proofs)\/lost\/).*/, '$1');
    for (const want of wants) {
      const i = said.findIndex(c => c.startsWith(place) && c.includes(want));
      if (i < 0) missed.push(`${file}: ${want}`); else said.splice(i, 1);
    }
  }
  assert.deepEqual({ missed, falseAlarms: said }, { missed: [], falseAlarms: [] });
});
