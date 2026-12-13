/* Hand – Administration : tableau de bord moderne (v2)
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
  .hm-kpis{display:grid;grid-template-columns:repeat(auto-fill,minmax(200px,1fr));gap:16px;perspective:900px}
  .hm-k{all:unset;box-sizing:border-box;cursor:pointer;position:relative;overflow:hidden;border-radius:20px;padding:18px 18px 16px;color:#fff;min-height:122px;
        background:linear-gradient(135deg,var(--c1),var(--c2));box-shadow:0 18px 30px -16px var(--c2),inset 0 1px 0 rgba(255,255,255,.35);
        transform:rotateX(var(--rx,0)) rotateY(var(--ry,0)) translateZ(0);transform-style:preserve-3d;transition:transform .25s ease,box-shadow .25s;
        animation:hmIn .6s cubic-bezier(.2,.8,.2,1) both}
  .hm-k:hover{box-shadow:0 26px 40px -18px var(--c2),inset 0 1px 0 rgba(255,255,255,.35)}
  .hm-k::before{content:"";position:absolute;inset:0;background:radial-gradient(260px 120px at var(--mx,30%) var(--my,0%),rgba(255,255,255,.35),transparent 60%);pointer-events:none}
  .hm-k::after{content:"";position:absolute;width:140px;height:140px;right:-40px;bottom:-60px;border-radius:50%;background:rgba(255,255,255,.12)}
  .hm-k .ic{position:absolute;top:14px;right:14px;width:42px;height:42px;border-radius:14px;display:grid;place-items:center;font-size:20px;
        background:rgba(255,255,255,.22);backdrop-filter:blur(4px);transform:translateZ(30px);box-shadow:0 8px 16px -8px rgba(0,0,0,.35)}
  .hm-k .n{font-size:38px;font-weight:800;line-height:1;letter-spacing:-.02em;transform:translateZ(40px);text-shadow:0 4px 12px rgba(0,0,0,.18)}
  .hm-k .l{font-size:13px;font-weight:600;opacity:.95;margin-top:6px;max-width:75%;transform:translateZ(20px)}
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
  .hm-bar:hover{filter:brightness(1.12) drop-shadow(0 6px 8px rgba(0,0,0,.18))}
  @keyframes hmGrow{from{transform:scaleY(0)}}
  .hm-line{fill:none;stroke-width:3;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:2000;stroke-dashoffset:2000;animation:hmDraw 1.4s ease forwards}
  @keyframes hmDraw{to{stroke-dashoffset:0}}
  .hm-dot{cursor:pointer;transition:r .15s}.hm-dot:hover{r:7}
  .hm-chip{font-size:11px;font-weight:700;color:#4F46E5;background:#EEF2FF;border-radius:999px;padding:2px 8px}

  /* Camembert 3D */
  .hm-pie{display:flex;gap:18px;align-items:center;flex-wrap:wrap}
  .hm-p3{position:relative;width:210px;height:170px;perspective:600px;flex:none;margin:0 auto}
  .hm-disk{position:absolute;left:5px;top:-20px;width:200px;height:200px;transform-style:preserve-3d;animation:hmSpin 40s linear infinite}
  .hm-p3:hover .hm-disk{animation-play-state:paused}
  @keyframes hmSpin{from{transform:rotateX(58deg) rotateZ(0)}to{transform:rotateX(58deg) rotateZ(360deg)}}
  .hm-layer{position:absolute;inset:0}.hm-layer svg{width:100%;height:100%;display:block}
  .hm-pc{position:absolute;left:0;right:0;top:58px;text-align:center;pointer-events:none}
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
  .hm-sb{all:unset;cursor:pointer;display:block;padding:6px 8px;border-radius:10px}.hm-sb:hover{background:#F8FAFC}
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
  th{background:#F8FAFF;font-size:12px;text-transform:uppercase;letter-spacing:.04em;color:var(--muted)}
  tbody tr{transition:background .15s}tbody tr:hover{background:#F8FAFF}

  @media (max-width:1100px){.hm-c,.hm-c.s5{grid-column:1/-1}}
  @media (max-width:900px){
    main>header,#app,#login,#denied,#boot{margin-left:0}
    main>header{padding:10px 16px} #app{padding:16px 14px 48px}
    .tabs{position:sticky;top:57px;width:auto;height:auto;flex-direction:row;overflow-x:auto;padding:8px 10px;bottom:auto;z-index:15}
    .hm-brand,.hm-sec{display:none}
    .tabs button{width:auto;white-space:nowrap}
    .hm-kpis{grid-template-columns:repeat(2,1fr);gap:10px}.hm-k{min-height:104px;padding:14px}.hm-k .n{font-size:30px}
  }`;
  const st = document.createElement('style'); st.id = 'hand-modern-css'; st.textContent = css; document.head.appendChild(st);

  /* ---------------- Outils ---------------- */
  const pd = s => { const m = /(\d{2})\/(\d{2})\/(\d{4})(?:\s+(\d{1,2}):(\d{2}))?/.exec(s || ''); return m ? new Date(+m[3], m[2] - 1, +m[1], +(m[4] || 0), +(m[5] || 0)) : null; };
  const d0 = (off = 0) => { const d = new Date(); d.setHours(0, 0, 0, 0); d.setDate(d.getDate() - off); return d; };
  const same = (a, b) => a && b && a.toDateString() === b.toDateString();
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const shade = (hex, p) => { const n = parseInt(hex.slice(1), 16), f = v => Math.max(0, Math.min(255, Math.round(p < 0 ? v * (1 + p) : v + (255 - v) * p))); return '#' + ((1 << 24) | (f(n >> 16) << 16) | (f(n >> 8 & 255) << 8) | f(n & 255)).toString(16).slice(1); };
  const nice = m => { if (m <= 4) return 4; const p = Math.pow(10, Math.floor(Math.log10(m))), s = [1, 2, 2.5, 5, 10].find(x => x * p * 4 >= m); return s * p * 4; };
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
    tabs.addEventListener('click', e => { if (e.isTrusted && e.target.closest('button')) { filter = null; applyFilter(); } }, true);
  }

  /* ---------------- Lecture des listes ---------------- */
  const readReq = () => $$('#requests tr').map(tr => ({ tr, date: pd(tr.cells[0]?.textContent), metier: (tr.cells[1]?.textContent || '').trim(), status: (tr.cells[5]?.textContent || '').trim(), price: parseInt((tr.cells[4]?.textContent || '').replace(/\D/g, '')) || 0 })).filter(r => r.date);
  const readCli = () => $$('#clients tr').map(tr => ({ tr, date: pd(tr.cells[3]?.textContent) })).filter(r => r.date);
  const readPros = () => $$('#approved > .row, #pending > .row').map(tr => ({ tr, date: pd((/inscrit le ([\d/]+ [\d:]+)/.exec(tr.textContent) || [])[1]), avail: $$('.pill', tr).some(p => p.textContent.trim() === 'Disponible') }));
  const ROWS = { requests: () => readReq(), clients: () => readCli(), approved: () => $$('#approved > .row').map(tr => ({ tr, avail: $$('.pill', tr).some(p => p.textContent.trim() === 'Disponible') })) };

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
    'Inscrits (total)': ['👥', '#06B6D4', '#155E75', () => openTab('clients')],
    'Inscrits aujourd’hui': ['✨', '#F59E0B', '#B45309', () => openTab('clients', F.today("Inscrits aujourd'hui"))],
    'Inscrits (7 jours)': ['📈', '#F97316', '#9A3412', () => openTab('clients', F.week('Inscrits ces 7 derniers jours'))],
    'Artisans validés': ['🛠️', '#6366F1', '#3730A3', () => openTab('approved')],
    'Artisans disponibles maintenant': ['🟢', '#14B8A6', '#115E59', () => openTab('approved', { label: 'Disponibles maintenant', fn: r => r.avail })]
  };
  const stats = $('#stats');
  let dash = $('#hm-dash');
  if (stats && !dash) { dash = document.createElement('div'); dash.id = 'hm-dash'; dash.innerHTML = '<div id="hm-cards"></div><div id="hm-charts-wrap"></div>'; stats.after(dash); }

  function renderCards() {
    const box = $('#hm-cards'); if (!box || !stats) return;
    const cards = $$('.stat', stats).map(c => ({ n: ($('.n', c)?.textContent || '').trim(), l: ($('.l', c)?.textContent || '').trim() }));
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
      b.onmousemove = e => { const r = b.getBoundingClientRect(), x = (e.clientX - r.left) / r.width, y = (e.clientY - r.top) / r.height;
        b.style.setProperty('--ry', ((x - .5) * 16).toFixed(1) + 'deg'); b.style.setProperty('--rx', ((.5 - y) * 14).toFixed(1) + 'deg');
        b.style.setProperty('--mx', (x * 100) + '%'); b.style.setProperty('--my', (y * 100) + '%'); };
      b.onmouseleave = () => { b.style.setProperty('--rx', '0deg'); b.style.setProperty('--ry', '0deg'); };
    });
  }

  /* ---------------- Graphiques ---------------- */
  /* Barres 3D (simples ou empilées) */
  function bars3d({ labels, series, colors, onClick, w = 600, h = 250, unit = '' }) {
    const n = labels.length, padL = 34, base = h - 40, top = 26, tot = labels.map((_, i) => series.reduce((a, s) => a + (s[i] || 0), 0));
    const M = nice(Math.max(1, ...tot)), slot = (w - padL - 16) / n, bw = Math.min(46, slot * .52), dx = Math.min(12, bw * .32), dy = dx * .65, id = 'hmb' + (++uid);
    let defs = '', g = '';
    for (let k = 0; k <= 4; k++) { const y = base - (base - top) * k / 4; g += `<line x1="${padL}" x2="${w - 4}" y1="${y}" y2="${y}" class="hm-gl"/><text x="${padL - 8}" y="${y + 4}" class="hm-ax" text-anchor="end">${Math.round(M * k / 4)}</text>`; }
    g += `<polygon points="${padL},${base} ${padL + dx},${base - dy} ${w - 4 + dx},${base - dy} ${w - 4},${base}" fill="#F1F5F9"/>`;
    labels.forEach((lab, i) => {
      const x = padL + slot * i + (slot - bw) / 2 - dx / 2; let y = base, last = null, parts = '';
      series.forEach((s, si) => {
        const v = s[i] || 0; if (!v) return; const c = colors(i, si), hh = (base - top) * v / M, y1 = y - hh, gid = `${id}_${i}_${si}`;
        defs += `<linearGradient id="${gid}" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="${shade(c, .12)}"/><stop offset="1" stop-color="${shade(c, -.12)}"/></linearGradient>`;
        parts += `<polygon points="${x + bw},${y1} ${x + bw + dx},${y1 - dy} ${x + bw + dx},${y - dy} ${x + bw},${y}" fill="${shade(c, -.38)}"/><rect x="${x}" y="${y1}" width="${bw}" height="${hh}" fill="url(#${gid})"/>`;
        y = y1; last = c;
      });
      if (last) parts += `<polygon points="${x},${y} ${x + dx},${y - dy} ${x + bw + dx},${y - dy} ${x + bw},${y}" fill="${shade(last, .4)}"/>`;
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
  /* Anneau 3D qui tourne */
  function donut3d(items, centerLabel, onClick) {
    const total = items.reduce((a, b) => a + b.value, 0) || 1, cx = 100, R = 92, r0 = 50;
    const arc = (a0, a1) => { a1 = Math.min(a1, a0 + Math.PI * 2 - 1e-4); const P = (a, r) => [cx + r * Math.cos(a), cx + r * Math.sin(a)], L = a1 - a0 > Math.PI ? 1 : 0, [x0, y0] = P(a0, R), [x1, y1] = P(a1, R), [x2, y2] = P(a1, r0), [x3, y3] = P(a0, r0); return `M${x0} ${y0}A${R} ${R} 0 ${L} 1 ${x1} ${y1}L${x2} ${y2}A${r0} ${r0} 0 ${L} 0 ${x3} ${y3}Z`; };
    let a = -Math.PI / 2, paths = '', side = '';
    items.forEach(it => { const a1 = a + it.value / total * Math.PI * 2; paths += `<path d="${arc(a, a1)}" fill="${it.color}" stroke="#fff" stroke-width="1.5"/>`; side += `<path d="${arc(a, a1)}" fill="${shade(it.color, -.4)}"/>`; a = a1; });
    let layers = ''; for (let k = 14; k >= 1; k--) layers += `<div class="hm-layer" style="transform:translateZ(${-k}px)"><svg viewBox="0 0 200 200">${side}</svg></div>`;
    const el = document.createElement('div'); el.className = 'hm-pie';
    el.innerHTML = `<div class="hm-p3"><div class="hm-disk">${layers}<div class="hm-layer"><svg viewBox="0 0 200 200">${paths}<circle cx="100" cy="100" r="${r0 - 1}" fill="#fff" opacity=".0"/></svg></div></div><div class="hm-pc"><b>${total}</b><span>${esc(centerLabel)}</span></div></div>
      <div class="hm-leg">${items.map((it, i) => `<button type="button" class="hm-li" data-i="${i}" style="--c:${it.color}"><i style="background:${it.color}"></i>${esc(it.label)}<b>${it.value}</b><em>${Math.round(it.value / total * 100)}%</em></button>`).join('')}</div>`;
    if (onClick) $$('.hm-li', el).forEach(b => b.onclick = () => onClick(+b.dataset.i));
    return el;
  }
  const card = (title, sub, cls = '') => { const c = document.createElement('div'); c.className = 'hm-c ' + cls; c.innerHTML = `<h4>${title}</h4><div class="sub">${sub}</div>`; return c; };
  const STC = { 'Terminée': ['#34D399', '#059669'], 'Ouverte': ['#60A5FA', '#2563EB'], 'Annulée': ['#FB7185', '#E11D48'] };

  function renderCharts() {
    const wrap = $('#hm-charts-wrap'); if (!wrap) return;
    const req = readReq(), cli = readCli(), pros = readPros();
    wrap.innerHTML = '<div class="hm-title">📈 Graphiques <span class="hm-chip">cliquez sur un élément pour ouvrir la liste</span></div><div class="hm-charts"></div>';
    const grid = $('.hm-charts', wrap);
    const days = [...Array(7)].map((_, i) => d0(6 - i));
    const dl = d => same(d, d0()) ? "Auj." : d.toLocaleDateString('fr-FR', { weekday: 'short', day: 'numeric' }).replace('.', '');

    /* 1. Demandes par jour */
    const perDay = days.map(d => req.filter(r => same(r.date, d)).length);
    const c1 = card('Demandes par jour', `<span>7 derniers jours</span><span class="hm-chip">${req.length} demandes</span>`);
    c1.appendChild(bars3d({ labels: days.map(dl), series: [perDay], colors: i => PAL[i % PAL.length], onClick: i => openTab('requests', F.day(days[i])) }));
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
    c3.appendChild(areaChart({ labels: days.map(dl), values: rev, fmt: fmtDH, onClick: i => openTab('requests', { label: 'Terminées le ' + days[i].toLocaleDateString('fr-FR'), fn: r => same(r.date, days[i]) && /termin/i.test(r.status) }) }));
    grid.appendChild(c3);

    /* 4. Statuts */
    const byS = {}; req.forEach(r => byS[r.status] = (byS[r.status] || 0) + 1);
    const okN = req.filter(r => /termin/i.test(r.status)).length, pct = req.length ? Math.round(okN / req.length * 100) : 0, C = 2 * Math.PI * 62;
    const c4 = card('Statut des demandes', '<span>Taux de demandes menées à bien</span>', 's5');
    const sEl = document.createElement('div'); sEl.className = 'hm-st';
    sEl.innerHTML = `<div class="hm-gauge"><svg viewBox="0 0 150 150"><defs><linearGradient id="hmgg" x1="0" x2="1" y1="0" y2="1"><stop offset="0" stop-color="#34D399"/><stop offset="1" stop-color="#0EA5E9"/></linearGradient></defs>
      <circle cx="75" cy="75" r="62" fill="none" stroke="#EEF2F7" stroke-width="16"/><circle class="hm-arc" cx="75" cy="75" r="62" fill="none" stroke="url(#hmgg)" stroke-width="16" stroke-linecap="round" stroke-dasharray="${C}" stroke-dashoffset="${C}"/></svg>
      <div class="c"><b>${pct}%</b><span>terminées</span></div></div>
      <div style="flex:1;min-width:170px">${Object.entries(byS).sort((a, b) => b[1] - a[1]).map(([s, v]) => { const c = STC[s] || ['#FBBF24', '#D97706']; return `<button type="button" class="hm-sb" data-s="${esc(s)}"><div class="t"><span>${esc(s)}</span><span>${v}</span></div><div class="tr"><div style="width:${v / req.length * 100}%;--c1:${c[0]};--c2:${c[1]}"></div></div></button>`; }).join('')}</div>`;
    $$('.hm-sb', sEl).forEach(b => b.onclick = () => openTab('requests', F.status(b.dataset.s)));
    c4.appendChild(sEl); grid.appendChild(c4);
    requestAnimationFrame(() => setTimeout(() => { const a = $('.hm-arc', sEl); if (a) a.style.strokeDashoffset = C * (1 - pct / 100); }, 60));

    /* 5. Inscriptions 14 jours */
    const d14 = [...Array(14)].map((_, i) => d0(13 - i));
    const sc = d14.map(d => cli.filter(r => same(r.date, d)).length), sp = d14.map(d => pros.filter(r => same(r.date, d)).length);
    const c5 = card('Nouvelles inscriptions', `<span>14 derniers jours</span><span class="hm-legend2"><span><i style="background:#06B6D4"></i>Clients</span><span><i style="background:#8B5CF6"></i>Artisans</span></span>`, 's12');
    c5.appendChild(bars3d({ labels: d14.map(d => same(d, d0()) ? 'Auj.' : d.getDate() + '/' + (d.getMonth() + 1)), series: [sc, sp], colors: (i, si) => si ? '#8B5CF6' : '#06B6D4', w: 1000, h: 240,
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

  /* ---------------- Mises à jour automatiques ---------------- */
  let tm; const refresh = () => { clearTimeout(tm); tm = setTimeout(() => { renderCharts(); applyFilter(); $('#app') && collapse($('#app')); }, 120); };
  renderCards(); renderCharts(); $('#app') && collapse($('#app'));
  stats && new MutationObserver(renderCards).observe(stats, { childList: true, subtree: true, characterData: true });
  ['requests', 'clients', 'approved', 'pending'].forEach(id => { const e = document.getElementById(id); e && new MutationObserver(refresh).observe(e, { childList: true }); });
})();
