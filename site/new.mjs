// Starts a new entry: npm run new -- notes "What a plaquette is"
import fs from 'node:fs';
import { fileURLToPath } from 'node:url';

const here = p => fileURLToPath(new URL(`../${p}`, import.meta.url));
const { shelves } = JSON.parse(fs.readFileSync(here('site/shelves.json'), 'utf8'));
const [shelfId, title] = process.argv.slice(2);
const shelf = shelves.find(s => s.id === shelfId);
const id = (title || '').toLowerCase().normalize('NFKD').replace(/[^a-z0-9\s-]/g, '').trim().replace(/[\s-]+/g, '-');
if (!shelf || !id) {
  console.error(`Usage: npm run new -- <${shelves.map(s => s.id).join('|')}> "Title"`);
  process.exit(1);
}
const now = new Date();
const date = [now.getFullYear(), now.getMonth() + 1, now.getDate()].map(n => String(n).padStart(2, '0')).join('-');
const body = (shelf.headings || []).map(h => `## ${h}\n`).join('\n');
const file = here(`content/${shelf.id}/${id}.md`);
const lines = [`title: ${title}`, 'summary: ', `date: ${date}`, 'by: Claude', ...(shelf.plain ? ['plain: '] : []), ...(shelf.steps ? ['step: '] : []), ...(shelf.status ? [`status: ${shelf.id === 'questions' ? 'open' : 'guess'}`] : []), 'tags: '];
fs.mkdirSync(here(`content/${shelf.id}`), { recursive: true });
fs.writeFileSync(file, `---\n${lines.join('\n')}\n---\n\n${body}`, { flag: 'wx' });
console.log(`Made content/${shelf.id}/${id}.md. Fill in the summary, then run: npm run check`);
