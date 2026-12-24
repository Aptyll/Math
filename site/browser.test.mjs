// Part of npm test. Opens the built page in a real browser, at phone and at computer width, and does what a reader does.
// It checks that things work, not how they look.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { after, afterEach, before, describe, test } from 'node:test';
import { pathToFileURL } from 'node:url';
import { chromium } from 'playwright-core';
import { at, shelves, entries, status } from './pages.mjs';

const ours = '/opt/pw-browsers/chromium'; // the browser on our cloud machines. Anywhere else, the Chrome that is installed
const title = new Map(entries.map(e => [e.id, e.title]));
const places = ['home', 'everything', 'workflow', ...shelves.map(s => `shelf-${s.id}`), ...title.keys()];
const pageWith = html => entries.find(e => e.html.includes(html)).id;

let browser;
before(async () => { browser = await chromium.launch({ timeout: 120e3, ...fs.existsSync(ours) ? { executablePath: ours } : { channel: 'chrome' } }); });
after(() => browser?.close());

for (const [name, width, height] of [['small phone', 320, 640], ['computer', 1280, 900]]) describe(`On a ${name}`, () => {
  let page;
  const crashes = [];
  before(async () => {
    page = await browser.newPage({ viewport: { width, height } });
    page.setDefaultTimeout(5000);
    page.on('pageerror', e => crashes.push(e.message));
    await page.route(/^https?:/, r => r.abort()); // the page must work with no internet
    await page.addInitScript(() => {
      window.visit = id => location.hash === `#${id}` || new Promise(done => { addEventListener('hashchange', done, { once: true }); location.hash = id; });
      window.unfold = () => { for (const fold of document.querySelectorAll('details')) fold.open = true; };
      window.cutOff = el => el.parentElement !== document.body && (getComputedStyle(el.parentElement).overflowX !== 'visible' || cutOff(el.parentElement));
    });
    await page.goto(pathToFileURL(at('dist/index.html')).href);
    await page.addStyleTag({ content: ':root{--font:"DejaVu Sans",Verdana,sans-serif}' }); // as wide as a reader's font may get
  });
  afterEach(() => assert.deepEqual(crashes.splice(0), [], 'the script crashed'));
  const visit = id => page.evaluate(id => visit(id), id);

  test('every page opens, fits the screen, and has working pictures and links', async () => {
    const seen = await page.evaluate(async places => {
      const all = [];
      for (const id of places) {
        await visit(id);
        unfold();
        const sticksOut = el => el.getBoundingClientRect().right > innerWidth && !cutOff(el);
        const tooWide = document.documentElement.scrollWidth > innerWidth
          && [...document.querySelectorAll('main *')].filter(el => sticksOut(el) && !sticksOut(el.parentElement)).map(el => `${el.localName}: ${el.textContent.trim().slice(0, 80)}`);
        const broken = await Promise.all([...document.images].map(i => { i.loading = 'eager'; return i.decode().then(() => '', () => i.src); }));
        all.push({ id, heading: document.querySelector('main h1')?.textContent, tooWide, broken: broken.filter(Boolean), films: [...document.querySelectorAll('video')].flatMap(v => [v.getAttribute('src'), v.getAttribute('poster')]), links: [...document.links].map(a => a.getAttribute('href')) });
      }
      return all;
    }, places);
    const home = seen[0].heading, known = new Set([...places, 'main'].map(id => `#${id}`));
    for (const { id, heading, tooWide, broken, films, links } of seen) {
      if (title.has(id)) assert.equal(heading, title.get(id), `#${id} shows another page`);
      else assert.ok(heading && (id === 'home' || heading !== home), `#${id} shows the front page`);
      assert.equal(tooWide, false, `#${id} is wider than the screen`);
      assert.deepEqual(broken, [], `#${id} has a broken picture`);
      assert.deepEqual(films.filter(f => !fs.existsSync(at('dist', f))), [], `#${id} has a video with no file`); // some test browsers cannot play mp4
      assert.deepEqual(links.filter(l => !known.has(l) && !/^https?:/.test(l)), [], `#${id} has a link that leads nowhere`);
    }
  });

  test('the tour goes from the front page through every stop', async () => {
    await visit('home');
    await page.click('.cover .button');
    for (const id of status.tour) {
      await page.getByRole('heading', { level: 1, name: title.get(id), exact: true }).waitFor();
      await page.click('.next');
    }
  });

  test('search finds every page by its title', async () => {
    await visit('everything');
    for (const [id, name] of title) {
      await page.fill('#search', name);
      assert.equal(await page.locator(`#hits a[href="#${id}"]`).count(), 1, `no result for "${name}"`);
    }
    await page.fill('#search', 'zzzzz');
    assert.equal(await page.locator('#hits a').count(), 0);
  });

  test('a dotted word shows what it means', async () => {
    await visit(pageWith('class="word"'));
    await page.evaluate(() => unfold());
    await page.locator('.word').first().scrollIntoViewIfNeeded();
    await page.waitForTimeout(200); // scrolling hides the meaning, so let it finish before the click
    await page.locator('.word').first().click();
    const box = page.locator('#meaning');
    assert.ok(await box.isVisible());
    assert.ok((await box.locator('p').textContent()).length > 10);
    await page.keyboard.press('Escape');
    assert.ok(await box.isHidden());
  });

  test('a folded section opens by click and shuts by keyboard', async () => {
    await visit('home'); // the test above may have left this same page open, with every fold unfolded
    await visit(pageWith('<details'));
    const fold = page.locator('details').first(), top = fold.locator('summary');
    await top.click();
    assert.equal(await fold.getAttribute('open'), '');
    await top.press('Enter');
    assert.equal(await fold.getAttribute('open'), null);
  });

  test('the toy on the front page changes worlds', async () => {
    await visit('home');
    const said = await page.textContent('#says');
    await page.click('.worlds button[aria-pressed=false]');
    assert.notEqual(await page.textContent('#says'), said);
  });

  test('the Workflow tab shows agents, and plays', async () => {
    await visit('workflow');
    await page.locator('.board li button').first().click();
    assert.ok(await page.locator('.board .about').first().isVisible());
    await page.click('.play');
    assert.equal(await page.textContent('.play'), 'Pause');
  });
});
