// The Workflow tab: who worked when, drawn from content/workflow.json. Times are stored in UTC and shown in the reader's own time zone.
function workflow({ looked, threads, messages }, { main, esc, byId, still }) {
  const QUIET = 2 * 3600e3; // a gap this long starts a new sitting
  const ms = s => Date.parse(s);
  const last = ms(looked);
  const pl = (n, one) => `${n} ${one}${n === 1 ? '' : 's'}`;
  const long = d => {
    const m = Math.round(d / 60e3);
    return m < 1 ? 'under a minute' : m < 60 ? pl(m, 'minute') : `${pl(Math.floor(m / 60), 'hour')}${m % 60 ? ` ${m % 60} min` : ''}`;
  };
  const short = d => {
    const m = Math.round(d / 60e3);
    return m < 1 ? '<1 min' : m < 60 ? `${m} min` : `${Math.floor(m / 60)} h${m % 60 ? ` ${m % 60} min` : ''}`;
  };
  const clock = t => new Date(t).toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' });
  const date = t => new Date(t).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
  const all = threads.map(t => ({ ...t, turns: t.turns.map(([a, b]) => [ms(a), b ? ms(b) : last]), open: t.turns.at(-1)[1] === null }));
  const talk = messages.map(([at, from, to, what]) => ({ at: ms(at), from, to, what }));
  const named = new Map(all.map(t => [t.id, t]));

  // Split the history into sittings, so long quiet nights do not squash the picture.
  const sittings = [];
  for (const [a, b] of all.flatMap(t => t.turns).sort((x, y) => x[0] - y[0])) {
    const now = sittings.at(-1);
    if (now && a - now.to < QUIET) now.to = Math.max(now.to, b); else sittings.push({ from: a, to: b });
  }

  main.innerHTML = `<section class="band flow"><div class="top"><h1>How the agents work</h1>
    <p>Every line is one AI agent with one job. Press play to watch them start, work and pass notes to each other.</p></div>
    ${sittings.length > 1 ? `<label class="pick">Look back at <select>${sittings.map((s, i) => `<option value="${i}">${date(s.from)}, ${clock(s.from)}</option>`).reverse().join('')}</select></label>` : ''}
    <p class="sums"></p>
    <div class="deck"><div class="player"><button type="button" class="play">Play</button><input type="range" min="0" max="1000" value="1000" aria-label="Move through time"><output></output></div>
    <p class="now"></p></div>
    <div class="board"><div class="ticks" aria-hidden="true"></div><ol></ol><svg class="notes" aria-hidden="true"></svg></div>
    <ul class="marks"><li><i class="m-work"></i>At work</li><li><i class="m-rest"></i>Open, but resting or waiting for a reply</li><li><i class="m-open"></i>Still working when we last looked</li><li><i class="m-note"></i>A note, with the dot at the agent who got it</li></ul>
    <p class="meta">Tap an agent to see what it did. Last updated ${date(last)}, ${clock(last)}, your time. This page does not update by itself.</p></section>
  <section class="band"><h2>What these times mean</h2><div class="halves"><div><h3>Measured</h3><p>When each agent started, each stretch it was at work, and when notes were sent. These come from the agents' own logs.</p></div>
    <div><h3>Not measured</h3><p>How hard it was thinking. A stretch at work also counts waiting for a computer run, a download or a permission. The time also says nothing about how good the work was. The one-line summaries are written by hand.</p></div></div></section>`;
  const $ = s => main.querySelector(s);
  const board = $('.board'), lanes = $('.board ol'), notes = $('.notes'), slide = $('.player input'), play = $('.play'), out = $('.player output');
  let from, to, end, crew, sent, story, at, chosen = null, playing = false, box;

  const pct = t => (t - from) / (to - from) * 100;
  const worked = (t, till = to) => t.turns.reduce((n, [a, b]) => n + Math.max(0, Math.min(b, to, till) - Math.max(a, from)), 0);
  const busy = (t, when) => t.turns.some(([a, b]) => a <= when && when <= b);
  const link = m => m.page ? `<a href="#${m.page}">${esc(m.label || byId.get(m.page).title)}</a>` : `<a href="${esc(m.link)}">${esc(m.label)}</a>`;

  function about(t) {
    const heard = talk.filter(m => m.to === t.id), told = talk.filter(m => m.from === t.id);
    const say = (list, who) => list.map(m => `<li>${clock(m.at)}, ${who === 'from' ? 'to' : 'from'} <b>${esc(named.get(who === 'from' ? m.to : m.from).title)}</b>: ${esc(m.what)}</li>`).join('');
    return `<p>${esc(t.did)}</p><p class="meta">Started ${clock(ms(t.start))}. At work for ${long(t.turns.reduce((n, [a, b]) => n + b - a, 0))}${t.open ? ' so far' : `, in ${pl(t.turns.length, 'stretch').replace('stretchs', 'stretches')}`}. ${t.state === 'done' ? 'Finished.' : t.open ? 'Still working when we last looked.' : 'Not finished yet.'} Model: ${esc(t.model)}.</p>
      ${t.made?.length ? `<p>Led to: ${t.made.map(link).join(', ')}</p>` : ''}
      ${told.length ? `<h3>Notes it sent</h3><ul>${say(told, 'from')}</ul>` : ''}${heard.length ? `<h3>Notes it got</h3><ul>${say(heard, 'to')}</ul>` : ''}`;
  }

  function open(s) {
    from = s.from; to = end = s.to;
    const room = (to - from) * .015;
    from -= room; to += room;
    crew = all.filter(t => t.turns.some(([a, b]) => b >= from && a <= to));
    sent = talk.filter(m => m.at >= from && m.at <= to);
    chosen = null;
    const edges = crew.flatMap(t => t.turns.flatMap(([a, b]) => [[a, 1], [b, -1]])).sort((x, y) => x[0] - y[0] || x[1] - y[1]);
    let n = 0, most = 0;
    for (const [, d] of edges) most = Math.max(most, n += d);
    $('.sums').innerHTML = `In ${long(s.to - s.from)}, <b>${pl(crew.length, 'agent')}</b> did <b>${long(crew.reduce((k, t) => k + worked(t), 0))}</b> of work${crew.length > 1 ? ' between them' : ''}.${most > 1 ? ` At the busiest moment, <b>${most}</b> worked at once.` : ''}`;
    lanes.innerHTML = crew.map(t => `<li data-id="${t.id}"><button type="button" aria-expanded="false"><span class="who"><b>${esc(t.title)}</b><span>${short(worked(t))}</span></span>
      <span class="track"><span class="ink"><i class="rest" style="left:${pct(t.turns[0][0])}%;width:${pct(t.turns.at(-1)[t.open ? 0 : 1]) - pct(t.turns[0][0])}%"></i>${t.turns.filter(([a, b]) => b >= from && a <= to).map(([a, b], i, l) => `<i class="work${t.open && i === l.length - 1 ? ' going' : ''}" style="left:${pct(a)}%;width:${pct(b) - pct(a)}%"></i>`).join('')}</span><i class="head"></i></span></button><div class="about" hidden></div></li>`).join('');
    story = [
      ...crew.map(t => ({ at: ms(t.start), says: `Started: ${t.title}` })),
      ...crew.filter(t => t.state === 'done').map(t => ({ at: t.turns.at(-1)[1], says: `Finished: ${t.title}` })),
      ...sent.map(m => ({ at: m.at, says: `Note from “${named.get(m.from).title}” to “${named.get(m.to).title}”: ${m.what}` })),
    ].filter(e => e.at >= from && e.at <= to).sort((a, b) => a.at - b.at);
    lay();
    move(to);
  }

  // Curves between lanes need real pixel positions, so they are redrawn whenever the board changes size.
  function lay() {
    if (!board.isConnected || !crew) return;
    const edge = board.getBoundingClientRect(), tracks = new Map([...lanes.children].map(li => [li.dataset.id, li.querySelector('.track').getBoundingClientRect()]));
    const one = tracks.get(crew[0].id);
    box = { left: one.left - edge.left, wide: one.width };
    const tick = [5, 10, 15, 30, 60, 120, 240, 480].map(m => m * 60e3).find(d => (to - from) / d <= Math.max(3, one.width / 95)) || 86400e3;
    let marks = '';
    for (let t = Math.ceil(from / tick) * tick; t < to; t += tick) {
      const x = box.left + pct(t) / 100 * box.wide, half = 36; // half a label. One that would stick out of the screen is left out
      if (edge.left + x > half && edge.left + x + half < document.documentElement.clientWidth) marks += `<span style="left:${x}px">${clock(t)}</span>`;
    }
    $('.ticks').innerHTML = marks;
    notes.setAttribute('viewBox', `0 0 ${edge.width} ${edge.height}`);
    notes.innerHTML = sent.map((m, i) => {
      const a = tracks.get(m.from), b = tracks.get(m.to);
      if (!a || !b) return '';
      const x = box.left + pct(m.at) / 100 * box.wide, y = a.top - edge.top + a.height / 2, z = b.top - edge.top + b.height / 2;
      const bow = Math.min(46, 8 + Math.abs(z - y) * .14) * (x + 50 > edge.width ? -1 : 1);
      return `<g data-i="${i}"><path d="M${x} ${y}C${x + bow} ${y} ${x + bow} ${z} ${x} ${z}"/><circle cx="${x}" cy="${z}" r="2.6"/><circle class="spark" r="4"/></g>`;
    }).join('');
    if (at) paint();
  }

  function paint() {
    const now = Math.min(at, end), done = pct(now), trail = (to - from) * .035;
    board.style.setProperty('--at', `${done}%`);
    crew.forEach((t, i) => {
      const li = lanes.children[i], on = busy(t, now);
      li.classList.toggle('later', ms(t.start) > at);
      li.classList.toggle('on', on);
      li.querySelector('.who span').textContent = ms(t.start) > now ? '' : short(worked(t, now));
      li.classList.toggle('dim', !!chosen && chosen !== t.id && !sent.some(m => [m.from, m.to].includes(chosen) && [m.from, m.to].includes(t.id)));
    });
    for (const g of notes.children) {
      const m = sent[g.dataset.i], age = at - m.at, path = g.firstChild, spark = g.lastChild;
      const mine = chosen && [m.from, m.to].includes(chosen);
      g.style.display = age < 0 || chosen && !mine ? 'none' : '';
      const flying = playing && age >= 0 && age < trail;
      g.classList.toggle('mine', !!mine);
      g.classList.toggle('fresh', flying);
      spark.style.display = flying ? '' : 'none';
      if (flying && path.getTotalLength) {
        const p = path.getPointAtLength(path.getTotalLength() * age / trail);
        spark.setAttribute('cx', p.x); spark.setAttribute('cy', p.y);
      }
    }
    const count = crew.filter(t => busy(t, now)).length;
    out.textContent = `${clock(now)}, ${count} at work`;
    $('.now').textContent = at >= to ? 'Tap an agent, or press play to watch from the start.' : story.filter(e => e.at <= at).at(-1)?.says || '';
  }
  function move(t) {
    at = Math.max(from, Math.min(to, t));
    slide.value = Math.round((at - from) / (to - from) * 1000);
    slide.setAttribute('aria-valuetext', clock(at));
    paint();
  }

  let before = 0;
  const step = now => {
    if (!playing || !board.isConnected) return;
    const next = at + Math.min(100, now - before) * (to - from) / 30e3; // a whole sitting plays in half a minute
    before = now;
    if (next >= to) stop();
    move(next);
    if (playing) requestAnimationFrame(step);
  };
  const stop = () => { playing = false; play.textContent = 'Play'; };
  play.addEventListener('click', () => {
    if (playing) { stop(); paint(); return; }
    playing = true;
    play.textContent = 'Pause';
    if (at >= to) move(from);
    before = performance.now();
    requestAnimationFrame(step);
  });
  slide.addEventListener('input', () => { stop(); move(from + slide.value / 1000 * (to - from)); });
  $('.pick select')?.addEventListener('change', ev => { stop(); open(sittings[ev.target.value]); });
  lanes.addEventListener('click', ev => {
    const button = ev.target.closest('button');
    if (!button) return;
    const li = button.parentElement, shut = chosen === li.dataset.id;
    for (const o of lanes.children) {
      const show = o === li && !shut, info = o.querySelector('.about');
      o.firstChild.setAttribute('aria-expanded', show);
      info.hidden = !show;
      if (show && !info.innerHTML) info.innerHTML = about(named.get(o.dataset.id));
    }
    chosen = shut ? null : li.dataset.id;
    lay();
  });
  if (still.matches) main.querySelector('.flow').classList.add('calm');
  open(sittings.at(-1));
  new ResizeObserver(lay).observe(board);
}
