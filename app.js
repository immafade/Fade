const tabs = [...document.querySelectorAll('[role="tab"]')];
const panels = [...document.querySelectorAll('[role="tabpanel"]')];
const smooth = () => (matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth');

function selectTab(tab, focus = false) {
  tabs.forEach((item) => {
    const selected = item === tab;
    item.setAttribute('aria-selected', String(selected));
    item.tabIndex = selected ? 0 : -1;
  });
  panels.forEach((panel) => { panel.hidden = panel.id !== tab.getAttribute('aria-controls'); });
  if (focus) tab.focus({ preventScroll: true });
}

tabs.forEach((tab, index) => {
  tab.addEventListener('click', () => selectTab(tab));
  tab.addEventListener('keydown', (event) => {
    if (!['ArrowLeft', 'ArrowRight', 'Home', 'End'].includes(event.key)) return;
    event.preventDefault();
    const next = event.key === 'Home' ? 0 : event.key === 'End' ? tabs.length - 1 : (index + (event.key === 'ArrowRight' ? 1 : -1) + tabs.length) % tabs.length;
    selectTab(tabs[next], true);
  });
});

document.querySelectorAll('[data-select-tab]').forEach((link) => {
  link.addEventListener('click', (event) => {
    const tab = document.getElementById(link.dataset.selectTab);
    if (!tab) return;
    event.preventDefault();
    selectTab(tab, true);
    document.getElementById('start').scrollIntoView({ behavior: smooth() });
  });
});

const copyStatus = document.getElementById('copy-status');
let statusTimeout;
document.querySelectorAll('[data-copy]').forEach((button) => {
  const label = button.querySelector('.copy-label');
  const originalLabel = label.textContent;
  const contentKind = button.dataset.copyKind === 'link' ? 'Download link' : 'Command';
  let feedbackTimeout;
  button.addEventListener('click', async () => {
    window.clearTimeout(feedbackTimeout);
    window.clearTimeout(statusTimeout);
    try {
      await navigator.clipboard.writeText(button.dataset.copy);
      label.textContent = 'Copied';
      copyStatus.textContent = `${contentKind} copied. Paste it into ${button.dataset.copyTarget || 'your terminal'}.`;
    } catch {
      const source = document.getElementById(button.dataset.copySource);
      source.hidden = false;
      const range = document.createRange();
      range.selectNodeContents(source.querySelector('code') || source);
      const selection = window.getSelection();
      selection.removeAllRanges();
      selection.addRange(range);
      label.textContent = 'Selected';
      copyStatus.textContent = `${contentKind} selected. Use your device’s Copy action.`;
    }
    feedbackTimeout = window.setTimeout(() => { label.textContent = originalLabel; }, 2500);
    statusTimeout = window.setTimeout(() => { copyStatus.textContent = ''; }, 4000);
  });
});

// Opened on a Mac (not an iPad): show the Mac way first.
const onMac = /Macintosh/.test(navigator.userAgent) && navigator.maxTouchPoints < 2;
if (onMac && !location.hash) selectTab(document.getElementById('tab-mac'));

// Old links into the guide, and links that start on one way of installing.
const legacy = {
  '#refresh': 'renewal', '#help-shortcut': 'help-signing', '#help-alpha': 'help-install', '#install-sidestore': 'install',
  '#help-updates': 'help-signing', '#have-sidestore': 'already-installed', '#mac': 'with-a-mac',
};

function applyStartingPoint() {
  if (!location.hash) return;
  const target = document.getElementById(legacy[location.hash] || location.hash.slice(1));
  const panel = target?.closest('[role="tabpanel"]');
  if (panel) selectTab(document.getElementById(panel.getAttribute('aria-labelledby')));
  // Direct help links open their answer.
  const help = target?.matches('details') ? target : target?.closest('details');
  if (help) help.open = true;
  if (legacy[location.hash] || panel) target?.scrollIntoView();
}
window.addEventListener('hashchange', applyStartingPoint);
applyStartingPoint();

document.querySelectorAll('a[href^="#help-"]').forEach((link) => {
  link.addEventListener('click', () => {
    const target = document.getElementById(link.hash.slice(1));
    if (target?.matches('details')) target.open = true;
  });
});
