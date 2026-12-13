/* Hand – Administration : tableau de bord moderne (v3.2, sans 3D)
   À coller à la fin du <script> de la page admin, ou à charger juste avant </body>.
   Ne modifie pas votre code existant : il lit les chiffres et les listes déjà affichés. */
(function () {
  const $ = (s, r = document) => r.querySelector(s), $$ = (s, r = document) => [...r.querySelectorAll(s)];
  if ($('#hand-modern-css')) return;

  /* ---------------- Styles ---------------- */
  const css = `
  :root{--bg:#F3F4FB;--ink:#0F172A;--muted:#64748B;--accent:#4F46E5;--accent-soft:#EEF2FF;--line:#E5E7EB;--card:#fff;
        --side:#0B1023;--radius:18px;--shadow:0 1px 2px rgba(15,23,42,.04),0 10px 30px -12px rgba(15,23,42,.18)}
  body{background:radial-gradient(1200px 500px at 100% -10%,#E0E7FF 0,transparent 60%),radial-gradient(900px 500px at 20% 0,#FCE7F3 0,transparent 55%),var(--bg);
       background-attachment:fixed;font:14.5px/1.5 Inter,system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;color:var(--ink)}
  main{max-width:none;padding:0;margin:0}
  main>header{position:sticky;top:0;z-index:20;background:rgba(255,255,255,.75);backdrop-filter:blur(14px);
        border-bottom:1px solid rgba(15,23,42,.06);padding:12px 28px;margin-left:260px}
  main>header img{width:36px;height:36px;border-radius:10px}
  main>header h1{font-size:18px;font-weight:800;letter-spacing:-.01em}
  #who{display:flex;align-items:center;gap:8px;font-weight:600;color:var(--ink)}
  #who::before{content:attr(data-initials);width:34px;height:34px;border-radius:50%;background:linear-gradient(135deg,#6366F1,#EC4899);color:#fff;
        display:grid;place-items:center;font-size:12px;font-weight:800;box-shadow:0 6px 14px -6px #6366F1}
  #logout{min-height:34px;padding:6px 12px;font-size:13px}
  #app,#login,#denied,#boot{margin-left:260px;padding:24px 28px 64px}
  #login,#denied{max-width:440px;margin:40px auto 0}
  body:has(#app.hidden) main>header{margin-left:0}
  #app>h2:first-child{margin-top:0;font-size:22px;font-weight:800}
  h2{font-size:17px;font-weight:800;letter-spacing:-.01em}
  .card{border:1px solid rgba(15,23,42,.06);border-radius:var(--radius);box-shadow:var(--shadow)}
  button{border-radius:10px;min-height:36px;padding:7px 14px;transition:all .15s}
  button:hover:not(:disabled){border-color:#C7D2FE;background:#F8FAFF}
  button.primary:hover,button.ok:hover{filter:brightness(1.08);background:revert}
  #refresh{font-size:13px;min-height:32px;padding:4px 14px;font-weight:600;background:linear-gradient(135deg,#6366F1,#8B5CF6);color:#fff;border:0;
        box-shadow:0 6px 14px -6px #6366F1}
  #refresh:hover{filter:brightness(1.1);background:linear-gradient(135deg,#6366F1,#8B5CF6)!important}
  #statsAt{font-size:12.5px;margin:14px 0 0}
  #stats{display:none}

  /* Section titres */
  .hm-title{display:flex;align-items:center;gap:10px;margin:26px 0 12px;font-size:13px;font-weight:800;text-transform:uppercase;letter-spacing:.08em;color:#475569}
  .hm-title::after{content:"";flex:1;height:1px;background:linear-gradient(90deg,#CBD5E1,transparent)}

  /* À traiter */
  .hm-todo{display:grid;grid-template-columns:repeat(auto-fill,minmax(170px,1fr));gap:12px}
  .hm-t{all:unset;box-sizing:border-box;cursor:pointer;display:flex;align-items:center;gap:12px;padding:12px 14px;border-radius:14px;background:#fff;
        border:1px solid rgba(15,23,42,.06);box-shadow:var(--shadow);transition:transform .2s,box-shadow .2s;position:relative}
  .hm-t:hover{transform:translateY(-3px);box-shadow:0 14px 28px -14px rgba(15,23,42,.35)}
  .hm-t .ic{width:38px;height:38px;border-radius:12px;display:grid;place-items:center;font-size:18px;background:#F1F5F9}
  .hm-t .n{font-size:22px;font-weight:800;line-height:1}
  .hm-t .l{font-size:12px;color:var(--muted);line-height:1.25;margin-top:3px}
  .hm-t.zero .n{color:#94A3B8}
  .hm-t.zero::after{content:"✓";position:absolute;top:8px;right:10px;font-size:12px;color:#10B981;font-weight:800}
  .hm-t.hot{background:linear-gradient(135deg,#FFF7ED,#FFEDD5);border-color:#FDBA74}
  .hm-t.hot .ic{background:linear-gradient(135deg,#FB923C,#F43F5E);box-shadow:0 8px 16px -8px #F43F5E}
  .hm-t.hot .n{color:#C2410C}
  .hm-t.hot::before{content:"";position:absolute;top:10px;right:10px;width:9px;height:9px;border-radius:50%;background:#F43F5E;
        box-shadow:0 0 0 0 rgba(244,63,94,.6);animation:hmPulse 1.6s infinite}
  @keyframes hmPulse{70%{box-shadow:0 0 0 10px rgba(244,63,94,0)}100%{box-shadow:0 0 0 0 rgba(244,63,94,0)}}

  /* Cartes KPI 3D */
  .hm-kpis{display:grid;grid-template-columns:repeat(auto-fill,minmax(200px,1fr));gap:16px}
  .hm-k{all:unset;box-sizing:border-box;cursor:pointer;position:relative;overflow:hidden;border-radius:20px;padding:18px 18px 16px;color:#fff;min-height:122px;
        background:linear-gradient(135deg,var(--c1),var(--c2));box-shadow:0 18px 30px -16px var(--c2),inset 0 1px 0 rgba(255,255,255,.35);
        transition:transform .2s ease,box-shadow .2s;
        animation:hmIn .6s cubic-bezier(.2,.8,.2,1) both}
  .hm-k:hover{transform:translateY(-3px);box-shadow:0 26px 40px -18px var(--c2),inset 0 1px 0 rgba(255,255,255,.35)}
    .hm-k::after{content:"";position:absolute;width:140px;height:140px;right:-40px;bottom:-60px;border-radius:50%;background:rgba(255,255,255,.12)}
  .hm-k .ic{position:absolute;top:14px;right:14px;width:42px;height:42px;border-radius:14px;display:grid;place-items:center;font-size:20px;
        background:rgba(255,255,255,.22)}
  .hm-k .n{font-size:38px;font-weight:800;line-height:1;letter-spacing:-.02em}
  .hm-k .l{font-size:13px;font-weight:600;opacity:.95;margin-top:6px;max-width:75%}
  .hm-k .go{position:absolute;left:18px;bottom:10px;font-size:11.5px;font-weight:700;opacity:0;transform:translateY(6px);transition:.2s}
  .hm-k:hover .go{opacity:.95;transform:none}
  .hm-k.nolink{cursor:default}
  @keyframes hmIn{from{opacity:0;transform:translateY(14px) scale(.97)}}

  /* Graphiques */
  .hm-charts{display:grid;grid-template-columns:repeat(12,1fr);gap:16px}
  .hm-c{grid-column:span 7;background:#fff;border-radius:var(--radius);border:1px solid rgba(15,23,42,.06);box-shadow:var(--shadow);padding:18px 18px 12px;min-width:0}
  .hm-c.s5{grid-column:span 5}.hm-c.s12{grid-column:1/-1}
  .hm-c h4{margin:0;font-size:15px;font-weight:800}
  .hm-c .sub{font-size:12px;color:var(--muted);margin:2px 0 8px;display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap}
  .hm-c .big{font-size:24px;font-weight:800;background:linear-gradient(135deg,#10B981,#0EA5E9);-webkit-background-clip:text;color:transparent}
  .hm-svg{width:100%;height:auto;display:block;overflow:visible}
  .hm-gl{stroke:#EEF0F5;stroke-width:1}
  .hm-ax{fill:#94A3B8;font-size:11px}
  .hm-lab{fill:#475569;font-size:11.5px;font-weight:600}
  .hm-val{fill:#0F172A;font-size:12.5px;font-weight:800}
  .hm-bar{cursor:pointer;transform-box:fill-box;transform-origin:50% 100%;animation:hmGrow .9s cubic-bezier(.2,.8,.2,1) both;transition:filter .15s}
  .hm-bar:hover{filter:brightness(1.1)}
  @keyframes hmGrow{from{transform:scaleY(0)}}
  .hm-line{fill:none;stroke-width:3;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:2000;stroke-dashoffset:2000;animation:hmDraw 1.4s ease forwards}
  @keyframes hmDraw{to{stroke-dashoffset:0}}
  .hm-dot{cursor:pointer;transition:r .15s}.hm-dot:hover{r:7}
  .hm-chip{font-size:11px;font-weight:700;color:#4F46E5;background:#EEF2FF;border-radius:999px;padding:2px 8px}

  /* Camembert 3D */
  .hm-pie{display:flex;gap:18px;align-items:center;flex-wrap:wrap}
  .hm-p3{position:relative;width:180px;height:180px;flex:none;margin:0 auto}
  .hm-donut{width:100%;height:100%;display:block;animation:hmPop .7s cubic-bezier(.2,.8,.2,1) both}
  @keyframes hmPop{from{opacity:0;transform:scale(.85) rotate(-20deg)}}
  .hm-pc{position:absolute;inset:0;display:grid;place-content:center;text-align:center;pointer-events:none}
  .hm-pc b{display:block;font-size:24px;font-weight:800;line-height:1}.hm-pc span{font-size:11px;color:var(--muted)}
  .hm-leg{flex:1;min-width:170px;display:flex;flex-direction:column;gap:4px}
  .hm-li{all:unset;cursor:pointer;display:flex;align-items:center;gap:8px;padding:5px 8px;border-radius:9px;font-size:13px}
  .hm-li:hover{background:#F5F6FF}
  .hm-li i{width:12px;height:12px;border-radius:4px;flex:none;box-shadow:0 2px 6px -1px var(--c)}
  .hm-li b{margin-left:auto;font-weight:800}.hm-li em{font-style:normal;color:var(--muted);font-size:11.5px;width:38px;text-align:right}

  /* Statuts */
  .hm-st{display:flex;gap:18px;align-items:center;flex-wrap:wrap}
  .hm-gauge{position:relative;width:150px;height:150px;flex:none;margin:0 auto}
  .hm-gauge svg{width:100%;height:100%;transform:rotate(-90deg);filter:drop-shadow(0 8px 12px rgba(16,185,129,.35))}
  .hm-gauge .c{position:absolute;inset:0;display:grid;place-content:center;text-align:center}
  .hm-gauge b{font-size:28px;font-weight:800;line-height:1}.hm-gauge span{font-size:11px;color:var(--muted)}
  .hm-arc{transition:stroke-dashoffset 1.2s cubic-bezier(.2,.8,.2,1)}
  .hm-sb{all:unset;cursor:pointer;display:block;box-sizing:border-box;width:100%;padding:6px 8px;border-radius:10px}.hm-sb:hover{background:#F8FAFC}
  .hm-sb .t{display:flex;justify-content:space-between;font-size:13px;font-weight:600}
  .hm-sb .tr{height:10px;border-radius:999px;background:#F1F5F9;margin-top:5px;overflow:hidden}
  .hm-sb .tr div{height:100%;border-radius:999px;background:linear-gradient(90deg,var(--c1),var(--c2));box-shadow:inset 0 -2px 0 rgba(0,0,0,.12),inset 0 2px 0 rgba(255,255,255,.35);
        animation:hmW 1s cubic-bezier(.2,.8,.2,1) both;transform-origin:left}
  @keyframes hmW{from{transform:scaleX(0)}}
  .hm-legend2{display:flex;gap:14px;font-size:12px;color:var(--muted)}.hm-legend2 i{display:inline-block;width:10px;height:10px;border-radius:3px;margin-right:5px;vertical-align:-1px}

  /* Barre de filtre */
  .hm-fbar{display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin:0 0 12px;padding:10px 14px;border-radius:14px;
        background:linear-gradient(135deg,#EEF2FF,#FCE7F3);border:1px solid #C7D2FE;font-size:13.5px}
  .hm-fbar b{color:#4338CA}
  .hm-fbar button{margin-left:auto;min-height:30px;padding:4px 12px;font-size:12.5px;font-weight:700}
  .hm-frow{display:none !important}
  .hm-flash{animation:hmFlash 1.2s ease}
  @keyframes hmFlash{0%{box-shadow:0 0 0 0 rgba(99,102,241,.5)}100%{box-shadow:0 0 0 14px rgba(99,102,241,0)}}

  /* Navigation latérale */
  .tabs{position:fixed;top:0;left:0;bottom:0;width:260px;background:linear-gradient(180deg,#0B1023,#1E1B4B);padding:20px 14px;overflow-y:auto;
        display:flex !important;flex-direction:column;gap:2px;z-index:30;margin:0 !important;flex-wrap:nowrap !important}
  .hm-brand{display:flex;align-items:center;gap:10px;color:#fff;font-weight:800;font-size:16px;padding:4px 10px 18px}
  .hm-brand img{width:34px;height:34px;border-radius:10px;box-shadow:0 8px 18px -6px #6366F1}
  .hm-sec{font-size:11px;text-transform:uppercase;letter-spacing:.08em;color:#6B7280;padding:16px 12px 6px}
  .tabs button{all:unset;display:flex;align-items:center;justify-content:space-between;gap:8px;padding:9px 12px;border-radius:11px;
        color:#CBD5E1;font-size:14px;cursor:pointer;box-sizing:border-box;width:100%;transition:background .15s}
  .tabs button:hover{background:rgba(255,255,255,.07);color:#fff}
  .tabs button.on{background:linear-gradient(135deg,#6366F1,#EC4899);color:#fff;font-weight:700;box-shadow:0 10px 20px -10px #EC4899}
  .tabs button span:empty{display:none}
  .tabs button span{min-width:20px;height:20px;padding:0 6px;border-radius:999px;background:#F59E0B;color:#111;font-size:11.5px;font-weight:800;display:inline-grid;place-items:center}
  .tabs button.on span{background:#fff;color:#6366F1}
  .tabs button span.hm-neutral{background:rgba(255,255,255,.14);color:#E2E8F0}

  /* Listes */
  .tab{scroll-margin-top:80px}
  .tab>h2:first-child{margin-top:30px}
  .list{gap:10px}
  .row{align-items:center;padding:14px 16px;transition:transform .15s,box-shadow .15s}
  .row:hover{transform:translateY(-2px);box-shadow:0 14px 26px -16px rgba(15,23,42,.35)}
  .row .main strong{font-size:15px;margin-right:4px}
  .row .main>div{margin-top:4px}
  .row .muted{font-size:13px}
  .actions{gap:6px}
  .actions button{min-height:32px;padding:5px 12px;font-size:13px}
  .pill{font-size:11.5px;padding:2px 9px;font-weight:600;background:#EEF2FF;color:#3730A3}
  .pill.g{background:#DCFCE7;color:#166534}.pill.o{background:#FEF3C7;color:#92400E}.pill.r{background:#FEE2E2;color:#991B1B}
  .pill.hm-more{background:transparent;border:1px dashed #A5B4FC;color:#4F46E5;cursor:pointer}
  .hm-hidden{display:none !important}
  table{background:#fff;border-radius:var(--radius);overflow:hidden}
  .card.scroll,.tab .card:has(>table){overflow-x:auto;-webkit-overflow-scrolling:touch}
  th{background:#F8FAFF;font-size:12px;text-transform:uppercase;letter-spacing:.04em;color:var(--muted)}
  tbody tr{transition:background .15s}tbody tr:hover{background:#F8FAFF}

  @media (prefers-reduced-motion:reduce){.hm-donut,.hm-k,.hm-bar,.hm-line,.hm-sb .tr div,.hm-t.hot::before{animation:none!important}.hm-line{stroke-dashoffset:0}}
  @media (max-width:1100px){.hm-c,.hm-c.s5{grid-column:1/-1}}
  @media (max-width:900px){
    main>header,#app,#login,#denied,#boot{margin-left:0}
    main>header{padding:10px 16px} #app{padding:16px 14px 48px}
    main>header{flex-wrap:wrap;gap:8px} main>header h1{font-size:15px;line-height:1.2} .tab{scroll-margin-top:130px}
    #who{font-size:0;gap:0} #logout{padding:4px 10px;font-size:12px;min-height:30px;white-space:nowrap}
    .tabs{position:fixed;top:auto;bottom:0;left:0;right:0;width:auto;height:auto;flex-direction:row !important;overflow-x:auto;padding:8px 10px calc(8px + env(safe-area-inset-bottom));
          z-index:40;box-shadow:0 -10px 30px -10px rgba(15,23,42,.5)}
    #app{padding-bottom:90px}
    .hm-brand,.hm-sec{display:none}
    .tabs button{width:auto;white-space:nowrap;flex:none;font-size:13px;padding:8px 12px}
    .hm-kpis{grid-template-columns:repeat(2,1fr);gap:10px}.hm-k{min-height:104px;padding:14px}.hm-k .n{font-size:30px}
  }`;
  const st = document.createElement('style'); st.id = 'hand-modern-css'; st.textContent = css; document.head.appendChild(st);

  /* ---------------- Outils ---------------- */
  const pd = s => { const m = /(\d{2})\/(\d{2})\/(\d{4})(?:\s+(\d{1,2}):(\d{2}))?/.exec(s || ''); return m ? new Date(+m[3], m[2] - 1, +m[1], +(m[4] || 0), +(m[5] || 0)) : null; };
  const d0 = (off = 0) => { const d = new Date(); d.setHours(0, 0, 0, 0); d.setDate(d.getDate() - off); return d; };
  const same = (a, b) => a && b && a.toDateString() === b.toDateString();
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const shade = (hex, p) => { const n = parseInt(hex.slice(1), 16), f = v => Math.max(0, Math.min(255, Math.round(p < 0 ? v * (1 + p) : v + (255 - v) * p))); return '#' + ((1 << 24) | (f(n >> 16) << 16) | (f(n >> 8 & 255) << 8) | f(n & 255)).toString(16).slice(1); };
  const nice = m => { if (m <= 4) return 4; const raw = m / 4, p = Math.pow(10, Math.floor(Math.log10(raw))), s = [1, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10].find(x => x * p >= raw); return s * p * 4; };
  const fmtDH = v => v.toLocaleString('fr-FR') + ' DH';
  const PAL = ['#6366F1', '#EC4899', '#F59E0B', '#10B981', '#06B6D4', '#8B5CF6', '#EF4444', '#84CC16', '#F97316', '#14B8A6', '#3B82F6', '#D946EF'];
  let uid = 0;

  /* ---------------- Initiales ---------------- */
  const who = $('#who');
  const setInit = () => who && who.setAttribute('data-initials', (who.textContent || '').trim().split(/\s+/).map(w => w[0] || '').join('').slice(0, 2).toUpperCase());
  setInit(); who && new MutationObserver(setInit).observe(who, { childList: true, characterData: true, subtree: true });

  /* ---------------- Menu latéral ---------------- */
  const tabs = $('.tabs');
  if (tabs && !$('.hm-brand', tabs)) {
    const logo = $('header img');
    const brand = document.createElement('div'); brand.className = 'hm-brand';
    brand.innerHTML = (logo ? `<img src="${esc(logo.getAttribute('src'))}" alt="">` : '') + '<span>Hand Admin</span>';
    const sec = t => { const d = document.createElement('div'); d.className = 'hm-sec'; d.textContent = t; return d; };
    const rest = $$('button', tabs);
    tabs.prepend(brand);
    [['À traiter', ['pending', 'reports', 'feedback']], ['Site web', ['siteReviews', 'siteMessages', 'siteWaitlist']], ['Suivi', ['requests', 'approved', 'clients']]]
      .forEach(([t, keys]) => { tabs.appendChild(sec(t)); keys.forEach(k => { const b = $(`[data-tab="${k}"]`, tabs); if (b) { tabs.appendChild(b); rest.splice(rest.indexOf(b), 1); } }); });
    if (rest.length) { tabs.appendChild(sec('Autres')); rest.forEach(b => tabs.appendChild(b)); }
    const fix = s => { const v = s.textContent.replace(/[()\s]/g, ''); if (v !== s.textContent) s.textContent = v; s.classList.toggle('hm-neutral', s.id === 'cClients'); };
    $$('button span', tabs).forEach(s => { fix(s); new MutationObserver(() => fix(s)).observe(s, { childList: true, characterData: true, subtree: true }); });
    /* un clic manuel sur un onglet enlève le filtre */
    tabs.addEventListener('click', e => {
      const btn = e.target.closest('button[data-tab]'); if (!e.isTrusted || !btn) return;
      filter = null; applyFilter();
      /* la liste s'affiche sous le tableau de bord : on y descend automatiquement */
      setTimeout(() => { const t = document.getElementById('tab-' + btn.dataset.tab); if (t) { t.scrollIntoView({ behavior: 'smooth', block: 'start' }); t.classList.remove('hm-flash'); void t.offsetWidth; t.classList.add('hm-flash'); } }, 30);
    }, true);
  }

  /* ---------------- Lecture des listes ---------------- */
  const readReq = () => $$('#requests tr').map(tr => ({ tr, date: pd(tr.cells[0]?.textContent), metier: (tr.cells[1]?.textContent || '').trim(), status: (tr.cells[5]?.textContent || '').trim(), price: parseInt((tr.cells[4]?.textContent || '').replace(/\D/g, '')) || 0 })).filter(r => r.date);
  const readCli = () => $$('#clients tr').map(tr => ({ tr, date: pd(tr.cells[3]?.textContent) })).filter(r => r.date);
  const readPros = () => $$('#approved > .row, #pending > .row').map(tr => ({ tr, date: pd((/inscrit le ([\d/]+ [\d:]+)/.exec(tr.textContent) || [])[1]), avail: $$('.pill', tr).some(p => p.textContent.trim() === 'Disponible') }));
  const ROWS = { pending: () => $$('#pending > .row').map(tr => ({ tr })), requests: () => readReq(), clients: () => readCli(), approved: () => $$('#approved > .row').map(tr => ({ tr, date: pd((/inscrit le ([\d/]+ [\d:]+)/.exec(tr.textContent) || [])[1]), avail: $$('.pill', tr).some(p => p.textContent.trim() === 'Disponible') })) };

  /* ---------------- Filtres + ouverture des listes ---------------- */
  let filter = null;
  function applyFilter() {
    $$('.hm-frow').forEach(e => e.classList.remove('hm-frow'));
    $$('.hm-fbar').forEach(e => e.remove());
    if (!filter || !ROWS[filter.tab]) return;
    let n = 0; ROWS[filter.tab]().forEach(r => { const ok = filter.fn(r); r.tr.classList.toggle('hm-frow', !ok); if (ok) n++; });
    const tab = $('#tab-' + filter.tab), h = tab && $('h2', tab); if (!h) return;
    const bar = document.createElement('div'); bar.className = 'hm-fbar';
    bar.innerHTML = `🔎 Filtre : <b>${esc(filter.label)}</b> · ${n} résultat${n > 1 ? 's' : ''}<button type="button">✕ Tout afficher</button>`;
    $('button', bar).onclick = () => { filter = null; applyFilter(); };
    if (filter.extra) { const x = document.createElement('button'); x.type = 'button'; x.className = 'hm-xtra'; x.textContent = filter.extra[0]; x.onclick = filter.extra[1]; $('button', bar).before(x); }
    h.after(bar);
  }
  function openTab(tab, f) {
    const b = $(`.tabs [data-tab="${tab}"]`); if (!b) return;
    b.click(); filter = f ? { tab, ...f } : null; applyFilter();
    const t = $('#tab-' + tab); if (t) { t.scrollIntoView({ behavior: 'smooth', block: 'start' }); t.classList.remove('hm-flash'); void t.offsetWidth; t.classList.add('hm-flash'); }
  }
  const F = {
    today: lab => ({ label: lab, fn: r => same(r.date, d0()) }),
    week: lab => ({ label: lab, fn: r => r.date && r.date >= d0(6) }),
    day: d => ({ label: 'Demandes du ' + d.toLocaleDateString('fr-FR', { weekday: 'long', day: 'numeric', month: 'long' }), fn: r => same(r.date, d) }),
    status: s => ({ label: 'Statut : ' + s, fn: r => r.status === s }),
    metier: m => ({ label: 'Métier : ' + m, fn: r => r.metier === m })
  };

  /* ---------------- Cartes chiffres ---------------- */
  const TODO = { 'Artisans à valider': ['pending', '🧑‍🔧'], 'Signalements ouverts': ['reports', '🚩'], 'Problèmes ouverts': ['feedback', '🐞'], 'Avis du site à valider': ['siteReviews', '⭐'], 'Messages du site non lus': ['siteMessages', '✉️'], 'Personnes à prévenir (site)': ['siteWaitlist', '🔔'] };
  const KPI = {
    'Demandes aujourd’hui': ['📋', '#3B82F6', '#1E40AF', () => openTab('requests', F.today("Demandes d'aujourd'hui"))],
    'Demandes (7 jours)': ['🗓️', '#8B5CF6', '#5B21B6', () => openTab('requests')],
    'Mises en relation': ['🤝', '#EC4899', '#9D174D', () => openTab('requests', { label: 'Mises en relation', fn: r => !/ouvert|annul/i.test(r.status) })],
    'Interventions terminées': ['✅', '#10B981', '#065F46', () => openTab('requests', { label: 'Interventions terminées', fn: r => /termin/i.test(r.status) })],
    'Inscrits (total)': ['👥', '#06B6D4', '#155E75', () => openTab('clients', { label: 'Tous les clients (les artisans sont dans « Artisans validés »)', fn: () => true, extra: ['🛠️ Voir les artisans', () => openTab('approved')] })],
    'Inscrits aujourd’hui': ['✨', '#F59E0B', '#B45309', () => openTab('clients', { ...F.today("Clients inscrits aujourd'hui"), extra: ["🛠️ Artisans inscrits aujourd'hui", () => openTab('approved', F.today("Artisans inscrits aujourd'hui"))] })],
    'Inscrits (7 jours)': ['📈', '#F97316', '#9A3412', () => openTab('clients', { ...F.week('Clients inscrits ces 7 derniers jours'), extra: ['🛠️ Artisans inscrits ces 7 jours', () => openTab('approved', F.week('Artisans inscrits ces 7 derniers jours'))] })],
    'Artisans validés': ['🛠️', '#6366F1', '#3730A3', () => openTab('approved')],
    'Artisans disponibles maintenant': ['🟢', '#14B8A6', '#115E59', () => openTab('approved', { label: 'Disponibles maintenant', fn: r => r.avail })]
  };
  const stats = $('#stats');
  let dash = $('#hm-dash');
  if (stats && !dash) { dash = document.createElement('div'); dash.id = 'hm-dash'; dash.innerHTML = '<div id="hm-cards"></div><div id="hm-charts-wrap"></div>'; stats.after(dash); }

  function renderCards() {
    const box = $('#hm-cards'); if (!box || !stats) return;
    const cards = $$('.stat', stats).map(c => ({ n: ($('.n', c)?.textContent || '').trim(), l: ($('.l', c)?.textContent || '').trim() }));
    const sig = JSON.stringify(cards); if (sig === box.dataset.sig) return; box.dataset.sig = sig;
    const todo = cards.filter(c => TODO[c.l]), kpi = cards.filter(c => !TODO[c.l]);
    let h = '';
    if (todo.length) {
      const pend = todo.reduce((a, c) => a + (+c.n || 0), 0);
      h += `<div class="hm-title">⚡ À traiter ${pend ? `<span class="hm-chip" style="background:#FFE4E6;color:#BE123C">${pend} en attente</span>` : '<span class="hm-chip" style="background:#DCFCE7;color:#166534">tout est à jour</span>'}</div><div class="hm-todo">`;
      todo.forEach((c, i) => { h += `<button type="button" class="hm-t ${c.n === '0' ? 'zero' : 'hot'}" data-todo="${i}"><span class="ic">${TODO[c.l][1]}</span><span><div class="n">${esc(c.n)}</div><div class="l">${esc(c.l)}</div></span></button>`; });
      h += '</div>';
    }
    h += '<div class="hm-title">📊 Vue d’ensemble</div><div class="hm-kpis">';
    kpi.forEach((c, i) => {
      const k = KPI[c.l] || ['📌', PAL[i % PAL.length], shade(PAL[i % PAL.length], -.45), null];
      h += `<button type="button" class="hm-k ${k[3] ? '' : 'nolink'}" data-kpi="${i}" style="--c1:${k[1]};--c2:${k[2]};animation-delay:${i * 50}ms"><span class="ic">${k[0]}</span><div class="n">${esc(c.n)}</div><div class="l">${esc(c.l)}</div>${k[3] ? '<span class="go">Voir la liste →</span>' : ''}</button>`;
    });
    h += '</div>';
    box.innerHTML = h;
    $$('[data-todo]', box).forEach(b => { const c = todo[+b.dataset.todo]; b.onclick = () => openTab(TODO[c.l][0]); });
    $$('[data-kpi]', box).forEach(b => {
      const c = kpi[+b.dataset.kpi], k = KPI[c.l]; if (k && k[3]) b.onclick = k[3];
    });
  }

  /* ---------------- Graphiques ---------------- */
  /* Barres (simples ou empilées) */
  function bars3d({ labels, series, colors, onClick, w = 600, h = 250, unit = '' }) {
    const n = labels.length, padL = 34, base = h - 40, top = 26, tot = labels.map((_, i) => series.reduce((a, s) => a + (s[i] || 0), 0));
    const M = nice(Math.max(1, ...tot)), slot = (w - padL - 16) / n, bw = Math.min(46, slot * .56), dx = 0, dy = 0, id = 'hmb' + (++uid);
    let defs = '', g = '';
    for (let k = 0; k <= 4; k++) { const y = base - (base - top) * k / 4; g += `<line x1="${padL}" x2="${w - 4}" y1="${y}" y2="${y}" class="hm-gl"/><text x="${padL - 8}" y="${y + 4}" class="hm-ax" text-anchor="end">${Math.round(M * k / 4)}</text>`; }
    g += `<line class="hm-floor-l" x1="${padL}" x2="${w - 4}" y1="${base}" y2="${base}" stroke="#CBD5E1" stroke-width="1.5"/>`;
    labels.forEach((lab, i) => {
      const x = padL + slot * i + (slot - bw) / 2 - dx / 2; let y = base, last = null, parts = '';
      series.forEach((s, si) => {
        const v = s[i] || 0; if (!v) return; const c = colors(i, si), hh = (base - top) * v / M, y1 = y - hh, gid = `${id}_${i}_${si}`;
        defs += `<linearGradient id="${gid}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${shade(c, .15)}"/><stop offset="1" stop-color="${c}"/></linearGradient>`;
        const topSeg = !series.slice(si + 1).some(s2 => s2[i]), r = topSeg ? Math.min(6, bw / 4, hh) : 0;
        parts += r ? `<path d="M${x} ${y}V${y1 + r}Q${x} ${y1} ${x + r} ${y1}H${x + bw - r}Q${x + bw} ${y1} ${x + bw} ${y1 + r}V${y}Z" fill="url(#${gid})"/>` : `<rect x="${x}" y="${y1}" width="${bw}" height="${hh}" fill="url(#${gid})"/>`;
        y = y1; last = c;
      });
      g += `<g class="hm-bar" data-i="${i}" style="animation-delay:${i * 60}ms"><title>${esc(lab)} : ${tot[i]}${unit}</title>${parts}<rect x="${x}" y="${top}" width="${bw + dx}" height="${base - top}" fill="transparent"/></g>`;
      g += `<text x="${x + (bw + dx) / 2}" y="${y - dy - 7}" text-anchor="middle" class="hm-val">${tot[i] || ''}</text><text x="${x + (bw + dx) / 2}" y="${base + 20}" text-anchor="middle" class="hm-lab">${esc(lab)}</text>`;
    });
    const el = document.createElement('div'); el.innerHTML = `<svg viewBox="0 0 ${w} ${h}" class="hm-svg"><defs>${defs}</defs>${g}</svg>`;
    if (onClick) $$('.hm-bar', el).forEach(b => b.onclick = () => onClick(+b.dataset.i));
    return el;
  }
  /* Courbe avec surface en dégradé */
  function areaChart({ labels, values, color = '#10B981', color2 = '#0EA5E9', onClick, w = 600, h = 230, fmt = v => v }) {
    const padL = 52, base = h - 34, top = 20, M = nice(Math.max(1, ...values)), n = values.length, id = 'hma' + (++uid);
    const X = i => padL + (w - padL - 14) * (n === 1 ? .5 : i / (n - 1)), Y = v => base - (base - top) * v / M;
    let p = `M${X(0)} ${Y(values[0])}`; for (let i = 1; i < n; i++) { const xm = (X(i - 1) + X(i)) / 2; p += ` C${xm} ${Y(values[i - 1])} ${xm} ${Y(values[i])} ${X(i)} ${Y(values[i])}`; }
    let g = '';
    for (let k = 0; k <= 4; k++) { const y = base - (base - top) * k / 4; g += `<line x1="${padL}" x2="${w - 4}" y1="${y}" y2="${y}" class="hm-gl"/><text x="${padL - 8}" y="${y + 4}" class="hm-ax" text-anchor="end">${Math.round(M * k / 4).toLocaleString('fr-FR')}</text>`; }
    g += `<path d="${p} L${X(n - 1)} ${base} L${X(0)} ${base}Z" fill="url(#${id}f)"/><path d="${p}" class="hm-line" stroke="url(#${id}s)" filter="url(#${id}sh)"/>`;
    values.forEach((v, i) => { g += `<circle class="hm-dot" data-i="${i}" cx="${X(i)}" cy="${Y(v)}" r="5" fill="#fff" stroke="${color}" stroke-width="3"><title>${esc(labels[i])} : ${fmt(v)}</title></circle><text x="${X(i)}" y="${base + 20}" text-anchor="middle" class="hm-lab">${esc(labels[i])}</text>`; if (v) g += `<text x="${X(i)}" y="${Y(v) - 12}" text-anchor="middle" class="hm-val" style="font-size:11px">${v.toLocaleString('fr-FR')}</text>`; });
    const el = document.createElement('div');
    el.innerHTML = `<svg viewBox="0 0 ${w} ${h}" class="hm-svg"><defs><linearGradient id="${id}f" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${color}" stop-opacity=".35"/><stop offset="1" stop-color="${color2}" stop-opacity="0"/></linearGradient><linearGradient id="${id}s" x1="0" x2="1"><stop offset="0" stop-color="${color}"/><stop offset="1" stop-color="${color2}"/></linearGradient><filter id="${id}sh" x="-10%" y="-30%" width="120%" height="160%"><feDropShadow dx="0" dy="6" stdDeviation="5" flood-color="${color}" flood-opacity=".35"/></filter></defs>${g}</svg>`;
    if (onClick) $$('.hm-dot', el).forEach(d => d.onclick = () => onClick(+d.dataset.i));
    return el;
  }
  /* Anneau des métiers */
  function donut3d(items, centerLabel, onClick) {
    const total = items.reduce((a, b) => a + b.value, 0) || 1, cx = 100, R = 92, r0 = 50;
    const arc = (a0, a1) => { a1 = Math.min(a1, a0 + Math.PI * 2 - 1e-4); const P = (a, r) => [cx + r * Math.cos(a), cx + r * Math.sin(a)], L = a1 - a0 > Math.PI ? 1 : 0, [x0, y0] = P(a0, R), [x1, y1] = P(a1, R), [x2, y2] = P(a1, r0), [x3, y3] = P(a0, r0); return `M${x0} ${y0}A${R} ${R} 0 ${L} 1 ${x1} ${y1}L${x2} ${y2}A${r0} ${r0} 0 ${L} 0 ${x3} ${y3}Z`; };
    let a = -Math.PI / 2, paths = '';
    items.forEach(it => { const a1 = a + it.value / total * Math.PI * 2; paths += `<path class="hm-seg" d="${arc(a, a1)}" fill="${it.color}" stroke="#fff" stroke-width="1.5"/>`; a = a1; });
    const el = document.createElement('div'); el.className = 'hm-pie';
    el.innerHTML = `<div class="hm-p3"><svg viewBox="0 0 200 200" class="hm-donut">${paths}</svg><div class="hm-pc"><b>${total}</b><span>${esc(centerLabel)}</span></div></div>
      <div class="hm-leg">${items.map((it, i) => `<button type="button" class="hm-li" data-i="${i}" style="--c:${it.color}"><i style="background:${it.color}"></i>${esc(it.label)}<b>${it.value}</b><em>${Math.round(it.value / total * 100)}%</em></button>`).join('')}</div>`;
    if (onClick) $$('.hm-li', el).forEach(b => b.onclick = () => onClick(+b.dataset.i));
    return el;
  }
  const card = (title, sub, cls = '') => { const c = document.createElement('div'); c.className = 'hm-c ' + cls; c.innerHTML = `<h4>${title}</h4><div class="sub">${sub}</div>`; return c; };
  const STC = { 'Terminée': ['#34D399', '#059669'], 'Ouverte': ['#60A5FA', '#2563EB'], 'Annulée': ['#FB7185', '#E11D48'] };

  function renderCharts() {
    const wrap = $('#hm-charts-wrap'); if (!wrap) return;
    const req = readReq(), cli = readCli(), pros = readPros();
    const sig = JSON.stringify([req.map(r => [+r.date, r.metier, r.status, r.price]), cli.map(r => +r.date), pros.map(r => +r.date), d0().getDate(), innerWidth < 700, $$('#approved > .row').map(r => r.textContent.length)]);
    if (sig === wrap.dataset.sig) return; wrap.dataset.sig = sig;
    wrap.innerHTML = '<div class="hm-title">📈 Graphiques <span class="hm-chip">cliquez sur un élément pour ouvrir la liste</span></div><div class="hm-charts"></div>';
    const grid = $('.hm-charts', wrap);
    const days = [...Array(7)].map((_, i) => d0(6 - i));
    const dl = d => same(d, d0()) ? "Auj." : d.toLocaleDateString('fr-FR', { weekday: 'short', day: 'numeric' }).replace('.', '');

    /* 1. Demandes par jour */
    const perDay = days.map(d => req.filter(r => same(r.date, d)).length);
    const c1 = card('Demandes par jour', `<span>7 derniers jours</span><span class="hm-chip">${req.length} demandes</span>`);
    c1.appendChild(bars3d({ labels: days.map(dl), series: [perDay], colors: i => PAL[i % PAL.length], h: 330, onClick: i => openTab('requests', F.day(days[i])) }));
    grid.appendChild(c1);

    /* 2. Métiers */
    const byM = {}; req.forEach(r => byM[r.metier] = (byM[r.metier] || 0) + 1);
    const mItems = Object.entries(byM).sort((a, b) => b[1] - a[1]).map(([label, value], i) => ({ label, value, color: PAL[i % PAL.length] }));
    const c2 = card('Demandes par métier', '<span>Les métiers les plus demandés</span>', 's5');
    c2.appendChild(mItems.length ? donut3d(mItems, 'demandes', i => openTab('requests', F.metier(mItems[i].label))) : Object.assign(document.createElement('p'), { className: 'muted', textContent: 'Pas encore de données.' }));
    grid.appendChild(c2);

    /* 3. Revenus */
    const done = req.filter(r => /termin/i.test(r.status));
    const rev = days.map(d => done.filter(r => same(r.date, d)).reduce((a, r) => a + r.price, 0)), totRev = rev.reduce((a, b) => a + b, 0);
    const avg = done.filter(r => r.price).length ? Math.round(totRev / done.filter(r => r.price).length) : 0;
    const c3 = card('Montant des interventions terminées', `<span>Total 7 jours · panier moyen ${fmtDH(avg)}</span><span class="big">${fmtDH(totRev)}</span>`);
    c3.appendChild(areaChart({ labels: days.map(dl), values: rev, fmt: fmtDH, h: 300, onClick: i => openTab('requests', { label: 'Terminées le ' + days[i].toLocaleDateString('fr-FR'), fn: r => same(r.date, days[i]) && /termin/i.test(r.status) }) }));
    grid.appendChild(c3);

    /* 4. Statuts */
    const byS = {}; req.forEach(r => byS[r.status] = (byS[r.status] || 0) + 1);
    const okN = req.filter(r => /termin/i.test(r.status)).length, pct = req.length ? Math.round(okN / req.length * 100) : 0, C = 2 * Math.PI * 62;
    const c4 = card('Statut des demandes', '<span>Taux de demandes menées à bien</span>', 's5');
    const sEl = document.createElement('div'); sEl.className = 'hm-st';
    sEl.innerHTML = `<div class="hm-gauge"><svg viewBox="0 0 150 150"><defs><linearGradient id="hmgg" x1="0" x2="1" y1="0" y2="1"><stop offset="0" stop-color="#34D399"/><stop offset="1" stop-color="#0EA5E9"/></linearGradient></defs>
      <circle class="hm-track" cx="75" cy="75" r="62" fill="none" stroke="#EEF2F7" stroke-width="16"/><circle class="hm-arc" cx="75" cy="75" r="62" fill="none" stroke="url(#hmgg)" stroke-width="16" stroke-linecap="round" stroke-dasharray="${C}" stroke-dashoffset="${C}"/></svg>
      <div class="c"><b>${pct}%</b><span>terminées</span></div></div>
      <div style="flex:1;min-width:170px">${Object.entries(byS).sort((a, b) => b[1] - a[1]).map(([s, v]) => { const c = STC[s] || ['#FBBF24', '#D97706']; return `<button type="button" class="hm-sb" data-s="${esc(s)}"><div class="t"><span>${esc(s)}</span><span>${v}</span></div><div class="tr"><div style="width:${v / req.length * 100}%;--c1:${c[0]};--c2:${c[1]}"></div></div></button>`; }).join('')}</div>`;
    $$('.hm-sb', sEl).forEach(b => b.onclick = () => openTab('requests', F.status(b.dataset.s)));
    c4.appendChild(sEl); grid.appendChild(c4);
    requestAnimationFrame(() => setTimeout(() => { const a = $('.hm-arc', sEl); if (a) a.style.strokeDashoffset = C * (1 - pct / 100); }, 60));

    /* 6. Classement des artisans */
    const ranked = $$('#approved > .row').map(tr => { const t = tr.textContent, m = /(\d+)\s*intervention/.exec(t), r = /★\s*([\d.]+)\s*\((\d+)\)/.exec(t);
      return { tr, name: ($('strong', tr)?.textContent || '?').trim(), n: m ? +m[1] : 0, note: r ? +r[1] : null, avis: r ? +r[2] : 0, avail: $$('.pill', tr).some(p => p.textContent.trim() === 'Disponible') }; })
      .sort((a, b) => b.n - a.n || (b.note || 0) - (a.note || 0)).slice(0, 8);
    const c6 = card('Classement des artisans', `<span>Par nombre d’interventions</span><span class="hm-chip">top ${ranked.length}</span>`);
    const rEl = document.createElement('div'); rEl.className = 'hm-rank'; const maxN = Math.max(1, ...ranked.map(a => a.n));
    rEl.innerHTML = ranked.length ? ranked.map((a, i) => { const c = PAL[i % PAL.length], ini = a.name.split(/\s+/).map(w => w[0] || '').join('').slice(0, 2).toUpperCase();
      return `<button type="button" class="hm-ri" data-i="${i}" title="${esc(a.name)}"><span class="av" style="background:linear-gradient(135deg,${c},${shade(c, -.35)})">${['🥇', '🥈', '🥉'][i] || esc(ini)}</span><span class="nm">${esc(a.name)}<i class="${a.avail ? 'on' : ''}"></i></span><span class="tr"><span style="width:${Math.max(3, a.n / maxN * 100)}%;--c:${c};--c2:${shade(c, .35)};animation-delay:${i * 70}ms"></span></span><b>${a.n}</b><em>${a.note != null ? '★ ' + a.note.toFixed(1) : '—'}</em></button>`; }).join('') : '<p class="muted">Pas encore d’artisan validé.</p>';
    $$('.hm-ri', rEl).forEach(b => { const a = ranked[+b.dataset.i]; b.onclick = () => openTab('approved', { label: 'Artisan : ' + a.name, fn: r => r.tr === a.tr }); });
    c6.appendChild(rEl); grid.appendChild(c6);

    /* 7. Étapes des demandes (entonnoir) */
    const rel = req.filter(r => !/ouvert|annul/i.test(r.status)).length, fin = okN, tot = req.length || 1;
    const c7 = card('Parcours des demandes', '<span>Où se perdent les demandes ?</span>', 's5');
    const fEl = document.createElement('div');
    const steps = [['Demandes', req.length, '#818CF8', '#4F46E5', () => openTab('requests')],
      ['Mises en relation', rel, '#F472B6', '#DB2777', () => openTab('requests', { label: 'Mises en relation', fn: r => !/ouvert|annul/i.test(r.status) })],
      ['Terminées', fin, '#34D399', '#059669', () => openTab('requests', { label: 'Interventions terminées', fn: r => /termin/i.test(r.status) })]];
    fEl.innerHTML = '<div class="hm-fun">' + steps.map((st, i) => (i ? `<div class="hm-fa">▼ ${steps[i - 1][1] ? Math.round(st[1] / steps[i - 1][1] * 100) : 0} %</div>` : '') +
      `<button type="button" class="hm-fs" data-i="${i}" style="--w:${46 + 54 * st[1] / tot}%;--c1:${st[2]};--c2:${st[3]};animation-delay:${i * 120}ms"><b>${st[1]}</b><span>${st[0]}</span></button>`).join('') + '</div>' +
      `<div class="hm-fnote">${Object.entries(byS).filter(([k]) => !/termin/i.test(k)).map(([k, v]) => `<button type="button" class="hm-chip hm-fk" data-s="${esc(k)}">${esc(k)} : ${v}</button>`).join('')}<span class="hm-chip" style="background:#DCFCE7;color:#166534">Réussite globale ${Math.round(fin / tot * 100)} %</span></div>`;
    $$('.hm-fs', fEl).forEach(b => b.onclick = steps[+b.dataset.i][4]);
    $$('.hm-fk', fEl).forEach(b => b.onclick = () => openTab('requests', F.status(b.dataset.s)));
    c7.appendChild(fEl); grid.appendChild(c7);

    /* 5. Inscriptions (14 jours, 7 sur téléphone) */
    const nD = innerWidth < 700 ? 7 : 14;
    const d14 = [...Array(nD)].map((_, i) => d0(nD - 1 - i));
    const sc = d14.map(d => cli.filter(r => same(r.date, d)).length), sp = d14.map(d => pros.filter(r => same(r.date, d)).length);
    const c5 = card('Nouvelles inscriptions', `<span>${nD} derniers jours</span><span class="hm-legend2"><span><i style="background:#06B6D4"></i>Clients</span><span><i style="background:#8B5CF6"></i>Artisans</span></span>`, 's12');
    c5.appendChild(bars3d({ labels: d14.map(d => same(d, d0()) ? 'Auj.' : d.getDate() + '/' + (d.getMonth() + 1)), series: [sc, sp], colors: (i, si) => si ? '#8B5CF6' : '#06B6D4', w: nD === 7 ? 600 : 1000, h: 260,
      onClick: i => openTab('clients', { label: 'Clients inscrits le ' + d14[i].toLocaleDateString('fr-FR'), fn: r => same(r.date, d14[i]) }) }));
    grid.appendChild(c5);
  }

  /* ---------------- Spécialités repliées ---------------- */
  const collapse = root => $$('.row .main > div', root).forEach(d => {
    if (d.dataset.hm) return;
    const ps = [...d.children].filter(e => e.classList.contains('pill')); if (ps.length !== d.children.length || ps.length <= 5) return;
    d.dataset.hm = '1'; ps.slice(4).forEach(p => p.classList.add('hm-hidden'));
    const more = document.createElement('span'); more.className = 'pill hm-more'; more.textContent = `+${ps.length - 4} autres`;
    more.onclick = () => { const open = more.dataset.open === '1'; ps.slice(4).forEach(p => p.classList.toggle('hm-hidden', open)); more.dataset.open = open ? '0' : '1'; more.textContent = open ? `+${ps.length - 4} autres` : 'Réduire'; };
    d.appendChild(more);
  });

  /* ---------------- Export Excel (.xlsx, sans bibliothèque externe) ---------------- */
  const CRC = (() => { const t = new Uint32Array(256); for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
  const crc32 = u => { let c = 0xFFFFFFFF; for (let i = 0; i < u.length; i++) c = CRC[(c ^ u[i]) & 255] ^ (c >>> 8); return (c ^ 0xFFFFFFFF) >>> 0; };
  function zip(files) {
    const enc = new TextEncoder(), parts = [], central = []; let off = 0;
    const dt = new Date(), T = (dt.getHours() << 11) | (dt.getMinutes() << 5) | (dt.getSeconds() >> 1), D = ((dt.getFullYear() - 1980) << 9) | ((dt.getMonth() + 1) << 5) | dt.getDate();
    files.forEach(f => {
      const name = enc.encode(f.name), data = enc.encode(f.data), crc = crc32(data);
      const h = new DataView(new ArrayBuffer(30));
      [[0, 0x04034b50, 4], [4, 20, 2], [6, 0x0800, 2], [8, 0, 2], [10, T, 2], [12, D, 2], [14, crc, 4], [18, data.length, 4], [22, data.length, 4], [26, name.length, 2], [28, 0, 2]].forEach(([o, v, n]) => n === 4 ? h.setUint32(o, v, true) : h.setUint16(o, v, true));
      parts.push(new Uint8Array(h.buffer), name, data);
      const c = new DataView(new ArrayBuffer(46));
      [[0, 0x02014b50, 4], [4, 20, 2], [6, 20, 2], [8, 0x0800, 2], [10, 0, 2], [12, T, 2], [14, D, 2], [16, crc, 4], [20, data.length, 4], [24, data.length, 4], [28, name.length, 2], [42, off, 4]].forEach(([o, v, n]) => n === 4 ? c.setUint32(o, v, true) : c.setUint16(o, v, true));
      central.push(new Uint8Array(c.buffer), name);
      off += 30 + name.length + data.length;
    });
    const cs = central.reduce((a, b) => a + b.length, 0), e = new DataView(new ArrayBuffer(22));
    e.setUint32(0, 0x06054b50, true); e.setUint16(8, files.length, true); e.setUint16(10, files.length, true); e.setUint32(12, cs, true); e.setUint32(16, off, true);
    return new Blob([...parts, ...central, new Uint8Array(e.buffer)], { type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' });
  }
  const xesc = s => String(s ?? '').replace(/[\x00-\x08\x0B\x0C\x0E-\x1F]/g, '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const colL = i => { let s = ''; i++; while (i) { const m = (i - 1) % 26; s = String.fromCharCode(65 + m) + s; i = Math.floor((i - 1) / 26); } return s; };
  const NS = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main', NR = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships', XH = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
  function xlsx(sheets) {
    const used = new Set(), names = sheets.map(sh => { let n = String(sh.name).replace(/[\[\]:*?\/\\]/g, '').slice(0, 31) || 'Feuille', k = 2; while (used.has(n)) n = n.slice(0, 28) + ' ' + k++; used.add(n); return n; });
    const files = [], defs = [];
    sheets.forEach((sh, si) => {
      const rows = (sh.rows.length ? sh.rows : [['(vide)']]).map(r => r.map(v => String(v ?? '').replace(/\s+/g, ' ').trim()));
      const head = rows[0], nc = Math.max(...rows.map(r => r.length));
      const widths = [...Array(nc)].map((_, c) => Math.min(60, Math.max(9, ...rows.map(r => (r[c] || '').length + 3))));
      const body = rows.map((r, ri) => `<row r="${ri + 1}">` + r.map((v, ci) => {
        const ref = colL(ci) + (ri + 1);
        if (ri === 0) return `<c r="${ref}" t="inlineStr" s="1"><is><t>${xesc(v)}</t></is></c>`;
        const m = /^(\d{1,9})(\s*DH)?$/.exec(v);
        if (m && (m[2] || /^(valeur|prix)/i.test(head[ci] || ''))) return `<c r="${ref}" s="${m[2] ? 2 : 0}"><v>${+m[1]}</v></c>`;
        return v ? `<c r="${ref}" t="inlineStr"><is><t xml:space="preserve">${xesc(v)}</t></is></c>` : '';
      }).join('') + '</row>').join('');
      const last = colL(nc - 1) + rows.length;
      if (rows.length > 1) defs.push(`<definedName name="_xlnm._FilterDatabase" localSheetId="${si}" hidden="1">'${xesc(names[si]).replace(/'/g, "''")}'!$A$1:$${colL(nc - 1)}$${rows.length}</definedName>`);
      files.push({ name: `xl/worksheets/sheet${si + 1}.xml`, data: `${XH}<worksheet xmlns="${NS}"><sheetViews><sheetView workbookViewId="0"${si ? '' : ' tabSelected="1"'}><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews><cols>${widths.map((w, i) => `<col min="${i + 1}" max="${i + 1}" width="${w}" customWidth="1"/>`).join('')}</cols><sheetData>${body}</sheetData>${rows.length > 1 ? `<autoFilter ref="A1:${last}"/>` : ''}</worksheet>` });
    });
    const n = sheets.length;
    files.unshift(
      { name: '[Content_Types].xml', data: `${XH}<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>${names.map((_, i) => `<Override PartName="/xl/worksheets/sheet${i + 1}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>`).join('')}</Types>` },
      { name: '_rels/.rels', data: `${XH}<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="${NR}/officeDocument" Target="xl/workbook.xml"/></Relationships>` },
      { name: 'xl/workbook.xml', data: `${XH}<workbook xmlns="${NS}" xmlns:r="${NR}"><sheets>${names.map((nm, i) => `<sheet name="${xesc(nm)}" sheetId="${i + 1}" r:id="rId${i + 1}"/>`).join('')}</sheets>${defs.length ? `<definedNames>${defs.join('')}</definedNames>` : ''}</workbook>` },
      { name: 'xl/_rels/workbook.xml.rels', data: `${XH}<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">${names.map((_, i) => `<Relationship Id="rId${i + 1}" Type="${NR}/worksheet" Target="worksheets/sheet${i + 1}.xml"/>`).join('')}<Relationship Id="rId${n + 1}" Type="${NR}/styles" Target="styles.xml"/></Relationships>` },
      { name: 'xl/styles.xml', data: `${XH}<styleSheet xmlns="${NS}"><numFmts count="1"><numFmt numFmtId="164" formatCode="#,##0 &quot;DH&quot;"/></numFmts><fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font></fonts><fills count="3"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill><fill><patternFill patternType="solid"><fgColor rgb="FF4F46E5"/><bgColor indexed="64"/></patternFill></fill></fills><borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders><cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs><cellXfs count="3"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/><xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/><xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/></cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>` });
    return zip(files);
  }
  const download = (name, sheets) => {
    const a = document.createElement('a'); a.href = URL.createObjectURL(xlsx(sheets));
    a.download = name + '_' + new Date().toISOString().slice(0, 10) + '.xlsx'; document.body.appendChild(a); a.click();
    setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 1000);
  };
  const tableRows = (tbodyId, onlyVisible) => {
    const tb = document.getElementById(tbodyId); if (!tb) return [];
    const head = $$('thead th', tb.closest('table')).map(th => th.textContent.trim());
    const keep = head.map((h, i) => h ? i : -1).filter(i => i >= 0);
    const body = $$('tr', tb).filter(tr => !onlyVisible || !tr.classList.contains('hm-frow')).map(tr => keep.map(i => tr.cells[i]?.textContent || ''));
    return [keep.map(i => head[i]), ...body];
  };
  const proRows = (listId, onlyVisible) => {
    const rows = $$('#' + listId + ' > .row').filter(r => !onlyVisible || !r.classList.contains('hm-frow')).map(r => {
      const m = $('.main', r), pills = $$('.main > .pill', r).map(p => p.textContent.trim()), mut = $$('.main > .muted', r).map(e => e.textContent.trim());
      const spec = $$('.main > div:not(.muted) .pill:not(.hm-more)', r).map(p => p.textContent.trim()).join(', ');
      const info = (mut[0] || '').split(' · ');
      return [$('strong', m)?.textContent.trim(), pills.join(', '), info[0] || '', info[1] || '', (info.find(x => /inscrit le/.test(x)) || '').replace('inscrit le ', ''), mut[1] || '', spec];
    });
    return [['Nom', 'Statut', 'Téléphone', 'Quartier', 'Inscrit le', 'Activité', 'Spécialités'], ...rows];
  };
  const statRows = () => [['Indicateur', 'Valeur'], ...$$('.stat', stats || document).map(c => [($('.l', c)?.textContent || '').trim(), ($('.n', c)?.textContent || '').trim()])];
  const EXPORTS = [
    ['📋 Demandes (7 jours)', 'demandes', () => tableRows('requests'), 'Demandes'],
    ['👥 Clients inscrits', 'clients', () => tableRows('clients'), 'Clients'],
    ['🛠️ Artisans validés', 'artisans_valides', () => proRows('approved'), 'Artisans validés'],
    ['🧑‍🔧 Artisans à valider', 'artisans_a_valider', () => proRows('pending'), 'Artisans à valider'],
    ['📊 Chiffres clés', 'chiffres_cles', statRows, 'Chiffres clés']
  ];
  const refreshBtn = $('#refresh');
  if (refreshBtn && !$('#hm-export')) {
    const css2 = document.createElement('style'); css2.textContent = `
      .hm-exp{position:relative;display:inline-block;margin-left:6px}
      #hm-export{font-size:13px;min-height:32px;padding:4px 14px;font-weight:700;background:linear-gradient(135deg,#10B981,#0EA5E9);color:#fff;border:0;box-shadow:0 6px 14px -6px #10B981}
      #hm-export:hover{filter:brightness(1.08);background:linear-gradient(135deg,#10B981,#0EA5E9)!important}
      .hm-menu{position:absolute;top:calc(100% + 8px);left:0;z-index:40;min-width:250px;background:#fff;border-radius:14px;padding:6px;border:1px solid #E5E7EB;
        box-shadow:0 20px 40px -12px rgba(15,23,42,.3);display:none;font-size:14px;font-weight:500;text-transform:none;letter-spacing:0}
      .hm-menu.open{display:block;animation:hmIn .2s ease}
      .hm-menu button{all:unset;box-sizing:border-box;display:flex;justify-content:space-between;width:100%;padding:9px 12px;border-radius:9px;cursor:pointer;color:#0F172A}
      .hm-menu button:hover{background:#F0FDF4}.hm-menu button em{font-style:normal;color:#94A3B8;font-size:12px}
      .hm-menu hr{border:0;border-top:1px solid #F1F5F9;margin:4px 0}
      .hm-fbar .hm-fx{margin-left:auto;background:#fff}.hm-fbar .hm-fx~button{margin-left:0}.hm-fbar .hm-xtra{background:#fff;color:#4F46E5}`;
    document.head.appendChild(css2);
    const wrapE = document.createElement('span'); wrapE.className = 'hm-exp';
    wrapE.innerHTML = `<button type="button" id="hm-export">⬇ Exporter Excel</button><div class="hm-menu" role="menu"></div>`;
    refreshBtn.after(wrapE);
    const menu = $('.hm-menu', wrapE);
    const fill = () => {
      menu.innerHTML = EXPORTS.map((e, i) => `<button type="button" data-x="${i}">${e[0]}<em>${Math.max(0, e[2]().length - 1)} lignes</em></button>`).join('') + '<hr><button type="button" data-x="all"><strong>📗 Tout dans un seul fichier Excel</strong><em>5 onglets</em></button>';
      $$('[data-x]', menu).forEach(b => b.onclick = () => {
        if (b.dataset.x === 'all') download('hand_admin', EXPORTS.map(e => ({ name: e[3], rows: e[2]() })));
        else { const e = EXPORTS[+b.dataset.x]; download(e[1], [{ name: e[3], rows: e[2]() }]); }
        menu.classList.remove('open');
      });
    };
    $('#hm-export', wrapE).onclick = e => { e.stopPropagation(); fill(); menu.classList.toggle('open'); };
    document.addEventListener('click', e => { if (!wrapE.contains(e.target)) menu.classList.remove('open'); });
  }
  /* bouton "Exporter ces résultats" dans la barre de filtre */
  const _apply = applyFilter;
  applyFilter = function () {
    _apply();
    const bar = $('.hm-fbar'); if (!bar || !filter) return;
    const b = document.createElement('button'); b.type = 'button'; b.className = 'hm-fx'; b.textContent = '⬇ Exporter ces résultats (Excel)';
    const tab = filter.tab, name = filter.label.normalize('NFD').replace(/[^\w]+/g, '_').toLowerCase();
    b.onclick = () => download(name, [{ name: filter.label, rows: tab === 'approved' ? proRows('approved', true) : tableRows(tab, true) }]);
    $('button', bar).before(b);
  };

  /* ---------------- Préférences (mémorisées dans ce navigateur) ---------------- */
  const pref = (k, v) => { try { if (v === undefined) return localStorage.getItem('hm_' + k); localStorage.setItem('hm_' + k, v); } catch (e) { return null; } };

  const css3 = document.createElement('style'); css3.id = 'hand-modern-css-3'; css3.textContent = `
  .hm-tools{display:flex;align-items:center;gap:8px;flex:1;justify-content:flex-end;min-width:0}
  .hm-search{position:relative;display:flex;align-items:center;gap:8px;background:#F1F5F9;border:1px solid transparent;border-radius:12px;padding:0 10px;width:min(380px,100%);transition:.2s}
  .hm-search:focus-within{background:#fff;border-color:#A5B4FC;box-shadow:0 0 0 4px rgba(99,102,241,.15)}
  .hm-search input{all:unset;flex:1;padding:8px 0;font-size:13.5px;min-width:0}
  .hm-search kbd{font:600 11px system-ui;color:#94A3B8;border:1px solid #CBD5E1;border-radius:6px;padding:1px 6px}
  .hm-res{position:absolute;top:calc(100% + 8px);left:0;right:0;min-width:320px;max-height:430px;overflow:auto;background:#fff;border:1px solid #E5E7EB;border-radius:14px;
        box-shadow:0 20px 40px -12px rgba(15,23,42,.3);padding:6px;display:none;z-index:50}
  .hm-res.open{display:block;animation:hmIn .18s ease}
  .hm-rg{font-size:10.5px;font-weight:800;text-transform:uppercase;letter-spacing:.08em;color:#94A3B8;padding:8px 10px 4px}
  .hm-r{all:unset;box-sizing:border-box;cursor:pointer;display:flex;gap:10px;align-items:center;width:100%;padding:8px 10px;border-radius:10px}
  .hm-r.sel,.hm-r:hover{background:#EEF2FF}
  .hm-r .ic{font-size:17px;flex:none}.hm-r .t{font-size:13.5px;font-weight:600;line-height:1.3}.hm-r .s{font-size:12px;color:var(--muted);line-height:1.3}
  .hm-r mark{background:#FDE68A;color:inherit;border-radius:3px;padding:0 1px}
  .hm-empty{padding:16px;color:var(--muted);font-size:13px;text-align:center}
  .hm-ib{all:unset;cursor:pointer;flex:none;width:36px;height:36px;border-radius:11px;display:grid;place-items:center;font-size:16px;background:#F1F5F9;transition:.15s}
  .hm-ib:hover{background:#E0E7FF}.hm-ib.on{background:linear-gradient(135deg,#F59E0B,#F43F5E);box-shadow:0 6px 14px -6px #F43F5E}
  .hm-hit{animation:hmHit 2.4s ease}@keyframes hmHit{0%,70%{background:#FEF9C3;box-shadow:0 0 0 3px #FDE047}}
  .hm-toasts{position:fixed;right:18px;bottom:18px;z-index:100;display:flex;flex-direction:column;gap:10px;align-items:flex-end;pointer-events:none}
  .hm-toast{all:unset;pointer-events:auto;cursor:pointer;display:flex;gap:10px;align-items:center;max-width:360px;padding:12px 16px;border-radius:14px;color:#fff;font-size:13.5px;font-weight:600;
        background:linear-gradient(135deg,#6366F1,#EC4899);box-shadow:0 18px 30px -12px rgba(99,102,241,.6);animation:hmToast .35s cubic-bezier(.2,.8,.2,1);transition:.5s}
  .hm-toast.out{opacity:0;transform:translateX(30px)}
  @keyframes hmToast{from{opacity:0;transform:translateY(20px) scale(.95)}}
  .hm-rank{display:flex;flex-direction:column;gap:4px}
  .hm-ri{all:unset;box-sizing:border-box;cursor:pointer;display:grid;grid-template-columns:34px minmax(90px,170px) 1fr 30px 52px;align-items:center;gap:10px;padding:6px 8px;border-radius:12px}
  .hm-ri:hover{background:#F5F6FF}
  .hm-ri .av{width:34px;height:34px;border-radius:11px;display:grid;place-items:center;color:#fff;font-size:12px;font-weight:800;box-shadow:0 6px 12px -6px rgba(0,0,0,.45)}
  .hm-ri .nm{font-size:13px;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
  .hm-ri .nm i{display:inline-block;width:7px;height:7px;border-radius:50%;background:#CBD5E1;margin-left:6px;vertical-align:1px}.hm-ri .nm i.on{background:#10B981;box-shadow:0 0 0 3px rgba(16,185,129,.2)}
  .hm-ri .tr{height:12px;border-radius:999px;background:#F1F5F9;overflow:hidden}
  .hm-ri .tr span{display:block;height:100%;border-radius:999px;background:linear-gradient(90deg,var(--c),var(--c2));box-shadow:inset 0 2px 0 rgba(255,255,255,.35);animation:hmW 1s cubic-bezier(.2,.8,.2,1) both;transform-origin:left}
  .hm-ri b{text-align:right;font-weight:800}.hm-ri em{font-style:normal;font-size:12px;color:#D97706;font-weight:700;text-align:right}
  .hm-fun{display:flex;flex-direction:column;align-items:center;gap:2px;padding:8px 0 4px}
  .hm-fs{all:unset;cursor:pointer;box-sizing:border-box;width:var(--w);display:flex;align-items:baseline;justify-content:center;gap:10px;padding:15px 10px;color:#fff;
        background:linear-gradient(180deg,var(--c1),var(--c2));clip-path:polygon(0 0,100% 0,93% 100%,7% 100%);transition:transform .2s;animation:hmIn .6s cubic-bezier(.2,.8,.2,1) both}
  .hm-fs:hover{transform:scale(1.04)}.hm-fs b{font-size:24px;font-weight:800;line-height:1}.hm-fs span{font-size:13px;font-weight:700}
  .hm-fa{font-size:11.5px;font-weight:800;color:var(--muted);padding:2px 0}
  .hm-fnote{display:flex;gap:8px;justify-content:center;margin-top:12px;flex-wrap:wrap}
  .hm-fk{all:unset;cursor:pointer;font-size:11px;font-weight:700;color:#BE123C;background:#FFE4E6;border-radius:999px;padding:2px 8px}
  @media (max-width:900px){
    .hm-tools{order:5;flex-basis:100%} .hm-search{width:auto;flex:1} .hm-search kbd{display:none} .hm-res{min-width:0}
    .hm-toasts{bottom:84px;right:10px;left:10px;align-items:stretch}
    .hm-ri{grid-template-columns:30px 1fr 60px 26px 46px;gap:8px}
  }
  /* ---------- Mode sombre ---------- */
  html.hm-dark{color-scheme:dark;--bg:#0B1020;--ink:#E2E8F0;--muted:#94A3B8;--line:#1F2940;--card:#121A2E;--accent-soft:#1E2445;--shadow:0 1px 2px rgba(0,0,0,.3),0 10px 30px -12px rgba(0,0,0,.7)}
  html.hm-dark body{background:radial-gradient(1200px 500px at 100% -10%,#1E1B4B 0,transparent 60%),radial-gradient(900px 500px at 20% 0,#3B0A2A 0,transparent 55%),#0B1020;color:#E2E8F0}
  html.hm-dark main>header{background:rgba(11,16,32,.8);border-color:#1F2940}
  html.hm-dark #who,html.hm-dark h1,html.hm-dark h2,html.hm-dark h4{color:#F1F5F9}
  html.hm-dark .card,html.hm-dark .hm-c,html.hm-dark .hm-t,html.hm-dark table{background:#121A2E;border-color:#1F2940;color:#E2E8F0}
  html.hm-dark .hm-t .ic,html.hm-dark .hm-ib,html.hm-dark .hm-search{background:#1A2238}
  html.hm-dark .hm-ib.on{background:linear-gradient(135deg,#F59E0B,#F43F5E)}
  html.hm-dark .hm-search:focus-within{background:#121A2E}
  html.hm-dark .hm-t.hot{background:linear-gradient(135deg,#3A1D0B,#2A1208);border-color:#9A3412}html.hm-dark .hm-t.hot .n{color:#FDBA74}
  html.hm-dark th{background:#172036;color:#94A3B8}html.hm-dark tbody tr:hover{background:#172036}html.hm-dark td,html.hm-dark th{border-color:#1F2940}
  html.hm-dark main>header button:not(.hm-ib),html.hm-dark .tab button:not(.ok):not(.primary),html.hm-dark .hm-fbar button,html.hm-dark input:not(.hm-search input){background:#1A2238;color:#E2E8F0;border-color:#2A3452}
  html.hm-dark .tab button.bad{color:#FCA5A5;border-color:#7F1D1D}
  html.hm-dark .pill{background:#1E2445;color:#C7D2FE}html.hm-dark .pill.g{background:#052E1B;color:#86EFAC}html.hm-dark .pill.o{background:#3A2A06;color:#FCD34D}html.hm-dark .pill.r{background:#3B0A0A;color:#FCA5A5}
  html.hm-dark .pill.hm-more{background:transparent;color:#A5B4FC}
  html.hm-dark .hm-fbar{background:linear-gradient(135deg,#1E1B4B,#3B0A2A);border-color:#3730A3}html.hm-dark .hm-fbar b{color:#A5B4FC}
  html.hm-dark .hm-menu,html.hm-dark .hm-res{background:#121A2E;border-color:#1F2940}html.hm-dark .hm-menu button{color:#E2E8F0}html.hm-dark .hm-menu button:hover{background:#1A2238}
  html.hm-dark .hm-r.sel,html.hm-dark .hm-r:hover,html.hm-dark .hm-li:hover,html.hm-dark .hm-sb:hover,html.hm-dark .hm-ri:hover{background:#1A2238}
  html.hm-dark .hm-gl{stroke:#1F2940}html.hm-dark .hm-val{fill:#F1F5F9}html.hm-dark .hm-lab{fill:#CBD5E1}html.hm-dark .hm-ax{fill:#64748B}
  html.hm-dark .hm-floor-l{stroke:#334155}html.hm-dark .hm-track{stroke:#1F2940}html.hm-dark .hm-seg{stroke:#121A2E}
  html.hm-dark .hm-sb .tr,html.hm-dark .hm-ri .tr{background:#1F2940}
  html.hm-dark .hm-chip{background:#1E2445;color:#A5B4FC}html.hm-dark .hm-title{color:#94A3B8}html.hm-dark .hm-title::after{background:linear-gradient(90deg,#334155,transparent)}
  html.hm-dark a{color:#93C5FD}html.hm-dark .hm-hit{animation:hmHitD 2.4s ease}@keyframes hmHitD{0%,70%{background:#3A3206;box-shadow:0 0 0 3px #CA8A04}}`;
  document.head.appendChild(css3);

  /* ---------------- Barre d'outils de l'en-tête ---------------- */
  const header = $('main > header'), logoSrc = $('header img')?.src;
  const tools = document.createElement('div'); tools.className = 'hm-tools';
  tools.innerHTML = `<div class="hm-search" role="search"><span aria-hidden="true">🔍</span><input type="search" placeholder="Rechercher un client, un artisan, une demande…" aria-label="Recherche globale"><kbd>Ctrl K</kbd><div class="hm-res" role="listbox"></div></div>
    <button type="button" class="hm-ib" id="hm-sound" title="Sons et notifications"></button><button type="button" class="hm-ib" id="hm-dark" title="Mode sombre"></button>`;
  if (header && !$('.hm-tools', header)) ($('#who', header) ? $('#who', header).before(tools) : header.appendChild(tools));

  /* ---------------- Mode sombre ---------------- */
  const darkBtn = $('#hm-dark');
  const setDark = on => { document.documentElement.classList.toggle('hm-dark', on); darkBtn.textContent = on ? '☀️' : '🌙'; darkBtn.title = on ? 'Mode clair' : 'Mode sombre'; pref('dark', on ? '1' : '0'); };
  setDark(pref('dark') === '1');
  darkBtn.onclick = () => setDark(!document.documentElement.classList.contains('hm-dark'));

  /* ---------------- Recherche globale ---------------- */
  const norm = s => (s || '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
  const sInput = $('.hm-search input'), sRes = $('.hm-res');
  const index = () => {
    const out = [];
    $$('#clients tr').forEach(tr => { if (!tr.cells[3]) return; out.push({ g: 'Clients', ic: '👥', tab: 'clients', tr, t: tr.cells[0].textContent.trim(), s: [1, 2, 3].map(i => tr.cells[i].textContent.trim()).join(' · ') }); });
    [['approved', 'Artisans validés'], ['pending', 'Artisans à valider']].forEach(([id, g]) => $$('#' + id + ' > .row').forEach(tr => out.push({ g, ic: '🛠️', tab: id, tr, t: ($('strong', tr)?.textContent || '').trim(), s: ($('.main > .muted', tr)?.textContent || '').trim(), x: $$('.pill', tr).map(p => p.textContent).join(' ') })));
    $$('#requests tr').forEach(tr => { if (!tr.cells[5]) return; out.push({ g: 'Demandes', ic: '📋', tab: 'requests', tr, t: tr.cells[1].textContent.trim() + ' — ' + tr.cells[2].textContent.trim(), s: [0, 3, 4, 5].map(i => tr.cells[i].textContent.trim()).join(' · ') }); });
    return out;
  };
  const hl = (txt, toks) => { let h = esc(txt); toks.forEach(k => { if (k.length < 2) return; const n = norm(h), i = n.indexOf(k); if (i >= 0 && !/[<>&]/.test(h.slice(i, i + k.length))) h = h.slice(0, i) + '<mark>' + h.slice(i, i + k.length) + '</mark>' + h.slice(i + k.length); }); return h; };
  let hits = [], sel = 0;
  const go = it => { sRes.classList.remove('open'); sInput.blur(); openTab(it.tab, { label: 'Recherche : ' + it.t, fn: r => r.tr === it.tr }); it.tr.classList.remove('hm-hit'); void it.tr.offsetWidth; it.tr.classList.add('hm-hit'); setTimeout(() => it.tr.scrollIntoView({ behavior: 'smooth', block: 'center' }), 350); };
  const runSearch = () => {
    const q = sInput.value.trim(); if (!q) { sRes.classList.remove('open'); return; }
    const toks = norm(q).split(/\s+/).filter(Boolean), qd = q.replace(/\D/g, '').replace(/^(00212|212|0)/, '');
    hits = index().filter(it => { const hay = norm(it.t + ' ' + it.s + ' ' + (it.x || '')); if (qd.length >= 4 && (it.t + it.s).replace(/\D/g, '').includes(qd)) return true; return toks.every(k => hay.includes(k)); }).slice(0, 12);
    sel = 0; let g = '';
    sRes.innerHTML = hits.length ? hits.map((it, i) => (it.g !== g ? `<div class="hm-rg">${esc(g = it.g)}</div>` : '') + `<button type="button" class="hm-r${i ? '' : ' sel'}" data-i="${i}"><span class="ic">${it.ic}</span><span><div class="t">${hl(it.t, toks)}</div><div class="s">${hl(it.s, toks)}</div></span></button>`).join('')
      : `<div class="hm-empty">Aucun résultat pour « ${esc(q)} »</div>`;
    $$('.hm-r', sRes).forEach(b => b.onmousedown = e => { e.preventDefault(); go(hits[+b.dataset.i]); });
    sRes.classList.add('open');
  };
  sInput.addEventListener('input', runSearch);
  sInput.addEventListener('focus', () => sInput.value && runSearch());
  sInput.addEventListener('blur', () => setTimeout(() => sRes.classList.remove('open'), 150));
  sInput.addEventListener('keydown', e => {
    const bs = $$('.hm-r', sRes);
    if (e.key === 'ArrowDown' || e.key === 'ArrowUp') { e.preventDefault(); if (!bs.length) return; sel = (sel + (e.key === 'ArrowDown' ? 1 : -1) + bs.length) % bs.length; bs.forEach((b, i) => b.classList.toggle('sel', i === sel)); bs[sel].scrollIntoView({ block: 'nearest' }); }
    else if (e.key === 'Enter' && hits[sel]) { e.preventDefault(); go(hits[sel]); }
    else if (e.key === 'Escape') { sInput.value = ''; sRes.classList.remove('open'); sInput.blur(); }
  });
  document.addEventListener('keydown', e => {
    const typing = /INPUT|TEXTAREA|SELECT/.test(document.activeElement?.tagName || '') || document.activeElement?.isContentEditable;
    if (((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') || (e.key === '/' && !typing)) { e.preventDefault(); sInput.focus(); sInput.select(); }
  });

  /* ---------------- Notifications (son + bulle + notification système) ---------------- */
  let audio = null, sound = pref('sound') === '1', unread = 0;
  const T0 = Date.now(), warming = () => Date.now() - T0 < 10000;
  const soundBtn = $('#hm-sound'), baseTitle = document.title;
  const ensureAudio = () => { try { audio = audio || new (window.AudioContext || window.webkitAudioContext)(); if (audio.state === 'suspended') audio.resume(); } catch (e) { } };
  const beep = () => { if (!audio) return; const t = audio.currentTime; [880, 1318.5].forEach((f, i) => { const o = audio.createOscillator(), g = audio.createGain(), s0 = t + i * .16; o.type = 'sine'; o.frequency.value = f; g.gain.setValueAtTime(.0001, s0); g.gain.exponentialRampToValueAtTime(.22, s0 + .02); g.gain.exponentialRampToValueAtTime(.0001, s0 + .28); o.connect(g); g.connect(audio.destination); o.start(s0); o.stop(s0 + .3); }); };
  const setSoundBtn = () => { soundBtn.textContent = sound ? '🔔' : '🔕'; soundBtn.classList.toggle('on', sound); soundBtn.title = sound ? 'Sons et notifications activés (cliquer pour couper)' : 'Activer les sons et notifications'; };
  setSoundBtn();
  document.addEventListener('pointerdown', () => { if (sound) ensureAudio(); }, { once: true });
  const toasts = document.createElement('div'); toasts.className = 'hm-toasts'; document.body.appendChild(toasts);
  const toast = (text, onGo, ic = '🔔') => { const t = document.createElement('button'); t.type = 'button'; t.className = 'hm-toast'; t.innerHTML = `<span>${ic}</span><span>${esc(text)}</span>`; t.onclick = () => { onGo && onGo(); t.remove(); }; toasts.appendChild(t); setTimeout(() => t.classList.add('out'), 7000); setTimeout(() => t.remove(), 7600); };
  const setTitle = () => { document.title = (unread ? `(${unread}) ` : '') + baseTitle; };
  document.addEventListener('visibilitychange', () => { if (!document.hidden) { unread = 0; setTitle(); } });
  const notify = (text, onGo) => {
    toast(text, onGo);
    if (sound) { ensureAudio(); beep(); }
    if (document.hidden) { unread++; setTitle(); if (sound && 'Notification' in window && Notification.permission === 'granted') { try { const n = new Notification('Hand – Administration', { body: text, icon: logoSrc, tag: 'hand-admin' }); n.onclick = () => { window.focus(); onGo && onGo(); n.close(); }; } catch (e) { } } }
  };
  soundBtn.onclick = () => {
    sound = !sound; pref('sound', sound ? '1' : '0'); setSoundBtn();
    if (sound) { ensureAudio(); beep(); toast('Sons activés : vous serez prévenu des nouvelles demandes et messages', null, '✅'); if ('Notification' in window && Notification.permission === 'default') Notification.requestPermission().catch(() => { }); }
  };
  /* nouvelles demandes */
  const reqKey = tr => [0, 1, 2, 3].map(i => tr.cells[i]?.textContent.trim()).join('|');
  let seenReq = null;
  const watchReq = () => {
    const rows = $$('#requests tr').filter(tr => tr.cells[5]);
    if (!seenReq || !seenReq.size || warming()) { seenReq = new Set(rows.map(reqKey)); return; }
    const fresh = rows.filter(tr => !seenReq.has(reqKey(tr)));
    rows.forEach(tr => seenReq.add(reqKey(tr)));
    if (fresh.length > 3) notify(`${fresh.length} nouvelles demandes`, () => openTab('requests'));
    else fresh.forEach(tr => notify(`Nouvelle demande : ${tr.cells[1].textContent.trim()} · ${tr.cells[3].textContent.trim()}`, () => openTab('requests', { label: 'Nouvelle demande', fn: r => r.tr === tr })));
  };
  /* éléments « à traiter » qui augmentent */
  const TODO_MSG = { 'Artisans à valider': 'Nouvel artisan à valider', 'Signalements ouverts': 'Nouveau signalement', 'Problèmes ouverts': 'Nouveau problème signalé', 'Avis du site à valider': 'Nouvel avis à valider', 'Messages du site non lus': 'Nouveau message sur le site', 'Personnes à prévenir (site)': 'Nouvelle inscription « Prévenez-moi »' };
  let seenTodo = null;
  const watchTodo = () => {
    if (!stats) return; const now = {}; $$('.stat', stats).forEach(c => { const l = ($('.l', c)?.textContent || '').trim(); if (TODO[l]) now[l] = +($('.n', c)?.textContent || 0) || 0; });
    if (!Object.keys(now).length) return;
    if (seenTodo && !warming()) Object.entries(now).forEach(([l, v]) => { if (v > (seenTodo[l] ?? v)) notify(`${TODO_MSG[l] || l} (${v})`, () => openTab(TODO[l][0])); });
    seenTodo = now;
  };
  watchReq(); watchTodo();
  const reqBody = document.getElementById('requests'); reqBody && new MutationObserver(() => setTimeout(watchReq, 150)).observe(reqBody, { childList: true });
  stats && new MutationObserver(() => setTimeout(watchTodo, 150)).observe(stats, { childList: true, subtree: true, characterData: true });

  /* graphique des inscriptions : 7 jours sur téléphone, 14 sur ordinateur */
  let wasSmall = innerWidth < 700;
  addEventListener('resize', () => { const sm = innerWidth < 700; if (sm !== wasSmall) { wasSmall = sm; renderCharts(); } });

  /* ---------------- Mises à jour automatiques ---------------- */
  let tm; const refresh = () => { clearTimeout(tm); tm = setTimeout(() => { renderCharts(); applyFilter(); $('#app') && collapse($('#app')); }, 120); };
  renderCards(); renderCharts(); $('#app') && collapse($('#app'));
  stats && new MutationObserver(renderCards).observe(stats, { childList: true, subtree: true, characterData: true });
  ['requests', 'clients', 'approved', 'pending'].forEach(id => { const e = document.getElementById(id); e && new MutationObserver(refresh).observe(e, { childList: true }); });
})();
