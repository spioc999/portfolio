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

  if (typeof module !== 'undefined') module.exports = { ripple, tilt, pull, dive };
})();
