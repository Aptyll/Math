{
const { shelves, statuses, verdicts, status, flow, words, entries } = JSON.parse(document.getElementById('data').textContent);
const main = document.getElementById('main');
const byId = new Map(entries.map(e => [e.id, e]));
const shelfOf = id => shelves.find(s => s.id === id);
const esc = s => String(s).replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);
const cap = s => s[0].toUpperCase() + s.slice(1);
const day = d => new Date(`${d}T12:00:00`).toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric' });
const still = matchMedia('(prefers-reduced-motion: reduce)');

// A shelf can word a label its own way, such as "Answer known" on the ladder.
const own = e => shelfOf(e.shelf).statuses?.[e.status];
const label = e => own(e)?.label || cap(e.status);
const means = e => own(e)?.means || statuses[e.status];
// Labels differ by shape and word, never by color.
const marks = {
  proven: '<circle cx="8" cy="8" r="6.5" fill="currentColor"/>',
  tested: '<circle cx="8" cy="8" r="6.5"/><path d="M8 1.5a6.5 6.5 0 0 1 0 13z" fill="currentColor"/>',
  guess: '<circle cx="8" cy="8" r="6.5" stroke-dasharray="2.6 2.5"/>',
  open: '<circle cx="8" cy="8" r="6.5"/>',
  failed: '<path d="M3 3l10 10M13 3L3 13"/>',
};
const badge = (status, text) => `<span class="tag"><svg viewBox="0 0 16 16" aria-hidden="true">${marks[status] || ''}</svg>${esc(text)}</span>`;
const tag = e => e.status ? badge(e.status, label(e)) : '';
const verdict = e => {
  const word = (e.skeptic || '').split(':')[0].trim();
  return Object.hasOwn(verdicts, word) ? word : '';
};
// The words of a film are on its page, so the player only needs a name.
const film = e => `<video src="${esc(e.video)}" poster="${esc(e.image)}" aria-label="${esc(e.alt)}" controls playsinline preload="none"></video>`;
const inShelf = s => {
  const all = entries.filter(e => e.shelf === s.id);
  if (s.steps) all.sort((a, b) => a.step - b.step).forEach((e, i) => { e.place = i + 1; });
  return all;
};
shelves.forEach(inShelf);

const row = (e, where) => `<li><a href="#${e.id}"><b>${e.place ? `${e.place}. ` : ''}${esc(e.title)}</b>${tag(e)}
  <span class="sum">${esc(e.plain || e.summary)}</span>
  ${verdict(e) ? `<span class="sum meta">Skeptic's verdict: ${verdict(e)}</span>` : ''}
  ${where ? `<span class="sum meta">${esc(shelfOf(e.shelf).name)}</span>` : ''}</a></li>`;
const list = (es, where) => `<ul class="list">${es.map(e => row(e, where)).join('')}</ul>`;

const ball = (x, y) => `<circle cx="${x}" cy="${y}" r="13" fill="var(--bright)"/>`;
const pictures = {
  zoom: `<svg viewBox="0 0 600 200" role="img" aria-label="Zooming in: an atom, then the clump in its middle, then the glue inside that clump.">
    <g fill="none" stroke="var(--line)" stroke-width="1.5"><path d="M100 88L300 22M100 112L300 178M292 86L500 22M292 114L500 178"/></g>
    <g fill="var(--panel)" stroke="var(--line)" stroke-width="1.5"><circle cx="100" cy="100" r="78"/><circle cx="300" cy="100" r="78"/><circle cx="500" cy="100" r="78"/></g>
    <g fill="none" stroke="var(--glow)" stroke-width="2">${[0, 60, 120].map(a => `<ellipse cx="100" cy="100" rx="66" ry="24" transform="rotate(${a} 100 100)"/>`).join('')}</g><circle cx="100" cy="100" r="9" fill="var(--bright)"/>
    <g stroke="var(--panel)" stroke-width="3">${[[276, 78], [322, 76], [300, 100], [262, 112], [338, 110], [282, 136], [322, 136]].map(([x, y], i) => `<circle cx="${x}" cy="${y}" r="24" fill="${i % 2 ? 'var(--glow)' : 'var(--soft)'}"/>`).join('')}</g>
    <g fill="none" stroke="var(--bright)" stroke-width="3" stroke-linecap="round"><path d="M500 62q-14 10 0 20t0 20"/><path d="M500 102q-16 0-18 12t-20 16"/><path d="M500 102q16 0 18 12t20 16"/></g><g fill="var(--glow)"><circle cx="500" cy="58" r="14"/><circle cx="460" cy="134" r="14"/><circle cx="540" cy="134" r="14"/></g></svg>
    <div class="caps"><span>An atom</span><span>Its middle</span><span>The glue inside</span></div>`,
  steps: `<svg viewBox="0 0 600 200" role="img" aria-label="A smooth ramp for light, and a staircase with a tall first step for the glue.">
    <g fill="var(--panel)" stroke="var(--glow)" stroke-width="2" stroke-linejoin="round"><path d="M10 180H270V40Z"/><path d="M325 180H410V90H470V58H530V34H590V180Z"/></g>
    ${ball(66, 136)}${ball(352, 166)}
    <path d="M394 174V96M388 103L394 95L400 103M388 167L394 175L400 167" stroke="var(--bright)" stroke-width="2" fill="none"/></svg>
    <div class="caps two-caps"><span><b>Light is a ramp.</b> A wiggle can be as small as you like.</span><span><b>The glue seems to be stairs.</b> There is a first step, and nothing smaller. Its height is called the mass gap.</span></div>`,
};

function home() {
  const ideas = entries.filter(e => e.shelf === 'ideas');
  const proofs = entries.filter(e => e.shelf === 'proofs').slice(0, 3);
  const tests = entries.filter(e => e.shelf === 'experiments').slice(0, 3);
  const used = Object.keys(statuses), watch = byId.get(status.watch);
  main.innerHTML = `
  <section class="band cover">
    <svg class="ripples" aria-hidden="true"></svg>
    <div class="say"><h1>Is there a smallest possible wiggle?</h1>
      <p>A powerful glue holds the middle of every atom together. Physicists think you cannot shake it as gently as you like. Below a certain size, there are no wiggles at all.</p>
      <p>Experiments and computers both point that way. Nobody has proved it. A proof is worth a million dollars, and we are trying for fun, with AI.</p>
      <p><a class="button" href="#${status.tour[0]}">Start the tour</a></p></div>
    <div class="toy"><div class="worlds" role="group" aria-label="Choose a world"><button data-m="0" aria-pressed="false">A world like light</button><button data-m="1" aria-pressed="true">A world like the glue</button></div>
      <p id="says" aria-live="polite"></p></div>
  </section>

  ${watch ? `<section class="band"><div class="watch">${film(watch)}<div><h2>Watch the puzzle in one minute</h2><p>${esc(watch.summary)}</p><p><a class="go" href="#${watch.id}">Read what it shows</a></p></div></div></section>` : ''}

  <section class="band"><h2>The puzzle in two pictures</h2>
    <div class="halves"><figure>${pictures.zoom}<p>You are made of atoms. In the middle of each atom is a tiny clump, held together by the strongest force we know. It follows a rule from a family called <b>Yang-Mills</b>.</p></figure>
    <figure>${pictures.steps}<p>Physicists expect the stairs, and computers agree. The puzzle is to prove it.</p></figure></div></section>

  <section class="band"><h2>Why should anyone care?</h2>
    <div class="care"><div class="weigh"><p class="big">About 91%</p><p>of a proton's weight is not the weight of the bits inside it. It is energy: the glue, the bits rushing around, and quantum effects. Protons are a big part of what you are made of.</p>
      <div class="bar" role="img" aria-label="9 percent weight of the bits, 91 percent energy"><i style="width:9%"></i><i></i></div><p class="meta">9% weight of the bits, 91% energy. <a href="https://www.sciencenews.org/article/proton-mass-quarks-calculation">Computer calculation, 2018</a></p></div>
      <ul class="why"><li><b>We rely on it without a proof.</b> Physicists use this theory every day. That its smallest wiggle costs something shows up in computer tests, but has never been proved.</li>
      <li><b>It would teach us something new.</b> Every known method stops short, so a proof would need a new way of thinking.</li>
      <li><b>It has a prize.</b> It is one of seven problems that the Clay Mathematics Institute picked in 2000, with a million dollars for each.</li></ul></div></section>

  <section class="band"><h2>How close is anyone?</h2>
    <ol class="path">${status.parts.map(p => `<li class="${p.open ? 'todo' : 'done'}"><h3>${esc(p.name)}</h3>${badge(p.mark || (p.open ? 'open' : 'proven'), p.state)}<p>${esc(p.says)} <a href="#${esc(p.entry)}">Read more</a></p></li>`).join('')}</ol>
    <p class="meta">Last checked ${day(status.checked)}</p></section>

  <section class="band"><h2>What we are trying</h2>
    <p class="intro">These are ideas, not answers. A second AI of the same kind plays the skeptic and tries to break each one. It can share the first one's blind spots.</p>${list(ideas.slice(0, 4))}
    <p><a class="go" href="#shelf-ideas">See all our ideas</a></p></section>

  ${proofs.length ? `<section class="band"><h2>What we have tried to prove</h2><p class="intro">Full arguments, written out step by step. Look at the label before you believe one.</p>${list(proofs)}<p><a class="go" href="#shelf-proofs">See all our proof attempts</a></p></section>` : ''}

  ${tests.length ? `<section class="band"><h2>What we have tested</h2>${list(tests)}<p><a class="go" href="#shelf-experiments">See all our tests</a></p></section>` : ''}

  <section class="band"><h2>How to tell what is true here</h2>
    <p class="intro">Ideas and results carry one of these labels. A label says how sure we are, not how much we like it.</p>
    <dl class="key">${used.map(k => `<div><dt>${badge(k, cap(k))}</dt><dd>${esc(statuses[k])}</dd></div>`).join('')}</dl></section>

  <section class="band"><h2>Where to next?</h2>
    <ul class="routes"><li><a href="#${status.tour[0]}"><b>I am new to this</b><span>A short tour, ${status.tour.length} pages, no math needed</span></a></li>
      <li><a href="#shelf-ladder"><b>I like puzzles</b><span>${entries.filter(e => e.shelf === 'ladder').length} steps from easy to unsolved</span></a></li>
      <li><a href="#everything"><b>I want to look around</b><span>Search and browse all ${entries.length} pages</span></a></li></ul></section>`;
  toy();
}

// A cartoon, not a simulation. Rings leave the bright dot. With a gap they fade out fast, without one they carry on.
let frame = 0;
function toy() {
  const cover = main.querySelector('.cover'), svg = cover.querySelector('svg'), says = document.getElementById('says');
  const rings = 22, space = 46;
  svg.innerHTML = `<defs><radialGradient id="light"><stop offset="0" stop-color="var(--glow)" stop-opacity=".6"/><stop offset=".45" stop-color="var(--glow)" stop-opacity=".16"/><stop offset="1" stop-color="var(--glow)" stop-opacity="0"/></radialGradient></defs>
    <ellipse fill="url(#light)"/>${'<ellipse class="ring"/>'.repeat(rings)}<circle r="4.5" fill="var(--bright)"/>`;
  const [light, ...ring] = svg.querySelectorAll('ellipse'), dot = svg.querySelector('circle');
  let at = null, gap = 1, shown = 1, poked = -9, wide = 0, tall = 0;
  const set = (el, o) => { for (const k in o) el.setAttribute(k, o[k]); };
  const place = () => {
    if (!svg.isConnected) return;
    wide = cover.clientWidth; tall = cover.clientHeight;
    svg.setAttribute('viewBox', `0 0 ${wide} ${tall}`);
    const [x, y] = at ? [at[0] * wide, at[1] * tall] : wide > 820 ? [wide * .72, tall * .56] : [wide * .5, main.querySelector('.toy').offsetTop - 95];
    set(dot, { cx: x, cy: y });
    set(light, { cx: x, cy: y, rx: Math.min(560, wide * .8), ry: Math.min(300, wide * .45) });
    ring.forEach(r => set(r, { cx: x, cy: y }));
  };
  const draw = ms => {
    const t = still.matches ? 0 : ms / 1000;
    shown = still.matches ? gap : shown + (gap - shown) * .06;
    ring.forEach((r, i) => {
      const far = (i + (t * .35) % 1) * space + 8, d = far / 100;
      const fade = shown * Math.exp(-1.35 * d) + (1 - shown) * .42 / (1 + .16 * d);
      const front = (t - poked) * 3.2 - d, kick = Math.exp(-8 * front * front) * 1.6;
      set(r, { rx: far, ry: far * .5, 'stroke-opacity': Math.min(1, fade * (1 + kick) * Math.min(1, far / 30)).toFixed(3) });
    });
  };
  const loop = ms => { if (!svg.isConnected) return; if (scrollY < tall) draw(ms); frame = requestAnimationFrame(loop); };
  const start = () => { place(); cancelAnimationFrame(frame); if (still.matches) draw(0); else frame = requestAnimationFrame(loop); };
  const tell = () => { says.textContent = (gap ? 'The ripples die out close by. That is what a smallest wiggle does.' : 'The ripples travel far. That is what happens with no smallest wiggle.') + ' Tap anywhere to poke. This is a cartoon, not data.'; };
  cover.addEventListener('click', ev => {
    if (ev.target.closest('a,button')) return;
    const box = cover.getBoundingClientRect();
    at = [(ev.clientX - box.left) / box.width, (ev.clientY - box.top) / box.height];
    poked = performance.now() / 1000;
    start();
  });
  const buttons = main.querySelectorAll('.worlds button');
  buttons.forEach(b => b.addEventListener('click', () => {
    gap = +b.dataset.m;
    poked = performance.now() / 1000;
    buttons.forEach(o => o.setAttribute('aria-pressed', o === b));
    tell(); start();
  }));
  tell();
  start();
  const resized = new ResizeObserver(place);
  resized.observe(cover);
}

function shelf(s, only) {
  const all = inShelf(s);
  const used = Object.keys(statuses).filter(k => all.some(e => e.status === k));
  const shown = only ? all.filter(e => e.status === only) : all;
  const pics = () => `<div class="pics">${shown.map(e => `<a href="#${e.id}">${e.image ? `<img src="${esc(e.image)}" alt="${esc(e.alt)}" loading="lazy">` : '<span class="noimg">Open to see it</span>'}<b>${esc(e.title)}</b><span class="meta">${esc(e.summary)}</span></a>`).join('')}</div>`;
  main.innerHTML = `<section class="band"><div class="top"><h1>${esc(s.menu || s.name)}</h1><p>${esc(s.about)}</p></div>
    ${used.length > 1 ? `<div class="filters" role="group" aria-label="Show only"><button aria-pressed="${!only}" data-s="">All</button>${used.map(k => `<button aria-pressed="${only === k}" data-s="${k}">${esc(s.statuses?.[k]?.label || cap(k))}</button>`).join('')}</div>` : ''}
    ${!all.length ? '<p class="empty">Nothing here yet. Check back soon.</p>' : s.id === 'gallery' ? pics() : list(shown)}</section>`;
  for (const b of main.querySelectorAll('.filters button')) b.addEventListener('click', () => {
    shelf(s, b.dataset.s);
    main.querySelector(`.filters [data-s="${b.dataset.s}"]`).focus();
  });
}

function entry(e) {
  const back = e.back.filter(id => id !== e.id).map(id => byId.get(id));
  const stop = status.tour.indexOf(e.id), next = stop >= 0 && byId.get(status.tour[stop + 1]);
  const s = shelfOf(e.shelf), rungs = s.steps ? inShelf(s) : [], above = rungs[rungs.indexOf(e) + 1];
  const on = next || above, v = verdict(e);
  main.innerHTML = `<article class="band"><div class="prose">
    <p class="crumb">${stop >= 0 ? `Tour, stop ${stop + 1} of ${status.tour.length}` : `<a href="#shelf-${e.shelf}">${esc(s.menu || s.name)}</a>${e.place ? `<span>Step ${e.place} of ${rungs.length}</span>` : ''}`}<span>${e.minutes} min read</span></p>
    <h1>${esc(e.title)}</h1><p class="lede">${esc(e.summary)}</p>
    ${e.status ? `<div class="sure">${tag(e)}<p>${esc(means(e))}${v ? ` <b>Skeptic's verdict: ${v}.</b> ${esc(verdicts[v])}` : ''}</p></div>` : ''}
    ${e.plain ? `<div class="plain"><h2>In short</h2><p>${esc(e.plain)}</p></div>` : ''}
    ${e.video ? `<p>${film(e)}</p>` : e.image ? `<p><img src="${esc(e.image)}" alt="${esc(e.alt)}"></p>` : ''}${e.link ? `<p><a class="button" href="${esc(e.link)}">Open the original</a></p>` : ''}${e.html}
    ${on ? `<a class="next" href="#${on.id}"><span>${next ? 'Next stop' : 'Next step up'}</span><b>${esc(on.title)}</b></a>` : stop >= 0 ? '<a class="next" href="#shelf-ideas"><span>That was the tour</span><b>See what we are trying</b></a>' : ''}</div>
    <aside>${e.skeptic ? `<div><h2>The skeptic, in one line</h2>${esc(e.skeptic)}</div>` : ''}
      ${back.length ? `<div><h2>Pages that mention this</h2><ul>${back.map(b => `<li><a href="#${b.id}">${esc(b.title)}</a></li>`).join('')}</ul></div>` : ''}
      <div><h2>About this page</h2>Checked ${day(e.date)}, by ${esc(e.by)}${e.tags.length ? `<br>Topics: ${esc(e.tags.join(', '))}` : ''}<br><code>${esc(e.file)}</code></div></aside></article>`;
}

function everything() {
  main.innerHTML = `<section class="band"><div class="top"><h1>Search and browse</h1></div>
    <input id="search" type="search" placeholder="Try a word, like glue or grid" aria-label="Search all pages" autocomplete="off"><div id="hits" aria-live="polite"></div></section>`;
  const box = document.getElementById('search'), hits = document.getElementById('hits');
  const show = () => {
    const ask = box.value.toLowerCase().split(/\s+/).filter(Boolean);
    if (!ask.length) {
      hits.innerHTML = `<ul class="list">${shelves.filter(s => inShelf(s).length).map(s => `<li><a href="#shelf-${s.id}"><b>${esc(s.name)}</b><span>${inShelf(s).length} ${inShelf(s).length === 1 ? 'page' : 'pages'}</span><span class="sum">${esc(s.about)}</span></a></li>`).join('')}</ul>`;
      return;
    }
    const found = entries.map(e => {
      const head = `${e.title} ${e.tags.join(' ')} ${e.status || ''}`.toLowerCase(), all = `${head} ${e.summary} ${e.plain || ''} ${e.text}`.toLowerCase();
      return [ask.every(w => all.includes(w)) ? 1 + ask.filter(w => head.includes(w)).length : 0, e];
    }).filter(f => f[0]).sort((a, b) => b[0] - a[0]).map(f => f[1]);
    hits.innerHTML = found.length ? `<p class="meta">${found.length} ${found.length === 1 ? 'page' : 'pages'} found</p>${list(found, true)}` : '<p class="empty">Nothing matches. Try fewer or shorter words.</p>';
  };
  box.addEventListener('input', show);
  show();
}

// Tap a dotted word to see what it means.
const meaning = document.getElementById('meaning');
document.addEventListener('click', ev => {
  const b = ev.target.closest('.word');
  if (!b) return;
  const w = words[b.dataset.w];
  meaning.innerHTML = `<b>${esc(w.word)}</b><p>${w.html}</p>`;
  meaning.showPopover();
  const r = b.getBoundingClientRect(), box = meaning.getBoundingClientRect();
  meaning.style.left = `${Math.max(12, Math.min(r.left, document.documentElement.clientWidth - box.width - 12))}px`;
  meaning.style.top = `${r.bottom + box.height + 12 < innerHeight ? r.bottom + 8 : Math.max(12, r.top - box.height - 8)}px`;
});
addEventListener('scroll', () => meaning.matches(':popover-open') && meaning.hidePopover(), { passive: true });

function route(moved) {
  const id = location.hash.slice(1);
  if (id === 'main') return;
  const s = shelves.find(s => `shelf-${s.id}` === id), e = byId.get(id), all = id === 'everything', agents = id === 'workflow';
  cancelAnimationFrame(frame);
  if (meaning.matches(':popover-open')) meaning.hidePopover();
  if (s) shelf(s); else if (e) entry(e); else if (all) everything(); else if (agents) workflow(flow, { main, esc, byId, still }); else home();
  const here = e && status.tour.includes(e.id) ? `#${status.tour[0]}` : all || agents ? `#${id}` : `#shelf-${(s || e && shelfOf(e.shelf) || {}).id}`;
  for (const a of document.querySelectorAll('nav a')) if (a.hash === here) a.setAttribute('aria-current', 'true'); else a.removeAttribute('aria-current');
  document.title = s ? `${s.menu || s.name}, Yang-Mills notebook` : e ? e.title : agents ? 'Workflow, Yang-Mills notebook' : 'Yang-Mills notebook';
  if (moved === true) { scrollTo(0, 0); main.focus({ preventScroll: true }); }
}
addEventListener('hashchange', () => route(true));
route();
}
