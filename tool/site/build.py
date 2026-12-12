# Fabrique les pages du site Hand (dossier hosting/) à partir d'un modèle commun.
# Lancement : python3 tool/site/build.py
import pathlib
HERE = pathlib.Path(__file__).parent
OUT = HERE.parents[1] / 'hosting'
PLAY = 'https://play.google.com/store/apps/details?id=ma.rtsjob.malem'
PLAY_ICON = '<svg viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M4 2.5v19c0 .4.4.6.7.4l16.5-9.5c.3-.2.3-.6 0-.8L4.7 2.1c-.3-.2-.7 0-.7.4z"/></svg>'

def t(ar, fr, tag='span', attrs=''):
    return f'<{tag} class="ar"{attrs}>{ar}</{tag}><{tag} class="fr"{attrs}>{fr}</{tag}>'

PAGES = [('index.html', 'الرئيسية', 'Accueil'), ('clients.html', 'للزبائن', 'Clients'),
         ('artisans.html', 'للحرفيين', 'Artisans'), ('avis.html', 'الآراء', 'Avis'), ('contact.html', 'اتصل بنا', 'Contact')]

def page(file, title, desc, search, body, extra_head='', extra_js=''):
    links = ''.join(f'<a href="{f}"{" aria-current=page" if f == file else ""}>{t(a, b)}</a>' for f, a, b in PAGES)
    verif = ('<meta name="google-site-verification" content="Ew-T0M7NtCHLuEV_oAGIwKmsLAfwJo0Sqtxv2GIdaIU" />\n'
             '<meta name="google-site-verification" content="CndmrBCnNgOY6jlkLX7Uo4i9f2XrAC6kseKSYSyE6FA" />\n') if file == 'index.html' else ''
    return f'''<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
{verif}<title>{title}</title>
<meta name="claude:search" content="{search}">
<meta name="description" content="{desc}">
<link rel="canonical" href="https://malam-a1f50.web.app/{'' if file == 'index.html' else file[:-5]}">
<meta property="og:type" content="website">
<meta property="og:site_name" content="Hand">
<meta property="og:title" content="{title}">
<meta property="og:description" content="{desc}">
<meta property="og:image" content="https://malam-a1f50.web.app/img/partage.jpg">
<meta property="og:image:width" content="1200"><meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#2563EB">
<link rel="icon" href="icone.png">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Cairo:wght@400;600;800&family=Space+Grotesk:wght@500;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="site.css">{extra_head}
</head>
<body>
<nav>
  <div class="wrap">
    <a class="brand" href="index.html"><img src="icone.png" alt=""><b>Hand</b></a>
    <div class="links">{links}</div>
    <a class="btn b-or cta-s" style="min-height:44px;padding:6px 16px" href="{PLAY}">{t('حمّل التطبيق', 'Télécharger')}</a>
    <button class="lang" id="lang" type="button" aria-label="Changer de langue / تبديل اللغة">{t('Français', 'العربية')}</button>
  </div>
</nav>
<div class="mnav"><div class="wrap">{links}</div></div>
{body}
<footer>
  <div class="wrap">
    <a class="brand" href="index.html" style="color:var(--ink)"><img src="icone.png" alt="" style="background:var(--blue)"><b>Hand</b></a>
    <a href="confidentialite">{t('سياسة الخصوصية', 'Politique de confidentialité')}</a>
    <a href="conditions">{t('شروط الاستعمال', "Conditions d'utilisation")}</a>
    <a href="suppression-compte">{t('حذف الحساب', 'Supprimer mon compte')}</a>
    <span>© 2026 RTSJOB — Tanger, Maroc — <a href="mailto:hand.app.contact@gmail.com">hand.app.contact@gmail.com</a></span>
  </div>
</footer>
<script src="site.js"></script>{extra_js}
</body>
</html>
'''

def ph(img):
    return f'<div class="ph"><img src="img/{img}.webp" alt="" loading="lazy"></div>'

def dl_band():
    return f'''<section class="band dl">
  <div class="wrap">
    <img src="icone.png" alt="Hand">
    {t('حمّل Hand الآن', 'Téléchargez Hand', 'h2')}
    {t('مجاني على أندرويد. التسجيل برقم الهاتف أو بحساب Google.', 'Gratuit sur Android. Inscription avec votre numéro de téléphone ou votre compte Google.', 'p')}
    <a class="btn b-or" href="{PLAY}">{PLAY_ICON} Google Play</a>
  </div>
</section>'''

def faq(items):
    return '<div class="faq">' + ''.join(
        f'<details><summary>{t(qa, qf)}</summary>{t(aa, af, "p")}</details>' for qa, qf, aa, af in items) + '</div>'

ICONS = {
 'drop': 'M12 2c-5.33 4.55-8 8.48-8 11.8 0 4.98 3.8 8.2 8 8.2s8-3.22 8-8.2c0-3.32-2.67-7.25-8-11.8z',
 'bolt': 'M7 2v11h3v9l7-12h-4l4-8z',
 'brush': 'M18 4V3c0-.55-.45-1-1-1H5c-.55 0-1 .45-1 1v4c0 .55.45 1 1 1h12c.55 0 1-.45 1-1V6h1v4H9v11c0 .55.45 1 1 1h2c.55 0 1-.45 1-1v-9h8V4h-3z',
 'key': 'M12.65 10C11.83 7.67 9.61 6 7 6c-3.31 0-6 2.69-6 6s2.69 6 6 6c2.61 0 4.83-1.67 5.65-4H17v4h4v-4h2v-4H12.65zM7 14c-1.1 0-2-.9-2-2s.9-2 2-2 2 .9 2 2-.9 2-2 2z',
 'wind': 'M14.5 17c0 1.65-1.35 3-3 3s-3-1.35-3-3h2c0 .55.45 1 1 1s1-.45 1-1-.45-1-1-1H2v-2h9.5c1.65 0 3 1.35 3 3zM19 6.5C19 4.57 17.43 3 15.5 3S12 4.57 12 6.5h2c0-.83.67-1.5 1.5-1.5s1.5.67 1.5 1.5S16.33 8 15.5 8H2v2h13.5c1.93 0 3.5-1.57 3.5-3.5zM18.5 11H2v2h16.5c.83 0 1.5.67 1.5 1.5s-.67 1.5-1.5 1.5v2c1.93 0 3.5-1.57 3.5-3.5S20.43 11 18.5 11z',
 'wrench': 'M22.7 19l-9.1-9.1c.9-2.3.4-5-1.5-6.9-2-2-5-2.4-7.4-1.3L9 6 6 9 1.6 4.7C.4 7.1.9 10.1 2.9 12.1c1.9 1.9 4.6 2.4 6.9 1.5l9.1 9.1c.4.4 1 .4 1.4 0l2.3-2.3c.5-.4.5-1.1.1-1.4z',
}

STATS_JS = """
<script type="module">
// Chiffres de l'accueil : visites comptées ici (+1 par session), le reste publié par la page admin.
const box = document.getElementById('chiffres');
const vals = { visits: 0, users: 0, clients: 0, artisans: 0 };
const shown = { visits: 0, users: 0, clients: 0, artisans: 0 };
let visible = false;
const fmt = (n) => Math.round(n).toLocaleString('fr-FR');
function run(k) {
  const el = box.querySelector(`[data-k="${k}"]`), num = el.querySelector('.num'), bar = el.querySelector('.bar s');
  const from = shown[k], to = vals[k], t0 = performance.now(), dur = from === 0 ? 2200 : 900;
  if (from === to) { num.textContent = fmt(to); bar.style.width = '100%'; return; }
  const step = (t) => {
    const p = Math.min(1, (t - t0) / dur), e = 1 - Math.pow(1 - p, 3);
    shown[k] = from + (to - from) * e;
    num.textContent = fmt(shown[k]);
    bar.style.width = `${from === 0 ? e * 100 : 100}%`;
    if (p < 1) requestAnimationFrame(step); else { shown[k] = to; el.classList.add('done'); }
  };
  if (from !== 0) { el.classList.remove('bump'); void el.offsetWidth; el.classList.add('bump'); }
  requestAnimationFrame(step);
}
const runAll = () => { if (visible) Object.keys(vals).forEach(run); };
new IntersectionObserver((list, io) => {
  if (list.some((e) => e.isIntersecting)) { visible = true; runAll(); io.disconnect(); }
}, { threshold: 0.3 }).observe(box);

try {
  const cfg = await (await fetch('/__/firebase/init.json')).json();
  const { initializeApp } = await import('https://www.gstatic.com/firebasejs/11.10.0/firebase-app.js');
  const fs = await import('https://www.gstatic.com/firebasejs/11.10.0/firebase-firestore.js');
  const db = fs.getFirestore(initializeApp(cfg));
  const visitsRef = fs.doc(db, 'siteStats', 'visits');
  if (!sessionStorage.getItem('hand-visit')) {
    sessionStorage.setItem('hand-visit', '1');
    fs.updateDoc(visitsRef, { count: fs.increment(1) })
      .catch((e) => e.code === 'not-found' ? fs.setDoc(visitsRef, { count: 1 }) : null).catch(() => {});
  }
  fs.onSnapshot(visitsRef, (s) => { vals.visits = s.data()?.count ?? 0; runAll(); }, () => {});
  fs.onSnapshot(fs.doc(db, 'siteStats', 'public'), (s) => {
    const d = s.data() ?? {};
    vals.users = d.users ?? 0; vals.clients = d.clients ?? 0; vals.artisans = d.artisans ?? 0;
    runAll();
  }, () => {});
} catch (e) {
  // Aperçu hors ligne (sans Firebase) : chiffres d'exemple, signalés comme tels.
  Object.assign(vals, { visits: 12480, users: 1350, clients: 1210, artisans: 140 });
  document.getElementById('statsNote').innerHTML =
    '<span class="fr">Aperçu : chiffres d’exemple. Sur le site en ligne, ce sont les vrais chiffres.</span>' +
    '<span class="ar">معاينة: أرقام للتوضيح فقط. على الموقع المنشور تظهر الأرقام الحقيقية.</span>';
  runAll();
}
</script>"""

GUIDE = {
 'fr': ([(7.5,'Inscription'),(11.5,'Votre numéro'),(17.8,'Code SMS'),(23.8,'Votre profil'),(33.5,'De quoi avez-vous besoin ?'),
         (41.8,'Décrivez le problème'),(45.2,'Photo et message vocal'),(50.2,'Adresse, moment et prix'),(57.5,'Demande envoyée'),
         (63.2,'Comparez les offres'),(71.0,'Posez vos questions'),(77.0,'Acceptez une offre'),(84.2,'Suivez l’intervention'),(91.8,'Code de début et prix')],
        [(104.5,'Inscription artisan'),(111.5,'Passez « Disponible »'),(115.5,'Une demande arrive'),(121.5,'Proposez votre prix'),
         (128.2,'Offre acceptée'),(137.2,'En route'),(140.8,'Sur place'),(146.5,'Au travail'),(153.0,'Notez-vous')]),
 'ar': ([(9.2,'التسجيل'),(12.8,'رقم هاتفك'),(18.2,'رمز الرسالة'),(26.2,'ملفك الشخصي'),(33.5,'ماذا تحتاج؟'),(43.0,'صف المشكلة'),
         (46.8,'صورة ورسالة صوتية'),(53.2,'العنوان والوقت والسعر'),(61.2,'تم إرسال الطلب'),(67.5,'قارن العروض'),(76.2,'اطرح أسئلتك'),
         (83.5,'اقبل عرضاً'),(90.8,'تابع التدخل'),(98.2,'رمز البدء والسعر')],
        [(110.2,'تسجيل الحرفي'),(117.5,'كن «متاحاً»'),(123.2,'وصل طلب'),(129.5,'اقترح سعرك'),(136.5,'تم قبول العرض'),
         (144.2,'في الطريق'),(148.2,'في عين المكان'),(153.8,'إلى العمل'),(161.5,'التقييم')]),
}
def mmss(x): return f'{int(x)//60}:{int(x)%60:02d}'
def chaps(l, items):
    return ''.join(f'<button type="button" data-t="{t}"><i>{mmss(t)}</i>{n}</button>' for t, n in items)
def guide_section():
    vids = ''.join(f'<video class="{l}" data-l="{l}" controls playsinline preload="none" poster="img/guide-{l}.webp"><source src="video/guide-{l}.mp4" type="video/mp4"></video>' for l in ('fr', 'ar'))
    lists = ''
    for l in ('fr', 'ar'):
        c, a = GUIDE[l]
        hc, ha = ('Côté client', 'Côté artisan') if l == 'fr' else ('للزبون', 'للحرفي')
        lists += f'<div class="chap {l}" data-l="{l}"><h3>{hc}</h3><div class="cl">{chaps(l, c)}</div><h3 class="art">{ha}</h3><div class="cl art">{chaps(l, a)}</div></div>'
    return f"""<section class="band guide" id="guide">
  <div class="wrap">
    <div class="gphone">{vids}</div>
    <div>
      <p class="kicker">{t('دليل الاستعمال بالفيديو', 'Guide vidéo')}</p>
      {t('كيف تستعمل Hand، خطوة بخطوة', 'Comment utiliser Hand, étape par étape', 'h2')}
      {t('في 3 دقائق: من التسجيل إلى التقييم، للزبون ثم للحرفي. اضغط على أي مرحلة للانتقال إليها مباشرة.', 'En 3 minutes : de l’inscription à la note, côté client puis côté artisan. Touchez une étape pour y aller directement.', 'p', ' class="lead"')}
      {lists}
    </div>
  </div>
</section>
"""
GUIDE_JS = """
<script>
// Guide vidéo : chapitres cliquables, étape en cours surlignée, une seule vidéo selon la langue.
document.querySelectorAll('#guide .chap').forEach((box) => {
  const v = document.querySelector(`#guide video[data-l="${box.dataset.l}"]`);
  const btns = [...box.querySelectorAll('button')];
  btns.forEach((b) => b.addEventListener('click', () => {
    const go = () => { v.currentTime = +b.dataset.t; v.play().catch(() => {}); };
    if (v.readyState >= 1) go(); else { v.addEventListener('loadedmetadata', go, { once: true }); v.preload = 'metadata'; v.load(); }
    if (innerWidth < 860) v.scrollIntoView({ behavior: 'smooth', block: 'center' });
  }));
  v.addEventListener('timeupdate', () => {
    let cur = null;
    for (const b of btns) if (v.currentTime + 0.3 >= +b.dataset.t) cur = b;
    btns.forEach((b) => b.classList.toggle('on', b === cur));
  });
});
document.addEventListener('hand-lang', () => document.querySelectorAll('#guide video').forEach((v) => v.pause()));
// Lien « #t=120 » (chapitres affichés par Google) : ouvrir le guide à ce moment de la vidéo.
const tm = location.hash.match(/^#t=(\\d+)$/), gv = document.querySelector('#guide video');
if (tm && gv) {
  gv.preload = 'metadata';
  gv.addEventListener('loadedmetadata', () => { gv.currentTime = +tm[1]; }, { once: true });
  gv.load();
  document.getElementById('guide').scrollIntoView();
}
</script>"""

# ------------------------------------------------------------------ Accueil
index_body = (HERE / '_index_body.html').read_text()
_m = '<section class="band" style="background:#fff;border-block:1px solid var(--line)">'
index_body = index_body.replace(_m, guide_section() + '\n' + _m, 1)
index = page('index.html', 'Hand – artisans à Tanger | Hand App',
  "Hand est une application gratuite qui met en relation les clients et les artisans au Maroc : plombier, électricien, peintre… Publiez votre demande, recevez des offres, choisissez.",
  "Page d'accueil du site de l'application mobile Hand, qui met en relation clients et artisans à Tanger. Page bleue et blanche en arabe et en français avec captures de l'application dans des téléphones, étapes, métiers, section artisans et téléchargement. Landing page d'application.",
  index_body, extra_js=STATS_JS + GUIDE_JS)

# ------------------------------------------------------------------ Clients
REQS = [
 ('drop', 'السباكة', 'Plomberie', 'تسرّب الماء تحت مغسلة المطبخ، والماء يسيل دون توقف.', "Fuite d'eau sous l'évier de la cuisine, ça coule sans arrêt.", 'ملاباطا', 'Malabata', 'الآن', 'Maintenant', '200 درهم', '200 DH'),
 ('bolt', 'الكهرباء', 'Électricité', 'مقابس الكهرباء في الصالون لا تعمل منذ الصباح.', 'Les prises du salon ne marchent plus depuis ce matin.', 'بني مكادة', 'Beni Makada', 'اليوم', "Aujourd'hui", '150 درهم', '150 DH'),
 ('brush', 'الصباغة', 'Peinture', 'طلاء غرفة مساحتها 12 متراً مربعاً، الجدران والسقف.', 'Repeindre une chambre de 12 m², murs et plafond.', 'إيبيريا', 'Iberia', 'موعد محدد', 'Rendez-vous planifié', 'الحرفيون يقترحون', 'Les artisans proposent'),
 ('key', 'الأقفال', 'Serrurerie', 'انغلق الباب وبقي المفتاح في الداخل.', 'Porte claquée, clés restées à l’intérieur.', 'وسط المدينة', 'Centre-ville', 'الآن', 'Maintenant', '150 درهم', '150 DH'),
 ('wind', 'التكييف', 'Climatisation', 'تنظيف المكيّف وشحنه بالغاز قبل الصيف.', "Nettoyage et recharge d'un climatiseur avant l'été.", 'مرشان', 'Marshan', 'اليوم', "Aujourd'hui", '250 درهم', '250 DH'),
 ('wrench', 'الأجهزة المنزلية', 'Électroménager', 'آلة الغسيل لم تعد تُصرّف الماء.', "La machine à laver ne vidange plus l'eau.", 'مسنانة', 'Mesnana', 'اليوم', "Aujourd'hui", 'الحرفيون يقترحون', 'Les artisans proposent'),
]
reqs_html = '<div class="reqs">' + ''.join(f'''<article class="req">
  <div class="t"><i><svg viewBox="0 0 24 24"><path fill="currentColor" d="{ICONS[ic]}"/></svg></i>{t(ta, tf)}</div>
  {t(da, df, 'p')}
  <div class="m"><span>{t(qa, qf)}</span><span>{t(wa, wf)}</span><span class="p">{t(pa, pf)}</span></div>
</article>''' for ic, ta, tf, da, df, qa, qf, wa, wf, pa, pf in REQS) + '</div>'

clients_body = f'''<header class="phhero" style="--bg:url(img/ai/hclient.webp)">
  <div class="bgimg" aria-hidden="true"></div><div class="veil" aria-hidden="true"></div>
  <div class="wrap"><div class="copy">
    <span class="badge"><i></i>{t('للزبائن', 'Pour les clients')}</span>
    {t('حرفي في منزلك، <em>دون عناء البحث</em>', 'Un artisan chez vous, <em>sans chercher</em>', 'h1')}
    {t('تنشر طلبك في دقيقة، والحرفيون القريبون منك هم من يأتونك بعروضهم. أنت تقارن وتختار.', 'Vous publiez votre demande en une minute, et ce sont les artisans proches qui viennent à vous avec leurs offres. Vous comparez et vous choisissez.', 'p')}
    <div class="cta"><a class="btn b-or" href="{PLAY}">{PLAY_ICON}{t('حمّل من Google Play', 'Télécharger sur Google Play')}</a>
    <a class="btn b-glass" href="#faq">{t('أسئلة شائعة', 'Questions fréquentes')}</a></div>
  </div></div>
</header>

<section class="band">
  <div class="wrap pband">
    <img src="img/ai/cliente.webp" alt="" loading="lazy">
    <div>
      {t('من أريكتك، في دقيقة واحدة', 'Depuis votre canapé, en une minute', 'h2')}
      {t('لم تعد بحاجة إلى البحث عن رقم حرفي أو سؤال الجيران. انشر طلبك، وستصلك العروض واحداً تلو الآخر: السعر، ووقت الوصول، والتقييم، وعدد الخدمات التي أنجزها كل حرفي.', 'Plus besoin de chercher un numéro ou de demander aux voisins. Publiez votre demande, les offres arrivent une à une : le prix, le délai d’arrivée, la note et le nombre d’interventions de chaque artisan.', 'p', ' class="lead"')}
      {t('صورة توضيحية', 'Photo d’illustration', 'p', ' class="ill" style="margin-top:14px"')}
    </div>
  </div>
</section>

<section class="band" style="padding-top:0">
  <div class="wrap">
    {t('التطبيق، شاشة تلو الأخرى', "L'application, écran par écran", 'h2')}
    {t('هذه صور حقيقية من التطبيق.', "Ce sont de vraies captures de l'application.", 'p', ' style="color:var(--muted);margin:10px 0 0"')}
    <div class="shots">
      <figure>{ph('c_home')}<figcaption>{t('1. اختر الحرفة', '1. Choisissez le métier')}</figcaption></figure>
      <figure>{ph('c_new')}<figcaption>{t('2. صِف المشكلة', '2. Décrivez le problème')}</figcaption></figure>
      <figure>{ph('c_offers')}<figcaption>{t('3. قارن العروض', '3. Comparez les offres')}</figcaption></figure>
      <figure>{ph('c_map')}<figcaption>{t('4. الحرفيون القريبون', '4. Les artisans proches')}</figcaption></figure>
    </div>
  </div>
</section>

<section class="band" style="background:#fff;border-block:1px solid var(--line)">
  <div class="wrap">
    {t('ماذا يمكن للزبون أن يطلب؟', 'Quelles demandes publier ?', 'h2')}
    {t('أمثلة توضّح شكل الطلب. الأسعار مجرد أمثلة: أنت من يقترح السعر، أو تترك الحرفيون يقترحونن.', "Des exemples pour vous montrer à quoi ressemble une demande. Les prix sont des exemples : c'est vous qui proposez votre prix, ou vous laissez les artisans proposer.", 'p', ' class="note"')}
    {reqs_html}
  </div>
</section>

<section class="band">
  <div class="wrap">
    {t('أسئلة شائعة لدى الزبائن', 'Questions fréquentes des clients', 'h2', ' id="faq"')}
    {faq([
      ('كيف أدفع للحرفي؟', 'Comment je paie l’artisan ?', 'نقداً، مباشرة للحرفي بعد الخدمة. لا يوجد أي دفع داخل التطبيق.', 'En espèces, directement à l’artisan après l’intervention. Aucun paiement dans l’application.'),
      ('هل يشمل السعر قطع الغيار؟', 'Le prix comprend-il les pièces ?', 'لا. السعر المتفق عليه هو مقابل اليد العاملة. أما القطع (صنبور، سلك، مقبس…) فتُدفع على حدة.', 'Non. Le prix convenu correspond à la main-d’œuvre. Les pièces (robinet, câble, prise…) sont payées à part.'),
      ('كم يبقى الطلب مفتوحاً؟', 'Combien de temps ma demande reste ouverte ?', '30 دقيقة. إذا لم يناسبك أي عرض، يمكنك إعادة نشره حتى 3 مرات.', '30 minutes. Si aucune offre ne vous convient, vous pouvez la relancer jusqu’à 3 fois.'),
      ('ما هو رمز البدء؟', 'C’est quoi le code de début ?', 'رمز من 4 أرقام يظهر لك في التطبيق. تعطيه للحرفي عند وصوله إلى منزلك، وبه تبدأ الخدمة. هكذا تتأكد أنه الحرفي الذي اخترته.', 'Un code à 4 chiffres affiché dans votre application. Vous le donnez à l’artisan quand il arrive chez vous : c’est ce qui lance l’intervention, et ça prouve que c’est bien l’artisan choisi.'),
      ('هل الحرفيون موثوقون؟', 'Les artisans sont-ils vérifiés ?', 'يراجع فريق Hand كل حرفي قبل أن يتمكن من الرد على الطلبات. وبعد كل خدمة، تساعدك التقييمات على الاختيار.', 'L’équipe Hand valide chaque artisan avant qu’il puisse répondre aux demandes. Ensuite, les notes laissées après chaque intervention vous aident à choisir.'),
      ('هل يمكنني الإلغاء؟', 'Je peux annuler ?', 'نعم، يمكنك إلغاء الطلب من شاشة التتبع.', 'Oui, vous pouvez annuler la demande depuis l’écran de suivi.'),
      ('هل استعمال Hand مدفوع؟', 'Est-ce que Hand est payant ?', 'لا، التطبيق مجاني للزبائن. تدفع فقط ثمن الخدمة للحرفي، نقداً.', 'Non, l’application est gratuite pour les clients. Vous payez seulement l’intervention à l’artisan, en espèces.'),
      ('هل يمكنني اقتراح سعري؟', 'Puis-je proposer mon propre prix ?', 'نعم، يمكنك اقتراح سعر عند نشر الطلب، أو تركه فارغاً ليقترح الحرفيون أسعارهم. وفي الحالتين، أنت من يختار العرض.', 'Oui, vous pouvez proposer un prix en publiant la demande, ou le laisser vide pour que les artisans proposent le leur. Dans tous les cas, c’est vous qui choisissez l’offre.'),
      ('هل يمكنني حجز موعد لاحق؟', 'Puis-je réserver pour plus tard ?', 'نعم. عند نشر الطلب تختار: الآن، أو اليوم، أو موعداً تحدده.', 'Oui. En publiant la demande, vous choisissez : maintenant, aujourd’hui, ou un rendez-vous planifié.'),
      ('هل أرى الحرفي وهو في الطريق؟', 'Puis-je voir l’artisan arriver ?', 'نعم، عندما يكون الحرفي «في الطريق» تظهر لك مكانه على الخريطة حتى يصل.', 'Oui, quand l’artisan est « en route », sa position s’affiche sur la carte jusqu’à son arrivée.'),
      ('من يرى رقم هاتفي؟', 'Qui voit mon numéro de téléphone ?', 'فقط الحرفي الذي قبلت عرضه، ليتمكن من الاتصال بك. الحرفيون الآخرون لا يرونه.', 'Seulement l’artisan dont vous avez accepté l’offre, pour pouvoir vous appeler. Les autres artisans ne le voient pas.'),
      ('ماذا أفعل إذا كانت هناك مشكلة مع حرفي؟', 'Que faire en cas de problème avec un artisan ?', 'يمكنك الإبلاغ عنه من التطبيق، وسيراجع فريق Hand البلاغ. ويمكنك أيضاً حظره حتى لا يرسل لك عروضاً مرة أخرى.', 'Vous pouvez le signaler depuis l’application, l’équipe Hand examine chaque signalement. Vous pouvez aussi le bloquer : il ne pourra plus vous faire d’offre.'),
      ('في أي مدن يعمل Hand؟', 'Dans quelles villes Hand fonctionne-t-il ?', 'بدأنا في طنجة. يبحث التطبيق عن الحرفيين القريبين منك حسب موقعك.', 'Nous commençons à Tanger. L’application cherche les artisans proches de vous selon votre position.'),
    ])}
  </div>
</section>
{dl_band()}'''
clients = page('clients.html', 'Hand – pour les clients',
  "Comment publier une demande sur Hand, recevoir des offres d'artisans à Tanger et choisir. Exemples de demandes et questions fréquentes.",
  "Page du site Hand pour les clients : captures de l'application, exemples de demandes de plomberie, électricité, peinture, et questions fréquentes. Bleu et blanc, en arabe et en français.",
  clients_body)

# ------------------------------------------------------------------ Artisans
artisans_body = f'''<header class="phhero dark" style="--bg:url(img/ai/hartisan.webp)">
  <div class="bgimg" aria-hidden="true"></div><div class="veil" aria-hidden="true"></div>
  <div class="wrap"><div class="copy">
    <span class="badge"><i></i>{t('للحرفيين', 'Pour les artisans')}</span>
    {t('هل أنت حرفي في طنجة؟ <em>زبائن جدد بالقرب منك</em>', 'Artisan à Tanger&nbsp;? <em>De nouveaux clients près de chez vous</em>', 'h1')}
    {t('Hand يربطك بالأشخاص الذين يحتاجون خدمتك في حيّك. ترى الطلب، وتقترح سعرك، والزبون يختار.', 'Hand vous met en relation avec les gens qui ont besoin de vous, dans votre quartier. Vous voyez la demande, vous proposez votre prix, le client choisit.', 'p')}
    <div class="cta"><a class="btn b-or" href="{PLAY}">{PLAY_ICON}{t('سجّل كحرفي', "S'inscrire comme artisan")}</a>
    <a class="btn b-glass" href="#faq">{t('أسئلة شائعة', 'Questions fréquentes')}</a></div>
  </div></div>
</header>

<section class="band pro">
  <div class="wrap" style="display:block">
    {t('ابدأ في 4 خطوات', 'Commencer en 4 étapes', 'h2')}
    <div class="reg">
      <div><i>1</i>{t('حمّل التطبيق', "Téléchargez l'application", 'b')}{t('من Google Play، مجاناً.', 'Sur Google Play, gratuitement.')}</div>
      <div><i>2</i>{t('اختر «حرفي»', 'Choisissez « Artisan »', 'b')}{t('سجّل برقم هاتفك واختر حرفتك (16 حرفة).', 'Inscrivez-vous avec votre numéro et choisissez vos métiers (16 au choix).')}</div>
      <div><i>3</i>{t('التوثيق', 'Validation', 'b')}{t('يراجع فريق Hand حسابك ويوثّقه.', "L'équipe Hand vérifie et valide votre compte.")}</div>
      <div><i>4</i>{t('كن متاحاً', 'Passez « Disponible »', 'b')}{t('فعّل «متاح» واستقبل الطلبات القريبة منك.', 'Activez « Disponible » et recevez les demandes proches.')}</div>
    </div>
  </div>
</section>

<section class="band">
  <div class="wrap">
    {t('تطبيق الحرفي', "L'application côté artisan", 'h2')}
    {t('صور حقيقية من التطبيق.', "De vraies captures de l'application.", 'p', ' style="color:var(--muted);margin:10px 0 0"')}
    <div class="shots" style="grid-template-columns:repeat(3,minmax(0,1fr))">
      <figure>{ph('a_requests')}<figcaption>{t('الطلبات القريبة والمداخيل', 'Demandes proches et gains')}</figcaption></figure>
      <figure>{ph('a_offer')}<figcaption>{t('اقترح السعر ووقت الوصول', 'Votre prix et votre délai')}</figcaption></figure>
      <figure>{ph('a_mission')}<figcaption>{t('تتبع المهمة', 'Suivi de la mission')}</figcaption></figure>
    </div>
  </div>
</section>

<section class="band" style="background:#fff;border-block:1px solid var(--line)">
  <div class="wrap">
    <div class="pband">
      <div>
        {t('اعرض أعمالك', 'Montrez votre travail', 'h2')}
        {t('في ملفك الشخصي، يمكنك إضافة حتى 6 صور لأعمالك المنجزة. الصور والتقييمات الجيدة تطمئن الزبائن.', "Dans votre profil, ajoutez jusqu'à 6 photos de vos réalisations. Les photos et les bonnes notes rassurent les clients.", 'p', ' class="lead"')}
        {t('صورة توضيحية', 'Photo d’illustration', 'p', ' class="ill" style="margin-top:14px"')}
      </div>
      <img src="img/ai/menuisier.webp" alt="" loading="lazy">
    </div>
    {t('أسئلة شائعة لدى الحرفيين', 'Questions fréquentes des artisans', 'h2', ' style="margin-top:48px" id="faq"')}
    {faq([
      ('من يحدد السعر؟', 'Qui fixe le prix ?', 'يمكن للزبون أن يقترح سعراً. يمكنك قبوله، أو اقتراح سعرك بالأزرار −/+ أو بكتابته.', 'Le client peut proposer un prix. Vous pouvez l’accepter, ou proposer le vôtre avec les boutons −/+ ou en le tapant.'),
      ('كم عرضاً يمكنني إرساله؟', 'Combien d’offres puis-je envoyer ?', 'عرض واحد لكل طلب. يمكنك تعديله ما دام الزبون لم يردّ بعد.', 'Une offre par demande. Vous pouvez la modifier tant que le client n’a pas répondu.'),
      ('كيف أحصل على أجري؟', 'Comment suis-je payé ?', 'يدفع لك الزبون نقداً مباشرة بعد الخدمة. وتُحسب القطع على حدة.', 'Le client vous paie en espèces, directement, après l’intervention. Les pièces sont comptées à part.'),
      ('ما هو رمز البدء؟', 'C’est quoi le code de début ?', 'عند وصولك إلى الزبون، يعطيك رمزاً من 4 أرقام. تكتبه في التطبيق لبدء الخدمة.', 'Quand vous arrivez chez le client, il vous donne un code à 4 chiffres. Vous le saisissez dans l’application pour commencer l’intervention.'),
      ('هل يجب أن أكون متاحاً دائماً؟', 'Dois-je être toujours disponible ?', 'لا. أنت من يفعّل «متاح» أو يوقفه متى شئت.', 'Non. Vous activez ou désactivez « Disponible » quand vous voulez.'),
      ('هل التسجيل مجاني؟', 'L’inscription est-elle gratuite ?', 'نعم، التسجيل واستعمال التطبيق مجانيان. ولا يمر أي دفع عبر Hand: الزبون يدفع لك مباشرة.', 'Oui, l’inscription et l’utilisation de l’application sont gratuites. Aucun paiement ne passe par Hand : le client vous paie directement.'),
      ('ما الوثائق المطلوبة للتوثيق؟', 'Quels documents pour la vérification ?', 'رقم هاتفك وبطاقة التعريف الوطنية. يراجع فريق Hand حسابك قبل أن تتمكن من الرد على الطلبات.', 'Votre numéro de téléphone et votre carte d’identité nationale (CIN). L’équipe Hand vérifie votre compte avant que vous puissiez répondre aux demandes.'),
      ('ما المسافة التي تصلني منها الطلبات؟', 'À quelle distance sont les demandes ?', 'تصلك الطلبات في حدود 5 كلم من موقعك، وقد تتسع إلى 10 كلم إذا لم يتلقَّ الزبون أي عرض.', 'Vous recevez les demandes dans un rayon de 5 km, qui peut s’élargir à 10 km si le client n’a reçu aucune offre.'),
      ('هل يمكنني اختيار أكثر من حرفة؟', 'Puis-je choisir plusieurs métiers ?', 'نعم، يمكنك اختيار عدة حرف من بين 16 حرفة، وتصلك طلبات كل حرفة تختارها.', 'Oui, vous pouvez choisir plusieurs métiers parmi les 16, et vous recevez les demandes de chacun.'),
      ('كم من الوقت لدي لإرسال عرض؟', 'Combien de temps pour faire une offre ?', 'يبقى الطلب مفتوحاً 30 دقيقة. كلما أرسلت عرضك بسرعة، زادت فرصتك.', 'Une demande reste ouverte 30 minutes. Plus vous répondez vite, plus vous avez de chances.'),
      ('هل يرى الزبون موقعي دائماً؟', 'Le client voit-il toujours ma position ?', 'لا. يرى الزبون موقعك فقط عندما تكون «في الطريق» إليه، حتى تصل.', 'Non. Le client voit votre position seulement quand vous êtes « en route » vers lui, jusqu’à votre arrivée.'),
      ('كيف أحصل على زبائن أكثر؟', 'Comment avoir plus de clients ?', 'أكمل ملفك الشخصي، وأضف صوراً لأعمالك، وأجب بسرعة، واحترم الوقت المتفق عليه. التقييمات الجيدة تجعل عروضك أكثر إقناعاً.', 'Complétez votre profil, ajoutez des photos de vos réalisations, répondez vite et respectez le délai annoncé. Les bonnes notes rendent vos offres plus convaincantes.'),
    ])}
  </div>
</section>
{dl_band()}'''
artisans = page('artisans.html', 'Hand – pour les artisans',
  "Artisans à Tanger : recevez des demandes de clients proches avec Hand, proposez votre prix, soyez payé en espèces. Inscription en 4 étapes.",
  "Page du site Hand pour recruter des artisans : avantages, inscription en 4 étapes, captures de l'application artisan et questions fréquentes. Fond sombre et orange, en arabe et en français.",
  artisans_body)

# ------------------------------------------------------------------ Avis
stars_btns = ''.join(f'<button type="button" data-s="{i}" aria-label="{i}">★</button>' for i in range(1, 6))
avis_body = f'''<header class="phero">
  <div class="wrap">
    <div>
      {t('آراء المستخدمين في Hand', 'Les avis sur Hand', 'h1')}
      {t('كل رأي هنا كتبه زبون أو حرفي حقيقي، ويراجعه فريق Hand قبل نشره.', 'Chaque avis ici a été écrit par un vrai client ou artisan, et relu par l’équipe Hand avant publication.', 'p')}
    </div>
    <div>
      <div class="big" id="avg">—</div>
      <div class="stars" id="avgStars" aria-hidden="true">★★★★★</div>
      <p id="count" style="margin-top:6px">{t('لا توجد آراء منشورة بعد', 'Aucun avis publié pour le moment')}</p>
    </div>
  </div>
</header>

<section class="band">
  <div class="wrap">
    {t('آخر الآراء', 'Derniers avis', 'h2')}
    <div id="revs" class="revs" aria-live="polite"></div>
    <div id="empty" class="empty">{t('كن من أوائل من يقدّمون رأيهم في Hand.', 'Soyez parmi les premiers à donner votre avis sur Hand.')}</div>
  </div>
</section>

<section class="band" style="background:#fff;border-block:1px solid var(--line)" id="donner">
  <div class="wrap">
    {t('شاركنا رأيك', 'Donnez votre avis', 'h2')}
    {t('هل جرّبت Hand كزبون أو كحرفي؟ اكتب لنا. سيظهر رأيك هنا بعد المراجعة.', 'Vous avez utilisé Hand comme client ou artisan ? Écrivez-nous. Votre avis apparaîtra ici après relecture.', 'p', ' class="lead"')}
    <form class="form" id="f" novalidate>
      <label>{t('الاسم', 'Prénom')}<input id="fName" name="name" maxlength="40" autocomplete="given-name" required></label>
      <label>{t('المدينة (اختياري)', 'Ville (facultatif)')}<input id="fCity" name="city" maxlength="40" value="Tanger"></label>
      <label>{t('أنت', 'Vous êtes')}<select id="fRole" name="role">
        <option value="client">Client · زبون</option><option value="artisan">Artisan · حرفي</option><option value="visitor">Visiteur · زائر</option></select></label>
      <div><span style="font-weight:700;display:block;margin-bottom:6px">{t('التقييم', 'Note')}</span><div class="starpick" id="fStars">{stars_btns}</div></div>
      <label class="full">{t('رأيك', 'Votre avis')}<textarea id="fMsg" name="message" maxlength="500" required></textarea></label>
      <label class="hp" aria-hidden="true">Site web<input id="fWeb" tabindex="-1" autocomplete="off"></label>
      <button class="btn b-bl" type="submit" id="fSend">{t('أرسل رأيك', 'Envoyer mon avis')}</button>
      <p class="msg" id="fMsgOut" role="status"></p>
    </form>
  </div>
</section>
{dl_band()}'''

avis_js = '''
<script type="module">
// Avis du site : lecture des avis publiés et envoi d'un nouvel avis (Firestore, collection siteReviews).
const $ = (id) => document.getElementById(id);
const lang = () => document.documentElement.lang;
const T = {
  ar: { count: (n) => n === 1 ? 'رأي واحد منشور' : n + ' آراء منشورة', none: 'لا توجد آراء منشورة بعد',
        roles: { client: 'زبون', artisan: 'حرفي', visitor: 'زائر' }, sent: 'شكراً! وصلنا رأيك، وسيظهر هنا بعد المراجعة.',
        bad: 'اكتب اسمك (حرفان على الأقل)، واختر التقييم، واكتب رأياً من 10 أحرف على الأقل.', fail: 'تعذّر إرسال رأيك. حاول مرة أخرى لاحقاً.',
        offline: 'يعمل هذا النموذج فقط على الموقع المنشور على الإنترنت.' },
  fr: { count: (n) => n === 1 ? '1 avis publié' : n + ' avis publiés', none: 'Aucun avis publié pour le moment',
        roles: { client: 'Client', artisan: 'Artisan', visitor: 'Visiteur' }, sent: 'Merci ! Votre avis a bien été reçu. Il apparaîtra ici après relecture.',
        bad: 'Indiquez votre prénom (2 lettres minimum), une note, et un avis d’au moins 10 caractères.', fail: 'Envoi impossible. Réessayez plus tard.',
        offline: 'Le formulaire fonctionne uniquement sur le site en ligne.' },
};
let reviews = [], stars = 0, db = null, fs = null;

function render() {
  const L = T[lang()] ?? T.fr;
  const list = $('revs');
  list.replaceChildren(...reviews.map((r) => {
    const el = document.createElement('article');
    el.className = 'rev';
    const s = document.createElement('div'); s.className = 's'; s.textContent = '★'.repeat(r.stars) + '☆'.repeat(5 - r.stars);
    const p = document.createElement('p'); p.textContent = r.message; p.dir = r.lang === 'ar' ? 'rtl' : 'ltr';
    const w = document.createElement('div'); w.className = 'w';
    const d = r.createdAt?.toDate?.();
    w.textContent = [r.name, r.city, L.roles[r.role] ?? '', d ? d.toLocaleDateString(lang() === 'ar' ? 'ar-MA' : 'fr-MA') : ''].filter(Boolean).join(' · ');
    el.append(s, p, w);
    return el;
  }));
  $('empty').style.display = reviews.length ? 'none' : '';
  $('avgStars').style.opacity = reviews.length ? 1 : .35;
  if (reviews.length) {
    const avg = reviews.reduce((a, r) => a + r.stars, 0) / reviews.length;
    $('avg').textContent = avg.toFixed(1).replace('.', lang() === 'fr' ? ',' : '.');
    $('count').textContent = L.count(reviews.length);
  } else {
    $('avg').textContent = '—';
    $('count').textContent = L.none;
  }
}
document.addEventListener('hand-lang', render);

// Choix des étoiles
const pick = (n) => { stars = n; $('fStars').querySelectorAll('button').forEach((b) => b.classList.toggle('on', +b.dataset.s <= n)); };
$('fStars').addEventListener('click', (e) => { const b = e.target.closest('button'); if (b) pick(+b.dataset.s); });

$('f').addEventListener('submit', async (e) => {
  e.preventDefault();
  const L = T[lang()] ?? T.fr, out = $('fMsgOut');
  out.className = 'msg'; out.textContent = '';
  if ($('fWeb').value) return;                                  // robot
  const name = $('fName').value.trim(), msg = $('fMsg').value.trim();
  if (name.length < 2 || msg.length < 10 || !stars) { out.className = 'msg err'; out.textContent = L.bad; return; }
  if (!db) { out.className = 'msg err'; out.textContent = L.offline; return; }
  $('fSend').disabled = true;
  try {
    await fs.addDoc(fs.collection(db, 'siteReviews'), {
      name, city: $('fCity').value.trim().slice(0, 40), role: $('fRole').value, stars,
      message: msg.slice(0, 500), lang: lang() === 'ar' ? 'ar' : 'fr', status: 'pending', createdAt: fs.serverTimestamp(),
    });
    $('f').reset(); pick(0);
    out.className = 'msg ok'; out.textContent = L.sent;
  } catch (err) {
    out.className = 'msg err'; out.textContent = L.fail;
  } finally { $('fSend').disabled = false; }
});

render();
// Configuration publique fournie par Firebase Hosting (aucune clé écrite ici).
try {
  const cfg = await (await fetch('/__/firebase/init.json')).json();
  const { initializeApp } = await import('https://www.gstatic.com/firebasejs/11.10.0/firebase-app.js');
  fs = await import('https://www.gstatic.com/firebasejs/11.10.0/firebase-firestore.js');
  db = fs.getFirestore(initializeApp(cfg));
  const q = fs.query(fs.collection(db, 'siteReviews'), fs.where('status', '==', 'approved'), fs.limit(60));
  fs.onSnapshot(q, (snap) => {
    reviews = snap.docs.map((d) => d.data())
      .sort((a, b) => (b.createdAt?.toMillis?.() ?? 0) - (a.createdAt?.toMillis?.() ?? 0));
    render();
  }, () => {});
} catch (e) { /* aperçu hors ligne : la page reste lisible, le formulaire l'indique */ }
</script>'''
avis = page('avis.html', 'Hand – avis des utilisateurs',
  "Les avis des clients et artisans qui utilisent Hand à Tanger, et le formulaire pour donner le vôtre.",
  "Page d'avis du site Hand : note moyenne, avis publiés après relecture et formulaire pour donner son avis avec des étoiles. Bleu et blanc, en arabe et en français. Page de témoignages et commentaires.",
  avis_body, extra_js=avis_js)


# ------------------------------------------------------------------ Contact
contact_body = f"""<header class="phero">
  <div class="wrap">
    <div>
      {t('تواصل معنا', 'Contactez-nous', 'h1')}
      {t('سؤال، أو اقتراح، أو رغبة في الشراكة؟ اكتب لنا، وسيرد عليك فريق Hand في أقرب وقت.', 'Une question, une idée, un partenariat ? Écrivez-nous, l’équipe Hand vous répond rapidement.', 'p')}
    </div>
    <div>
      <p style="margin:0 0 8px">{t('أو مباشرة عبر البريد الإلكتروني:', 'Ou directement par e-mail :')}</p>
      <p style="margin:0"><a style="color:#fff;font-weight:800" href="mailto:hand.app.contact@gmail.com">hand.app.contact@gmail.com</a></p>
    </div>
  </div>
</header>

<section class="band">
  <div class="wrap pband" style="align-items:start">
    <form class="form" id="f" novalidate style="grid-template-columns:1fr">
      <label>{t('الاسم', 'Prénom et nom')}<input id="fName" maxlength="40" autocomplete="name" required></label>
      <label>{t('الهاتف أو البريد الإلكتروني (للرد عليك)', 'Téléphone ou e-mail (pour vous répondre)')}<input id="fContact" maxlength="80" autocomplete="tel" required></label>
      <label>{t('الموضوع', 'Sujet')}<select id="fTopic">
        <option value="question">Question · سؤال</option><option value="artisan">Je suis artisan · أنا حرفي</option>
        <option value="partner">Partenariat · شراكة</option><option value="other">Autre · موضوع آخر</option></select></label>
      <label>{t('الرسالة', 'Message')}<textarea id="fMsg" maxlength="1000" required></textarea></label>
      <label class="hp" aria-hidden="true">Site web<input id="fWeb" tabindex="-1" autocomplete="off"></label>
      <button class="btn b-bl" type="submit" id="fSend">{t('أرسل الرسالة', 'Envoyer le message')}</button>
      <p class="msg" id="fMsgOut" role="status"></p>
    </form>
    <div>
      <img src="img/ai/electricien.webp" alt="" loading="lazy">
      {t('لا يطّلع على معلوماتك إلا فريق Hand، ولا نستعملها إلا للرد عليك.', 'Vos coordonnées sont lues uniquement par l’équipe Hand, pour vous répondre.', 'p', ' class="ill" style="margin-top:14px"')}
    </div>
  </div>
</section>
{dl_band()}"""

contact_js = """
<script type="module">
const $ = (id) => document.getElementById(id);
const lang = () => document.documentElement.lang;
const T = {
  ar: { sent: 'شكراً! وصلتنا رسالتك وسنرد عليك في أقرب وقت.', bad: 'اكتب اسمك، ورقم الهاتف أو البريد الإلكتروني، ورسالة من 10 أحرف على الأقل.',
        fail: 'تعذّر إرسال الرسالة. حاول لاحقاً، أو راسلنا عبر البريد الإلكتروني.', offline: 'يعمل هذا النموذج فقط على الموقع المنشور على الإنترنت.' },
  fr: { sent: 'Merci ! Votre message a bien été reçu, nous vous répondrons rapidement.', bad: 'Indiquez votre nom, un téléphone ou un e-mail, et un message d’au moins 10 caractères.',
        fail: 'Envoi impossible. Réessayez plus tard ou écrivez-nous par e-mail.', offline: 'Le formulaire fonctionne uniquement sur le site en ligne.' },
};
let db = null, fs = null;
$('f').addEventListener('submit', async (e) => {
  e.preventDefault();
  const L = T[lang()] ?? T.fr, out = $('fMsgOut');
  out.className = 'msg'; out.textContent = '';
  if ($('fWeb').value) return;
  const name = $('fName').value.trim(), contact = $('fContact').value.trim(), msg = $('fMsg').value.trim();
  if (name.length < 2 || contact.length < 6 || msg.length < 10) { out.className = 'msg err'; out.textContent = L.bad; return; }
  if (!db) { out.className = 'msg err'; out.textContent = L.offline; return; }
  $('fSend').disabled = true;
  try {
    await fs.addDoc(fs.collection(db, 'siteMessages'), {
      name: name.slice(0, 40), contact: contact.slice(0, 80), topic: $('fTopic').value,
      message: msg.slice(0, 1000), lang: lang() === 'ar' ? 'ar' : 'fr', status: 'new', createdAt: fs.serverTimestamp(),
    });
    $('f').reset();
    out.className = 'msg ok'; out.textContent = L.sent;
  } catch (err) { out.className = 'msg err'; out.textContent = L.fail; }
  finally { $('fSend').disabled = false; }
});
try {
  const cfg = await (await fetch('/__/firebase/init.json')).json();
  const { initializeApp } = await import('https://www.gstatic.com/firebasejs/11.10.0/firebase-app.js');
  fs = await import('https://www.gstatic.com/firebasejs/11.10.0/firebase-firestore.js');
  db = fs.getFirestore(initializeApp(cfg));
} catch (e) { /* aperçu hors ligne */ }
</script>"""
contact = page('contact.html', 'Hand – contact',
  "Contactez l'équipe Hand : question, idée ou partenariat. Application de mise en relation clients et artisans à Tanger.",
  "Page contact du site Hand avec formulaire (nom, téléphone ou e-mail, sujet, message) et adresse e-mail. Bleu et blanc, en arabe et en français.",
  contact_body, extra_js=contact_js)

# ------------------------------------------------------------------ 404
nf_body = f"""<header class="phero" style="min-height:60vh;display:flex;align-items:center">
  <div class="wrap" style="grid-template-columns:1fr;text-align:center">
    <div>
      <div class="big">404</div>
      {t('هذه الصفحة غير موجودة', 'Cette page n’existe pas', 'h1')}
      {t('ربما تغيّر الرابط. عد إلى الصفحة الرئيسية.', 'Le lien a peut-être changé. Revenez à l’accueil.', 'p')}
      <p style="margin-top:24px"><a class="btn b-or" href="/">{t('الصفحة الرئيسية', 'Accueil')}</a></p>
    </div>
  </div>
</header>"""
nf = page('404.html', 'Hand – page introuvable', 'Page introuvable.', 'Page 404 du site Hand.', nf_body)
import re
nf = re.sub(r'(href|src)="(?!https?:|mailto:|/|#)', r'\1="/', nf)


# ------------------------------------------------------------------ SEO : une page par langue
# Chaque page existe en deux versions : arabe (adresse actuelle) et français (adresse « fr-… »).
# On retire l'autre langue du code HTML, on met titre / description / liens hreflang dans la bonne
# langue et on ajoute les données structurées schema.org (application, FAQ, vidéo).
import hashlib, json
from bs4 import BeautifulSoup
SITE = 'https://malam-a1f50.web.app/'
TODAY = '2026-12-12'
URL = {'ar': {'index.html': '', 'clients.html': 'clients', 'artisans.html': 'artisans', 'avis.html': 'avis', 'contact.html': 'contact'},
       'fr': {'index.html': 'fr', 'clients.html': 'fr-clients', 'artisans.html': 'fr-artisans', 'avis.html': 'fr-avis', 'contact.html': 'fr-contact'}}
META = {
 'index.html': (
   'Hand – حرفي قريب منك في طنجة بالسعر الذي تختاره',
   'Hand تطبيق مجاني يربطك بحرفيين قريبين منك في طنجة: سبّاك، كهربائي، صبّاغ، نجّار، تقني تكييف. انشر طلبك، تصلك العروض في دقائق، واختر السعر المناسب.',
   'Hand – Trouvez un artisan à Tanger au prix que vous choisissez',
   'Plombier, électricien, peintre, menuisier à Tanger : publiez votre demande gratuitement sur Hand, recevez les offres des artisans proches en quelques minutes et choisissez.'),
 'clients.html': (
   'اطلب حرفياً في طنجة وقارن العروض – Hand',
   'تحتاج سبّاكاً أو كهربائياً أو صبّاغاً في طنجة؟ صف المشكلة في Hand، اقترح سعرك، قارن عروض الحرفيين القريبين منك واختر. التطبيق مجاني للزبائن.',
   'Demander un artisan à Tanger et comparer les offres – Hand',
   'Besoin d’un plombier, d’un électricien ou d’un peintre à Tanger ? Décrivez le problème sur Hand, proposez votre prix, comparez les offres des artisans proches et choisissez.'),
 'artisans.html': (
   'حرفي في طنجة؟ اعثر على زبائن قريبين منك – Hand',
   'سبّاك أو كهربائي أو صبّاغ أو نجّار في طنجة؟ سجّل مجاناً في Hand، استقبل طلبات الزبائن القريبين منك، واقترح سعرك ومدة وصولك.',
   'Artisans à Tanger : trouvez des clients près de chez vous – Hand',
   'Plombier, électricien, peintre ou menuisier à Tanger ? Inscrivez-vous gratuitement sur Hand, recevez les demandes des clients proches et proposez votre prix.'),
 'avis.html': (
   'آراء مستعملي تطبيق Hand في طنجة',
   'آراء حقيقية لزبائن وحرفيين استعملوا تطبيق Hand في طنجة. شاركنا رأيك أنت أيضاً.',
   'Avis des utilisateurs de l’application Hand à Tanger',
   'Avis réels de clients et d’artisans qui utilisent l’application Hand à Tanger. Donnez votre avis vous aussi.'),
 'contact.html': (
   'اتصل بفريق Hand',
   'سؤال أو اقتراح أو شراكة؟ راسل فريق Hand، تطبيق الربط بين الزبائن والحرفيين في طنجة.',
   'Contacter l’équipe Hand',
   'Une question, une idée ou un partenariat ? Écrivez à l’équipe Hand, l’application qui met en relation clients et artisans à Tanger.'),
}
CRUMB = {'clients.html': ('للزبائن', 'Clients'), 'artisans.html': ('للحرفيين', 'Artisans'), 'avis.html': ('الآراء', 'Avis'), 'contact.html': ('اتصل بنا', 'Contact')}
ALT = {
 'c_home': ('الشاشة الرئيسية للزبون في تطبيق Hand', 'Écran d’accueil client de l’application Hand'),
 'c_new': ('شاشة «طلب جديد» في تطبيق Hand', 'Écran « Nouvelle demande » de l’application Hand'),
 'c_offers': ('العروض التي تصل الزبون في الوقت الفعلي', 'Offres des artisans reçues en temps réel par le client'),
 'c_map': ('تتبع الحرفي على الخريطة', 'Suivi de l’artisan sur la carte'),
 'a_requests': ('الطلبات القريبة عند الحرفي', 'Demandes à proximité côté artisan'),
 'a_offer': ('الحرفي يقترح سعره', 'L’artisan propose son prix'),
 'a_mission': ('متابعة التدخل عند الحرفي', 'Suivi de l’intervention côté artisan'),
 'ai/plombier': ('سبّاك أثناء العمل في طنجة (صورة توضيحية)', 'Plombier au travail à Tanger (photo d’illustration)'),
 'ai/electricien': ('كهربائي أثناء العمل (صورة توضيحية)', 'Électricien au travail (photo d’illustration)'),
 'ai/peintre': ('صبّاغ يطلي جداراً (صورة توضيحية)', 'Peintre en bâtiment au travail (photo d’illustration)'),
 'ai/clim': ('تقني تكييف أثناء العمل (صورة توضيحية)', 'Technicien en climatisation (photo d’illustration)'),
 'ai/menuisier': ('نجّار في ورشته (صورة توضيحية)', 'Menuisier dans son atelier (photo d’illustration)'),
 'ai/cliente': ('زبونة تطلب حرفياً من هاتفها (صورة توضيحية)', 'Cliente qui demande un artisan sur son téléphone (photo d’illustration)'),
}
VID = {'fr': ('Comment utiliser Hand : guide vidéo client et artisan', 'Guide pas à pas de l’application Hand : inscription, demande, offres, suivi et note, côté client puis côté artisan.', 168),
       'ar': ('كيف تستعمل Hand: دليل الاستعمال بالفيديو للزبون والحرفي', 'دليل خطوة بخطوة لتطبيق Hand: التسجيل، الطلب، العروض، التتبع والتقييم، للزبون ثم للحرفي.', 178)}
VER = {f: hashlib.md5((OUT / f).read_bytes()).hexdigest()[:8] for f in ('site.css', 'site.js')}

def localize(file, html, lang):
    other = 'fr' if lang == 'ar' else 'ar'
    at, ad, ft, fd = META[file]
    title, desc = (at, ad) if lang == 'ar' else (ft, fd)
    url = SITE + URL[lang][file]
    s = BeautifulSoup(html, 'html.parser')
    for el in s.select('.' + other):
        el.decompose()
    s.html['lang'], s.html['dir'] = lang, 'rtl' if lang == 'ar' else 'ltr'
    s.html['data-page'] = '1'
    s.find('meta', attrs={'name': 'claude:search'}).decompose()
    s.title.string = title
    s.find('meta', attrs={'name': 'description'})['content'] = desc
    s.find('meta', attrs={'property': 'og:title'})['content'] = title
    s.find('meta', attrs={'property': 'og:description'})['content'] = desc
    s.find('link', rel='canonical')['href'] = url
    og = s.find('meta', attrs={'property': 'og:type'})
    extra = [f'<meta property="og:url" content="{url}">',
             f'<meta property="og:locale" content="{"ar_MA" if lang == "ar" else "fr_MA"}">',
             f'<meta property="og:locale:alternate" content="{"fr_MA" if lang == "ar" else "ar_MA"}">',
             f'<link rel="alternate" hreflang="ar" href="{SITE + URL["ar"][file]}">',
             f'<link rel="alternate" hreflang="fr" href="{SITE + URL["fr"][file]}">',
             f'<link rel="alternate" hreflang="x-default" href="{SITE + URL["ar"][file]}">']
    if file == 'index.html':
        extra.append('<link rel="preload" as="image" href="img/ai/hero.webp" fetchpriority="high">')
    for e in reversed(extra):
        og.insert_before(BeautifulSoup(e, 'html.parser'))
    # liens internes : adresses propres, dans la même langue
    for a in s.find_all('a', href=True):
        base, _, frag = a['href'].partition('#')
        if base in URL[lang]:
            a['href'] = (URL[lang][base] or './') + ('#' + frag if frag else '')
        elif base in ('confidentialite', 'conditions', 'suppression-compte') and not frag:
            a['href'] = base + '#' + lang
    # bouton de langue → lien vers la même page dans l'autre langue
    b = s.find(id='lang')
    sw = s.new_tag('a', attrs={'class': 'lang', 'id': 'lang', 'href': URL[other][file] or './', 'hreflang': other, 'lang': other})
    sw.string = 'Français' if lang == 'ar' else 'العربية'
    b.replace_with(sw)
    # textes alternatifs des images
    for img in s.find_all('img'):
        k = img.get('src', '')[4:-5]
        if k in ALT:
            img['alt'] = ALT[k][0 if lang == 'ar' else 1]
    for tag, attr in (('link', 'href'), ('script', 'src')):
        for el in s.find_all(tag, attrs={attr: True}):
            if el[attr] in VER:
                el[attr] += '?v=' + VER[el[attr]]
    # données structurées
    home = SITE + URL[lang]['index.html']
    graph = []
    if file == 'index.html':
        graph += [
          {'@type': 'Organization', '@id': SITE + '#org', 'name': 'Hand', 'alternateName': 'هاند', 'url': SITE,
           'logo': SITE + 'icone.png', 'email': 'hand.app.contact@gmail.com', 'sameAs': [PLAY],
           'address': {'@type': 'PostalAddress', 'addressLocality': 'Tanger', 'addressCountry': 'MA'}},
          {'@type': 'WebSite', '@id': SITE + '#site', 'name': 'Hand', 'url': SITE, 'inLanguage': ['ar', 'fr'], 'publisher': {'@id': SITE + '#org'}},
          {'@type': 'MobileApplication', 'name': 'Hand', 'operatingSystem': 'Android', 'applicationCategory': 'LifestyleApplication',
           'description': desc, 'image': SITE + 'icone.png', 'downloadUrl': PLAY, 'installUrl': PLAY, 'inLanguage': ['ar', 'fr'],
           'areaServed': {'@type': 'City', 'name': 'Tanger'}, 'publisher': {'@id': SITE + '#org'},
           'offers': {'@type': 'Offer', 'price': '0', 'priceCurrency': 'MAD'}}]
        name, vdesc, dur = VID[lang]
        c, a = GUIDE[lang]
        marks = c + a
        clips = [{'@type': 'Clip', 'name': n, 'startOffset': int(st),
                  'endOffset': int(marks[i + 1][0]) if i + 1 < len(marks) else dur, 'url': f'{home}#t={int(st)}'}
                 for i, (st, n) in enumerate(marks)]
        graph.append({'@type': 'VideoObject', 'name': name, 'description': vdesc, 'inLanguage': lang,
                      'thumbnailUrl': SITE + f'img/guide-{lang}.webp', 'contentUrl': SITE + f'video/guide-{lang}.mp4',
                      'embedUrl': home + '#guide', 'uploadDate': TODAY + 'T12:00:00+01:00', 'duration': f'PT{dur // 60}M{dur % 60}S',
                      'publisher': {'@id': SITE + '#org'}, 'hasPart': clips})
    else:
        graph.append({'@type': 'BreadcrumbList', 'itemListElement': [
            {'@type': 'ListItem', 'position': 1, 'name': 'Hand', 'item': home},
            {'@type': 'ListItem', 'position': 2, 'name': CRUMB[file][0 if lang == 'ar' else 1], 'item': url}]})
    qs = [(d.summary.get_text(' ', strip=True), d.p.get_text(' ', strip=True)) for d in s.select('.faq details') if d.summary and d.p]
    if qs:
        graph.append({'@type': 'FAQPage', 'inLanguage': lang, 'mainEntity': [
            {'@type': 'Question', 'name': q, 'acceptedAnswer': {'@type': 'Answer', 'text': r}} for q, r in qs]})
    ld = s.new_tag('script', attrs={'type': 'application/ld+json'})
    ld.string = json.dumps({'@context': 'https://schema.org', '@graph': graph}, ensure_ascii=False).replace('</', '<\\/')
    s.head.append(ld)
    return str(s)

nf = nf.replace('href="/index.html"', 'href="/"')
nf = re.sub(r'href="/(clients|artisans|avis|contact)\.html"', r'href="/\1"', nf)
nf = nf.replace('<meta charset="utf-8">', '<meta charset="utf-8">\n<meta name="robots" content="noindex">', 1)
for k, v in VER.items():
    nf = nf.replace(f'"/{k}"', f'"/{k}?v={v}"')
for name, html in [('index.html', index), ('clients.html', clients), ('artisans.html', artisans), ('avis.html', avis), ('contact.html', contact)]:
    for lang in ('ar', 'fr'):
        (OUT / (URL[lang][name] or 'index') .__add__('.html')).write_text(localize(name, html, lang), encoding='utf-8')
(OUT / '404.html').write_text(nf, encoding='utf-8')

pairs = [(URL['ar'][f], URL['fr'][f]) for f in URL['ar']]
sm = ''
for ar, fr in pairs:
    alts = (f'<xhtml:link rel="alternate" hreflang="ar" href="{SITE}{ar}"/><xhtml:link rel="alternate" hreflang="fr" href="{SITE}{fr}"/>'
            f'<xhtml:link rel="alternate" hreflang="x-default" href="{SITE}{ar}"/>')
    for u in (ar, fr):
        sm += f'  <url><loc>{SITE}{u}</loc><lastmod>{TODAY}</lastmod>{alts}</url>\n'
for u in ('confidentialite', 'conditions', 'suppression-compte'):
    sm += f'  <url><loc>{SITE}{u}</loc><lastmod>{TODAY}</lastmod></url>\n'
(OUT / 'sitemap.xml').write_text('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" '
  'xmlns:xhtml="http://www.w3.org/1999/xhtml">\n' + sm + '</urlset>\n', encoding='utf-8')
(OUT / 'robots.txt').write_text(f'User-agent: *\nDisallow: /admin\nSitemap: {SITE}sitemap.xml\n', encoding='utf-8')
print('ok')
