// Cloud Functions de Hand : notifications push (étape 7).
// Région europe-west1 (même région que la base Firestore).
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getStorage } from 'firebase-admin/storage';
import { FieldValue, Timestamp, getFirestore } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { setGlobalOptions } from 'firebase-functions/v2';
import {
  onDocumentCreated,
  onDocumentUpdated,
  onDocumentWritten,
} from 'firebase-functions/v2/firestore';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { logger } from 'firebase-functions';
import { createTransport } from 'nodemailer';
import {
  ArtisanCandidate,
  counterEvent,
  EXTENDED_RADIUS_KM,
  Event,
  MAX_RELAUNCHES,
  OPEN_MINUTES,
  GeoPoint,
  RADIUS_KM,
  langOf,
  message,
  publicArtisan,
  retentionCutoff,
  scheduledAction,
  selectArtisans,
  statusEvent,
} from './logic';

initializeApp();
setGlobalOptions({ region: 'europe-west1', maxInstances: 5 });

const db = getFirestore();

interface Target {
  uid: string;
  token: string;
  lang: 'fr' | 'ar';
}

/** Jeton de notification et langue d'un utilisateur (ou null). */
async function targetOf(uid: string): Promise<Target | null> {
  const snap = await db.collection('users').doc(uid).get();
  const token = snap.get('fcmToken');
  if (typeof token !== 'string' || token.length === 0) return null;
  return { uid, token, lang: langOf(snap.get('locale')) };
}

/**
 * Envoie la notification à chaque destinataire dans sa langue.
 * `data.route` indique à l'application quel écran ouvrir au toucher.
 */
async function notify(uids: string[], event: Event, route: string) {
  const all = await Promise.all(uids.map(targetOf));
  const targets = all.filter((t): t is Target => t !== null);
  // Diagnostic : destinataires sans jeton (notifications pas encore activées).
  await Promise.all(
    uids
      .filter((_, i) => all[i] === null)
      .map((uid) =>
        db
          .collection('users')
          .doc(uid)
          .update({
            lastPush: {
              at: FieldValue.serverTimestamp(),
              kind: event.kind,
              ok: false,
              error: 'pas-de-jeton',
            },
          })
          .catch(() => undefined),
      ),
  );
  if (targets.length === 0) return;
  const res = await getMessaging().sendEach(
    targets.map((t) => {
      const m = message(event, t.lang);
      return {
        token: t.token,
        notification: { title: m.title, body: m.body },
        data: { route },
        android: {
          priority: 'high' as const,
          notification: { sound: 'default' },
        },
      };
    }),
  );
  logger.info(`${event.kind} : ${res.successCount} envoyée(s), ${res.failureCount} échec(s)`);
  // Diagnostic visible dans la console Firestore (users/{uid}.lastPush).
  await Promise.all(
    res.responses.map((r, i) =>
      db
        .collection('users')
        .doc(targets[i].uid)
        .update({
          lastPush: {
            at: FieldValue.serverTimestamp(),
            kind: event.kind,
            ok: r.success,
            error: r.success ? null : (r.error?.code ?? 'inconnue'),
          },
        })
        .catch(() => undefined),
    ),
  );
}

/** Artisans validés, disponibles et du bon métier. */
async function availableArtisans(trade: string): Promise<ArtisanCandidate[]> {
  // Un seul filtre côté base (pas d'index composé) ; le reste ici.
  const snap = await db
    .collection('artisans')
    .where('trades', 'array-contains', trade)
    .get();
  const docs = snap.docs.filter(
    (d) => d.get('status') === 'approved' && d.get('online') === true,
  );
  return docs.map((d) => {
    const loc = d.get('location');
    return {
      uid: d.id,
      location:
        loc && typeof loc.lat === 'number' && typeof loc.lng === 'number'
          ? { lat: loc.lat, lng: loc.lng }
          : null,
    };
  });
}

async function notifyArtisansAround(
  requestId: string,
  data: FirebaseFirestore.DocumentData,
  minKm: number,
  maxKm: number,
) {
  const location = data.location as GeoPoint | undefined;
  if (!location) return;
  const chosen = selectArtisans(
    { clientId: data.clientId, location },
    await availableArtisans(data.trade),
    minKm,
    maxKm,
  );
  // Chaque artisan reçoit la distance qui le concerne.
  await Promise.all(
    chosen.map((a) =>
      notify(
        [a.uid],
        {
          kind: 'newRequest',
          trade: data.trade,
          km: a.km,
          price: typeof data.clientPrice === 'number' ? data.clientPrice : null,
        },
        `/artisan/offer/${requestId}`,
      ),
    ),
  );
}

/** Nouvelle demande → artisans à moins de 5 km. */
export const onRequestCreated = onDocumentCreated(
  'requests/{requestId}',
  async (event) => {
    const data = event.data?.data();
    if (!data || data.status !== 'open') return;
    await notifyArtisansAround(event.params.requestId, data, 0, RADIUS_KM);
  },
);

/**
 * Chaque minute :
 * - demandes ouvertes depuis 5 à 30 minutes, sans aucune offre : envoyées
 *   aux artisans de 5 à 10 km (une seule fois) ;
 * - demandes arrivées à la fin des 30 minutes sans aucune offre : le client
 *   est prévenu (« Personne n'a répondu ») pour relancer (une seule fois).
 */
export const widenSearch = onSchedule(
  { schedule: 'every 1 minutes', timeZone: 'Africa/Casablanca' },
  async () => {
  const now = Date.now();
  // Filtre sur la date seulement (pas d'index composé) ; le statut ici.
  const snap = await db
    .collection('requests')
    .where('createdAt', '<=', Timestamp.fromMillis(now - 5 * 60 * 1000))
    .where('createdAt', '>=', Timestamp.fromMillis(now - (OPEN_MINUTES + 10) * 60 * 1000))
    .get();
  logger.info(`widenSearch : ${snap.size} demande(s) entre 5 et ${OPEN_MINUTES + 10} minutes`);
  for (const doc of snap.docs) {
    const created = doc.get('createdAt') as Timestamp | undefined;
    if (!created) continue;
    const action = scheduledAction({
      ageMin: (now - created.toMillis()) / 60000,
      status: doc.get('status'),
      widened: !!doc.get('widenedAt'),
      noOfferNotified: !!doc.get('noOfferNotifiedAt'),
    });
    if (!action) continue;
    const offers = await doc.ref.collection('offers').limit(1).get();
    if (action === 'widen') {
      // Marqué d'abord : jamais deux fois, même si l'envoi échoue.
      await doc.ref.update({ widenedAt: FieldValue.serverTimestamp() });
      if (offers.empty) {
        await notifyArtisansAround(doc.id, doc.data(), RADIUS_KM, EXTENDED_RADIUS_KM);
      }
    } else {
      await doc.ref.update({ noOfferNotifiedAt: FieldValue.serverTimestamp() });
      if (offers.empty && doc.get('clientId')) {
        await notify(
          [doc.get('clientId')],
          {
            kind: 'noOffer',
            trade: doc.get('trade') ?? '',
            relaunchesLeft: Math.max(0, MAX_RELAUNCHES - (doc.get('relaunchCount') ?? 0)),
          },
          `/client/request/${doc.id}`,
        );
      }
    }
  }
});

/** Nouvelle offre → le client. */
export const onOfferCreated = onDocumentCreated(
  'requests/{requestId}/offers/{artisanId}',
  async (event) => {
    const offer = event.data?.data();
    if (!offer) return;
    const req = await db.collection('requests').doc(event.params.requestId).get();
    const clientId = req.get('clientId');
    if (!clientId) return;
    await notify(
      [clientId],
      { kind: 'newOffer', artisanName: offer.artisanName ?? '', price: offer.price },
      `/client/request/${event.params.requestId}`,
    );
  },
);

/**
 * Proposition de prix du client : l'artisan est prévenu ; puis le client
 * reçoit la réponse (prix accepté ou gardé).
 */
export const onOfferUpdated = onDocumentUpdated(
  'requests/{requestId}/offers/{artisanId}',
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after || after.status !== 'pending') return;
    // Offre refusée puis reprise par le client : l'artisan est prévenu.
    if (before.status === 'declined') {
      await notify(
        [event.params.artisanId],
        { kind: 'offerReconsidered', price: after.price },
        `/artisan/offer/${event.params.requestId}`,
      );
      return;
    }
    const kind = counterEvent(before.counterStatus, after.counterStatus);
    if (!kind) return;
    const requestId = event.params.requestId;
    if (kind === 'counterOffer') {
      await notify(
        [event.params.artisanId],
        { kind, price: after.counterPrice, offerPrice: after.price },
        `/artisan/offer/${requestId}`,
      );
      return;
    }
    const req = await db.collection('requests').doc(requestId).get();
    const clientId = req.get('clientId');
    if (!clientId || req.get('status') !== 'open') return;
    await notify(
      [clientId],
      { kind, artisanName: after.artisanName ?? '', price: after.price },
      `/client/request/${requestId}`,
    );
  },
);

/** Nouveau message dans une discussion → l'autre personne est prévenue. */
export const onChatMessageCreated = onDocumentCreated(
  'requests/{requestId}/chats/{artisanId}/messages/{messageId}',
  async (event) => {
    const m = event.data?.data();
    if (!m) return;
    const { requestId, artisanId } = event.params;
    const chat = await db.doc(`requests/${requestId}/chats/${artisanId}`).get();
    const clientId = chat.get('clientId') as string | undefined;
    if (!clientId) return;
    const fromArtisan = m.from === artisanId;
    const media = m.voice ? 'voice' : m.photo ? 'photo' : null;
    await notify(
      [fromArtisan ? clientId : artisanId],
      {
        kind: 'chatMessage',
        fromName: fromArtisan ? ((chat.get('artisanName') as string) || null) : null,
        text: (m.text as string | undefined) ?? '',
        media,
      },
      fromArtisan
        ? `/client/chat/${requestId}/${artisanId}`
        : `/artisan/chat/${requestId}`,
    );
  },
);

/** Changement de statut → l'artisan (acceptée, annulée) ou le client (suivi). */
export const onRequestUpdated = onDocumentUpdated(
  'requests/{requestId}',
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;
    const id0 = event.params.requestId;

    // Demande relancée par le client : on repart de zéro (recherche élargie
    // à refaire) et les artisans proches sont prévenus à nouveau.
    if (
      after.status === 'open' &&
      (after.relaunchCount ?? 0) > (before.relaunchCount ?? 0)
    ) {
      await event.data?.after.ref.update({
        widenedAt: FieldValue.delete(),
        noOfferNotifiedAt: FieldValue.delete(),
      });
      await notifyArtisansAround(id0, after, 0, RADIUS_KM);
      return;
    }

    const kind = statusEvent(before.status, after.status);
    if (!kind) return;
    const id = event.params.requestId;
    const artisanId: string | undefined = after.assignedArtisanId;

    if (kind === 'offerAccepted' || kind === 'cancelled') {
      if (!artisanId) return;
      await notify(
        [artisanId],
        kind === 'offerAccepted'
          ? { kind, address: after.address ?? '' }
          : { kind },
        `/artisan/mission/${id}`,
      );
      return;
    }

    // En route / sur place / terminé : le client, avec le nom de l'artisan.
    let artisanName = '';
    if (artisanId) {
      const offer = await db
        .collection('requests')
        .doc(id)
        .collection('offers')
        .doc(artisanId)
        .get();
      artisanName = offer.get('artisanName') ?? '';
    }
    await notify([after.clientId], { kind, artisanName }, `/client/request/${id}`);
  },
);

/**
 * Suppression de compte demandée depuis l'application (exigence Google Play) :
 * l'utilisateur crée deletionRequests/{uid}. On efface son profil, sa fiche
 * artisan, ses photos (profil et réalisations) puis son compte de connexion ;
 * ses demandes encore ouvertes sont annulées.
 */
export const onDeletionRequested = onDocumentCreated(
  'deletionRequests/{uid}',
  async (event) => {
    const uid = event.params.uid;
    const open = await db
      .collection('requests')
      .where('clientId', '==', uid)
      .where('status', '==', 'open')
      .get();
    const batch = db.batch();
    for (const d of open.docs) batch.update(d.ref, { status: 'cancelled' });
    batch.delete(db.collection('users').doc(uid));
    batch.delete(db.collection('artisans').doc(uid));
    await batch.commit();
    const bucket = getStorage().bucket('malam-a1f50.firebasestorage.app');
    for (const prefix of [`users/${uid}/`, `artisans/${uid}/`]) {
      await bucket.deleteFiles({ prefix }).catch((e) =>
        logger.warn('suppression fichiers', prefix, e),
      );
    }
    await getAuth()
      .deleteUser(uid)
      .catch((e) => logger.warn('suppression compte', uid, e));
    await event.data?.ref.delete();
    logger.info('compte supprimé', uid);
  },
);

/**
 * Chaque nuit (3 h, heure du Maroc) : efface les demandes et les avis de plus
 * de 24 mois, comme annoncé dans la politique de confidentialité. Pour une
 * demande : offres, discussions, code de début, numéro du client et
 * fichiers (photos, vocaux) sont effacés avec elle.
 */
export const purgeOldData = onSchedule(
  { schedule: '0 3 * * *', timeZone: 'Africa/Casablanca', timeoutSeconds: 540 },
  async () => {
    const cutoff = Timestamp.fromDate(retentionCutoff(new Date()));
    const bucket = getStorage().bucket('malam-a1f50.firebasestorage.app');
    let requests = 0;
    let reviews = 0;
    // Par lots de 200 ; ce qui reste sera traité la nuit suivante.
    const old = await db
      .collection('requests')
      .where('createdAt', '<', cutoff)
      .limit(200)
      .get();
    for (const doc of old.docs) {
      for (const prefix of [`requests/${doc.id}/`, `chats/${doc.id}/`]) {
        await bucket
          .deleteFiles({ prefix })
          .catch((e) => logger.warn('fichiers', prefix, e));
      }
      await db.recursiveDelete(doc.ref);
      requests++;
    }
    const oldReviews = await db
      .collection('reviews')
      .where('createdAt', '<', cutoff)
      .limit(400)
      .get();
    const batch = db.batch();
    for (const doc of oldReviews.docs) {
      batch.delete(doc.ref);
      reviews++;
    }
    if (reviews > 0) await batch.commit();
    logger.info(`purgeOldData : ${requests} demande(s), ${reviews} avis effacés`);
  },
);

/**
 * Carte des clients : chaque changement de fiche artisan met à jour (ou
 * retire) sa fiche publique, avec une position arrondie à environ 500 m.
 */
export const onArtisanWritten = onDocumentWritten(
  'artisans/{uid}',
  async (event) => {
    const uid = event.params.uid;
    const ref = db.collection('publicArtisans').doc(uid);
    const artisan = event.data?.after.data();
    const user = artisan
      ? (await db.collection('users').doc(uid).get()).data()
      : undefined;
    const pub = publicArtisan(artisan, user);
    if (pub) {
      await ref.set({ ...pub, updatedAt: FieldValue.serverTimestamp() });
    } else {
      await ref.delete();
    }
  },
);

// ---------- Notifications par e-mail (formulaire Contact et « Prévenez-moi » du site) ----------
// Le mot de passe d'application Gmail est enregistré par l'admin (page admin) dans config/mail :
// jamais dans le code. L'état du dernier envoi est rangé dans config/mailInfo (lu par l'admin).
const MAIL_BOX = 'hand.app.contact@gmail.com';
const TOPICS: Record<string, string> = {
  question: 'Question', artisan: 'Je suis artisan', partner: 'Partenariat', other: 'Autre',
};
const oneLine = (v: unknown, max = 200) => String(v ?? '').replace(/[\r\n]+/g, ' ').trim().slice(0, max);

async function mailToTeam(subject: string, lines: string[], replyTo?: string) {
  const info = db.collection('config').doc('mailInfo');
  const pass = (await db.collection('config').doc('mail').get()).get('appPassword');
  if (typeof pass !== 'string' || pass.length < 16) {
    logger.info('e-mail non envoyé : mot de passe d’application non enregistré');
    await info.set({ lastError: 'Mot de passe d’application non enregistré', lastErrorAt: FieldValue.serverTimestamp() }, { merge: true });
    return;
  }
  try {
    await createTransport({ service: 'gmail', auth: { user: MAIL_BOX, pass: pass.replace(/\s/g, '') } }).sendMail({
      from: `Site Hand <${MAIL_BOX}>`, to: MAIL_BOX, subject: oneLine(subject, 150), text: lines.join('\n'),
      ...(replyTo ? { replyTo } : {}),
    });
    await info.set({ lastSentAt: FieldValue.serverTimestamp(), lastSubject: oneLine(subject, 150), lastError: FieldValue.delete() }, { merge: true });
  } catch (e) {
    const msg = oneLine((e as Error).message, 300);
    logger.error('envoi e-mail impossible', msg);
    await info.set({ lastError: msg, lastErrorAt: FieldValue.serverTimestamp() }, { merge: true });
  }
}

const emailOf = (contact: string) => (/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(contact) ? contact : undefined);

/** Nouveau message de la page Contact du site → e-mail à l'équipe. */
export const onSiteMessageCreated = onDocumentCreated('siteMessages/{id}', async (event) => {
  const m = event.data?.data();
  if (!m) return;
  const contact = oneLine(m.contact, 80);
  await mailToTeam(`[Site Hand] Message de ${oneLine(m.name, 40)} (${TOPICS[m.topic] ?? 'Autre'})`, [
    `Nom : ${oneLine(m.name, 40)}`,
    `Contact : ${contact}`,
    `Sujet : ${TOPICS[m.topic] ?? 'Autre'}`,
    `Langue de la page : ${m.lang === 'ar' ? 'arabe' : 'français'}`,
    '',
    String(m.message ?? '').slice(0, 1000),
    '',
    '— Message reçu par la page Contact de handmaroc.com. Il est aussi dans la page admin (onglet « Messages du site »).',
  ], emailOf(contact));
});

/** Nouvelle inscription « Prévenez-moi » du site → e-mail à l'équipe. */
export const onSiteWaitlistCreated = onDocumentCreated('siteWaitlist/{id}', async (event) => {
  const w = event.data?.data();
  if (!w) return;
  const role = w.role === 'artisan' ? 'artisan' : 'client';
  await mailToTeam(`[Site Hand] « Prévenez-moi » : nouveau ${role}`, [
    `Contact : ${oneLine(w.contact, 80)}`,
    `Profil : ${role}`,
    `Langue de la page : ${w.lang === 'ar' ? 'arabe' : 'français'}`,
    '',
    '— Inscrit sur handmaroc.com pour être prévenu de la sortie sur Google Play (page admin, onglet « Prévenez-moi »).',
  ]);
});
