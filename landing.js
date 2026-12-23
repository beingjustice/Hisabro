const root = document.documentElement;
const $ = (selector, from = document) => from.querySelector(selector);
const $$ = (selector, from = document) => [...from.querySelectorAll(selector)];

function setLanguage(language) {
  root.lang = language;
  for (const s of $$('.screen')) {
    s.src = s.getAttribute('src').replace(/(en|bn)-/, `${language}-`);
  }
  for (const b of $$('[data-set]')) {
    b.setAttribute('aria-pressed', b.dataset.set === language);
  }
  $('[data-bn-hash]').hash = language === 'bn' ? 'bn' : '';
  dispatchEvent(new Event('languagechange'));
}
for (const b of $$('[data-set]')) {
  b.addEventListener('click', () => setLanguage(b.dataset.set));
}

for (const b of $$('.button')) {
  b.addEventListener('click', () => {
    b.classList.add('is-going');
    setTimeout(() => b.classList.remove('is-going'), 3500);
  });
}

const clamp = (x, low = 0, high = 1) => Math.min(high, Math.max(low, x));
const ease = (x) => x * x * (3 - 2 * x);
const mix = (a, b, t) => a + (b - a) * t;
const make = (name, parent) => {
  const e = document.createElement('div');
  e.className = name;
  parent.append(e);
  return e;
};

// Cards on the screens as [x, y, width, height] in the app's own pixels, and
// where each one floats to: [right, down, forward, turn].
const cards = {
  home: [],
  given: [[[16, 56, 328, 118], [-46, -8, 130, -3]], [[16, 564, 328, 72], [40, 6, 90, 2]]],
  bazar: [
    [[16, 108, 328, 72], [-64, -26, 70, -3]],
    [[16, 181, 328, 72], [-22, -8, 110, -1]],
    [[16, 254, 328, 72], [22, 10, 150, 1]],
    [[16, 327, 328, 72], [64, 28, 190, 3]],
  ],
  left: [[[16, 56, 328, 118], [34, -14, 90, 2]], [[16, 182, 328, 72], [-52, 20, 170, -3]]],
  returned: [[[16, 234, 160, 78], [-58, -6, 170, -5]], [[184, 234, 160, 78], [58, -6, 170, 5]]],
  personal: [[[16, 56, 328, 118], [-46, -10, 150, -3]], [[16, 484, 328, 72], [46, 0, 100, 2]]],
  report: [[[16, 201, 328, 240], [-30, -8, 110, -2]], [[16, 449, 328, 217], [34, 14, 170, 2]]],
};

// What the money went on: bazar rows around the phone in the opening view, as
// [row's top, right, down, forward, turn], from the middle of the phone.
const bought = [
  [108, -250, -232, 90, -7],
  [181, 236, -240, 150, 6],
  [254, -218, -84, 190, 4],
  [327, 160, -112, 60, -5],
];

// Bangla letters are taller, so a few cards sit lower there.
const lower = {
  home: { 64: [64, 212], 397: [403], 470: [476], 606: [612] },
  personal: { 484: [487] },
  report: { 201: [203, 242], 449: [453] },
};
/// Puts [element] over a card, and moves it when the language changes.
function place(element, name, [x, top, w, tall], isPiece = false) {
  const put = () => {
    const [y, h = tall] = (root.lang === 'bn' && lower[name]?.[top]) || [top];
    Object.assign(element.style, { left: `${x}em`, top: `${y}em`, width: `${w}em`, height: `${h}em` });
    if (!isPiece) return;
    element.style.backgroundImage = `url(img/${root.lang}-${name}.webp)`;
    element.style.backgroundPosition = `${-x}em ${-y}em`;
  };
  // The balance card at the top is rounder than the others.
  if (top < 100 && tall > 100) element.style.borderRadius = '26em';
  put();
  addEventListener('languagechange', put);
  return element;
}

const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
// A phone held sideways is too low for the moving page.
if (!still && innerHeight >= 480) start();
if (location.hash === '#bn' || navigator.language.startsWith('bn')) setLanguage('bn');

function buildPhone(parent) {
  const phone = make('phone', parent);
  for (let i = 0; i < 6; i++) {
    make('edge', phone).style.transform = `translateZ(${i * 4 - 24}em)`;
  }
  const face = make('face', phone);
  return { phone, face };
}

/// Wraps each word of a heading, so it can rise from behind an edge.
function splitWords(heading) {
  for (const side of heading.children) {
    const words = side.textContent.split(' ');
    side.textContent = '';
    words.forEach((word, i) => {
      const box = document.createElement('span');
      const inner = document.createElement('span');
      box.className = 'w';
      inner.textContent = word;
      box.append(inner);
      side.append(...(i ? [' ', box] : [box]));
    });
  }
}

function start() {
  root.classList.add('live');
  const narrow = matchMedia('(max-width: 900px)');
  let width, height, unit;

  // The story: one phone, a screen for each chapter.
  const story = $('.story');
  const chapters = [...story.children];
  const last = chapters.length - 1;
  const stage = document.createElement('div');
  stage.className = 'stage';
  const count = make('count', stage);
  count.ariaHidden = 'true';
  const { phone, face } = buildPhone(stage);
  const screens = chapters.map((c) => $('.screen', c));
  for (const s of screens) s.loading = 'eager';
  face.append(...screens);
  const floats = chapters.flatMap((c, chapter) =>
    cards[c.dataset.screen].map(([box, to], order) => {
      const hole = make('hole', face);
      place(hole, c.dataset.screen, box);
      const piece = place(make('piece', phone), c.dataset.screen, box, true);
      return { chapter, order, to, hole, piece };
    }));
  const glare = make('glare', face);
  const goods = bought.map(([top, ...to]) => ({ top, to, piece: place(make('piece', phone), 'bazar', [16, top, 328, 72], true) }));
  stage.append(...chapters);
  story.append(stage);
  const words = chapters.map((c) => {
    const heading = $('h1,h2', c);
    splitWords(heading);
    return { box: $('.words', c), heading, rest: [...$('.words', c).children].slice(1), lines: [] };
  });

  // How the phone stands in each chapter: right and down as parts of the
  // stage, size, and turns in degrees.
  const wide = [
    [0, 0.27, 1.02, 12, 0, 0],
    [0.235, 0, 1, 6, -26, 3],
    [0.225, 0, 1, 10, 24, -3],
    [0.235, 0, 1, 4, -24, 2],
    [0.225, 0, 1, 12, 20, -2],
    [0.235, 0, 1, 6, -28, 3],
    [0.225, 0, 1, 4, 16, 0],
  ];
  const small = wide.map(([, , , rx, ry, rz], i) =>
    i === 0 ? [0, 0.55, 0.94, 14, 0, 0] : [0, 0.2, 0.86, rx, ry * 0.75, rz]);
  // Money left in the space, chapter by chapter.
  const money = [2000, 2000, 500, 500, 0, 0, 0];
  let shownCount = '';
  let countHeight = 0;
  const look = [0, 0];
  const digits = (n) => '৳' + n.toLocaleString(root.lang === 'bn' ? 'bn-BD' : 'en-US');

  function drawStory(at, intro) {
    const i = Math.min(last - 1, Math.floor(at));
    const step = ease(clamp((at - i - 0.18) / 0.64));
    const poses = narrow.matches ? small : wide;
    const pose = poses[i].map((v, k) => mix(v, poses[i + 1][k], step));
    let [x, y, size, rx, ry, rz] = pose;
    const wait = 1 - ease(intro);
    y += wait * 0.35;
    rx += wait * 50;
    // Up to the first scroll it turns towards the pointer.
    const opening = clamp(1 - at * 2);
    ry += look[0] * 16 * opening;
    rx -= look[1] * 9 * opening;
    // It never stands quite still, so the depth stays visible.
    ry += (at - Math.round(at)) * 10;
    phone.style.transform =
      `translate3d(${x * width}px,${y * height}px,0) rotateX(${rx}deg) rotateY(${ry}deg) rotateZ(${rz}deg) scale(${size})`;
    glare.style.transform = `translateX(${ry * 1.6 + rx}%)`;

    screens.forEach((s, n) => {
      const enter = n === 0 ? 1 : ease(clamp((at - n + 0.68) / 0.36));
      const leave = ease(clamp((at - n - 0.32) / 0.36));
      s.style.transform = `translateY(${(1 - enter) * 100 - leave * 22}%)`;
      s.style.visibility = enter === 0 || leave === 1 ? 'hidden' : '';
    });
    for (const { chapter, order, to, hole, piece } of floats) {
      const away = Math.abs(at - chapter);
      let up = ease(clamp(1 - (away - 0.1 + order * 0.015) / 0.2));
      if (chapter === 0) up *= ease(clamp(intro * 2 - 1));
      const isUp = up > 0;
      piece.style.visibility = hole.style.visibility = isUp ? '' : 'hidden';
      if (!isUp) continue;
      const near = narrow.matches ? 0.55 : 1;
      piece.style.setProperty('--up', up);
      piece.style.transform =
        `translate3d(${to[0] * up * near}em,${to[1] * up}em,${1 + to[2] * up * near}em) rotateZ(${to[3] * up}deg)`;
      hole.style.opacity = up;
    }

    // The bazar comes out of the phone, and flies past when the story starts.
    const gone = ease(clamp((at - 0.08) / 0.4));
    goods.forEach(({ top, to, piece }, n) => {
      const out = ease(clamp(intro * 2.4 - 1 - n * 0.13));
      const isShown = out > 0 && gone < 1;
      piece.style.visibility = isShown ? '' : 'hidden';
      if (!isShown) return;
      const near = narrow.matches ? 0.5 : 1;
      const far = 1 + gone * 1.6;
      const lift = narrow.matches ? -70 : 0;
      piece.style.setProperty('--up', out * 0.8);
      piece.style.opacity = clamp((1 - gone) * 1.6) * clamp(out * 4);
      piece.style.transform =
        `translate3d(${to[0] * out * near * far}em,${mix(0, to[1] + lift + 364 - top, out) - gone * 120}em,${4 + to[2] * out * near + gone * 300}em) rotateZ(${to[3] * out * far}deg) scale(${mix(1, 0.74, out)})`;
    });

    words.forEach((w, n) => {
      const offset = at - n;
      const come = n === 0 ? intro : clamp((offset + 0.5) / 0.36);
      const go = ease(clamp((offset - 0.16) / 0.2));
      const isShown = come > 0 && go < 1;
      w.box.style.visibility = isShown ? '' : 'hidden';
      if (!isShown) return;
      w.box.style.opacity = 1 - go;
      w.box.style.transform = `translateY(${go * -70}px)`;
      for (const [inner, line] of w.lines) {
        const t = ease(clamp(come * 1.9 - line * 0.28));
        inner.style.transform = `translateY(${(1 - t) * 115}%) rotate(${(1 - t) * 5}deg)`;
      }
      const t = ease(clamp(come * 2 - 1));
      for (const r of w.rest) {
        r.style.opacity = t;
        r.style.transform = `translateY(${(1 - t) * 24}px)`;
      }
    });

    const amount = Math.round(mix(money[i], money[i + 1], ease(clamp((at - i - 0.25) / 0.55))) * (1 - (1 - intro) ** 4));
    const text = digits(amount);
    if (text !== shownCount) count.textContent = shownCount = text;
    // It opens as the biggest thing on the page, then sinks behind the story.
    const sunk = ease(clamp((at - 0.1) / 0.75));
    count.style.opacity = mix(1, 0.13, clamp(sunk * 1.5)) * clamp((4.55 - at) / 0.35);
    count.style.transform =
      `translate(-50%,${mix(narrow.matches ? 6 : height * 0.015, height - countHeight * 0.76, sunk)}px)`;
  }

  // The other tools pass by in a half circle.
  const tools = $('.tools');
  const items = $$('.tool', tools).map((e) => ({ screen: $('.screen', e), text: $('div', e) }));
  function drawTools(p) {
    const at = clamp((p - 0.06) / 0.88) * (items.length - 1);
    const near = Math.round(at);
    // Rests at each one for a moment.
    const f = at - near;
    const eased = near + Math.sign(f) * 0.5 * ease(clamp(Math.abs(f) * 2)) ;
    const gap = Math.min(width * (narrow.matches ? 0.62 : 0.24), 330);
    items.forEach(({ screen, text }, n) => {
      const d = n - eased;
      const side = clamp(d, -1, 1);
      const far = Math.abs(d);
      screen.style.transform =
        `translate(-50%,0) translate3d(${d * gap}px,${far * far * 14}px,${-far * 190}px) rotateY(${-side * 42}deg) rotateZ(${side * 2}deg)`;
      screen.style.opacity = clamp(2.9 - far);
      screen.style.zIndex = 10 - Math.round(far * 2);
      const shown = clamp(1 - far * 2.6);
      text.style.opacity = shown;
      text.style.visibility = shown ? '' : 'hidden';
      text.style.transform = `translateX(${d * 90}px)`;
    });
  }

  // The accounts fly from the old phone, through Drive, to the new one.
  const move = $('.move');
  const runway = document.createElement('div');
  runway.className = 'runway';
  const pin = $('.pin', move);
  pin.before(runway);
  runway.append(pin);
  const flight = $('.flight', move);
  const oldPhone = buildPhone(flight);
  const newPhone = buildPhone(flight);
  const homes = [oldPhone, newPhone].map(({ face }) => {
    const s = document.createElement('img');
    s.className = 'screen';
    s.src = 'img/en-home.webp';
    s.alt = '';
    s.loading = 'lazy';
    face.append(s);
    return s;
  });
  const cloud = make('cloud', flight);
  cloud.innerHTML = '<svg viewBox="0 0 120 80" fill="none" stroke="currentColor" stroke-width="4" stroke-linejoin="round"><path d="M32 72a24 24 0 0 1-3-47.800A34 34 0 0 1 94 34a19.500 19.500 0 0 1-3 38z"/></svg><span lang="en">Your Google Drive</span><span lang="bn">আপনার Google Drive</span>';
  const flying = [[16, 64, 328, 207], [16, 397, 328, 72], [16, 470, 328, 72], [16, 606, 160, 78], [184, 606, 160, 78]]
    .map((box) => {
      const holder = make('phone', flight);
      const hole = place(make('hole', oldPhone.face), 'home', box);
      const piece = place(make('piece', holder), 'home', box, true);
      piece.style.setProperty('--up', 0.5);
      return { holder, hole };
    });
  function drawMove(p) {
    const size = narrow.matches ? 0.5 : 0.8;
    const side = width * (narrow.matches ? 0.27 : 0.29);
    const down = height * (narrow.matches ? 0.1 : 0.09);
    const lost = ease(clamp((p - 0.5) / 0.4));
    const found = ease(clamp(p / 0.28));
    const oldTurn = 22;
    const newTurn = -22;
    oldPhone.phone.style.transform =
      `translate3d(${-side}px,${down + lost * height * 0.85}px,${-lost * 300}px) rotateY(${oldTurn}deg) rotateZ(${-lost * 38}deg) scale(${size})`;
    newPhone.phone.style.transform =
      `translate3d(${side}px,${down + (1 - found) * height}px,0) rotateY(${newTurn}deg) rotateZ(${(1 - found) * 24}deg) scale(${size})`;
    homes[1].style.opacity = ease(clamp((p - 0.84) / 0.1));
    flying.forEach(({ holder, hole }, n) => {
      const t = clamp((p - 0.2 - n * 0.055) / 0.42);
      const e = ease(t);
      hole.style.opacity = clamp(t * 12);
      const middle = Math.sin(Math.PI * e);
      holder.style.visibility = t > 0 && p < 0.96 ? '' : 'hidden';
      holder.style.transform =
        `translate3d(${mix(-side, side, e)}px,${down - middle * height * 0.13}px,${2 + middle * 160}px) rotateY(${mix(oldTurn, newTurn, e)}deg) rotateZ(${middle * (n % 2 ? 7 : -7)}deg) scale(${size * (1 - middle * 0.55)})`;
    });
    const seen = ease(clamp((p - 0.1) / 0.15));
    const beat = Math.sin(clamp((p - 0.25) / 0.55) * Math.PI);
    cloud.style.opacity = seen;
    cloud.style.transform =
      `translate(-50%,-50%) translateY(${narrow.matches ? -height * 0.27 : -height * 0.02}px) scale(${mix(0.8, 1, seen) + beat * 0.12})`;
  }

  const install = $('.install');
  const mark = $('.mark');
  const steps = $$('li', install);
  function drawInstall(p) {
    const t = ease(clamp(p * 1.5));
    mark.style.transform = `translateY(${(1 - t) * 80}px) rotateX(${(1 - t) * 64}deg) rotateZ(${(1 - t) * -24}deg) scale(${mix(0.55, 1, t)})`;
    steps.forEach((s, n) => {
      const on = ease(clamp(p * 4 - 1 - n * 0.7));
      s.style.opacity = mix(0.22, 1, on);
      s.style.transform = `translateX(${(1 - on) * 28}px)`;
    });
  }

  const footer = $('footer');
  const letters = [...$('.wordmark').children];
  function drawFooter(p) {
    letters.forEach((l, n) => {
      const t = ease(clamp(p * 2 - 0.55 - n * 0.075));
      l.style.transform = `translateY(${(1 - t) * 100}%)`;
    });
  }

  // Each part follows the scroll with a little weight.
  const parts = [
    { box: story, length: () => story.offsetHeight - stage.offsetHeight, from: () => bar, draw: (p) => drawStory(p * last, intro) },
    { box: tools, length: () => tools.offsetHeight - height, from: () => bar, draw: drawTools },
    { box: runway, length: () => runway.offsetHeight - height, from: () => bar, draw: drawMove },
    { box: install, length: () => Math.min(install.offsetHeight, innerHeight * 0.8), from: () => innerHeight, draw: drawInstall },
    { box: footer, length: () => footer.offsetHeight, from: () => innerHeight, draw: drawFooter },
  ];
  const sections = [story, tools, move, install, footer].map((box) => ({ box }));
  const bar = 64;
  let intro = 0;
  let introAt = 0;
  let frame = 0;
  let before = 0;
  const aim = [0, 0];

  function measure() {
    width = stage.clientWidth;
    height = stage.offsetHeight;
    countHeight = count.offsetHeight;
    unit = (narrow.matches ? Math.min(height * 0.82, width * 1.75) : Math.min(height * 0.86, 820)) / 800;
    for (const e of [phone, oldPhone.phone, newPhone.phone, ...flying.map((f) => f.holder)]) {
      e.style.fontSize = `${unit}px`;
    }
    for (const s of homes) s.src = `img/${root.lang}-home.webp`;
    for (const w of words) {
      let top = null;
      let line = -1;
      w.lines = $$(`:scope > [lang=${root.lang}] .w`, w.heading).map((box) => {
        if (box.offsetTop !== top) {
          top = box.offsetTop;
          line++;
        }
        return [box.firstChild, line];
      });
    }
    for (const s of sections) s.end = s.box.getBoundingClientRect().bottom + scrollY;
    for (const part of parts) {
      part.top = part.box.getBoundingClientRect().top + scrollY - part.from();
      part.size = Math.max(1, part.length());
      part.drawn = null;
    }
    wake();
  }

  let tone = '';
  function setTone() {
    const at = scrollY + innerHeight * 0.55;
    const section = sections.find((s) => at < s.end) ?? sections.at(-1);
    const next = section.box === story
      ? chapters[Math.round(parts[0].now * last)].dataset.tone
      : section.box.dataset.tone;
    if (next !== tone) root.dataset.tone = tone = next;
  }

  function tick(time) {
    frame = 0;
    const passed = Math.min(64, time - before || 16);
    before = time;
    let isMoving = false;
    if (intro < 1) {
      introAt ||= time;
      intro = clamp((time - introAt) / 2400);
      parts[0].drawn = null;
      isMoving = true;
    }
    if (parts[0].now * last < 0.5 && look.some((v, k) => Math.abs(aim[k] - v) > 0.002)) {
      look.forEach((v, k) => { look[k] += (aim[k] - v) * (1 - Math.exp(-passed / 160)); });
      parts[0].drawn = null;
      isMoving = true;
    }
    for (const part of parts) {
      const goal = clamp((scrollY - part.top) / part.size);
      part.now ??= goal;
      part.now += (goal - part.now) * (1 - Math.exp(-passed / 90));
      if (Math.abs(goal - part.now) < 0.0002) part.now = goal;
      else isMoving = true;
      if (part.now === part.drawn) continue;
      part.drawn = part.now;
      part.draw(part.now);
    }
    setTone();
    if (isMoving) wake();
    else before = 0;
  }
  function wake() {
    frame ||= requestAnimationFrame(tick);
  }

  addEventListener('scroll', wake, { passive: true });
  if (matchMedia('(hover: hover)').matches) {
    stage.addEventListener('pointermove', (e) => {
      if (scrollY > innerHeight) return;
      aim[0] = e.clientX / width - 0.5;
      aim[1] = e.clientY / height - 0.5;
      wake();
    });
  }
  addEventListener('resize', measure);
  addEventListener('languagechange', measure);
  document.fonts.ready.then(measure);
  measure();
}
