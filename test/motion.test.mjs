import test from 'node:test';
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';

const { ripple, tilt, dive, spot } = createRequire(import.meta.url)('../web/motion.js');

test('ripple is flat at and beyond the radius', () => {
  assert.deepEqual(ripple(120, 0, 120), { y: 0, s: 1 });
  assert.deepEqual(ripple(500, 0, 120), { y: 0, s: 1 });
});

test('ripple peaks under the cursor', () => {
  assert.deepEqual(ripple(0, 0, 120), { y: -14, s: 1.12 });
});

test('ripple falls off smoothly', () => {
  const { y } = ripple(60, 0, 120);
  assert.ok(Math.abs(y) < 14 && Math.abs(y) > 0);
});

test('tilt follows the pointer', () => {
  assert.deepEqual(tilt(1, 1), { rx: -6, ry: 6 });
});

test('tilt clamps', () => {
  assert.equal(tilt(5, -5).ry, 6);
});

test('dive clamps and handles no scroll', () => {
  assert.equal(dive(-5, 100), 0);
  assert.equal(dive(250, 100), 1);
  assert.equal(dive(50, 0), 0);
  assert.equal(dive(50, 100), 0.5);
});

test('spot gives the pointer position inside a box as percentages', () => {
  const box = { left: 100, top: 50, width: 200, height: 100 };
  assert.deepEqual(spot(200, 100, box), { x: 50, y: 50 });
});

test('spot stays within the box when the pointer is outside it', () => {
  const box = { left: 0, top: 0, width: 100, height: 100 };
  assert.deepEqual(spot(-40, 500, box), { x: 0, y: 100 });
});

test('spot has no position for an empty box', () => {
  assert.deepEqual(spot(5, 5, { left: 0, top: 0, width: 0, height: 0 }), { x: 50, y: 50 });
});
