/* Admin Hand — couleurs simples (bleu, jaune, vert, rouge) + boutons « Voir le site » et « Retour en haut ».
   Chargé après admin-moderne.js : ne fait que surcharger ses couleurs, sans rien changer à son fonctionnement. */
(() => {
  const BLEU = '#3B82F6', JAUNE = '#FACC15', VERT = '#16A34A', ROUGE = '#EF4444', TEXTE_JAUNE = '#1F2937';

  const css = document.createElement('style');
  css.id = 'hm-couleurs';
  css.textContent = `
  /* Cartes « Vue d'ensemble » : bleu, jaune, vert, rouge, à plat */
  .hm-k:nth-child(4n+1){--c1:${BLEU}!important;--c2:${BLEU}!important}
  .hm-k:nth-child(4n+2){--c1:${JAUNE}!important;--c2:${JAUNE}!important;color:${TEXTE_JAUNE}!important}
  .hm-k:nth-child(4n+3){--c1:${VERT}!important;--c2:${VERT}!important}
  .hm-k:nth-child(4n+4){--c1:${ROUGE}!important;--c2:${ROUGE}!important}
  .hm-k{box-shadow:0 10px 22px -14px rgba(15,23,42,.45)!important}
  .hm-k:nth-child(4n+2) *{color:${TEXTE_JAUNE}!important}

  /* Boutons */
  #refresh,#refresh:hover{background:${BLEU}!important;color:#fff!important;border-color:${BLEU}!important}
  #hm-export,#hm-export:hover{background:${VERT}!important;color:#fff!important;border-color:${VERT}!important}
  #logout{background:#fff;color:${ROUGE};border:1.5px solid ${ROUGE}}
  #logout:hover{background:${ROUGE};color:#fff}
  .hm-ib.on,html.hm-dark .hm-ib.on{background:${JAUNE}!important;color:${TEXTE_JAUNE}!important}
  .hm-t.hot .ic{background:${ROUGE}!important}
  #who::before{background:${BLEU}!important;box-shadow:none!important}

  /* Menu de gauche : bleu foncé, élément choisi en jaune */
  .tabs{background:#1E3A8A!important}
  .tabs button.on{background:${JAUNE}!important;color:${TEXTE_JAUNE}!important;box-shadow:none!important}
  .tabs button.on *{color:${TEXTE_JAUNE}!important}
  /* Titres de rubrique du menu (À traiter, Site web, Suivi) : plus grands et plus lisibles */
  .tabs .hm-sec{font-size:15px!important;font-weight:800!important;letter-spacing:.04em!important;color:#FFFFFF!important;
    opacity:1!important;margin-top:18px!important;padding:6px 12px 6px!important;border-bottom:2px solid rgba(255,255,255,.18)}

  /* Bouton « Voir le site » (en haut du menu de gauche) */
  .hm-site{display:inline-flex;align-items:center;gap:6px;min-height:34px;padding:6px 12px;border-radius:10px;
    background:${BLEU};color:#fff!important;font-size:13px;font-weight:700;text-decoration:none;white-space:nowrap}
  .hm-site:hover{filter:brightness(1.1)}
  .tabs .hm-site{display:flex;justify-content:center;margin:4px 12px 8px;padding:9px 12px;background:${JAUNE};color:${TEXTE_JAUNE}!important;border-radius:11px;font-size:14px}

  /* Bouton « Retour en haut » (flottant) */
  #hm-haut{position:fixed;right:22px;bottom:22px;z-index:60;width:48px;height:48px;border:0;border-radius:50%;
    background:${BLEU};color:#fff;font-size:22px;font-weight:800;cursor:pointer;box-shadow:0 10px 24px -10px rgba(15,23,42,.6);
    opacity:0;pointer-events:none;transform:translateY(10px);transition:opacity .2s,transform .2s}
  #hm-haut.on{opacity:1;pointer-events:auto;transform:none}
  #hm-haut:hover{background:#60A5FA}
  /* Survol : changement net quand la souris passe sur un bouton */
  .tabs button,.hm-k,.hm-t,#refresh,#hm-export,#logout,.hm-site,.hm-ib{transition:background .15s,color .15s,transform .15s,box-shadow .15s,filter .15s!important}
  .tabs button:not(.on):hover{background:#FFFFFF!important;color:${BLEU}!important;font-weight:700;transform:translateX(4px)}
  .tabs button:not(.on):hover *{color:${BLEU}!important}
  .tabs button.on:hover{background:#FDE047!important}
  .hm-k:hover{transform:translateY(-4px) scale(1.02)!important;filter:brightness(1.08)!important;box-shadow:0 16px 28px -12px rgba(15,23,42,.55)!important;outline:3px solid #FFFFFF;outline-offset:-3px}
  .hm-t:hover{transform:translateY(-3px)!important;box-shadow:0 0 0 2px ${BLEU},0 12px 22px -12px rgba(15,23,42,.4)!important}
  #refresh:hover{background:#60A5FA!important;transform:translateY(-2px)}
  #hm-export:hover{background:#22C55E!important;transform:translateY(-2px)}
  #logout:hover{background:${ROUGE}!important;color:#fff!important;transform:translateY(-2px)}
  .tabs .hm-site:hover{background:#FFFFFF!important;color:${BLEU}!important;filter:none;transform:translateY(-2px)}
  .hm-ib:hover{background:${JAUNE}!important;transform:translateY(-2px)}
  #hm-haut:hover{transform:translateY(-3px)}
  /* Les cartes sont des boutons : la règle générale « button:hover » de la page les peindrait en blanc */
  .hm-k:hover{background:linear-gradient(135deg,var(--c1),var(--c2))!important;color:#fff}
  .hm-k:nth-child(4n+2):hover{color:${TEXTE_JAUNE}!important}
  /* Écriture noire sur les boutons et les cartes de couleur (le menu de gauche reste en blanc sur bleu foncé) */
  .hm-k,.hm-k *,.hm-k:hover,.hm-k:hover *{color:#111827!important}
  #refresh,#refresh:hover,#hm-export,#hm-export:hover,#hm-haut,#hm-haut:hover,#logout,#logout:hover{color:#111827!important}`;
  document.head.appendChild(css);

  // « Voir le site » tout en haut du menu de gauche, sous « Hand Admin » (repli : dans l'en-tête)
  const ajouterLien = () => {
    const brand = document.querySelector('.tabs .hm-brand'), header = document.querySelector('main > header');
    const deja = document.querySelector('.hm-site');
    if (deja) { if (brand && brand.nextElementSibling !== deja) brand.after(deja); return !!brand; }
    if (!brand && !header) return false;
    const a = document.createElement('a');
    a.className = 'hm-site'; a.href = '/fr'; a.target = '_blank'; a.rel = 'noopener';
    a.title = 'Ouvrir handmaroc.com dans un nouvel onglet';
    a.textContent = '🌐 Voir le site';
    brand ? brand.after(a) : header.querySelector('#who')?.before(a) ?? header.appendChild(a);
    return !!brand;
  };
  if (!ajouterLien()) { let n = 0; const t = setInterval(() => { if (ajouterLien() || ++n > 20) clearInterval(t); }, 500); }

  // « Retour en haut » : apparaît dès qu'on a fait défiler la page
  if (!document.getElementById('hm-haut')) {
    const b = document.createElement('button');
    b.type = 'button'; b.id = 'hm-haut'; b.title = 'Retour en haut'; b.setAttribute('aria-label', 'Retour en haut');
    b.textContent = '↑';
    b.onclick = () => window.scrollTo({ top: 0, behavior: 'smooth' });
    document.body.appendChild(b);
    const maj = () => b.classList.toggle('on', window.scrollY > 300);
    window.addEventListener('scroll', maj, { passive: true }); maj();
  }
})();
