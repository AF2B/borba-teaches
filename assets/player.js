'use strict';
{
// ---- Reading time of a step, in seconds ----
const BASE_SECONDS = 2, SECONDS_PER_WORD = .3, LONGEST_SECONDS = 9;
// ---- Each step: first phase, second phase, then a pause to read ----
const PHASE_ENDS = [.38, .76];
const LONGEST_FRAME = .1;

const words = document.body.dataset;
const quiet = matchMedia('(prefers-reduced-motion: reduce)').matches;
let playing = !quiet, players = [], last = 0;

const smooth = v => v * v * (3 - 2 * v);
const LETTER = 12, SMALLEST_TAG = 40, TAG_MARGIN = 20;
// The same rule as tagWidth in scene.clj, which checks the drawings.
const tagWidth = text => Math.max(SMALLEST_TAG, [...text].length * LETTER + TAG_MARGIN);

const makePlayer = svg => {
  const steps = JSON.parse(svg.dataset.steps);
  const lab = svg.closest('.lab');
  const buttons = [...lab.querySelectorAll('.steps button')];
  const nodes = new Map([...svg.querySelectorAll('[data-id]')].map(node => [node.dataset.id, node]));
  const textOf = node => node.querySelector('.plate text') || node.querySelector('text');
  const toneOf = node => node.getAttribute('class').split(' ')[1];
  const initial = new Map([...nodes].map(([id, node]) => [id, {
    x: +node.dataset.x, y: +node.dataset.y, on: node.style.opacity !== '0',
    text: textOf(node)?.textContent ?? '', tone: toneOf(node),
  }]));

  const alongPipe = (action, share) => {
    const line = nodes.get(action.pipe).querySelector('path');
    const at = line.getPointAtLength(line.getTotalLength() * (action.back ? 1 - share : share));
    return { x: at.x, y: at.y };
  };
  // The state while a phase runs; share goes from 0 to 1.
  const during = (before, actions, share) => {
    const state = new Map([...before].map(([id, one]) => [id, { ...one }]));
    for (const action of actions) {
      const one = state.get(action.on);
      if ('show' in action) one.on = action.show;
      if ('text' in action) one.text = action.text;
      if ('tone' in action) one.tone = action.tone;
      if ('to' in action) { one.x += (action.to[0] - one.x) * share; one.y += (action.to[1] - one.y) * share; }
      if ('pipe' in action) { Object.assign(one, alongPipe(action, share)); one.on = action.stays || share < 1; }
    }
    return state;
  };
  const starts = [];
  let state = initial;
  for (const step of steps) {
    const middle = during(state, step.phases[0], 1), end = during(middle, step.phases[1], 1);
    starts.push([state, middle, end]);
    state = end;
  }

  const paint = current => {
    for (const [id, node] of nodes) {
      const one = current.get(id), kind = node.getAttribute('class').split(' ')[0];
      node.style.opacity = +one.on;
      node.setAttribute('class', `${kind} ${one.tone}`);
      if (kind === 'pipe' || kind === 'arrow') continue;
      node.setAttribute('transform', `translate(${one.x} ${one.y})`);
      const text = textOf(node);
      if (text.textContent !== one.text) text.textContent = one.text;
      if (kind !== 'tag' && kind !== 'cube') continue;
      const box = node.querySelector('rect'), width = tagWidth(one.text);
      box.setAttribute('width', width); box.setAttribute('x', -width / 2);
      if (kind === 'cube') node.querySelector('.plate').style.opacity = +(one.text !== '');
    }
  };
  const seconds = steps.map(step => Math.min(LONGEST_SECONDS, BASE_SECONDS + step.words * SECONDS_PER_WORD));
  const player = { visible: false, step: 0, at: 0 };
  player.draw = () => {
    const [before, middle, end] = starts[player.step], phases = steps[player.step].phases, [one, two] = PHASE_ENDS;
    paint(player.at < one ? during(before, phases[0], smooth(player.at / one))
      : player.at < two ? during(middle, phases[1], smooth((player.at - one) / (two - one))) : end);
    buttons.forEach((button, i) => i === player.step ? button.setAttribute('aria-current', 'step') : button.removeAttribute('aria-current'));
  };
  player.advance = elapsed => {
    player.at += elapsed / seconds[player.step];
    if (player.at >= 1) { player.at = 0; player.step = (player.step + 1) % steps.length; }
    player.draw();
  };
  player.show = step => { player.step = step; player.at = playing ? 0 : 1; player.draw(); };
  buttons.forEach((button, i) => button.addEventListener('click', () => player.show(i)));
  lab.querySelector('.toggle').addEventListener('click', () => setPlaying(!playing));
  player.svg = svg;
  player.steps = steps.length;
  player.show(0);
  return player;
};

const frame = now => {
  if (!playing) return;
  const elapsed = Math.min(LONGEST_FRAME, (now - last) / 1000);
  last = now;
  for (const player of players) if (player.visible) player.advance(elapsed);
  requestAnimationFrame(frame);
};
const labelToggles = () => document.querySelectorAll('.toggle').forEach(button => { button.textContent = playing ? words.pause : words.play; });
const setPlaying = on => {
  const started = on && !playing;
  playing = on;
  labelToggles();
  if (started) { last = performance.now(); requestAnimationFrame(frame); }
};

// A drawing only runs while the reader can see it, so it starts at its first step.
const watcher = new IntersectionObserver(entries => {
  for (const entry of entries) {
    const player = players.find(one => one.svg === entry.target);
    if (player) player.visible = entry.isIntersecting;
  }
}, { threshold: .4 });

const COPY_MESSAGE_MS = 2500;
const copy = async (button, source) => {
  const before = button.textContent;
  try { await navigator.clipboard.writeText(source.textContent); button.textContent = words.copied; }
  catch { getSelection().selectAllChildren(source); button.textContent = words.selected; }
  setTimeout(() => { button.textContent = before; }, COPY_MESSAGE_MS);
};

// ---- Pages: the address after # names a page, or a part of one ----
const view = document.getElementById('view'), siteTitle = document.title;
// The other language has the same pages, under the same names.
const otherLanguage = document.querySelector('.language'), otherAddress = otherLanguage.getAttribute('href');
let shown = '';
const open = () => {
  const wanted = location.hash.slice(1) || 'home';
  const named = `[id="${CSS.escape(wanted)}"]`, pages = [...document.querySelectorAll('template')];
  // An address may also name a part of a page, such as zig-next.
  const page = pages.find(one => one.id === wanted) || pages.find(one => one.content.querySelector(named));
  const id = page?.id ?? 'home';
  if (id !== shown) {
    shown = id;
    watcher.disconnect();
    view.replaceChildren((page || document.querySelector('template[id="home"]')).content.cloneNode(true));
    players = [...view.querySelectorAll('svg[data-steps]')].map(makePlayer);
    players.forEach(player => watcher.observe(player.svg));
    view.querySelectorAll('.copy').forEach(button => button.addEventListener('click', () => copy(button, view.querySelector('.source'))));
    labelToggles();
    document.title = page?.dataset.title ? `${page.dataset.title} | ${siteTitle}` : siteTitle;
  }
  otherLanguage.href = otherAddress + (id === 'home' ? '' : `#${wanted}`);
  const part = id === wanted ? null : view.querySelector(named);
  if (part) part.scrollIntoView(); else scrollTo(0, 0);
};
addEventListener('hashchange', open);
open();
if (playing) { last = performance.now(); requestAnimationFrame(frame); }
}
