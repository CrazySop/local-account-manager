// Chrome serializes this function into an isolated world. Keep it self-contained.
export function onPage(op, origin, login = null) {
  if (window !== window.top || location.protocol !== 'https:' || location.origin !== origin ||
      new URL(location.href).username || new URL(location.href).password || document.visibilityState !== 'visible') {
    return false;
  }
  if (op === 'probe') return true;
  if (op !== 'canFill' && op !== 'fill') return false;
  if (op === 'fill' && (typeof login?.user !== 'string' || typeof login.pass !== 'string' || !login.pass)) return false;
  const visible = el => {
    if (el.matches(':disabled, [readonly]') || el.closest('[hidden], [inert]') || el.getClientRects().length === 0) return false;
    const bounds = el.getBoundingClientRect();
    if (bounds.width <= 0 || bounds.height <= 0 || bounds.bottom <= 0 || bounds.right <= 0 ||
        bounds.top >= innerHeight || bounds.left >= innerWidth) return false;
    if (el.checkVisibility) return el.checkVisibility({checkOpacity: true, checkVisibilityCSS: true});
    for (let p = el; p; p = p.parentElement) {
      const css = getComputedStyle(p);
      if (css.opacity === '0' || css.visibility !== 'visible' || css.display === 'none') return false;
    }
    return true;
  };
  const sameSite = raw => {
    try {
      const url = new URL(raw || location.href, document.baseURI);
      return url.protocol === 'https:' && url.origin === origin && !url.username && !url.password;
    } catch { return false; }
  };
  const targets = [];
  for (const form of document.forms) {
    if ((form.getAttribute('method') || '').toLowerCase() !== 'post' || !sameSite(form.getAttribute('action'))) continue;
    const fields = [...form.elements];
    if (fields.some(el => (el.hasAttribute('formaction') && !sameSite(el.getAttribute('formaction'))) ||
        (el.hasAttribute('formmethod') && el.getAttribute('formmethod').toLowerCase() !== 'post'))) continue;
    const inputs = fields.filter(el => el instanceof HTMLInputElement && visible(el));
    const pass = inputs.filter(el => el.type === 'password');
    if (pass.length !== 1 || pass[0].autocomplete.split(/\s+/).includes('new-password')) continue;
    const names = inputs.filter(el => ['email', 'text'].includes(el.type));
    const marked = names.filter(el => el.autocomplete.split(/\s+/).includes('username'));
    const users = marked.length ? marked : names;
    if (users.length === 1) targets.push([users[0], pass[0]]);
  }
  if (targets.length !== 1) return false;
  if (op === 'canFill') return true;
  const [user, password] = targets[0];
  // Write both before dispatching events; don't read passwords or submit the form.
  user.value = login.user;
  password.value = login.pass;
  for (const el of [user, password]) {
    el.dispatchEvent(new Event('input', {bubbles: true}));
    el.dispatchEvent(new Event('change', {bubbles: true}));
  }
  return true;
}
