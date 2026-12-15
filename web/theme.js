// Page behaviour that is not animation. The saved theme is applied earlier by the inline script in <head>.
const root = document.documentElement;
const toggle = document.getElementById('theme-toggle');

// The switch is checked when dark. It stays hidden (data-pending) until its state is right.
function syncSwitch() {
  if (!toggle) return;
  toggle.setAttribute('aria-checked', String(root.dataset.theme !== 'light'));
  toggle.removeAttribute('data-pending');
}
syncSwitch();
toggle?.addEventListener('click', () => {
  const next = root.dataset.theme === 'dark' ? 'light' : 'dark';
  root.dataset.theme = next;
  syncSwitch();
  try { localStorage.setItem('theme', next); } catch (e) {}
});

// Language menu: closes on Escape (focus returns to its button) and on a click outside it.
const menu = document.querySelector('.lang-menu');
if (menu) {
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && menu.open) { menu.open = false; menu.querySelector('summary').focus(); }
  });
  document.addEventListener('click', (e) => { if (menu.open && !menu.contains(e.target)) menu.open = false; });
}

// Printing: open every company group, and put back the ones that were closed afterwards.
// (print CSS also shows them where the browser supports ::details-content.)
let closed = [];
window.addEventListener('beforeprint', () => {
  closed = [...document.querySelectorAll('details.co:not([open])')];
  for (const d of closed) d.open = true;
});
window.addEventListener('afterprint', () => { for (const d of closed) d.open = false; closed = []; });
