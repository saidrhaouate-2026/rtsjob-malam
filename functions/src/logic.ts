// Logique pure des notifications (testée sans Firebase).

export type Lang = 'fr' | 'ar';

export interface GeoPoint {
  lat: number;
  lng: number;
}

export interface ArtisanCandidate {
  uid: string;
  location?: GeoPoint | null;
}

/** Distance à vol d'oiseau en km (même formule que l'application). */
export function distanceKm(a: GeoPoint, b: GeoPoint): number {
  const R = 6371;
  const rad = (d: number) => (d * Math.PI) / 180;
  const dLat = rad(b.lat - a.lat);
  const dLng = rad(b.lng - a.lng);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.sqrt(h));
}

export const RADIUS_KM = 5;

/** Durée d'ouverture d'une demande (minutes) et nombre de relances. */
export const OPEN_MINUTES = 30;
export const MAX_RELAUNCHES = 3;

/**
 * Ce que le robot de chaque minute doit faire pour une demande ouverte
 * depuis `ageMin` minutes : élargir la recherche (5–30 min, une fois), ou
 * prévenir le client que personne n'a répondu (à la fin, une fois).
 */
export function scheduledAction(r: {
  ageMin: number;
  status: string;
  widened: boolean;
  noOfferNotified: boolean;
}): 'widen' | 'noOffer' | null {
  if (r.status !== 'open') return null;
  if (r.ageMin >= 5 && r.ageMin < OPEN_MINUTES) return r.widened ? null : 'widen';
  if (r.ageMin >= OPEN_MINUTES && r.ageMin < OPEN_MINUTES + 10) {
    return r.noOfferNotified ? null : 'noOffer';
  }
  return null;
}
export const EXTENDED_RADIUS_KM = 10;

/**
 * Artisans à prévenir entre [minKm, maxKm[ autour de la demande (CLAUDE.md §6) :
 * d'abord 0–5 km, puis 5–10 km si personne n'a fait d'offre après 5 minutes.
 * Le client lui-même (s'il est aussi artisan) n'est jamais prévenu.
 */
export function selectArtisans(
  request: { clientId: string; location: GeoPoint },
  artisans: ArtisanCandidate[],
  minKm: number,
  maxKm: number,
): { uid: string; km: number }[] {
  const out: { uid: string; km: number }[] = [];
  for (const a of artisans) {
    if (a.uid === request.clientId || !a.location) continue;
    const km = distanceKm(request.location, a.location);
    if (km >= minKm && km < maxKm) out.push({ uid: a.uid, km });
  }
  return out.sort((x, y) => x.km - y.km);
}

const TRADES: Record<string, { fr: string; ar: string }> = {
  plomberie: { fr: 'plomberie', ar: 'الترصيص' },
  electricite: { fr: 'électricité', ar: 'الكهرباء' },
  peinture: { fr: 'peinture', ar: 'الصباغة' },
  menuiserie: { fr: 'menuiserie', ar: 'النجارة' },
  climatisation: { fr: 'climatisation', ar: 'التكييف' },
  serrurerie: { fr: 'serrurerie', ar: 'الأقفال' },
  maconnerie: { fr: 'maçonnerie', ar: 'البناء' },
  carrelage: { fr: 'carrelage', ar: 'الزليج والبلاط' },
  platre: { fr: 'plâtre', ar: 'الجبس' },
  aluminium: { fr: 'aluminium et vitrerie', ar: 'الألمنيوم والزجاج' },
  ferronnerie: { fr: 'ferronnerie', ar: 'الحدادة واللحام' },
  etancheite: { fr: 'étanchéité', ar: 'العزل المائي' },
  electromenager: { fr: 'électroménager', ar: 'إصلاح الأجهزة المنزلية' },
  jardinage: { fr: 'jardinage', ar: 'البستنة' },
  menage: { fr: 'ménage', ar: 'التنظيف' },
  demenagement: { fr: 'déménagement', ar: 'نقل الأثاث' },
};

export function tradeLabel(id: string, lang: Lang): string {
  return TRADES[id]?.[lang] ?? id;
}

export function langOf(value: unknown): Lang {
  return value === 'ar' ? 'ar' : 'fr';
}

/** « 1,2 km » en français, « 1.2 » en arabe. */
function km(value: number, lang: Lang): string {
  const s = value.toFixed(1);
  return lang === 'fr' ? s.replace('.', ',') : s;
}

export interface Message {
  title: string;
  body: string;
}

export type Event =
  | { kind: 'newRequest'; trade: string; km: number; price: number | null }
  | { kind: 'newOffer'; artisanName: string; price: number }
  | { kind: 'offerAccepted'; address: string }
  | { kind: 'onTheWay'; artisanName: string }
  | { kind: 'onSite'; artisanName: string }
  | { kind: 'done'; artisanName: string }
  | { kind: 'cancelled' }
  | { kind: 'noOffer'; trade: string; relaunchesLeft: number }
  | { kind: 'counterOffer'; price: number; offerPrice: number }
  | { kind: 'offerReconsidered'; price: number }
  | { kind: 'counterAccepted'; artisanName: string; price: number }
  | { kind: 'counterDeclined'; artisanName: string; price: number }
  | { kind: 'chatMessage'; fromName: string | null; text: string; media: 'photo' | 'voice' | null };

export function message(e: Event, lang: Lang): Message {
  const fr = lang === 'fr';
  switch (e.kind) {
    case 'newRequest': {
      const t = tradeLabel(e.trade, lang);
      const price =
        e.price == null
          ? fr ? 'Faites votre offre.' : 'قدم عرضك.'
          : fr ? `Le client propose ${e.price} DH.` : `الزبون يقترح ${e.price} درهم.`;
      return fr
        ? { title: `Nouvelle demande de ${t} à ${km(e.km, lang)} km`, body: price }
        : { title: `طلب جديد (${t}) على بعد ${km(e.km, lang)} كلم`, body: price };
    }
    case 'newOffer':
      return fr
        ? { title: 'Nouvelle offre', body: `${e.artisanName} propose ${e.price} DH.` }
        : { title: 'عرض جديد', body: `${e.artisanName} يقترح ${e.price} درهم.` };
    case 'offerAccepted':
      return fr
        ? { title: 'Votre offre a été acceptée !', body: `Rendez-vous : ${e.address}.` }
        : { title: 'تم قبول عرضك!', body: `العنوان: ${e.address}.` };
    case 'onTheWay':
      return fr
        ? { title: `${e.artisanName} est en route`, body: 'Préparez le code de début.' }
        : { title: `${e.artisanName} في الطريق`, body: 'جهز رمز البدء.' };
    case 'onSite':
      return fr
        ? { title: `${e.artisanName} est sur place`, body: "L'intervention commence." }
        : { title: `${e.artisanName} في عين المكان`, body: 'بدأ التدخل.' };
    case 'done':
      return fr
        ? { title: 'Intervention terminée', body: `Notez ${e.artisanName} en 1 minute.` }
        : { title: 'انتهى التدخل', body: `قيم ${e.artisanName} في دقيقة.` };
    case 'noOffer': {
      const t = tradeLabel(e.trade, lang);
      const canRelaunch = e.relaunchesLeft > 0;
      return fr
        ? {
            title: `Personne n'a encore répondu (${t})`,
            body: canRelaunch
              ? 'Relancez votre demande pour prévenir à nouveau les artisans.'
              : 'Publiez une nouvelle demande, avec un prix un peu plus élevé si possible.',
          }
        : {
            title: `لم يرد أحد بعد (${t})`,
            body: canRelaunch
              ? 'أعد إطلاق طلبك لتنبيه الحرفيين من جديد.'
              : 'انشر طلباً جديداً، بثمن أعلى قليلاً إن أمكن.',
          };
    }
    case 'counterOffer':
      return fr
        ? { title: `Le client propose ${e.price} DH`, body: `Votre offre : ${e.offerPrice} DH. Acceptez son prix ou gardez le vôtre.` }
        : { title: `الزبون يقترح ${e.price} درهم`, body: `عرضك: ${e.offerPrice} درهم. اقبل ثمنه أو احتفظ بثمنك.` };
    case 'offerReconsidered':
      return fr
        ? { title: 'Le client reconsidère votre offre', body: `Votre offre de ${e.price} DH est de nouveau en attente.` }
        : { title: 'الزبون يعيد النظر في عرضك', body: `عرضك (${e.price} درهم) عاد في انتظار الرد.` };
    case 'counterAccepted':
      return fr
        ? { title: `${e.artisanName} accepte ${e.price} DH`, body: "Choisissez-le pour confirmer l'intervention." }
        : { title: `${e.artisanName} قبل ${e.price} درهم`, body: 'اختره لتأكيد التدخل.' };
    case 'counterDeclined':
      return fr
        ? { title: `${e.artisanName} garde son prix`, body: `Son offre reste à ${e.price} DH.` }
        : { title: `${e.artisanName} احتفظ بثمنه`, body: `عرضه يبقى ${e.price} درهم.` };
    case 'chatMessage': {
      const who = e.fromName ?? (fr ? 'Le client' : 'الزبون');
      const body =
        e.media === 'photo'
          ? fr ? 'Photo' : 'صورة'
          : e.media === 'voice'
            ? fr ? 'Message vocal' : 'رسالة صوتية'
            : e.text;
      return {
        title: fr ? `Message de ${who}` : `رسالة من ${who}`,
        body: chatPreview(body),
      };
    }
    case 'cancelled':
      return fr
        ? { title: 'Demande annulée', body: 'Le client a annulé cette intervention.' }
        : { title: 'تم إلغاء الطلب', body: 'ألغى الزبون هذا التدخل.' };
  }
}

/** Quelle notification envoyer quand la proposition de prix du client change. */
export function counterEvent(
  before: string | undefined,
  after: string | undefined,
): 'counterOffer' | 'counterAccepted' | 'counterDeclined' | null {
  if (before === after) return null;
  if (after === 'pending') return 'counterOffer';
  if (before === 'pending' && after === 'accepted') return 'counterAccepted';
  if (before === 'pending' && after === 'declined') return 'counterDeclined';
  return null;
}

/** Quelle notification envoyer quand le statut d'une demande change. */
export function statusEvent(
  before: string,
  after: string,
): 'offerAccepted' | 'onTheWay' | 'onSite' | 'done' | 'cancelled' | null {
  if (before === after) return null;
  if (before === 'open' && after === 'assigned') return 'offerAccepted';
  if (after === 'on_the_way') return 'onTheWay';
  if (after === 'on_site') return 'onSite';
  if (after === 'done') return 'done';
  // Annulation après le choix d'un artisan : on prévient l'artisan.
  if (after === 'cancelled' && before !== 'open') return 'cancelled';
  return null;
}

/** Durée de conservation des demandes et avis (politique de confidentialité). */
export const RETENTION_MONTHS = 24;

/** Date avant laquelle les données sont effacées (24 mois avant `now`). */
export function retentionCutoff(now: Date): Date {
  const d = new Date(now.getTime());
  const day = d.getUTCDate();
  d.setUTCDate(1);
  d.setUTCMonth(d.getUTCMonth() - RETENTION_MONTHS);
  // 29 février → 28 février si l'année n'est pas bissextile.
  const last = new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth() + 1, 0)).getUTCDate();
  d.setUTCDate(Math.min(day, last));
  return d;
}

/** Position arrondie (≈ 500 m) : on montre le quartier, pas la maison. */
export function approxPoint(p: GeoPoint, step = 0.005): GeoPoint {
  const r = (v: number) => Math.round(v / step) * step;
  return { lat: Number(r(p.lat).toFixed(4)), lng: Number(r(p.lng).toFixed(4)) };
}

/**
 * Fiche publique d'un artisan pour la carte des clients, ou null s'il ne
 * doit pas apparaître (pas validé, hors ligne, sans position).
 */
export function publicArtisan(
  artisan: Record<string, any> | undefined,
  user: Record<string, any> | undefined,
): Record<string, unknown> | null {
  const loc = artisan?.location;
  if (
    !artisan ||
    artisan.status !== 'approved' ||
    artisan.online !== true ||
    !loc ||
    typeof loc.lat !== 'number' ||
    typeof loc.lng !== 'number' ||
    typeof loc.geohash !== 'string'
  ) {
    return null;
  }
  const first =
    (typeof user?.firstName === 'string' && user.firstName) ||
    (typeof user?.name === 'string' ? user.name.trim().split(/\s+/)[0] : '') ||
    '';
  return {
    firstName: first,
    trades: Array.isArray(artisan.trades) ? artisan.trades : [],
    ratingSum: artisan.ratingSum ?? 0,
    ratingCount: artisan.ratingCount ?? 0,
    jobsCount: artisan.jobsCount ?? 0,
    verified: artisan.verified?.cin === true,
    location: approxPoint({ lat: loc.lat, lng: loc.lng }),
    // Zone d'environ 20 × 40 km, pour chercher « autour de moi ».
    cell: loc.geohash.slice(0, 4),
  };
}

/** Aperçu d'un message de discussion dans une notification (100 caractères). */
export function chatPreview(text: string): string {
  const t = text.trim();
  return t.length <= 100 ? t : `${t.slice(0, 99)}…`;
}
