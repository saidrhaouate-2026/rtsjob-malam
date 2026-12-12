// Langue du site (arabe / français), gardée d'une page à l'autre.
{
  const root = document.documentElement;
  const set = (l) => {
    root.lang = l; root.dir = l === 'ar' ? 'rtl' : 'ltr';
    try { localStorage.setItem('hand-lang', l); } catch (e) {}
    document.dispatchEvent(new CustomEvent('hand-lang', { detail: l }));
  };
  let saved = null;
  try { saved = localStorage.getItem('hand-lang'); } catch (e) {}
  let start = saved || ((navigator.language || '').startsWith('fr') ? 'fr' : 'ar');
  if (location.hash === '#fr') start = 'fr';
  if (location.hash === '#ar') start = 'ar';
  set(start);
  document.getElementById('lang').addEventListener('click', () => set(root.lang === 'ar' ? 'fr' : 'ar'));
}
