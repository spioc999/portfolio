// Motion layer: pure maths (unit-tested with `node --test test/`) and, later, the DOM wiring.
(function () {
  const clamp = (v, lo, hi) => Math.min(hi, Math.max(lo, v));

  // Offset and scale of a letter whose centre is (dx, dy) px from the cursor.
  function ripple(dx, dy, radius) {
    const d = Math.hypot(dx, dy);
    if (d >= radius) return { y: 0, s: 1 };
    const f = (1 - d / radius) ** 2;
    return { y: -14 * f, s: 1 + 0.12 * f };
  }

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

  // ---- DOM layer: runs only in a browser that allows motion ----

  function enhanceHero(doc) {
    const hero = doc.querySelector('.hero');
    const letters = [...doc.querySelectorAll('.name .ch')].map((el) => ({ el, cx: 0, cy: 0, y: 0, s: 1 }));
    const portrait = doc.querySelector('.portrait');
    if (!hero || !letters.length) return;

    let pointer = null; // page coordinates, or null when the pointer is away
    let running = false;

    // Rest-state centres in page coordinates. Measured on entering the hero and on resize,
    // with each letter's current offset taken out, so scrolling never makes them stale.
    function measure() {
      const sx = window.scrollX, sy = window.scrollY;
      for (const l of letters) {
        const r = l.el.getBoundingClientRect();
        l.cx = r.left + r.width / 2 + sx;
        l.cy = r.top + r.height / 2 + sy - l.y;
      }
    }

    function frame() {
      let moving = false;
      for (const l of letters) {
        const t = pointer ? ripple(pointer.x - l.cx, pointer.y - l.cy, 120) : { y: 0, s: 1 };
        l.y += (t.y - l.y) * 0.18;
        l.s += (t.s - l.s) * 0.18;
        if (Math.abs(l.y - t.y) < 0.05 && Math.abs(l.s - t.s) < 0.001) { l.y = t.y; l.s = t.s; }
        else moving = true;
        l.el.style.setProperty('--ry', l.y.toFixed(2) + 'px');
        l.el.style.setProperty('--rs', l.s.toFixed(3));
      }
      if (moving || pointer) requestAnimationFrame(frame);
      else running = false;
    }
    function start() { if (!running) { running = true; requestAnimationFrame(frame); } }

    hero.addEventListener('pointerenter', measure);
    hero.addEventListener('pointermove', (e) => {
      pointer = { x: e.clientX + window.scrollX, y: e.clientY + window.scrollY };
      start();
    });
    const rest = () => {
      pointer = null;
      start();
    };
    hero.addEventListener('pointerleave', rest);
    doc.documentElement.addEventListener('pointerleave', rest);
    window.addEventListener('blur', rest);
    window.addEventListener('resize', measure);

    if (portrait) {
      portrait.addEventListener('pointermove', (e) => {
        const r = portrait.getBoundingClientRect();
        const t = tilt(((e.clientX - r.left) / r.width) * 2 - 1, ((e.clientY - r.top) / r.height) * 2 - 1);
        portrait.style.setProperty('--rx', t.rx.toFixed(2) + 'deg');
        portrait.style.setProperty('--ryt', t.ry.toFixed(2) + 'deg');
        light(portrait, e);
        portrait.style.setProperty('--lo', '1');
      });
      portrait.addEventListener('pointerleave', () => {
        portrait.style.removeProperty('--rx');
        portrait.style.removeProperty('--ryt');
        portrait.style.removeProperty('--lo');
      });
    }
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

  // Voice rings from the microphone on click or tap.
  function enhanceRings(doc) {
    const portrait = doc.querySelector('.portrait');
    if (!portrait) return;
    portrait.addEventListener('click', () => {
      portrait.classList.remove('speak');
      void portrait.offsetWidth; // restart the animation
      portrait.classList.add('speak');
    });
  }

  // Hobby tiles: play each scene when it scrolls into view (also when already on screen),
  // and again on hover or tap. Without this, the scenes stay in their finished frame.
  function enhanceTiles(doc) {
    const tiles = [...doc.querySelectorAll('.tile')];
    const play = (t) => { t.classList.remove('play'); void t.getBoundingClientRect(); t.classList.add('play'); };
    for (const t of tiles) {
      t.addEventListener('pointerenter', () => play(t));
      t.addEventListener('click', () => play(t));
    }
    if (!('IntersectionObserver' in window)) return;
    const io = new IntersectionObserver((entries) => {
      for (const e of entries) if (e.isIntersecting) { play(e.target); io.unobserve(e.target); }
    }, { threshold: 0.6 });
    for (const t of tiles) io.observe(t);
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
    if (calm) { enhanceScroll(document); enhanceRings(document); enhanceTiles(document); }
    if (calm && fine) { enhanceHero(document); enhanceCards(document); enhanceBacklight(document); }
  }

  if (typeof module !== 'undefined') module.exports = { ripple, tilt, dive, spot };
})();
