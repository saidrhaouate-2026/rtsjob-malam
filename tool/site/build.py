# Fabrique les pages du site Hand (dossier hosting/) à partir d'un modèle commun.
# Lancement : python3 tool/site/build.py
import pathlib
HERE = pathlib.Path(__file__).parent
OUT = HERE.parents[1] / 'hosting'
PLAY = 'https://play.google.com/store/apps/details?id=ma.rtsjob.malem'
PLAY_ICON = '<svg viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M4 2.5v19c0 .4.4.6.7.4l16.5-9.5c.3-.2.3-.6 0-.8L4.7 2.1c-.3-.2-.7 0-.7.4z"/></svg>'

def t(ar, fr, tag='span', attrs=''):
    return f'<{tag} class="ar"{attrs}>{ar}</{tag}><{tag} class="fr"{attrs}>{fr}</{tag}>'

PAGES = [('index.html', 'الرئيسية', 'Accueil'), ('clients.html', 'للزبناء', 'Clients'),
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
    {t('حمّل Hand دابا', 'Téléchargez Hand', 'h2')}
    {t('مجاني على أندرويد. التسجيل برقم الهاتف ولا بحساب Google.', 'Gratuit sur Android. Inscription avec votre numéro de téléphone ou votre compte Google.', 'p')}
    <a class="btn b-or" href="{PLAY}">{PLAY_ICON} Google Play</a>
  </div>
</section>'''

def faq(items):
    return '<div class="faq">' + ''.join(
        f'<details>{t(qa, qf, "summary")}{t(aa, af, "p")}</details>' for qa, qf, aa, af in items) + '</div>'

ICONS = {
 'drop': 'M12 2c-5.33 4.55-8 8.48-8 11.8 0 4.98 3.8 8.2 8 8.2s8-3.22 8-8.2c0-3.32-2.67-7.25-8-11.8z',
 'bolt': 'M7 2v11h3v9l7-12h-4l4-8z',
 'brush': 'M18 4V3c0-.55-.45-1-1-1H5c-.55 0-1 .45-1 1v4c0 .55.45 1 1 1h12c.55 0 1-.45 1-1V6h1v4H9v11c0 .55.45 1 1 1h2c.55 0 1-.45 1-1v-9h8V4h-3z',
 'key': 'M12.65 10C11.83 7.67 9.61 6 7 6c-3.31 0-6 2.69-6 6s2.69 6 6 6c2.61 0 4.83-1.67 5.65-4H17v4h4v-4h2v-4H12.65zM7 14c-1.1 0-2-.9-2-2s.9-2 2-2 2 .9 2 2-.9 2-2 2z',
 'wind': 'M14.5 17c0 1.65-1.35 3-3 3s-3-1.35-3-3h2c0 .55.45 1 1 1s1-.45 1-1-.45-1-1-1H2v-2h9.5c1.65 0 3 1.35 3 3zM19 6.5C19 4.57 17.43 3 15.5 3S12 4.57 12 6.5h2c0-.83.67-1.5 1.5-1.5s1.5.67 1.5 1.5S16.33 8 15.5 8H2v2h13.5c1.93 0 3.5-1.57 3.5-3.5zM18.5 11H2v2h16.5c.83 0 1.5.67 1.5 1.5s-.67 1.5-1.5 1.5v2c1.93 0 3.5-1.57 3.5-3.5S20.43 11 18.5 11z',
 'wrench': 'M22.7 19l-9.1-9.1c.9-2.3.4-5-1.5-6.9-2-2-5-2.4-7.4-1.3L9 6 6 9 1.6 4.7C.4 7.1.9 10.1 2.9 12.1c1.9 1.9 4.6 2.4 6.9 1.5l9.1 9.1c.4.4 1 .4 1.4 0l2.3-2.3c.5-.4.5-1.1.1-1.4z',
}

# ------------------------------------------------------------------ Accueil
index_body = (HERE / '_index_body.html').read_text()
index = page('index.html', 'Hand – artisans à Tanger | Hand App',
  "Hand est une application gratuite qui met en relation les clients et les artisans au Maroc : plombier, électricien, peintre… Publiez votre demande, recevez des offres, choisissez.",
  "Page d'accueil du site de l'application mobile Hand, qui met en relation clients et artisans à Tanger. Page bleue et blanche en arabe et en français avec captures de l'application dans des téléphones, étapes, métiers, section artisans et téléchargement. Landing page d'application.",
  index_body)

# ------------------------------------------------------------------ Clients
REQS = [
 ('drop', 'الترصيص', 'Plomberie', 'تسرب الماء تحت مغسلة المطبخ، الماء كيسيل بلا توقف.', "Fuite d'eau sous l'évier de la cuisine, ça coule sans arrêt.", 'ملاباطا', 'Malabata', 'دابا', 'Maintenant', '200 درهم', '200 DH'),
 ('bolt', 'الكهرباء', 'Électricité', 'البريزات ديال الصالون ما بقاوش خدامين من الصباح.', 'Les prises du salon ne marchent plus depuis ce matin.', 'بني مكادة', 'Beni Makada', 'اليوم', "Aujourd'hui", '150 درهم', '150 DH'),
 ('brush', 'الصباغة', 'Peinture', 'صباغة بيت ديال 12 متر، الحيوط والسقف.', 'Repeindre une chambre de 12 m², murs et plafond.', 'إيبيريا', 'Iberia', 'موعد مبرمج', 'Rendez-vous planifié', 'الحرفيين يقترحو', 'Les artisans proposent'),
 ('key', 'الأقفال', 'Serrurerie', 'الباب تسد والساروت بقا لداخل.', 'Porte claquée, clés restées à l’intérieur.', 'وسط المدينة', 'Centre-ville', 'دابا', 'Maintenant', '150 درهم', '150 DH'),
 ('wind', 'التكييف', 'Climatisation', 'تنظيف وشحن الكليماتيزور قبل الصيف.', "Nettoyage et recharge d'un climatiseur avant l'été.", 'مرشان', 'Marshan', 'اليوم', "Aujourd'hui", '250 درهم', '250 DH'),
 ('wrench', 'الأجهزة المنزلية', 'Électroménager', 'الماشينة ديال التصبين ما بقاتش كتخرج الما.', "La machine à laver ne vidange plus l'eau.", 'مسنانة', 'Mesnana', 'اليوم', "Aujourd'hui", 'الحرفيين يقترحو', 'Les artisans proposent'),
]
reqs_html = '<div class="reqs">' + ''.join(f'''<article class="req">
  <div class="t"><i><svg viewBox="0 0 24 24"><path fill="currentColor" d="{ICONS[ic]}"/></svg></i>{t(ta, tf)}</div>
  {t(da, df, 'p')}
  <div class="m"><span>{t(qa, qf)}</span><span>{t(wa, wf)}</span><span class="p">{t(pa, pf)}</span></div>
</article>''' for ic, ta, tf, da, df, qa, qf, wa, wf, pa, pf in REQS) + '</div>'

clients_body = f'''<header class="phero">
  <div class="wrap">
    <div>
      {t('للزبناء: حرفي فدارك، بلا ما تقلب', 'Pour les clients : un artisan chez vous, sans chercher', 'h1')}
      {t('كتنشر الطلب فدقيقة، والحرفيين القريبين منك هوما اللي كيجيو عندك بالعروض ديالهم. نتا كتقارن وكتختار.', 'Vous publiez votre demande en une minute, et ce sont les artisans proches qui viennent à vous avec leurs offres. Vous comparez et vous choisissez.', 'p')}
      <p style="margin-top:24px"><a class="btn b-or" href="{PLAY}">{PLAY_ICON}{t('حمّل من Google Play', 'Télécharger sur Google Play')}</a></p>
    </div>
    <div class="stage" style="height:clamp(360px,36vw,460px)" aria-hidden="true">
      <div class="ph ph1"><img src="img/c_new.webp" alt=""></div><div class="ph ph2"><img src="img/c_offers.webp" alt=""></div>
    </div>
  </div>
</header>

<section class="band">
  <div class="wrap pband">
    <img src="img/ai/cliente.webp" alt="" loading="lazy">
    <div>
      {t('من الكنبة ديالك، فدقيقة', 'Depuis votre canapé, en une minute', 'h2')}
      {t('ما بقاش خصك تقلب على نمرة ديال حرفي ولا تسول الجيران. نشر الطلب، والعروض كتوصلك واحد بواحد: الثمن، وقت الوصول، التقييم، وعدد الخدمات اللي دار كل حرفي.', 'Plus besoin de chercher un numéro ou de demander aux voisins. Publiez votre demande, les offres arrivent une à une : le prix, le délai d’arrivée, la note et le nombre d’interventions de chaque artisan.', 'p', ' class="lead"')}
      {t('صورة توضيحية', 'Photo d’illustration', 'p', ' class="ill" style="margin-top:14px"')}
    </div>
  </div>
</section>

<section class="band" style="padding-top:0">
  <div class="wrap">
    {t('التطبيق، شاشة بشاشة', "L'application, écran par écran", 'h2')}
    {t('هادو تصاور حقيقيين من التطبيق.', "Ce sont de vraies captures de l'application.", 'p', ' style="color:var(--muted);margin:10px 0 0"')}
    <div class="shots">
      <figure>{ph('c_home')}<figcaption>{t('1. اختار الحرفة', '1. Choisissez le métier')}</figcaption></figure>
      <figure>{ph('c_new')}<figcaption>{t('2. وصف المشكل', '2. Décrivez le problème')}</figcaption></figure>
      <figure>{ph('c_offers')}<figcaption>{t('3. قارن العروض', '3. Comparez les offres')}</figcaption></figure>
      <figure>{ph('c_map')}<figcaption>{t('4. الحرفيين القريبين', '4. Les artisans proches')}</figcaption></figure>
    </div>
  </div>
</section>

<section class="band" style="background:#fff;border-block:1px solid var(--line)">
  <div class="wrap">
    {t('شنو يقدر يطلب الزبون؟', 'Quelles demandes publier ?', 'h2')}
    {t('أمثلة باش تفهم كيفاش كيكون الطلب. الأثمنة غير أمثلة: نتا اللي كتقترح الثمن، ولا كتخلي الحرفيين يقترحو.', "Des exemples pour vous montrer à quoi ressemble une demande. Les prix sont des exemples : c'est vous qui proposez votre prix, ou vous laissez les artisans proposer.", 'p', ' class="note"')}
    {reqs_html}
  </div>
</section>

<section class="band">
  <div class="wrap">
    {t('أسئلة كيطرحوها الزبناء', 'Questions fréquentes des clients', 'h2')}
    {faq([
      ('كيفاش كنخلص الحرفي؟', 'Comment je paie l’artisan ?', 'نقداً، مباشرة للحرفي من بعد الخدمة. ما كاين حتى خلاص فالتطبيق.', 'En espèces, directement à l’artisan après l’intervention. Aucun paiement dans l’application.'),
      ('الثمن فيه القطع؟', 'Le prix comprend-il les pièces ?', 'لا. الثمن اللي كتتفقو عليه هو ديال اليد. القطع (روبيني، فيل، بريزة…) كتخلصهم بوحدهم.', 'Non. Le prix convenu correspond à la main-d’œuvre. Les pièces (robinet, câble, prise…) sont payées à part.'),
      ('شحال كيبقى الطلب مفتوح؟', 'Combien de temps ma demande reste ouverte ?', '30 دقيقة. إلى ما عجبك حتى عرض، تقدر تعاود تنشرو حتى 3 مرات.', '30 minutes. Si aucune offre ne vous convient, vous pouvez la relancer jusqu’à 3 fois.'),
      ('شنو هو رمز البداية؟', 'C’est quoi le code de début ?', 'رقم ديال 4 أرقام كيبان ليك فالتطبيق. كتعطيه للحرفي ملي يوصل لدارك، وبيه كتبدا الخدمة. هكا كتأكد أنه هو الحرفي اللي اخترتي.', 'Un code à 4 chiffres affiché dans votre application. Vous le donnez à l’artisan quand il arrive chez vous : c’est ce qui lance l’intervention, et ça prouve que c’est bien l’artisan choisi.'),
      ('واش الحرفيين موثوقين؟', 'Les artisans sont-ils vérifiés ?', 'فريق Hand كيراجع كل حرفي قبل ما يقدر يجاوب على الطلبات. ومن بعد كل خدمة، التقييمات كتعاونك تختار.', 'L’équipe Hand valide chaque artisan avant qu’il puisse répondre aux demandes. Ensuite, les notes laissées après chaque intervention vous aident à choisir.'),
      ('نقدر نلغي؟', 'Je peux annuler ?', 'إيه، تقدر تلغي الطلب من شاشة التتبع.', 'Oui, vous pouvez annuler la demande depuis l’écran de suivi.'),
    ])}
  </div>
</section>
{dl_band()}'''
clients = page('clients.html', 'Hand – pour les clients',
  "Comment publier une demande sur Hand, recevoir des offres d'artisans à Tanger et choisir. Exemples de demandes et questions fréquentes.",
  "Page du site Hand pour les clients : captures de l'application, exemples de demandes de plomberie, électricité, peinture, et questions fréquentes. Bleu et blanc, en arabe et en français.",
  clients_body)

# ------------------------------------------------------------------ Artisans
artisans_body = f'''<header class="phero dark">
  <div class="wrap">
    <div>
      {t('نتا حرفي فطنجة؟ زبناء جداد قراب منك', 'Artisan à Tanger ? De nouveaux clients près de chez vous', 'h1')}
      {t('Hand كيوصلك بالناس اللي محتاجين الخدمة ديالك فالحومة ديالك. نتا كتشوف الطلب، كتقترح الثمن ديالك، والزبون كيختار.', 'Hand vous met en relation avec les gens qui ont besoin de vous, dans votre quartier. Vous voyez la demande, vous proposez votre prix, le client choisit.', 'p', ' style="color:#C9D2CF"')}
      <p style="margin-top:24px"><a class="btn b-or" href="{PLAY}">{PLAY_ICON}{t('سجّل كحرفي', "S'inscrire comme artisan")}</a></p>
    </div>
    <div class="stage" style="height:clamp(360px,36vw,460px)" aria-hidden="true">
      <div class="ph ph1" style="background:#000"><img src="img/a_requests.webp" alt=""></div><div class="ph ph2" style="background:#000"><img src="img/a_offer.webp" alt=""></div>
    </div>
  </div>
</header>

<section class="band pro" style="padding-top:0">
  <div class="wrap" style="display:block">
    {t('كيفاش تبدا فـ 4 خطوات', 'Commencer en 4 étapes', 'h2')}
    <div class="reg">
      <div><i>1</i>{t('حمّل التطبيق', "Téléchargez l'application", 'b')}{t('من Google Play، مجاناً.', 'Sur Google Play, gratuitement.')}</div>
      <div><i>2</i>{t('اختار «حرفي»', 'Choisissez « Artisan »', 'b')}{t('سجّل برقم الهاتف ديالك واختار الحرف ديالك (16 حرفة).', 'Inscrivez-vous avec votre numéro et choisissez vos métiers (16 au choix).')}</div>
      <div><i>3</i>{t('التوثيق', 'Validation', 'b')}{t('فريق Hand كيراجع الحساب ديالك وكيوثقو.', "L'équipe Hand vérifie et valide votre compte.")}</div>
      <div><i>4</i>{t('ولّي متاح', 'Passez « Disponible »', 'b')}{t('شعل «متاح» وتوصّل بالطلبات اللي قريبة منك.', 'Activez « Disponible » et recevez les demandes proches.')}</div>
    </div>
  </div>
</section>

<section class="band">
  <div class="wrap">
    {t('التطبيق ديال الحرفي', "L'application côté artisan", 'h2')}
    {t('تصاور حقيقيين من التطبيق.', "De vraies captures de l'application.", 'p', ' style="color:var(--muted);margin:10px 0 0"')}
    <div class="shots" style="grid-template-columns:repeat(3,minmax(0,1fr))">
      <figure>{ph('a_requests')}<figcaption>{t('الطلبات القريبة والمداخيل', 'Demandes proches et gains')}</figcaption></figure>
      <figure>{ph('a_offer')}<figcaption>{t('اقترح الثمن ووقت الوصول', 'Votre prix et votre délai')}</figcaption></figure>
      <figure>{ph('a_mission')}<figcaption>{t('تتبع المهمة', 'Suivi de la mission')}</figcaption></figure>
    </div>
  </div>
</section>

<section class="band" style="background:#fff;border-block:1px solid var(--line)">
  <div class="wrap">
    <div class="pband">
      <div>
        {t('بيّن الخدمة ديالك', 'Montrez votre travail', 'h2')}
        {t('فالبروفيل ديالك، تقدر تزيد حتى 6 تصاور ديال الخدمات اللي درتي. التصاور والتقييمات الزوينة كيطمّنو الزبناء.', "Dans votre profil, ajoutez jusqu'à 6 photos de vos réalisations. Les photos et les bonnes notes rassurent les clients.", 'p', ' class="lead"')}
        {t('صورة توضيحية', 'Photo d’illustration', 'p', ' class="ill" style="margin-top:14px"')}
      </div>
      <img src="img/ai/menuisier.webp" alt="" loading="lazy">
    </div>
    {t('أسئلة كيطرحوها الحرفيين', 'Questions fréquentes des artisans', 'h2', ' style="margin-top:48px"')}
    {faq([
      ('شكون اللي كيحدد الثمن؟', 'Qui fixe le prix ?', 'الزبون يقدر يقترح ثمن. نتا تقدر تقبلو، ولا تقترح الثمن ديالك بالأزرار −/+ ولا تكتبو.', 'Le client peut proposer un prix. Vous pouvez l’accepter, ou proposer le vôtre avec les boutons −/+ ou en le tapant.'),
      ('شحال من عرض نقدر نصيفط؟', 'Combien d’offres puis-je envoyer ?', 'عرض واحد لكل طلب. تقدر تبدلو مادام الزبون باقي ما جاوبش.', 'Une offre par demande. Vous pouvez la modifier tant que le client n’a pas répondu.'),
      ('كيفاش كنتخلص؟', 'Comment suis-je payé ?', 'الزبون كيخلصك نقداً مباشرة من بعد الخدمة. القطع كتحسبهم بوحدهم.', 'Le client vous paie en espèces, directement, après l’intervention. Les pièces sont comptées à part.'),
      ('شنو هو رمز البداية؟', 'C’est quoi le code de début ?', 'ملي توصل عند الزبون، كيعطيك رمز ديال 4 أرقام. كتكتبو فالتطبيق باش تبدا الخدمة.', 'Quand vous arrivez chez le client, il vous donne un code à 4 chiffres. Vous le saisissez dans l’application pour commencer l’intervention.'),
      ('واش ضروري نكون ديما متاح؟', 'Dois-je être toujours disponible ?', 'لا. نتا اللي كتشعل ولا كتطفي «متاح» ملي بغيتي.', 'Non. Vous activez ou désactivez « Disponible » quand vous voulez.'),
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
      {t('آراء الناس على Hand', 'Les avis sur Hand', 'h1')}
      {t('كل رأي هنا كتبو زبون ولا حرفي حقيقي، وفريق Hand كيراجعو قبل ما ينشرو.', 'Chaque avis ici a été écrit par un vrai client ou artisan, et relu par l’équipe Hand avant publication.', 'p')}
    </div>
    <div>
      <div class="big" id="avg">—</div>
      <div class="stars" id="avgStars" aria-hidden="true">★★★★★</div>
      <p id="count" style="margin-top:6px">{t('ما زال حتى رأي منشور', 'Aucun avis publié pour le moment')}</p>
    </div>
  </div>
</header>

<section class="band">
  <div class="wrap">
    {t('آخر الآراء', 'Derniers avis', 'h2')}
    <div id="revs" class="revs" aria-live="polite"></div>
    <div id="empty" class="empty">{t('كون من الأوائل اللي يعطيو رأيهم على Hand.', 'Soyez parmi les premiers à donner votre avis sur Hand.')}</div>
  </div>
</section>

<section class="band" style="background:#fff;border-block:1px solid var(--line)" id="donner">
  <div class="wrap">
    {t('عطينا رأيك', 'Donnez votre avis', 'h2')}
    {t('جربتي Hand كزبون ولا كحرفي؟ كتب لينا. الرأي ديالك كيبان هنا من بعد المراجعة.', 'Vous avez utilisé Hand comme client ou artisan ? Écrivez-nous. Votre avis apparaîtra ici après relecture.', 'p', ' class="lead"')}
    <form class="form" id="f" novalidate>
      <label>{t('الاسم', 'Prénom')}<input id="fName" name="name" maxlength="40" autocomplete="given-name" required></label>
      <label>{t('المدينة (اختياري)', 'Ville (facultatif)')}<input id="fCity" name="city" maxlength="40" value="Tanger"></label>
      <label>{t('نتا', 'Vous êtes')}<select id="fRole" name="role">
        <option value="client">Client · زبون</option><option value="artisan">Artisan · حرفي</option><option value="visitor">Visiteur · زائر</option></select></label>
      <div><span style="font-weight:700;display:block;margin-bottom:6px">{t('التقييم', 'Note')}</span><div class="starpick" id="fStars">{stars_btns}</div></div>
      <label class="full">{t('الرأي ديالك', 'Votre avis')}<textarea id="fMsg" name="message" maxlength="500" required></textarea></label>
      <label class="hp" aria-hidden="true">Site web<input id="fWeb" tabindex="-1" autocomplete="off"></label>
      <button class="btn b-bl" type="submit" id="fSend">{t('صيفط الرأي', 'Envoyer mon avis')}</button>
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
  ar: { count: (n) => n === 1 ? 'رأي واحد منشور' : n + ' آراء منشورة', none: 'ما زال حتى رأي منشور',
        roles: { client: 'زبون', artisan: 'حرفي', visitor: 'زائر' }, sent: 'شكراً! توصلنا بالرأي ديالك، وغادي يبان هنا من بعد المراجعة.',
        bad: 'كتب الاسم (حرفين على الأقل)، اختار التقييم، وكتب رأي فيه 10 حروف على الأقل.', fail: 'ما قدرناش نصيفطو الرأي. عاود من بعد.',
        offline: 'الفورمولير كيخدم غير فالسيت المنشور على الإنترنت.' },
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
      {t('تواصل معانا', 'Contactez-nous', 'h1')}
      {t('سؤال، اقتراح، ولا بغيتي تولي شريك؟ كتب لينا، وفريق Hand كيجاوبك فأقرب وقت.', 'Une question, une idée, un partenariat ? Écrivez-nous, l’équipe Hand vous répond rapidement.', 'p')}
    </div>
    <div>
      <p style="margin:0 0 8px">{t('ولا مباشرة بالإيميل:', 'Ou directement par e-mail :')}</p>
      <p style="margin:0"><a style="color:#fff;font-weight:800" href="mailto:hand.app.contact@gmail.com">hand.app.contact@gmail.com</a></p>
    </div>
  </div>
</header>

<section class="band">
  <div class="wrap pband" style="align-items:start">
    <form class="form" id="f" novalidate style="grid-template-columns:1fr">
      <label>{t('الاسم', 'Prénom et nom')}<input id="fName" maxlength="40" autocomplete="name" required></label>
      <label>{t('الهاتف ولا الإيميل (باش نجاوبوك)', 'Téléphone ou e-mail (pour vous répondre)')}<input id="fContact" maxlength="80" autocomplete="tel" required></label>
      <label>{t('الموضوع', 'Sujet')}<select id="fTopic">
        <option value="question">Question · سؤال</option><option value="artisan">Je suis artisan · أنا حرفي</option>
        <option value="partner">Partenariat · شراكة</option><option value="other">Autre · حاجة أخرى</option></select></label>
      <label>{t('الرسالة', 'Message')}<textarea id="fMsg" maxlength="1000" required></textarea></label>
      <label class="hp" aria-hidden="true">Site web<input id="fWeb" tabindex="-1" autocomplete="off"></label>
      <button class="btn b-bl" type="submit" id="fSend">{t('صيفط الرسالة', 'Envoyer le message')}</button>
      <p class="msg" id="fMsgOut" role="status"></p>
    </form>
    <div>
      <img src="img/ai/electricien.webp" alt="" loading="lazy">
      {t('المعلومات ديالك كيشوفها غير فريق Hand، وكنستعملوها غير باش نجاوبوك.', 'Vos coordonnées sont lues uniquement par l’équipe Hand, pour vous répondre.', 'p', ' class="ill" style="margin-top:14px"')}
    </div>
  </div>
</section>
{dl_band()}"""

contact_js = """
<script type="module">
const $ = (id) => document.getElementById(id);
const lang = () => document.documentElement.lang;
const T = {
  ar: { sent: 'شكراً! توصلنا بالرسالة ديالك وغادي نجاوبوك فأقرب وقت.', bad: 'كتب الاسم، رقم الهاتف ولا الإيميل، ورسالة فيها 10 حروف على الأقل.',
        fail: 'ما قدرناش نصيفطو الرسالة. عاود من بعد، ولا كتب لينا بالإيميل.', offline: 'الفورمولير كيخدم غير فالسيت المنشور على الإنترنت.' },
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
      {t('هاد الصفحة ما كايناش', 'Cette page n’existe pas', 'h1')}
      {t('يمكن تبدل الرابط. رجع للصفحة الرئيسية.', 'Le lien a peut-être changé. Revenez à l’accueil.', 'p')}
      <p style="margin-top:24px"><a class="btn b-or" href="/">{t('الصفحة الرئيسية', 'Accueil')}</a></p>
    </div>
  </div>
</header>"""
nf = page('404.html', 'Hand – page introuvable', 'Page introuvable.', 'Page 404 du site Hand.', nf_body)
import re
nf = re.sub(r'(href|src)="(?!https?:|mailto:|/|#)', r'\1="/', nf)

SITE = 'https://malam-a1f50.web.app/'
(OUT / 'sitemap.xml').write_text('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n' +
  ''.join(f'  <url><loc>{SITE}{u}</loc></url>\n' for u in ['', 'clients', 'artisans', 'avis', 'contact', 'confidentialite', 'conditions', 'suppression-compte']) +
  '</urlset>\n', encoding='utf-8')
(OUT / 'robots.txt').write_text(f'User-agent: *\nDisallow: /admin\nSitemap: {SITE}sitemap.xml\n', encoding='utf-8')
for name, html in [('index.html', index), ('clients.html', clients), ('artisans.html', artisans), ('avis.html', avis), ('contact.html', contact), ('404.html', nf)]:
    (OUT / name).write_text(html, encoding='utf-8')
print('ok')
