// Motion layer: pure maths (unit-tested with `node --test test/`) and, later, the DOM wiring.
(function () {
  const clamp = (v, lo, hi) => Math.min(hi, Math.max(lo, v));

  // Degrees for a pointer at normalised (px, py) in [-1, 1] over an element.
  function tilt(px, py, max = 6) {
    return { rx: -clamp(py, -1, 1) * max, ry: clamp(px, -1, 1) * max };
  }

  // Scroll progress, 0 to 1.
  function dive(scrollY, scrollable) {
    return scrollable > 0 ? clamp(scrollY / scrollable, 0, 1) : 0;
  }

  // Pointer position inside a box as percentages (0 to 100), for the light that follows it.
  function spot(clientX, clientY, box) {
    if (!box.width || !box.height) return { x: 50, y: 50 };
    return {
      x: clamp(((clientX - box.left) / box.width) * 100, 0, 100),
      y: clamp(((clientY - box.top) / box.height) * 100, 0, 100),
    };
  }

  // Index of the section being read: the last heading at or above `line`; the last one at the page end; -1 above them all.
  function current(tops, line, atEnd) {
    if (atEnd) return tops.length - 1;
    let found = -1;
    tops.forEach((top, i) => { if (top <= line) found = i; });
    return found;
  }

  // ---- DOM layer: runs only in a browser; only enhanceNav and the medal also run under reduced motion ----

  // Marks the nav link of the section being read, and keeps it visible in the narrow scrolling row.
  function enhanceNav(doc) {
    const nav = doc.querySelector('.links');
    if (!nav) return;
    const links = [...nav.querySelectorAll('a')];
    const heads = links.map((a) => doc.getElementById(a.hash.slice(1)));
    if (heads.some((h) => !h)) return;
    const root = doc.documentElement;
    let active = -1, queued = false;
    function update() {
      queued = false;
      const atEnd = window.scrollY > 0 && window.scrollY + window.innerHeight >= root.scrollHeight - 2;
      const next = current(heads.map((h) => h.getBoundingClientRect().top), 140, atEnd);
      if (next === active) return;
      links[active]?.removeAttribute('aria-current');
      active = next;
      const a = links[active];
      if (!a) { nav.scrollLeft = 0; return; }
      a.setAttribute('aria-current', 'location');
      const box = nav.getBoundingClientRect(), r = a.getBoundingClientRect();
      nav.scrollLeft += r.left - box.left - (box.width - r.width) / 2;
    }
    window.addEventListener('scroll', () => { if (!queued) { queued = true; requestAnimationFrame(update); } }, { passive: true });
    window.addEventListener('resize', update);
    update();
  }


  // The portrait tilts under the pointer.
  function enhancePortrait(doc) {
    const portrait = doc.querySelector('.portrait');
    if (!portrait) return;
    portrait.addEventListener('pointermove', (e) => {
      const r = portrait.getBoundingClientRect();
      const t = tilt(((e.clientX - r.left) / r.width) * 2 - 1, ((e.clientY - r.top) / r.height) * 2 - 1);
      portrait.style.setProperty('--rx', t.rx.toFixed(2) + 'deg');
      portrait.style.setProperty('--ryt', t.ry.toFixed(2) + 'deg');
    });
    portrait.addEventListener('pointerleave', () => {
      portrait.style.removeProperty('--rx');
      portrait.style.removeProperty('--ryt');
    });
  }

  // Sets --lx/--ly (percent) on `el` from a pointer event, for the CSS light.
  function light(el, e) {
    const p = spot(e.clientX, e.clientY, el.getBoundingClientRect());
    el.style.setProperty('--lx', p.x.toFixed(1) + '%');
    el.style.setProperty('--ly', p.y.toFixed(1) + '%');
  }

  // Cards, chips and hobby tiles: the light follows the pointer (CSS shows it only on hover).
  function enhanceCards(doc) {
    for (const card of doc.querySelectorAll('.card, .chip, .tile')) card.addEventListener('pointermove', (e) => light(card, e));
  }

  // The backlight follows the pointer across the page (fixed layer under the content).
  function enhanceBacklight(doc) {
    const layer = doc.querySelector('.backlight');
    if (!layer) return;
    const root = doc.documentElement;
    let x = 0, y = 0, queued = false;
    function paint() { queued = false; root.style.setProperty('--px', x + 'px'); root.style.setProperty('--py', y + 'px'); }
    doc.addEventListener('pointermove', (e) => {
      x = e.clientX; y = e.clientY;
      layer.classList.add('on');
      if (!queued) { queued = true; requestAnimationFrame(paint); }
    }, { passive: true });
    root.addEventListener('pointerleave', () => layer.classList.remove('on'));
  }

  // The portrait is a medal: click or Enter turns it over. Works under reduced motion too (the CSS then swaps without turning).
  // With `hint`, it turns over once by itself at the start and back, so the visitor sees it can be done. Hovering does not
  // stop the hint; the first click does.
  function enhanceMedal(doc, hint) {
    const medal = doc.querySelector('.medal');
    if (!medal) return;
    const box = medal.parentElement;
    const timers = [];
    medal.addEventListener('click', () => {
      timers.forEach(clearTimeout);
      const flipped = box.classList.toggle('flipped');
      medal.setAttribute('aria-pressed', String(flipped));
    });
    if (hint) {
      timers.push(setTimeout(() => box.classList.add('flipped'), 500));
      timers.push(setTimeout(() => box.classList.remove('flipped'), 1500));
    }
  }

  function enhanceScroll(doc) {
    const root = doc.documentElement;
    let queued = false;
    function update() {
      queued = false;
      root.style.setProperty('--dive', dive(window.scrollY, root.scrollHeight - window.innerHeight).toFixed(3));
    }
    window.addEventListener('scroll', () => { if (!queued) { queued = true; requestAnimationFrame(update); } }, { passive: true });
    window.addEventListener('resize', update);
    update();

    // Fade up once, and only what starts below the fold: nothing already on screen is hidden.
    const below = [...doc.querySelectorAll('.content > h2, .block')].filter((el) => el.getBoundingClientRect().top > window.innerHeight);
    if (!('IntersectionObserver' in window)) return;
    const io = new IntersectionObserver((entries) => {
      for (const e of entries) if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); }
    }, { rootMargin: '0px 0px -8% 0px' });
    for (const el of below) { el.classList.add('pre'); io.observe(el); }
  }

  if (typeof document !== 'undefined' && typeof matchMedia === 'function') {
    const calm = matchMedia('(prefers-reduced-motion: no-preference)').matches;
    const fine = matchMedia('(hover: hover) and (pointer: fine)').matches;
    enhanceMedal(document, calm);
    enhanceNav(document);
    if (calm) { enhanceScroll(document); }
    if (calm && fine) { enhancePortrait(document); enhanceCards(document); enhanceBacklight(document); }
  }

  if (typeof module !== 'undefined') module.exports = { tilt, dive, spot, current };
})();
