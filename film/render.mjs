// Turns film.js into a video. Needs ffmpeg, and "npm ci" both here and in the folder above.
//   node render.mjs                  the whole film: out/film.mp4 to share, out/small.mp4 for the site, out/film.jpg as its cover
//   node render.mjs 3 12.5 40        only stills at these seconds, to look at while changing something
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import http from 'node:http';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright-core';

const FPS = 60, COVER = 0;
const here = path.dirname(fileURLToPath(import.meta.url)), out = path.join(here, 'out');
fs.mkdirSync(out, { recursive: true });

// Browsers only load scripts like film.js from a server, so be one, for this computer only.
const types = { '.html': 'text/html', '.js': 'text/javascript', '.woff2': 'font/woff2' };
const server = http.createServer((ask, answer) => {
  const file = path.join(here, path.normalize(new URL(ask.url, 'http://x').pathname));
  if (!file.startsWith(here) || !fs.existsSync(file)) return answer.writeHead(404).end();
  answer.writeHead(200, { 'content-type': types[path.extname(file)] || 'application/octet-stream' });
  fs.createReadStream(file).pipe(answer);
});
await new Promise(done => server.listen(0, '127.0.0.1', done));

const ours = '/opt/pw-browsers/chromium'; // the browser on our cloud machines. Anywhere else, the Chrome that is installed
const browsers = [];
async function open() {
  const browser = await chromium.launch({ args: ['--enable-unsafe-swiftshader'], ...fs.existsSync(ours) ? { executablePath: ours } : { channel: 'chrome' } });
  browsers.push(browser);
  const page = await browser.newPage();
  page.on('pageerror', e => { console.error(e); process.exit(1); });
  page.on('console', m => { if (m.type() === 'error') console.error(m.text()); });
  await page.goto(`http://127.0.0.1:${server.address().port}/film.html#still`);
  await page.waitForFunction(() => window.film);
  return page;
}
const shoot = async (page, t) => Buffer.from(await page.evaluate(t => {
  film.draw(t);
  return document.getElementById('film').toDataURL('image/jpeg', .97).split(',')[1];
}, t), 'base64');

const stills = process.argv.slice(2).map(Number);
if (stills.length) {
  const page = await open();
  for (const t of stills) fs.writeFileSync(path.join(out, `still-${t}.jpg`), await shoot(page, t));
} else {
  const pages = await Promise.all(Array.from({ length: Math.min(4, os.cpus().length) }, open));
  const total = Math.round(FPS * await pages[0].evaluate(() => film.LENGTH));
  const save = (name, crf) => ['-vf', 'scale=out_color_matrix=bt709:out_range=tv:flags=accurate_rnd+full_chroma_int,format=yuv420p', '-c:v', 'libx264', '-preset', 'medium', '-crf', crf, '-aq-mode', '3',
    '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-movflags', '+faststart', path.join(out, name)];
  const ffmpeg = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-c:v', 'mjpeg', '-framerate', FPS, '-i', '-', ...save('film.mp4', 18), ...save('small.mp4', 23)],
    { stdio: ['pipe', 'inherit', 'inherit'] });
  const finished = new Promise((ok, no) => ffmpeg.on('close', code => code ? no(new Error(`ffmpeg stopped with ${code}`)) : ok()));
  // Every page draws every fourth frame. They are written in order.
  for (let f = 0; f < total; f += pages.length) {
    const some = await Promise.all(pages.map((p, i) => f + i < total ? shoot(p, (f + i) / FPS) : null));
    for (const jpg of some) if (jpg && !ffmpeg.stdin.write(jpg)) await new Promise(go => ffmpeg.stdin.once('drain', go));
    if (f % 600 < pages.length) console.log(`${Math.round(f / FPS)} of ${total / FPS} seconds`);
  }
  ffmpeg.stdin.end();
  await finished;
  fs.writeFileSync(path.join(out, 'film.jpg'), await shoot(pages[0], COVER));
}
await Promise.all(browsers.map(b => b.close()));
server.close();
