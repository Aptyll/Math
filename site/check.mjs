// npm run check: says exactly what is wrong, if anything. Writes nothing.
import { stopIfWrong, shelves, entries } from './pages.mjs';

stopIfWrong();
console.log(`${entries.length} pages are fine.`);
for (const s of shelves.filter(s => s.plain)) for (const e of entries) {
  if (e.shelf === s.id && !e.plain) console.log(`  Tip: ${e.file} has no "plain" line, the two-sentence version for people who do not do math.`);
}
