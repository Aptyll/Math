// Turns the text of a page into HTML: Markdown, plus $math$, [[links]], sections that fold, and dictionary words.
import MarkdownIt from 'markdown-it';
import katex from 'katex';

export const esc = s => String(s).replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);

// byId: every page by name. folds: headings that fold, with a note for each. words: the dictionary.
// hasPicture(src), leadsNowhere(href) and mistake(message) are supplied by pages.mjs.
export function makeRenderer({ byId, folds, words, hasPicture, leadsNowhere, mistake }) {
  const md = new MarkdownIt({ html: false, linkify: true, typographer: false });
  let current; // the page being rendered
  const fail = m => mistake(`${current.file}: ${m}`);

  // $math$ becomes MathML, so the page needs no math fonts or scripts.
  const math = (tex, displayMode) => {
    try { return katex.renderToString(tex, { output: 'mathml', displayMode, throwOnError: true }); }
    catch (err) { fail(`math "${tex.trim()}": ${err.message}`); return ''; }
  };
  // $$ ... $$ on lines of its own.
  md.block.ruler.before('fence', 'math', (state, start, end, silent) => {
    const line = n => state.src.slice(state.bMarks[n] + state.tShift[n], state.eMarks[n]).trim();
    if (!line(start).startsWith('$$')) return false;
    let last = start, text = line(start).slice(2);
    while (!text.endsWith('$$')) {
      if (++last >= end) return false;
      text += `\n${line(last)}`;
    }
    if (!silent) state.push('html_block', '', 0).content = `<div class="scroll">${math(text.slice(0, -2), true)}</div>`;
    state.line = last + 1;
    return true;
  }, { alt: ['paragraph', 'list'] });
  // $ ... $ inside a sentence. "$5 and $6" stays as money. Browsers cannot break a formula over two lines, so one that
  // may be wider than a phone scrolls sideways.
  const shown = html => html.replace(/<annotation.*?<\/annotation>|<[^>]*>/gs, '').replace(/&\w+;/g, ' ').length;
  md.inline.ruler.before('escape', 'math', (state, silent) => {
    const m = state.src.slice(state.pos).match(/^\$(?![\s$])((?:\\.|[^$\\])*?)(?<!\s)\$(?!\d)/);
    if (!m) return false;
    if (!silent) {
      const html = math(m[1], false);
      state.push('html_inline', '', 0).content = shown(html) > 20 ? html.replace('class="katex"', 'class="katex long"') : html;
    }
    state.pos += m[0].length;
    return true;
  });

  // [[page-name]] or [[page-name|words to show]] links to another page.
  md.inline.ruler.before('link', 'wiki', (state, silent) => {
    const m = state.src.slice(state.pos).match(/^\[\[([^\]|\n]+)(?:\|([^\]\n]+))?\]\]/);
    if (!m) return false;
    if (!silent) {
      const target = byId.get(m[1]);
      if (!target) fail(`[[${m[1]}]] does not match any page`);
      else target.back.add(current.id);
      const link = state.push('link_open', 'a', 1);
      link.attrs = [['href', `#${m[1]}`]];
      link.meta = 'page';
      state.push('text', '', 0).content = m[2] || target?.title || m[1];
      state.push('link_close', 'a', -1);
    }
    state.pos += m[0].length;
    return true;
  });
  // Links written any other way.
  md.renderer.rules.link_open = (tokens, i, options, env, self) => {
    const href = tokens[i].attrGet('href');
    if (tokens[i].meta !== 'page' && leadsNowhere(href)) fail(`the link to ${href} leads nowhere. Use [[page-name]] or a full https address`);
    return self.renderToken(tokens, i, options);
  };

  const needPicture = src => {
    if (!hasPicture(src)) fail(`no picture at content/${src}; put it in content/images/ and write images/<name>`);
  };
  const image = md.renderer.rules.image;
  md.renderer.rules.image = (tokens, i, ...rest) => {
    needPicture(tokens[i].attrGet('src'));
    if (!tokens[i].content) fail('a picture has no description, write ![what it shows](images/...)');
    return image(tokens, i, ...rest);
  };
  md.renderer.rules.table_open = () => '<div class="scroll"><table>';
  md.renderer.rules.table_close = () => '</table></div>';

  // Headings named in "folds" (site/shelves.json), or starting with "More:", become sections that open on a click.
  const foldNote = Object.fromEntries(Object.entries(folds).map(([k, v]) => [k.toLowerCase(), v]));
  function fold(tokens) {
    const out = [];
    let open = null;
    const close = () => {
      if (!open) return;
      const inner = md.renderer.render(open.tokens, md.options, {});
      const block = new tokens[0].constructor('html_block', '', 0);
      const note = open.note || (inner.includes('<math') ? 'Has formulas' : '');
      block.content = `<details class="more"><summary><h2>${esc(open.title)}</h2>${note ? `<span>${esc(note)}</span>` : ''}</summary>${inner}</details>`;
      out.push(block);
      open = null;
    };
    for (let i = 0; i < tokens.length; i++) {
      const t = tokens[i];
      if (t.type === 'heading_open' && t.level === 0 && Number(t.tag[1]) <= 2) {
        close();
        const title = tokens[i + 1].content.trim(), more = title.match(/^more:\s*(.+)$/i);
        if (more || Object.hasOwn(foldNote, title.toLowerCase())) {
          open = { title: more ? more[1] : title, note: foldNote[title.toLowerCase()], tokens: [] };
          i += 2;
          continue;
        }
      }
      (open ? open.tokens : out).push(t);
    }
    close();
    return out;
  }

  // Marks the first use of each dictionary word on a page, so readers can tap it.
  const names = words.flatMap((w, i) => w.names.map(n => [n, i])).sort((a, b) => b[0].length - a[0].length);
  const wordAt = new Map(names.map(([n, i]) => [n.toLowerCase(), i]));
  const plain = s => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  const anyWord = new RegExp(`(?<![\\w-])(${names.map(([n]) => plain(n)).join('|')})(s?)(?![\\w-])`, 'gi');
  function markWords(tokens, skip) {
    if (!names.length) return;
    const left = new Set(words.map((_, i) => i).filter(i => !skip(words[i])));
    tokens.forEach((t, k) => {
      if (t.type !== 'inline' || tokens[k - 1]?.type === 'heading_open') return;
      let inLink = 0;
      t.children = t.children.flatMap(c => {
        if (c.type === 'link_open') inLink++;
        if (c.type === 'link_close') inLink--;
        if (c.type !== 'text' || inLink) return [c];
        const out = [];
        const add = (type, content) => { const n = new c.constructor(type, '', 0); n.content = content; out.push(n); };
        let from = 0;
        for (const m of c.content.matchAll(anyWord)) {
          const i = wordAt.get(m[1].toLowerCase());
          if (!left.delete(i)) continue;
          add('text', c.content.slice(from, m.index));
          add('html_inline', `<button type="button" class="word" data-w="${i}">${esc(m[0])}</button>`);
          from = m.index + m[0].length;
        }
        if (!out.length) return [c];
        add('text', c.content.slice(from));
        return out;
      });
    });
  }

  return {
    // A whole page. skipWord(word) says which dictionary words to leave alone on it.
    page(entry, skipWord) {
      current = entry;
      if (entry.image) needPicture(entry.image);
      try {
        const tokens = md.parse(entry.body, {});
        markWords(tokens, skipWord);
        return md.renderer.render(fold(tokens), md.options, {});
      } catch (err) { fail(err.message); return ''; }
    },
    // One line of text that belongs to a page.
    line(text, entry) {
      current = entry;
      return md.renderInline(text);
    },
  };
}
