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

  // How far a button follows a cursor at (dx, dy) from its centre; nothing when out of reach.
  function pull(dx, dy, w, h, reach = 40, strength = 0.25) {
    const ox = Math.max(Math.abs(dx) - w / 2, 0);
    const oy = Math.max(Math.abs(dy) - h / 2, 0);
    if (Math.hypot(ox, oy) > reach) return { x: 0, y: 0 };
    return { x: dx * strength, y: dy * strength };
  }

  // Scroll progress, 0 to 1.
  function dive(scrollY, scrollable) {
    return scrollable > 0 ? clamp(scrollY / scrollable, 0, 1) : 0;
  }

  // ---- DOM layer: runs only in a browser that allows motion ----

  function enhanceHero(doc) {
    const hero = doc.querySelector('.hero');
    const letters = [...doc.querySelectorAll('.name .ch')].map((el) => ({ el, cx: 0, cy: 0, y: 0, s: 1 }));
    const portrait = doc.querySelector('.portrait');
    const button = doc.querySelector('.hero .button');
    if (!hero || !letters.length) return;

    let pointer = null; // page coordinates, or null when the pointer is away
    let running = false;
    let btn = { x: 0, y: 0, cx: 0, cy: 0, w: 0, h: 0 };

    // Rest-state centres in page coordinates. Measured on entering the hero and on resize,
    // with each letter's current offset taken out, so scrolling never makes them stale.
    function measure() {
      const sx = window.scrollX, sy = window.scrollY;
      for (const l of letters) {
        const r = l.el.getBoundingClientRect();
        l.cx = r.left + r.width / 2 + sx;
        l.cy = r.top + r.height / 2 + sy - l.y;
      }
      if (button) {
        const r = button.getBoundingClientRect();
        btn = { ...btn, w: r.width, h: r.height, cx: r.left + r.width / 2 + sx - btn.x, cy: r.top + r.height / 2 + sy - btn.y };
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
      if (button) {
        const p = pull(pointer.x - btn.cx, pointer.y - btn.cy, btn.w, btn.h);
        btn.x = p.x; btn.y = p.y;
        button.style.setProperty('--bx', p.x.toFixed(1) + 'px');
        button.style.setProperty('--by', p.y.toFixed(1) + 'px');
      }
    });
    const rest = () => {
      pointer = null;
      start();
      if (button) { btn.x = btn.y = 0; button.style.removeProperty('--bx'); button.style.removeProperty('--by'); }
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
      });
      portrait.addEventListener('pointerleave', () => {
        portrait.style.removeProperty('--rx');
        portrait.style.removeProperty('--ryt');
      });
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
    const below = [...doc.querySelectorAll('.content > h2, .row')].filter((el) => el.getBoundingClientRect().top > window.innerHeight);
    if (!('IntersectionObserver' in window)) return;
    const io = new IntersectionObserver((entries) => {
      for (const e of entries) if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); }
    }, { rootMargin: '0px 0px -8% 0px' });
    for (const el of below) { el.classList.add('pre'); io.observe(el); }
  }

  if (typeof document !== 'undefined' && typeof matchMedia === 'function') {
    const calm = matchMedia('(prefers-reduced-motion: no-preference)').matches;
    const fine = matchMedia('(hover: hover) and (pointer: fine)').matches;
    if (calm) enhanceScroll(document);
    if (calm && fine) enhanceHero(document);
  }

  if (typeof module !== 'undefined') module.exports = { ripple, tilt, pull, dive };
})();
