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

// ---------- Page Contact : la carte d'illustration devient une vraie carte au clic
// Leaflet (hébergé sur le site) + fond OpenStreetMap. Chargés seulement au clic.
// La position du visiteur reste dans son navigateur : rien n'est envoyé à Hand.
const amapBtn = document.querySelector('.amap-open');
if (amapBtn) {
  const AR = document.documentElement.lang === 'ar';
  const T = AR ? {
    locate: 'حدّد موقعي', locating: 'جارٍ تحديد موقعك…', me: 'أنت هنا', denied: 'تعذّر تحديد موقعك. يمكنك تحريك الخريطة يدوياً.',
    note: 'تظهر في تطبيق Hand أسماء الحرفيين المتاحين حولك وأسعارهم. هذه الخريطة تبيّن منطقة البحث (5 كم).', err: 'تعذّر تحميل الخريطة.',
  } : {
    locate: 'Me localiser', locating: 'Recherche de votre position…', me: 'Vous êtes ici', denied: 'Position introuvable. Vous pouvez déplacer la carte à la main.',
    note: 'Dans l’application Hand, les artisans disponibles autour de vous s’affichent avec leur prix. Cette carte montre la zone de recherche (5 km).', err: 'Impossible de charger la carte.',
  };
  const load = (tag, attrs) => new Promise((ok, ko) => {
    const e = Object.assign(document.createElement(tag), attrs);
    e.onload = ok; e.onerror = ko; document.head.appendChild(e);
  });
  amapBtn.addEventListener('click', async () => {
    const box = document.createElement('div');
    box.className = 'amap-live';
    box.innerHTML = `<div class="amap-map" dir="ltr"></div><div class="amap-bar"><button type="button" class="amap-loc">${T.locate}</button><span class="amap-msg" aria-live="polite"></span></div><p class="amap-note">${T.note}</p>`;
    amapBtn.replaceWith(box);
    const msg = box.querySelector('.amap-msg');
    try {
      await Promise.all([
        load('link', { rel: 'stylesheet', href: '/vendor/leaflet/leaflet.css' }),
        window.L ? 0 : load('script', { src: '/vendor/leaflet/leaflet.js' }),
      ]);
    } catch { msg.textContent = T.err; return; }
    const L = window.L, TANGER = [35.7595, -5.834];
    const map = L.map(box.querySelector('.amap-map'), { scrollWheelZoom: false }).setView(TANGER, 13);
    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
      maxZoom: 19, attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
    }).addTo(map);
    let me, zone;
    const show = (ll) => {
      me && me.remove(); zone && zone.remove();
      zone = L.circle(ll, { radius: 5000, color: '#2563EB', weight: 2, dashArray: '6 7', fillColor: '#2563EB', fillOpacity: 0.07 }).addTo(map);
      me = L.circleMarker(ll, { radius: 9, color: '#fff', weight: 3, fillColor: '#2563EB', fillOpacity: 1 }).addTo(map).bindTooltip(T.me);
      map.fitBounds(zone.getBounds(), { padding: [10, 10] });
    };
    show(TANGER);
    const locBtn = box.querySelector('.amap-loc');
    locBtn.addEventListener('click', () => {
      if (!navigator.geolocation) { msg.textContent = T.denied; return; }
      msg.textContent = T.locating; locBtn.disabled = true;
      navigator.geolocation.getCurrentPosition(
        (p) => { msg.textContent = ''; locBtn.disabled = false; show([p.coords.latitude, p.coords.longitude]); },
        () => { msg.textContent = T.denied; locBtn.disabled = false; },
        { enableHighAccuracy: false, timeout: 10000, maximumAge: 300000 },
      );
    });
    box.querySelector('.amap-map').focus?.();
  });
}
