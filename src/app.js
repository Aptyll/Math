{
const DATA = JSON.parse(document.getElementById('data').textContent);
const { shelves, statuses, entries, status } = DATA;
const main = document.getElementById('main');
const search = document.getElementById('search');
const byId = new Map(entries.map(e => [e.id, e]));
const esc = s => String(s).replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);
const day = d => new Date(`${d}T12:00:00`).toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric' });
const cap = s => s[0].toUpperCase() + s.slice(1);
const tag = s => s ? `<span class="tag ${s}">${cap(s)}</span>` : '';
const shelfName = id => shelves.find(s => s.id === id).name;

const row = (e, where) => `<li><a href="#${e.id}"><b>${e.step ? `${e.step}. ` : ''}${esc(e.title)}</b>${tag(e.status)}
  <span class="sum">${esc(e.summary)}</span>${where ? `<span class="sum meta">${esc(shelfName(e.shelf))}, ${day(e.date)}</span>` : ''}</a></li>`;
const list = (es, where) => `<ul class="list">${es.map(e => row(e, where)).join('')}</ul>`;

function home() {
  const open = entries.filter(e => e.shelf === 'questions' && e.status === 'open');
  main.innerHTML = `
  <section class="band cover">
    <div><h1>Yang-Mills notebook</h1><p>${esc(status.problem)}</p><p><a class="go" href="#${status.start}">Start here</a></p></div>
    <figure class="lattice">
      <svg viewBox="0 0 560 330" role="img" aria-label="A grid of dots. The middle dot is poked, and the ripple shrinks with distance."></svg>
      <label for="gap">Size of the gap</label>
      <input id="gap" type="range" min="0" max="100" value="45">
      <output for="gap" id="gapsays"></output>
    </figure>
  </section>
  <section class="band"><h2>Where the problem stands</h2>
    <div class="halves">${status.parts.map(p => `<div><h3>${esc(p.name)}</h3><span class="tag ${p.open ? 'open' : 'proven'}">${esc(p.state)}</span>
      <p>${esc(p.says)} <a href="#${p.entry}">Read more</a></p></div>`).join('')}</div>
    <p class="meta" style="margin-top:20px">Checked ${day(status.checked)}</p></section>
  <section class="band graph"><h2>Questions to pick up</h2>${open.length ? list(open.slice(0, 5)) : '<p>No open questions right now.</p>'}</section>
  <section class="band two">
    <div><h2>Shelves</h2><ul class="list">${shelves.map(s => `<li><a class="shelf" href="#shelf-${s.id}"><b>${esc(s.name)}</b><span class="meta">${esc(s.about)}</span><span>${entries.filter(e => e.shelf === s.id).length}</span></a></li>`).join('')}</ul></div>
    <div><h2>Newest pages</h2>${list(entries.filter(e => !['questions', 'library'].includes(e.shelf)).slice(0, 5), true)}</div>
  </section>`;
  lattice();
}

// A cartoon: ripple size falls like exp(-gap * distance) / distance. Not a simulation.
function lattice() {
  const svg = main.querySelector('svg'), gap = document.getElementById('gap'), says = document.getElementById('gapsays');
  const step = 40, cols = 13, rows = 7, x = c => 40 + c * step, y = r => 45 + r * step;
  const draw = () => {
    const m = gap.value / 45;
    let s = '';
    for (let c = 0; c < cols; c++) s += `<path d="M${x(c)} ${y(0)}V${y(rows - 1)}"/>`;
    for (let r = 0; r < rows; r++) s += `<path d="M${x(0)} ${y(r)}H${x(cols - 1)}"/>`;
    s = `<g stroke="#fff" stroke-opacity=".32" stroke-width="1.5">${s}</g>`;
    for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) {
      const d = Math.hypot(c - 6, r - 3), size = d ? Math.exp(-m * (d - 1)) / d : 1.25;
      s += `<circle cx="${x(c)}" cy="${y(r)}" r="${(2.5 + 15 * size).toFixed(1)}" fill="${size > .04 ? '#ffe84a' : '#fff'}"/>`;
    }
    svg.innerHTML = s;
    says.textContent = +gap.value === 0
      ? 'No gap: a poke in the middle is felt far away.'
      : 'With a gap, a poke fades fast. The prize asks for a proof that Yang-Mills works like this. (A cartoon, not data.)';
  };
  gap.addEventListener('input', draw);
  draw();
}

function shelf(s, only) {
  const all = entries.filter(e => e.shelf === s.id);
  if (s.steps) all.sort((a, b) => a.step - b.step);
  const used = Object.keys(statuses).filter(k => all.some(e => e.status === k));
  const shown = only ? all.filter(e => e.status === only) : all;
  const pics = () => `<div class="pics">${shown.map(e => `<a href="#${e.id}">${e.image ? `<img src="${esc(e.image)}" alt="${esc(e.alt)}" loading="lazy">` : '<span class="noimg">Open to see it</span>'}<b>${esc(e.title)}</b><br><span class="meta">${esc(e.summary)}</span></a>`).join('')}</div>`;
  main.innerHTML = `<section class="band"><div class="top" style="padding-top:0"><h1>${esc(s.name)}</h1><p>${esc(s.about)}</p></div>
    ${used.length > 1 ? `<div class="filters"><button aria-pressed="${!only}" data-s="">All</button>${used.map(k => `<button aria-pressed="${only === k}" data-s="${k}">${cap(k)}</button>`).join('')}</div>` : ''}
    ${!all.length ? `<p class="empty">Nothing here yet. The first page goes in <code>content/${esc(s.id)}/</code>.</p>` : s.id === 'gallery' ? pics() : list(shown)}</section>`;
  for (const b of main.querySelectorAll('.filters button')) b.addEventListener('click', () => {
    shelf(s, b.dataset.s);
    main.querySelector(`.filters [data-s="${b.dataset.s}"]`).focus();
  });
}

function entry(e) {
  const back = e.back.filter(id => id !== e.id).map(id => byId.get(id));
  main.innerHTML = `<article class="band"><div class="prose"><h1>${esc(e.title)}</h1><p class="lede">${esc(e.summary)}</p>
    ${e.image ? `<p><img src="${esc(e.image)}" alt="${esc(e.alt)}"></p>` : ''}${e.link ? `<p><a class="go" href="${esc(e.link)}">Open the original</a></p>` : ''}${e.html}</div>
    <aside>${e.status ? `<div>${tag(e.status)}<p>${esc(statuses[e.status])}</p></div>` : ''}
      ${e.skeptic ? `<div><h2>What the skeptic says</h2>${esc(e.skeptic)}</div>` : ''}
      <div><h2>Shelf</h2><a href="#shelf-${e.shelf}">${esc(shelfName(e.shelf))}</a></div>
      <div><h2>Written</h2>${day(e.date)}, by ${esc(e.by)}</div>
      ${e.tags.length ? `<div><h2>Tags</h2>${esc(e.tags.join(', '))}</div>` : ''}
      ${back.length ? `<div><h2>Pages that link here</h2><ul>${back.map(b => `<li><a href="#${b.id}">${esc(b.title)}</a></li>`).join('')}</ul></div>` : ''}
      <div><h2>File</h2><code>${esc(e.file)}</code></div></aside></article>`;
}

function results(q) {
  const words = q.toLowerCase().split(/\s+/).filter(Boolean);
  const score = e => {
    const head = `${e.title} ${e.tags.join(' ')} ${e.status || ''}`.toLowerCase(), all = `${head} ${e.summary.toLowerCase()} ${e.text}`;
    return words.every(w => all.includes(w)) ? 1 + words.filter(w => head.includes(w)).length : 0;
  };
  const hits = entries.map(e => [score(e), e]).filter(h => h[0]).sort((a, b) => b[0] - a[0]).map(h => h[1]);
  main.innerHTML = `<section class="band"><div class="top" style="padding-top:0"><h1>${hits.length} ${hits.length === 1 ? 'page' : 'pages'} found</h1></div>
    ${hits.length ? list(hits, true) : '<p class="empty">Nothing matches. Try fewer or shorter words.</p>'}</section>`;
}

function route(moved) {
  let id = location.hash.slice(1);
  if (id === 'main') return;
  const s = shelves.find(s => `shelf-${s.id}` === id), e = byId.get(id);
  search.value = '';
  if (s) shelf(s); else if (e) entry(e); else home();
  for (const a of document.querySelectorAll('nav a')) {
    if (a.hash === `#shelf-${(s && s.id) || (e && e.shelf)}`) a.setAttribute('aria-current', 'true'); else a.removeAttribute('aria-current');
  }
  document.title = s ? `${s.name}, Yang-Mills notebook` : e ? e.title : 'Yang-Mills notebook';
  if (moved === true) { scrollTo(0, 0); main.focus({ preventScroll: true }); }
}
search.addEventListener('input', () => search.value.trim() ? results(search.value) : route());
// Links to the page already in the address bar still need to close a search.
document.addEventListener('click', ev => {
  const a = ev.target.closest('a[href^="#"]');
  if (a && a.hash === location.hash && a.hash !== '#main') route(true);
});
addEventListener('hashchange', () => route(true));
route();
}
