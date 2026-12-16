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
