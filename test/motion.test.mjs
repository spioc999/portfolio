import test from 'node:test';
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';

const { ripple, tilt, pull, dive } = createRequire(import.meta.url)('../web/motion.js');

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

test('pull is zero far from the box', () => {
  assert.deepEqual(pull(300, 0, 100, 40), { x: 0, y: 0 });
});

test('pull follows nearby cursors', () => {
  assert.deepEqual(pull(40, -20, 100, 40), { x: 10, y: -5 });
});

test('dive clamps and handles no scroll', () => {
  assert.equal(dive(-5, 100), 0);
  assert.equal(dive(250, 100), 1);
  assert.equal(dive(50, 0), 0);
  assert.equal(dive(50, 100), 0.5);
});
