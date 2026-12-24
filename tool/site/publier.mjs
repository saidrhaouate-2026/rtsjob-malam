// Prépare le site pour la mise en ligne (lancé automatiquement par « firebase deploy »).
//
// Les pages de hosting/ restent bilingues : on les modifie à la main comme avant.
// Ce script fabrique dans dist-site/ la version publiée, pensée pour Google (SEO) :
//   - une page par langue : /clients en arabe, /fr-clients en français (l'autre langue est retirée) ;
//   - titre, description et liens « hreflang » dans la bonne langue ;
//   - données structurées schema.org (organisation, FAQ, guide vidéo avec chapitres, fil d'Ariane) ;
//   - textes alternatifs des images, sitemap.xml avec les deux langues, cache des fichiers CSS / JS.
// Aucun module à installer : Node seul suffit.
// Lancement à la main : node tool/site/publier.mjs
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { fileURLToPath } from 'node:url';
import { execFileSync } from 'node:child_process';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const SRC = path.join(ROOT, 'hosting');
const OUT = path.join(ROOT, 'dist-site');
const SITE = 'https://handmaroc.com/';
const TODAY = new Date().toISOString().slice(0, 10);

// Adresse de chaque page dans chaque langue (sans « .html » : Firebase « cleanUrls »).
const URL = {
  ar: { 'index.html': '', 'clients.html': 'clients', 'artisans.html': 'artisans', 'avis.html': 'avis', 'contact.html': 'contact' },
  fr: { 'index.html': 'fr', 'clients.html': 'fr-clients', 'artisans.html': 'fr-artisans', 'avis.html': 'fr-avis', 'contact.html': 'fr-contact' },
};
const LEGAL = ['confidentialite', 'conditions', 'suppression-compte'];

// Titres (≈ 60 caractères) et descriptions (≈ 155 caractères) vus dans Google.
const META = {
  'index.html': {
    ar: ['Hand – حرفي قريب منك في طنجة بالسعر الذي تختاره',
      'Hand تطبيق مجاني يربطك بحرفيين قريبين منك في طنجة: سبّاك، كهربائي، صبّاغ، نجّار، تقني تكييف. انشر طلبك، تصلك العروض في دقائق، واختر السعر المناسب.'],
    fr: ['Hand – Trouvez un artisan à Tanger au prix que vous choisissez',
      'Plombier, électricien, peintre, menuisier à Tanger : publiez votre demande gratuitement sur Hand, recevez les offres des artisans proches et choisissez.'],
  },
  'clients.html': {
    ar: ['اطلب حرفياً في طنجة دون عناء: دليل الزبون – Hand',
      'كيف تطلب حرفياً في طنجة عبر Hand: صف المشكلة، اقترح سعراً أو لا، قارن عروض الحرفيين القريبين، تابع وصول الحرفي، وادفع نقداً.'],
    fr: ['Trouver un artisan à Tanger sans chercher : guide client – Hand',
      'Comment demander un artisan à Tanger sur Hand : décrire le problème, proposer ou non un prix, comparer les offres, suivre l’arrivée, payer en espèces.'],
  },
  'artisans.html': {
    ar: ['حرفي في طنجة؟ اعثر على زبائن قريبين منك – Hand',
      'سبّاك أو كهربائي أو صبّاغ أو نجّار في طنجة؟ سجّل مجاناً في Hand، استقبل طلبات الزبائن القريبين منك، واقترح سعرك ومدة وصولك.'],
    fr: ['Artisans à Tanger : trouvez des clients près de chez vous – Hand',
      'Plombier, électricien, peintre ou menuisier à Tanger ? Inscrivez-vous gratuitement sur Hand, recevez les demandes des clients proches et proposez votre prix.'],
  },
  'avis.html': {
    ar: ['آراء Hand: كيف تعمل التقييمات وكيف تشارك رأيك',
      'في Hand، يقيّم الزبون والحرفي كلٌّ منهما الآخر بعد كل تدخل مكتمل، رأي واحد لكل تدخل ودون آراء مزيفة. اعرف كيف تعمل الآراء وشاركنا رأيك.'],
    fr: ['Avis sur Hand : comment marchent les notes et les avis',
      'Sur Hand, client et artisan se notent après chaque intervention terminée : un avis par intervention, aucun faux avis. Comment ça marche, et donnez le vôtre.'],
  },
  'contact.html': {
    ar: ['اتصل بفريق Hand – تطبيق الحرفيين في طنجة',
      'سؤال أو اقتراح أو شراكة؟ راسل فريق Hand عبر واتساب أو البريد الإلكتروني أو الاستمارة. Hand تطبيق يربط الزبائن بالحرفيين في طنجة.'],
    fr: ['Contacter l’équipe Hand – artisans à Tanger',
      'Une question, une idée ou un partenariat ? Écrivez à l’équipe Hand par WhatsApp, e-mail ou formulaire : l’application qui relie clients et artisans à Tanger.'],
  },
};
const CRUMB = { 'clients.html': ['للزبائن', 'Clients'], 'artisans.html': ['للحرفيين', 'Artisans'], 'avis.html': ['الآراء', 'Avis'], 'contact.html': ['اتصل بنا', 'Contact'] };

// Textes alternatifs des images (clé = chemin sans « img/ », sans « fr/ » et sans extension).
const ALT = {
  c_home: ['الشاشة الرئيسية للزبون في تطبيق Hand', 'Écran d’accueil client de l’application Hand'],
  c_new: ['شاشة «طلب جديد» في تطبيق Hand', 'Écran « Nouvelle demande » de l’application Hand'],
  c_offers: ['العروض التي تصل الزبون في الوقت الفعلي', 'Offres des artisans reçues en temps réel par le client'],
  c_map: ['تتبع الحرفي على الخريطة', 'Suivi de l’artisan sur la carte'],
  a_requests: ['الطلبات القريبة عند الحرفي', 'Demandes à proximité côté artisan'],
  a_offer: ['الحرفي يقترح سعره', 'L’artisan propose son prix'],
  a_mission: ['متابعة التدخل عند الحرفي', 'Suivi de l’intervention côté artisan'],
  'ai/plombier': ['سبّاك أثناء العمل (صورة توضيحية)', 'Plombier au travail (photo d’illustration)'],
  'ai/electricien': ['كهربائي أثناء العمل (صورة توضيحية)', 'Électricien au travail (photo d’illustration)'],
  'ai/peintre': ['صبّاغ أثناء العمل (صورة توضيحية)', 'Peintre en bâtiment au travail (photo d’illustration)'],
  'ai/clim': ['تقني تكييف أثناء العمل (صورة توضيحية)', 'Technicien en climatisation (photo d’illustration)'],
  'ai/menuisier': ['نجّار في ورشته (صورة توضيحية)', 'Menuisier dans son atelier (photo d’illustration)'],
  'ai/cliente': ['زبونة تطلب حرفياً من هاتفها (صورة توضيحية)', 'Cliente qui demande un artisan sur son téléphone (photo d’illustration)'],
  'ai/serrurier': ['مصلح أقفال أثناء العمل (صورة توضيحية)', 'Serrurier au travail sur une porte (photo d’illustration)'],
  'ai/macon': ['بنّاء أثناء العمل (صورة توضيحية)', 'Maçon au travail sur un chantier (photo d’illustration)'],
  'ai/carreleur': ['زلّايجي يضع الزليج (صورة توضيحية)', 'Carreleur posant du carrelage (photo d’illustration)'],
  'ai/platrier': ['جبّاس أثناء العمل (صورة توضيحية)', 'Plâtrier (gebs) au travail (photo d’illustration)'],
  'ai/aluminium': ['تركيب الألمنيوم والزجاج (صورة توضيحية)', 'Pose de menuiserie aluminium et vitrage (photo d’illustration)'],
  'ai/ferronnier': ['حدّاد يلحم (صورة توضيحية)', 'Ferronnier en train de souder (photo d’illustration)'],
  'ai/etancheite': ['أشغال العزل المائي على سطح (صورة توضيحية)', 'Travaux d’étanchéité sur un toit-terrasse (photo d’illustration)'],
  'ai/electromenager': ['تقني يصلح جهازاً منزلياً (صورة توضيحية)', 'Technicien réparant un appareil électroménager (photo d’illustration)'],
  'ai/jardinier': ['بستاني أثناء العمل (صورة توضيحية)', 'Jardinier entretenant un jardin (photo d’illustration)'],
  'ai/menage': ['عاملة تنظيف في منزل (صورة توضيحية)', 'Ménage et nettoyage d’un logement (photo d’illustration)'],
  'ai/peinture-aqua': ['صالون بجدران بلون أزرق مخضرّ Aqua Splash (صورة توضيحية)', 'Salon aux murs bleu-vert Aqua Splash, couleur 2027 (photo d’illustration)'],
  'ai/peinture-drenching': ['غرفة نوم مصبوغة كلها بلون الطوبي (صورة توضيحية)', 'Chambre entièrement peinte en terracotta, color drenching (photo d’illustration)'],
  'ai/peinture-bicolore': ['جدار بلونين وقوس مصبوغ بالأخضر الزيتوني (صورة توضيحية)', 'Mur bicolore et arche peinte en vert olive (photo d’illustration)'],
  'ai/peinture-chaux': ['جدار بتأثير الجير بلون رملي (صورة توضيحية)', 'Mur à la chaux couleur sable (photo d’illustration)'],
  'ai/peinture-tadelakt': ['حمام بجدران من التدلاكت (صورة توضيحية)', 'Salle de bain en tadelakt (photo d’illustration)'],
  'ai/menage-salon': ['صالون مغربي نظيف وجاهز لرمضان (صورة توضيحية)', 'Salon marocain propre et rangé avant Ramadan (photo d’illustration)'],
  'ai/menage-cuisine': ['مطبخ نظيف وخزائن مرتبة (صورة توضيحية)', 'Cuisine propre et placards rangés (photo d’illustration)'],
  'ai/menage-produits': ['أدوات التنظيف: قفازات ومناديل وفرشاة وممسحة مطاطية (صورة توضيحية)', 'Matériel de ménage : gants, chiffons, brosse et raclette (photo d’illustration)'],
  'ai/demenagement': ['عمال نقل الأثاث (صورة توضيحية)', 'Déménageurs transportant des meubles (photo d’illustration)'],
};

// Métier de chaque page « métier » (données structurées Service). Clé = fichier de hosting/.
const TRADE = {
  'plombier-tanger.html': ['السباكة', 'Plomberie'], 'electricien-tanger.html': ['الكهرباء', 'Électricité'],
  'peintre-tanger.html': ['الصباغة', 'Peinture'], 'menuisier-tanger.html': ['النجارة', 'Menuiserie'],
  'climatisation-tanger.html': ['التكييف', 'Climatisation'], 'serrurier-tanger.html': ['الأقفال', 'Serrurerie'],
  'macon-tanger.html': ['البناء', 'Maçonnerie'], 'carreleur-tanger.html': ['الزليج والبلاط', 'Carrelage'],
  'platrier-tanger.html': ['الجبس', 'Plâtre / Gebs'], 'aluminium-vitrerie-tanger.html': ['الألمنيوم والزجاج', 'Aluminium et vitrerie'],
  'ferronnier-soudeur-tanger.html': ['الحدادة واللحام', 'Ferronnerie / Soudure'], 'etancheite-tanger.html': ['العزل المائي', 'Étanchéité'],
  'reparation-electromenager-tanger.html': ['إصلاح الأجهزة المنزلية', 'Réparation électroménager'],
  'jardinier-tanger.html': ['البستنة', 'Jardinage'], 'menage-tanger.html': ['التنظيف', 'Ménage'],
  'demenagement-tanger.html': ['نقل الأثاث', 'Déménagement'],
};

// Réseaux officiels (schema.org « sameAs » : aide Google à relier la marque à ses comptes).
const SAME_AS = ['https://www.facebook.com/share/1JTXPd9rnR/', 'https://www.instagram.com/hand.app.contact/', 'https://www.tiktok.com/@hand33213'];

// Date de dernière modification d'un fichier de hosting/ (sitemap). Repli : aujourd'hui.
function lastmod(file) {
  try {
    const d = execFileSync('git', ['log', '-1', '--format=%cs', '--', path.join('hosting', file)], { cwd: ROOT, encoding: 'utf8' }).trim();
    return /^\d{4}-\d\d-\d\d$/.test(d) ? d : TODAY;
  } catch { return TODAY; }
}

// Guide vidéo : titre, description, durée en secondes.
const VIDEO = {
  fr: ['Comment utiliser Hand : guide vidéo client et artisan',
    'Guide pas à pas de l’application Hand : inscription, demande, offres, suivi et note, côté client puis côté artisan.', 168],
  ar: ['كيف تستعمل Hand: دليل الاستعمال بالفيديو للزبون والحرفي',
    'دليل خطوة بخطوة لتطبيق Hand: التسجيل، الطلب، العروض، التتبع والتقييم، للزبون ثم للحرفي.', 178],
};

// ---------------------------------------------------------------- outils
const VOID = new Set(['area', 'base', 'br', 'col', 'embed', 'hr', 'img', 'input', 'link', 'meta', 'source', 'track', 'wbr']);
const TOKEN = /<!--[\s\S]*?-->|<(script|style)\b(?:[^>"']|"[^"]*"|'[^']*')*>[\s\S]*?<\/\1\s*>|<(\/?)([a-zA-Z][\w-]*)((?:[^>"']|"[^"]*"|'[^']*')*)>/g;
const hasClass = (attrs, c) => {
  const m = /\bclass\s*=\s*"([^"]*)"/.exec(attrs || '');
  return !!m && m[1].split(/\s+/).includes(c);
};

// Retire tous les éléments portant la classe `cls` (et leur contenu).
function removeClass(html, cls) {
  let out = '', last = 0, skip = null, m;
  TOKEN.lastIndex = 0;
  while ((m = TOKEN.exec(html))) {
    const [, , close, name, attrs] = m;
    if (!name) continue; // commentaire, script ou style
    const tag = name.toLowerCase();
    if (skip) {
      if (tag === skip.tag) skip.depth += close ? -1 : (attrs.trim().endsWith('/') ? 0 : 1);
      if (skip.depth === 0) { out += html.slice(last, skip.start); last = TOKEN.lastIndex; skip = null; }
      continue;
    }
    if (!close && hasClass(attrs, cls)) {
      if (VOID.has(tag) || attrs.trim().endsWith('/')) { out += html.slice(last, m.index); last = TOKEN.lastIndex; }
      else skip = { tag, depth: 1, start: m.index };
    }
  }
  if (skip) throw new Error(`balise <${skip.tag} class="${cls}"> jamais fermée`);
  return out + html.slice(last);
}

const ENT = { amp: '&', lt: '<', gt: '>', quot: '"', '#39': "'", apos: "'", nbsp: ' ' };
const text = (h) => h.replace(/<[^>]*>/g, ' ').replace(/&(#?\w+);/g, (x, e) => ENT[e] ?? x).replace(/\s+/g, ' ').trim();
const attr = (s) => s.replace(/&/g, '&amp;').replace(/"/g, '&quot;');
function setTag(html, re, value, label) {
  re.lastIndex = 0;
  if (!re.test(html)) throw new Error(`${label} introuvable`);
  return html.replace(re, value);
}
const hash = (f) => crypto.createHash('md5').update(fs.readFileSync(path.join(SRC, f))).digest('hex').slice(0, 8);
const VER = { 'site.css': hash('site.css'), 'site.js': hash('site.js') };

// ---------------------------------------------------------------- vitesse (Core Web Vitals)
// Taille réelle d'une image (PNG, JPEG, WebP), lue dans son en-tête, sans bibliothèque.
const SIZE = {};
function imgSize(rel) {
  if (rel in SIZE) return SIZE[rel];
  let r = null;
  try {
    const b = fs.readFileSync(path.join(SRC, rel));
    if (b.readUInt32BE(0) === 0x89504e47) r = [b.readUInt32BE(16), b.readUInt32BE(20)];
    else if (b.toString('ascii', 0, 4) === 'RIFF' && b.toString('ascii', 8, 12) === 'WEBP') {
      const k = b.toString('ascii', 12, 16);
      if (k === 'VP8 ') r = [b.readUInt16LE(26) & 0x3fff, b.readUInt16LE(28) & 0x3fff];
      else if (k === 'VP8L') { const n = b.readUInt32LE(21); r = [(n & 0x3fff) + 1, ((n >> 14) & 0x3fff) + 1]; }
      else if (k === 'VP8X') r = [b.readUIntLE(24, 3) + 1, b.readUIntLE(27, 3) + 1];
    } else if (b[0] === 0xff && b[1] === 0xd8) {
      for (let i = 2; i < b.length - 9;) {
        if (b[i] !== 0xff) { i++; continue; }
        const m = b[i + 1];
        if (m >= 0xc0 && m <= 0xcf && ![0xc4, 0xc8, 0xcc].includes(m)) { r = [b.readUInt16BE(i + 7), b.readUInt16BE(i + 5)]; break; }
        i += 2 + b.readUInt16BE(i + 2);
      }
    }
  } catch { r = null; }
  return (SIZE[rel] = r);
}
const FONT_CSS = /<link href="(https:\/\/fonts\.googleapis\.com\/css2\?[^"]+)" rel="stylesheet">/;
function speed(h) {
  // Logo : petite image WebP (6 Ko) au lieu du PNG 512 px (27 Ko). icone.png reste l'icône de partage.
  h = h.replace(/(<img\b[^>]*\bsrc=")icone\.png"/g, '$1img/logo.webp"');
  // Largeur et hauteur sur chaque image : la page ne « saute » plus pendant le chargement.
  h = h.replace(/<img\b[^>]*>/g, (tag) => {
    if (/\bwidth=/.test(tag) || /\bheight=/.test(tag)) return tag;
    const src = /\bsrc="([^"?#:]+)"/.exec(tag)?.[1];
    const wh = src && imgSize(src);
    return wh ? tag.replace(/^<img/, `<img width="${wh[0]}" height="${wh[1]}"`) : tag;
  });
  // Grande photo du haut de page : chargée en priorité (élément le plus visible).
  const bg = /<header\b[^>]*--bg:url\((img\/[\w/.-]+)\)/.exec(h)?.[1];
  if (bg && !h.includes(`rel="preload" as="image" href="${bg}"`))
    h = h.replace('<link rel="icon"', `<link rel="preload" as="image" href="${bg}" fetchpriority="high">\n<link rel="icon"`);
  // Polices Google : chargées sans bloquer l'affichage du texte.
  h = h.replace(FONT_CSS, (x, u) => `<link rel="preload" as="style" href="${u}" onload="this.onload=null;this.rel='stylesheet'">\n<noscript><link href="${u}" rel="stylesheet"></noscript>`);
  return h;
}

// ---------------------------------------------------------------- une page dans une langue
function localize(file, src, lang) {
  const other = lang === 'ar' ? 'fr' : 'ar';
  const [title, desc] = META[file][lang];
  const self = SITE + URL[lang][file];
  const home = SITE + URL[lang]['index.html'];
  let h = removeClass(src, other);

  h = setTag(h, /<html\b[^>]*>/, `<html lang="${lang}" dir="${lang === 'ar' ? 'rtl' : 'ltr'}" data-page="1">`, '<html>');
  h = setTag(h, /<title>[\s\S]*?<\/title>/, `<title>${title}</title>`, '<title>');
  h = setTag(h, /<meta name="description" content="[^"]*">/, `<meta name="description" content="${attr(desc)}">`, 'description');
  h = setTag(h, /<meta property="og:title" content="[^"]*">/, `<meta property="og:title" content="${attr(title)}">`, 'og:title');
  h = setTag(h, /<meta property="og:description" content="[^"]*">/, `<meta property="og:description" content="${attr(desc)}">`, 'og:description');
  h = h.replace(/<meta name="claude:search" content="[^"]*">\n?/, '');
  h = h.replace(/<meta name="hand:[\w-]+" content="[^"]*">\n?/g, '');
  const solo = ONLY[file];
  h = setTag(h, /<link rel="canonical" href="[^"]*">/, [
    `<link rel="canonical" href="${self}">`,
    ...(solo ? [] : [
      `<link rel="alternate" hreflang="ar" href="${SITE + URL.ar[file]}">`,
      `<link rel="alternate" hreflang="fr" href="${SITE + URL.fr[file]}">`,
      `<link rel="alternate" hreflang="x-default" href="${SITE + URL.ar[file]}">`]),
    `<meta property="og:url" content="${self}">`,
    `<meta property="og:locale" content="${lang === 'ar' ? 'ar_MA' : 'fr_MA'}">`,
    ...(solo ? [] : [`<meta property="og:locale:alternate" content="${lang === 'ar' ? 'fr_MA' : 'ar_MA'}">`]),
  ].join('\n'), 'canonical');

  // Bouton de langue → lien vers la même page dans l'autre langue.
  h = setTag(h, /<button class="lang" id="lang"[^>]*>[\s\S]*?<\/button>/,
    `<a class="lang" id="lang" href="${(solo ? URL[other][PAGE[file].parent || 'index.html'] : URL[other][file]) || './'}" hreflang="${other}" lang="${other}" aria-label="${lang === 'ar' ? 'Français' : 'العربية'}"><span class="l-long">${lang === 'ar' ? 'Français' : 'العربية'}</span><span class="l-short" aria-hidden="true">${lang === 'ar' ? 'FR' : 'عربي'}</span></a>`, 'bouton de langue');

  // Liens internes : adresses propres, dans la même langue.
  h = h.replace(/href="([\w-]+)\.html(#[^"]*)?"/g, (x, base, frag = '') => {
    const u = URL[lang][base + '.html'];
    return u === undefined ? x : `href="${u || './'}${frag}"`;
  });
  h = h.replace(new RegExp(`href="(${LEGAL.join('|')})"`, 'g'), `href="$1#${lang}"`);

  // Textes alternatifs.
  h = h.replace(/<img\b[^>]*>/g, (tag) => {
    const k = /src="img\/(?:fr\/)?([\w/-]+)\.\w+"/.exec(tag)?.[1];
    if (!k || !ALT[k]) return tag;
    const alt = attr(ALT[k][lang === 'ar' ? 0 : 1]);
    return /\balt="/.test(tag) ? tag.replace(/\balt="[^"]*"/, `alt="${alt}"`) : tag.replace(/^<img/, `<img alt="${alt}"`);
  });

  // CSS / JS : numéro de version (le navigateur peut les garder en cache longtemps).
  for (const f of Object.keys(VER)) h = h.replaceAll(`"${f}"`, `"${f}?v=${VER[f]}"`);

  // Données structurées.
  const graph = [];
  if (file === 'index.html') {
    graph.push(
      { '@type': 'Organization', '@id': SITE + '#org', name: 'Hand', alternateName: 'هاند', url: SITE, logo: SITE + 'icone.png',
        email: 'hand.app.contact@gmail.com', telephone: '+212675002124', sameAs: SAME_AS,
        address: { '@type': 'PostalAddress', addressLocality: 'Tanger', addressCountry: 'MA' },
        areaServed: { '@type': 'City', name: 'Tanger' } },
      { '@type': 'WebSite', '@id': SITE + '#site', name: 'Hand', url: SITE, inLanguage: ['ar', 'fr'], publisher: { '@id': SITE + '#org' } });
    h = h.replace('<link rel="icon"', '<link rel="preload" as="image" href="img/ai/hero.webp" fetchpriority="high">\n<link rel="icon"');
    const marks = [...h.matchAll(/<button[^>]*data-t="([\d.]+)"[^>]*>([\s\S]*?)<\/button>/g)]
      .map(([, t, inner]) => [Math.floor(+t), text(inner.replace(/<i>[\s\S]*?<\/i>/, ''))]);
    if (marks.length) {
      const [name, description, dur] = VIDEO[lang];
      graph.push({
        '@type': 'VideoObject', name, description, inLanguage: lang,
        thumbnailUrl: `${SITE}img/guide-${lang}.webp`, contentUrl: `${SITE}video/guide-${lang}.mp4`, embedUrl: `${home}#guide`,
        uploadDate: '2026-12-12T12:00:00+01:00', duration: `PT${Math.floor(dur / 60)}M${dur % 60}S`, publisher: { '@id': SITE + '#org' },
        hasPart: marks.map(([t, n], i) => ({ '@type': 'Clip', name: n, startOffset: t, endOffset: marks[i + 1]?.[0] ?? dur, url: `${home}#t=${t}` })),
      });
    }
  } else {
    const L = lang === 'ar' ? 0 : 1, parent = PAGE[file]?.parent;
    const crumbs = [['Hand', home], ...(parent ? [[CRUMB[parent][L], SITE + URL[lang][parent]]] : []), [CRUMB[file][L], self]];
    graph.push({ '@type': 'BreadcrumbList', itemListElement: crumbs.map(([name, item], i) => ({ '@type': 'ListItem', position: i + 1, name, item })) });
    if (TRADE[file]) {
      const bg = /--bg:url\((img\/[\w/.-]+)\)/.exec(h)?.[1];
      graph.push({ '@type': 'Service', name: CRUMB[file][L], serviceType: TRADE[file][L], description: desc, url: self, inLanguage: lang,
        ...(bg ? { image: SITE + bg } : {}),
        provider: { '@type': 'Organization', '@id': SITE + '#org', name: 'Hand', url: SITE },
        areaServed: { '@type': 'City', name: lang === 'ar' ? 'طنجة' : 'Tanger' } });
    }
    // Pages rubriques (Métiers, Conseils) : liste des pages qu'elles contiennent.
    const kids = Object.keys(PAGE).filter((f) => PAGE[f].parent === file && (!ONLY[f] || ONLY[f] === lang));
    if (kids.length) graph.push({ '@type': 'CollectionPage', name: title, description: desc, url: self, inLanguage: lang,
      mainEntity: { '@type': 'ItemList', numberOfItems: kids.length,
        itemListElement: kids.map((f, i) => ({ '@type': 'ListItem', position: i + 1, name: CRUMB[f][L], url: SITE + URL[lang][f] })) } });
    if (file === 'contact.html') graph.push({ '@type': 'ContactPage', name: title, url: self, inLanguage: lang,
      mainEntity: { '@type': 'Organization', '@id': SITE + '#org', name: 'Hand', url: SITE,
        contactPoint: { '@type': 'ContactPoint', contactType: 'customer support', telephone: '+212675002124',
          email: 'hand.app.contact@gmail.com', areaServed: 'MA', availableLanguage: ['ar', 'fr'] } } });
    const date = PAGE[file]?.article;
    if (date) graph.push({ '@type': 'BlogPosting', headline: title, description: desc, inLanguage: lang, url: self, mainEntityOfPage: self,
      datePublished: date, dateModified: PAGE[file].modified || date,
      image: /<meta property="og:image" content="([^"]+)">/.exec(h)?.[1] || SITE + 'img/partage.jpg',
      author: { '@type': 'Organization', name: 'Hand', url: SITE }, publisher: { '@type': 'Organization', name: 'Hand', logo: { '@type': 'ImageObject', url: SITE + 'icone.png' } } });
  }
  const qa = [...h.matchAll(/<details\b[^>]*>\s*<summary\b[^>]*>([\s\S]*?)<\/summary>([\s\S]*?)<\/details>/g)]
    .map(([, q, a]) => [text(q), text(a)]).filter(([q, a]) => q && a);
  if (qa.length && file !== 'index.html') graph.push({ '@type': 'FAQPage', inLanguage: lang,
    mainEntity: qa.map(([q, a]) => ({ '@type': 'Question', name: q, acceptedAnswer: { '@type': 'Answer', text: a } })) });
  const ld = JSON.stringify({ '@context': 'https://schema.org', '@graph': graph }).replaceAll('</', '<\\/');
  return speed(h.replace('</head>', `<script type="application/ld+json">${ld}</script>\n</head>`));
}

// ---------------------------------------------------------------- pages ajoutées (articles « Conseils »…)
// Toute page de hosting/ qui a ces balises dans son <head> est publiée en deux langues, sans toucher à ce script :
//   <meta name="hand:titre-ar" content="…"> <meta name="hand:desc-ar" content="…">
//   <meta name="hand:titre-fr" content="…"> <meta name="hand:desc-fr" content="…">
//   <meta name="hand:fil-ar" content="…">   <meta name="hand:fil-fr" content="…">   (nom court, fil d'Ariane)
//   facultatif : <meta name="hand:parent" content="conseils.html">  (rubrique de la page)
//                <meta name="hand:article" content="2026-12-13">     (date de publication d'un article)
//                <meta name="hand:modifie" content="2027-01-20">     (date de mise à jour)
// Adresses : conseils.html → /conseils (arabe) et /fr-conseils (français).
const PAGE = {};
// Page dans une seule langue : <meta name="hand:langues" content="fr"> (balises -ar inutiles).
// Pas de page arabe, pas de hreflang ; le bouton de langue mène à la rubrique dans l'autre langue.
const ONLY = {};
const metaOf = (h, n) => {
  const v = new RegExp(`<meta name="hand:${n}" content="([^"]*)">`).exec(h)?.[1];
  return v && v.replace(/&(#?\w+);/g, (x, e) => ENT[e] ?? x);
};
for (const f of fs.readdirSync(SRC).filter((x) => x.endsWith('.html')).sort()) {
  const h = fs.readFileSync(path.join(SRC, f), 'utf8');
  const tf = metaOf(h, 'titre-fr');
  if (!tf || META[f]) continue;
  const solo = metaOf(h, 'langues') === 'fr';
  const need = (solo ? ['desc-fr'] : ['titre-ar', 'desc-ar', 'desc-fr']).filter((n) => !metaOf(h, n));
  if (need.length) throw new Error(`${f} : balise hand:${need.join(', hand:')} manquante`);
  const base = f.slice(0, -5);
  if (solo) ONLY[f] = 'fr';
  URL.ar[f] = solo ? 'fr-' + base : base; URL.fr[f] = 'fr-' + base;
  META[f] = { ar: solo ? [tf, metaOf(h, 'desc-fr')] : [metaOf(h, 'titre-ar'), metaOf(h, 'desc-ar')], fr: [tf, metaOf(h, 'desc-fr')] };
  CRUMB[f] = [metaOf(h, 'fil-ar') || metaOf(h, 'fil-fr') || META[f].ar[0], metaOf(h, 'fil-fr') || tf];
  PAGE[f] = { parent: metaOf(h, 'parent'), article: metaOf(h, 'article'), modified: metaOf(h, 'modifie') };
}
for (const [f, p] of Object.entries(PAGE)) if (p.parent && !URL.ar[p.parent]) throw new Error(`${f} : rubrique ${p.parent} inconnue`);

// ---------------------------------------------------------------- fabrication
fs.rmSync(OUT, { recursive: true, force: true });
fs.cpSync(SRC, OUT, { recursive: true });
const report = [];
for (const file of Object.keys(URL.ar)) {
  const src = fs.readFileSync(path.join(SRC, file), 'utf8');
  // Page en une seule langue : la copie brute (adresse sans « fr- ») ne doit pas être publiée.
  if (ONLY[file]) fs.rmSync(path.join(OUT, file), { force: true });
  for (const lang of ONLY[file] ? [ONLY[file]] : ['ar', 'fr']) {
    const name = (URL[lang][file] || 'index') + '.html';
    const html = localize(file, src, lang);
    fs.writeFileSync(path.join(OUT, name), html);
    report.push(`${name.padEnd(34)} ${META[file][lang][0]}`);
  }
}
// Page 404 : bilingue, jamais indexée.
const nf = path.join(OUT, '404.html');
if (fs.existsSync(nf)) {
  let h = fs.readFileSync(nf, 'utf8');
  if (!h.includes('name="robots"')) h = h.replace('<meta charset="utf-8">', '<meta charset="utf-8">\n<meta name="robots" content="noindex">');
  for (const f of Object.keys(VER)) h = h.replaceAll(`"/${f}"`, `"/${f}?v=${VER[f]}"`).replaceAll(`"${f}"`, `"/${f}?v=${VER[f]}"`);
  fs.writeFileSync(nf, speed(h));
}

// Pages légales et page « Télécharger » : aperçu au partage (Facebook, WhatsApp, X) + vitesse.
for (const f of [...LEGAL, 'telecharger']) {
  const p = path.join(OUT, f + '.html');
  if (!fs.existsSync(p)) continue;
  let h = fs.readFileSync(p, 'utf8');
  const title = text(/<title>([\s\S]*?)<\/title>/.exec(h)?.[1] || 'Hand');
  const desc = /<meta name="description" content="([^"]*)">/.exec(h)?.[1] || '';
  const add = [];
  if (!/rel="canonical"/.test(h)) add.push(`<link rel="canonical" href="${SITE + f}">`);
  if (!/property="og:title"/.test(h)) add.push(`<meta property="og:title" content="${attr(title)}">`);
  if (!/property="og:description"/.test(h) && desc) add.push(`<meta property="og:description" content="${desc}">`);
  if (!/property="og:image"/.test(h)) add.push(`<meta property="og:image" content="${SITE}img/partage.jpg">`);
  if (!/property="og:url"/.test(h)) add.push(`<meta property="og:url" content="${SITE + f}">`, '<meta property="og:type" content="website">', '<meta property="og:site_name" content="Hand">');
  if (!/name="twitter:card"/.test(h)) add.push('<meta name="twitter:card" content="summary_large_image">');
  if (add.length) h = h.replace('</head>', add.join('\n') + '\n</head>');
  fs.writeFileSync(p, speed(h));
}

// Page admin : ses scripts sont gardés 1 an en cache, donc on ajoute ?v=empreinte
// pour que chaque nouvelle version arrive tout de suite dans le navigateur.
const adm = path.join(OUT, 'admin.html');
if (fs.existsSync(adm)) {
  let h = fs.readFileSync(adm, 'utf8');
  h = h.replace(/src="(admin-[\w-]+\.js)"/g, (m, f) => fs.existsSync(path.join(SRC, f)) ? `src="${f}?v=${hash(f)}"` : m);
  fs.writeFileSync(adm, h);
}

let sm = '';
for (const file of Object.keys(URL.ar)) {
  if (ONLY[file]) { sm += `  <url><loc>${SITE + URL[ONLY[file]][file]}</loc><lastmod>${lastmod(file)}</lastmod></url>\n`; continue; }
  const alts = ['ar', 'fr'].map((l) => `<xhtml:link rel="alternate" hreflang="${l}" href="${SITE + URL[l][file]}"/>`).join('')
    + `<xhtml:link rel="alternate" hreflang="x-default" href="${SITE + URL.ar[file]}"/>`;
  for (const l of ['ar', 'fr']) sm += `  <url><loc>${SITE + URL[l][file]}</loc><lastmod>${lastmod(file)}</lastmod>${alts}</url>\n`;
}
for (const u of LEGAL) sm += `  <url><loc>${SITE + u}</loc><lastmod>${lastmod(u + '.html')}</lastmod></url>\n`;
fs.writeFileSync(path.join(OUT, 'sitemap.xml'), '<?xml version="1.0" encoding="UTF-8"?>\n'
  + '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">\n' + sm + '</urlset>\n');
fs.writeFileSync(path.join(OUT, 'robots.txt'), `User-agent: *\nDisallow: /admin\n# Fichiers techniques de Firebase (pas des pages)\nDisallow: /__/\nSitemap: ${SITE}sitemap.xml\n`);

console.log('Site prêt dans dist-site/ :\n' + report.join('\n'));
