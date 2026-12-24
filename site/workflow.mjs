// Records what the agents did in content/workflow.json, for the Workflow tab. Run `npm run workflow` for help.
// Where the numbers come from is explained in site/README.md, under "Update the Workflow tab".
import fs from 'node:fs';
import { fileURLToPath } from 'node:url';

const file = fileURLToPath(new URL('../content/workflow.json', import.meta.url));
const flow = JSON.parse(fs.readFileSync(file, 'utf8'));
const stop = m => { console.error(m); process.exit(1); };
const help = `Usage: npm run workflow -- <what> ...
  start <id> "<title>" <started> "<model>" "<one line: what it did>"   a new agent
  turn <id> <ended> <milliseconds>                                      one finished stretch of work
  open <id> <started>                                                   a stretch still running
  state <id> <working|waiting|done>
  did <id> "<one line>"
  made <id> <page-name>                                                 or: made <id> "<label>" <https link>
  note <time> <from-id> <to-id> "<a few words>"                         a message between two agents
  looked [time]                                                         when you last checked. Do this last
Times are UTC, like 2026-12-24T00:10:00Z. Then run: npm run check`;

const utc = s => {
  const t = Date.parse(s);
  if (isNaN(t) || !/Z$/.test(s)) stop(`Not a UTC time: ${s}`);
  return t;
};
const iso = t => new Date(Math.round(t / 1000) * 1000).toISOString().replace('.000Z', 'Z');
const agent = id => flow.threads.find(t => t.id === id) || stop(`No agent called "${id}". Known: ${flow.threads.map(t => t.id).join(', ')}`);
const [what, ...a] = process.argv.slice(2);
const need = n => a.length >= n && a.slice(0, n).every(Boolean) || stop(help);

const jobs = {
  start() {
    need(5);
    if (flow.threads.some(t => t.id === a[0])) stop(`"${a[0]}" is already there`);
    flow.threads.push({ id: a[0], title: a[1], start: iso(utc(a[2])), model: a[3], did: a[4], state: 'working', turns: [[iso(utc(a[2])), null]] });
    flow.threads.sort((x, y) => x.start.localeCompare(y.start));
  },
  turn() {
    need(3);
    const t = agent(a[0]), end = utc(a[1]), begin = end - Number(a[2]);
    if (!(a[2] > 0)) stop('The length must be in milliseconds');
    if (a[2] < 1000) return console.log('Under a second, so it is only bookkeeping. Skipped.');
    if (t.turns.some(([, b]) => b === iso(end))) return console.log('Already recorded.');
    if (t.turns.at(-1)?.[1] === null) t.turns.pop();
    const before = t.turns.at(-1)?.[1] || t.start;
    if (iso(end) < before) stop(`"${a[0]}" already has a later turn. Add turns oldest first`);
    t.turns.push([iso(begin) < before ? before : iso(begin), iso(end)]);
  },
  open() {
    need(2);
    const t = agent(a[0]);
    if (t.turns.at(-1)?.[1] === null) t.turns.pop();
    t.turns.push([iso(utc(a[1])), null]);
    t.state = 'working';
  },
  state() { need(2); agent(a[0]).state = a[1]; },
  did() { need(2); agent(a[0]).did = a[1]; },
  made() { need(2); (agent(a[0]).made ||= []).push(a[2] ? { label: a[1], link: a[2] } : { page: a[1] }); },
  note() {
    need(4);
    agent(a[1]); agent(a[2]);
    flow.messages.push([iso(utc(a[0])), a[1], a[2], a[3]]);
    flow.messages.sort((x, y) => x[0].localeCompare(y[0]));
  },
  looked() { flow.looked = iso(a[0] ? utc(a[0]) : Date.now()); },
};
if (!Object.hasOwn(jobs, what ?? '')) stop(help);
jobs[what]();
// One agent or message per line, so two people's changes rarely collide.
const lines = list => list.map(x => `    ${JSON.stringify(x)}`).join(',\n');
fs.writeFileSync(file, `{\n  "looked": ${JSON.stringify(flow.looked)},\n  "threads": [\n${lines(flow.threads)}\n  ],\n  "messages": [\n${lines(flow.messages)}\n  ]\n}\n`);
