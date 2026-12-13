// Langue du site (arabe / français).
// Site en ligne : une adresse par langue (/clients en arabe, /fr-clients en français, fabriquées par
// tool/site/publier.mjs) ; le bouton de langue y est un lien. Pages bilingues de hosting/ (aperçu) :
// le bouton change la langue dans la page. Le choix est gardé pour les visites suivantes.
{
  const root = document.documentElement;
  const sw = document.getElementById('lang');
  let saved = null;
  try { saved = localStorage.getItem('hand-lang'); } catch (e) {}
  const save = (l) => { try { localStorage.setItem('hand-lang', l); } catch (e) {} };
  const hash = location.hash === '#fr' ? 'fr' : location.hash === '#ar' ? 'ar' : null;
  const browser = (navigator.language || '').startsWith('fr') ? 'fr' : null;
  if (root.dataset.page) {
    if (hash) save(hash);
    const want = hash || saved || browser;
    if (want && want !== root.lang && sw) location.replace(sw.href);
    if (sw) sw.addEventListener('click', () => save(sw.getAttribute('hreflang')));
  } else {
    const set = (l) => {
      root.lang = l; root.dir = l === 'ar' ? 'rtl' : 'ltr';
      save(l);
      document.dispatchEvent(new CustomEvent('hand-lang', { detail: l }));
    };
    set(hash || saved || browser || 'ar');
    if (sw) sw.addEventListener('click', () => set(root.lang === 'ar' ? 'fr' : 'ar'));
  }
}

// Menu du téléphone : bouton ☰ ajouté dans la barre du haut ; il ouvre / ferme le panneau .mnav.
{
  const root = document.documentElement;
  const wrap = document.querySelector('nav .wrap'), panel = document.querySelector('.mnav');
  if (wrap && panel) {
    panel.id = 'mnav';
    const cta = document.querySelector('nav .cta-s');
    if (cta) panel.querySelector('.wrap').append(Object.assign(cta.cloneNode(true), { style: '' }));
    const b = document.createElement('button');
    b.type = 'button'; b.className = 'burger';
    b.setAttribute('aria-controls', 'mnav'); b.setAttribute('aria-expanded', 'false');
    b.innerHTML = '<i aria-hidden="true"></i>';
    const label = () => b.setAttribute('aria-label', root.lang === 'ar' ? 'القائمة' : 'Menu');
    label(); document.addEventListener('hand-lang', label);
    wrap.append(b);
    const toggle = (open) => { root.classList.toggle('menu-open', open); b.setAttribute('aria-expanded', String(open)); };
    b.addEventListener('click', (e) => { e.stopPropagation(); toggle(!root.classList.contains('menu-open')); });
    panel.addEventListener('click', (e) => { if (e.target.closest('a')) toggle(false); });
    document.addEventListener('click', (e) => { if (!panel.contains(e.target)) toggle(false); });
    document.addEventListener('keydown', (e) => { if (e.key === 'Escape') { toggle(false); b.focus(); } });
    matchMedia('(min-width: 961px)').addEventListener('change', () => toggle(false));
  }
}

// Lien « #t=120 » (chapitres du guide affichés par Google) : ouvrir le guide vidéo à ce moment.
{
  const m = location.hash.match(/^#t=(\d+)$/);
  const v = m && [...document.querySelectorAll('#guide video')].find((x) => x.offsetParent !== null);
  if (v) {
    v.preload = 'metadata';
    v.addEventListener('loadedmetadata', () => { v.currentTime = +m[1]; }, { once: true });
    v.load();
    document.getElementById('guide').scrollIntoView();
  }
}

// Animations : apparition au défilement, téléphones qui bougent en 3D sous la souris.
if (!matchMedia('(prefers-reduced-motion: reduce)').matches) {
  const root = document.documentElement;
  root.classList.add('anim');
  const SEL = 'main h2, section h2, .lead, .step, .req, .rev, .shots figure, .pgal figure, .pband > *, .reg > div, .trust > div, .faq details, .trades, .dl img, .form, .note';
  const io = new IntersectionObserver((list) => list.forEach((e) => {
    if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); }
  }), { threshold: 0.12, rootMargin: '0px 0px -40px 0px' });
  document.querySelectorAll(SEL).forEach((el) => {
    if (el.closest('.vhero, nav, footer')) return;
    const i = [...el.parentElement.children].indexOf(el);
    el.style.setProperty('--d', `${(i % 4) * 90}ms`);
    el.classList.add('rv');
    io.observe(el);
  });

  if (matchMedia('(hover: hover) and (pointer: fine)').matches) {
    document.querySelectorAll('.ph, .step .shot, .pgal figure, .pband img').forEach((el) => {
      el.classList.add('tilt');
      const big = el.matches('.ph, .step .shot');
      el.addEventListener('pointermove', (e) => {
        const r = el.getBoundingClientRect();
        const x = (e.clientX - r.left) / r.width, y = (e.clientY - r.top) / r.height;
        el.classList.add('on');
        el.style.setProperty('--ry', `${(x - 0.5) * (big ? 22 : 10)}deg`);
        el.style.setProperty('--rx', `${(0.5 - y) * (big ? 18 : 8)}deg`);
        el.style.setProperty('--sc', big ? 1.04 : 1.02);
        el.style.setProperty('--gx', `${x * 100}%`);
        el.style.setProperty('--gy', `${y * 100}%`);
      });
      el.addEventListener('pointerleave', () => {
        el.classList.remove('on');
        ['--rx', '--ry', '--sc'].forEach((p) => el.style.removeProperty(p));
      });
    });
    // En-tête : les cartes suivent légèrement la souris
    const hero = document.querySelector('.vhero'), live = document.querySelector('.live');
    if (hero && live) hero.addEventListener('pointermove', (e) => {
      const r = hero.getBoundingClientRect();
      live.style.translate = `${((e.clientX - r.left) / r.width - 0.5) * -24}px ${((e.clientY - r.top) / r.height - 0.5) * -16}px`;
    });
  }
}

// Recherche et filtres (pages Métiers et Conseils) : <div class="filt" data-items=".mcard">
document.querySelectorAll('.filt').forEach((box) => {
  const items = [...document.querySelectorAll(box.dataset.items)];
  const inputs = [...box.querySelectorAll('input[type=search]')];
  const chips = [...box.querySelectorAll('.fchips button')];
  const none = [...box.querySelectorAll('.fnone')];
  const norm = (s) => s.toLowerCase().normalize('NFD').replace(/[̀-ًͯ-ْـ]/g, '')
    .replace(/[أإآ]/g, 'ا').replace(/ة/g, 'ه').replace(/ى/g, 'ي').replace(/[’']/g, ' ');
  const text = items.map((el) => norm(el.textContent + ' ' + (el.dataset.k || '')));
  let cat = 'all';
  const apply = () => {
    const q = norm(inputs.map((i) => i.value).join(' ')).trim().split(/\s+/).filter(Boolean);
    let shown = 0;
    items.forEach((el, i) => {
      const ok = (cat === 'all' || el.dataset.cat === cat) && q.every((w) => text[i].includes(w));
      el.hidden = !ok; if (ok) shown++;
    });
    none.forEach((p) => { p.hidden = shown > 0; });
  };
  inputs.forEach((i) => i.addEventListener('input', apply));
  chips.forEach((b) => b.addEventListener('click', () => {
    cat = b.dataset.f; chips.forEach((c) => { const on = c === b; c.classList.toggle('on', on); c.setAttribute('aria-pressed', on); }); apply();
  }));
});
