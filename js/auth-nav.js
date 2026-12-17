(() => {
  const LOGIN_HREF = 'login.html';
  const PROFILE_LABEL = 'Profili';

  function findLoginLinks() {
    return Array.from(document.querySelectorAll('a[href]')).filter((a) => {
      const href = (a.getAttribute('href') || '').trim().toLowerCase();
      return href === LOGIN_HREF || href.endsWith('/' + LOGIN_HREF);
    });
  }

  function setLabel(link, user) {
    link.textContent = PROFILE_LABEL;
    link.setAttribute('data-auth-state', 'logged-in');
    link.title = user && user.email ? `I kyçur si ${user.email}` : 'Profili juaj';
    // keep active class behavior on login page
    if (window.location.pathname.toLowerCase().endsWith('/login.html') || window.location.pathname.toLowerCase().endsWith('login.html')) {
      link.classList.add('active');
    }
  }

  async function run() {
    const links = findLoginLinks();
    if (!links.length) return;

    // quick session cache to avoid flicker
    try {
      const cached = sessionStorage.getItem('wt_auth_user');
      if (cached) {
        const user = JSON.parse(cached);
        if (user && user.email) links.forEach((l) => setLabel(l, user));
      }
    } catch (_) {}

    try {
      const res = await fetch('/api/auth/me', { method: 'GET', headers: { 'Accept': 'application/json' } });
      const data = await res.json().catch(() => ({}));
      if (res.ok && data && data.authenticated && data.user) {
        sessionStorage.setItem('wt_auth_user', JSON.stringify(data.user));
        links.forEach((l) => setLabel(l, data.user));
      } else {
        sessionStorage.removeItem('wt_auth_user');
      }
    } catch (_) {
      // ignore network errors; keep default/cached state
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', run);
  } else {
    run();
  }
})();
