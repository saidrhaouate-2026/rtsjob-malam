// Simulation « en conditions réelles » de Hand, sur une copie locale de
// Firebase (émulateurs) : vraies règles de sécurité, vraies Cloud Functions,
// clients et artisans virtuels à Tanger. Rien n'est envoyé à la vraie base.
// Lancer : npm run simulation (dans ce dossier).
import { readFileSync, writeFileSync } from 'node:fs';
import {
  initializeTestEnvironment, assertSucceeds, assertFails,
} from '@firebase/rules-unit-testing';
import {
  doc, setDoc, updateDoc, getDoc, getDocs, writeBatch, serverTimestamp,
  collection, runTransaction, query, where,
} from 'firebase/firestore';
import { ref, uploadBytes } from 'firebase/storage';

const PROJECT = 'demo-malem';
const results = []; // { section, step, ok, detail }
let section = '';

// ---------- Outils ----------
const BASE32 = '0123456789bcdefghjkmnpqrstuvwxyz';
function geohash(lat, lng, precision = 9) {
  let [latMin, latMax, lngMin, lngMax] = [-90, 90, -180, 180];
  let hash = '', bit = 0, ch = 0, even = true;
  while (hash.length < precision) {
    if (even) {
      const mid = (lngMin + lngMax) / 2;
      if (lng > mid) { ch |= 16 >> bit; lngMin = mid; } else lngMax = mid;
    } else {
      const mid = (latMin + latMax) / 2;
      if (lat > mid) { ch |= 16 >> bit; latMin = mid; } else latMax = mid;
    }
    even = !even;
    if (bit < 4) bit++; else { hash += BASE32[ch]; bit = 0; ch = 0; }
  }
  return hash;
}
const loc = (lat, lng) => ({ geohash: geohash(lat, lng), lat, lng });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function step(name, fn) {
  try {
    const detail = await fn();
    results.push({ section, step: name, ok: true, detail: detail ?? '' });
    console.log(`  ✔ ${name}${detail ? ` — ${detail}` : ''}`);
  } catch (e) {
    results.push({ section, step: name, ok: false, detail: String(e?.message ?? e).slice(0, 300) });
    console.log(`  ✘ ${name} — ${e?.message ?? e}`);
  }
}
function title(s) { section = s; console.log(`\n▶ ${s}`); }
function expect(cond, msg) { if (!cond) throw new Error(msg); }

// ---------- Personnages ----------
const P = {
  // Clients
  sara: { phone: '+212600000101', name: 'Sara Alaoui', role: 'client', district: 'Malabata' },
  omar: { phone: '+212600000102', name: 'Omar Benali', role: 'client', district: 'Iberia' },
  nadia: { phone: '+212600000103', name: 'Nadia Tazi', role: 'client', district: 'Marshan' },
  // Artisans (positions réelles à Tanger)
  youssef: { phone: '+212600000201', name: 'Youssef Amrani', role: 'artisan', district: 'Malabata',
    trades: ['plomberie'], at: loc(35.7806, -5.7890) },            // ≈ 0,3 km de Sara
  karim: { phone: '+212600000202', name: 'Karim Idrissi', role: 'artisan', district: 'Iberia',
    trades: ['plomberie', 'carrelage'], at: loc(35.7700, -5.8150) }, // ≈ 2,6 km
  hamza: { phone: '+212600000203', name: 'Hamza Fassi', role: 'artisan', district: 'Gzenaya',
    trades: ['plomberie'], at: loc(35.7350, -5.8560) },            // ≈ 8 km (hors 5 km)
  rachid: { phone: '+212600000204', name: 'Rachid Kettani', role: 'artisan', district: 'Centre',
    trades: ['electricite'], at: loc(35.7790, -5.8050) },          // électricien
  ali: { phone: '+212600000205', name: 'Ali Berrada', role: 'artisan', district: 'Malabata',
    trades: ['plomberie'], at: loc(35.7795, -5.7880) },            // pas encore validé
  mehdi: { phone: '+212600000206', name: 'Mehdi Ouazzani', role: 'artisan', district: 'Malabata',
    trades: ['plomberie'], at: loc(35.7800, -5.7885) },            // validé mais hors ligne
};
const SARA_HOME = loc(35.7790, -5.7870);  // Malabata
const OMAR_HOME = loc(35.7700, -5.8100);  // Iberia
const NADIA_HOME = loc(35.7880, -5.8200); // Marshan

let env;
const db = (uid) => env.authenticatedContext(uid, { phone_number: P[uid].phone }).firestore();
const st = (uid) => env.authenticatedContext(uid, { phone_number: P[uid].phone }).storage();
const boss = () => env.authenticatedContext('boss', { phone_number: '+212600000999' }).firestore();

async function adminRead(path) {
  let data;
  await env.withSecurityRulesDisabled(async (ctx) => {
    const s = await getDoc(doc(ctx.firestore(), path));
    data = s.exists() ? s.data() : null;
  });
  return data;
}

/** Attend la notification `kind` pour `uid` (Cloud Function → users/{uid}.lastPush). */
const seen = {};
async function waitPush(uid, kind, timeout = 15000) {
  const t0 = Date.now();
  while (Date.now() - t0 < timeout) {
    const u = await adminRead(`users/${uid}`);
    const lp = u?.lastPush;
    const at = lp?.at?.toMillis?.() ?? 0;
    if (lp?.kind === kind && at > (seen[uid] ?? 0)) { seen[uid] = at; return; }
    await sleep(300);
  }
  throw new Error(`notification « ${kind} » non reçue par ${uid}`);
}
/** Vérifie qu'aucune nouvelle notification n'est arrivée pour `uid`. */
async function noPush(uid, wait = 2500) {
  await sleep(wait);
  const lp = (await adminRead(`users/${uid}`))?.lastPush;
  const at = lp?.at?.toMillis?.() ?? 0;
  if (at > (seen[uid] ?? 0)) throw new Error(`${uid} a reçu « ${lp.kind} » alors qu'il ne devait rien recevoir`);
}
async function markSeen(uid) {
  const lp = (await adminRead(`users/${uid}`))?.lastPush;
  seen[uid] = lp?.at?.toMillis?.() ?? 0;
}

async function createRequest(uid, id, { trade, description, address, at, price }) {
  await setDoc(doc(db(uid), `requests/${id}`), {
    clientId: uid, trade, description, photos: [], voiceUrl: null, address,
    location: at, when: 'now', clientPrice: price, status: 'open',
    assignedArtisanId: null, acceptedOfferId: null, startCode: null,
    createdAt: serverTimestamp(),
  });
}

async function sendOffer(uid, reqId, price, eta, message) {
  const d = db(uid);
  const a = (await getDoc(doc(d, `artisans/${uid}`))).data();
  return setDoc(doc(d, `requests/${reqId}/offers/${uid}`), {
    artisanId: uid, artisanName: P[uid].name, price, etaMinutes: eta, message,
    status: 'pending', createdAt: serverTimestamp(),
    artisanRatingSum: a.ratingSum ?? 0, artisanRatingCount: a.ratingCount,
    artisanJobs: a.jobsCount, artisanVerified: a.verified.cin,
    artisanLocation: a.location ?? null, artisanPhone: P[uid].phone, artisanPhoto: null,
  });
}

async function chat(uid, reqId, artisanId, clientId, msg, kind = 'text') {
  const d = db(uid);
  const b = writeBatch(d);
  b.set(doc(collection(d, `requests/${reqId}/chats/${artisanId}/messages`)),
    { from: uid, ...msg, createdAt: serverTimestamp() });
  b.set(doc(d, `requests/${reqId}/chats/${artisanId}`), {
    artisanId, clientId, artisanName: P[artisanId].name,
    lastText: msg.text ?? '', lastKind: kind, lastFrom: uid, lastAt: serverTimestamp(),
  }, { merge: true });
  return b.commit();
}

// ======================================================================
async function main() {
  env = await initializeTestEnvironment({
    projectId: PROJECT,
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
    storage: { rules: readFileSync('../storage.rules', 'utf8') },
  });
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'admins/boss'), { note: 'admin virtuel' });
  });

  // ------------------------------------------------------------------
  title('1. Inscription des clients et des artisans');
  for (const [uid, p] of Object.entries(P)) {
    await step(`${p.name} (${p.role}) crée son compte`, async () => {
      const d = db(uid);
      const [firstName, lastName] = p.name.split(' ');
      const b = writeBatch(d);
      b.set(doc(d, `users/${uid}`), {
        role: p.role, name: p.name, firstName, lastName, phone: p.phone, city: 'Tanger',
        district: p.district, photoUrl: null, createdAt: serverTimestamp(),
        termsVersion: 1, termsAcceptedAt: serverTimestamp(),
      });
      if (p.role === 'artisan') {
        b.set(doc(d, `artisans/${uid}`), {
          trades: p.trades, bio: '', yearsExperience: 5,
          verified: { cin: false, phone: true }, status: 'pending', online: false,
          rating: 0, ratingCount: 0, jobsCount: 0, portfolio: [],
        });
      }
      await assertSucceeds(b.commit());
    });
  }
  await step('Un artisan ne peut pas se valider lui-même', () =>
    assertFails(updateDoc(doc(db('ali'), 'artisans/ali'), { status: 'approved' })));
  await step('Un client ne peut pas lire le profil d’un autre', () =>
    assertFails(getDoc(doc(db('omar'), 'users/sara'))));

  // ------------------------------------------------------------------
  title('2. Validation par l’administrateur, mise en ligne, carte');
  for (const uid of ['youssef', 'karim', 'hamza', 'rachid', 'mehdi']) {
    await step(`L’admin valide ${P[uid].name}`, () =>
      assertSucceeds(updateDoc(doc(boss(), `artisans/${uid}`),
        { status: 'approved', verified: { cin: uid !== 'hamza', phone: true } })));
  }
  for (const uid of ['youssef', 'karim', 'hamza', 'rachid', 'ali']) {
    await step(`${P[uid].name} passe « Disponible » avec sa position`, () =>
      assertSucceeds(updateDoc(doc(db(uid), `artisans/${uid}`), { online: true, location: P[uid].at })));
  }
  await step('Carte des clients : artisans validés et disponibles visibles (position arrondie)', async () => {
    await sleep(4000);
    const visible = [];
    for (const uid of ['youssef', 'karim', 'hamza', 'rachid', 'ali', 'mehdi']) {
      const pub = await adminRead(`publicArtisans/${uid}`);
      if (pub) visible.push(uid);
      if (uid === 'youssef' && pub) {
        expect(pub.location.lat !== P.youssef.at.lat, 'position non arrondie');
        expect(pub.firstName === 'Youssef', 'prénom manquant');
      }
    }
    expect(['youssef', 'karim', 'hamza', 'rachid'].every((u) => visible.includes(u)), `visibles : ${visible}`);
    expect(!visible.includes('ali'), 'Ali (non validé) visible sur la carte');
    expect(!visible.includes('mehdi'), 'Mehdi (hors ligne) visible sur la carte');
    return `visibles : ${visible.join(', ')} — Ali (en attente) et Mehdi (hors ligne) cachés`;
  });
  await step('Un client lit la carte, mais pas les fiches privées des artisans', async () => {
    await assertSucceeds(getDocs(collection(db('sara'), 'publicArtisans')));
    await assertFails(getDoc(doc(db('sara'), 'artisans/youssef')));
  });
  for (const uid of Object.keys(P)) await markSeen(uid);

  // ------------------------------------------------------------------
  title('3. Sara publie une demande de plomberie (Malabata, 200 DH)');
  await step('Sara envoie sa demande', () => assertSucceeds(createRequest('sara', 'fuite', {
    trade: 'plomberie', description: 'Fuite d’eau sous l’évier de la cuisine, ça coule beaucoup',
    address: 'Rue 12, Malabata, Tanger', at: SARA_HOME, price: 200,
  })));
  await step('Notification à Youssef (≈ 0,3 km)', () => waitPush('youssef', 'newRequest'));
  await step('Notification à Karim (≈ 2,6 km)', () => waitPush('karim', 'newRequest'));
  await step('Pas de notification à Hamza (≈ 8 km), Rachid (électricien), Ali (non validé), Mehdi (hors ligne)',
    async () => { for (const u of ['hamza', 'rachid', 'ali', 'mehdi']) await noPush(u, u === 'hamza' ? 2500 : 0); });
  await step('Youssef voit la demande dans sa liste', async () => {
    const q = query(collection(db('youssef'), 'requests'),
      where('status', '==', 'open'), where('trade', '==', 'plomberie'));
    const s = await assertSucceeds(getDocs(q));
    expect(s.docs.some((d) => d.id === 'fuite'), 'demande absente');
  });
  await step('Rachid (électricien) et Ali (non validé) ne peuvent pas la voir', async () => {
    await assertFails(getDoc(doc(db('rachid'), 'requests/fuite')));
    await assertFails(getDoc(doc(db('ali'), 'requests/fuite')));
  });
  await step('Omar (autre client) ne peut pas lire la demande de Sara', () =>
    assertFails(getDoc(doc(db('omar'), 'requests/fuite'))));

  // ------------------------------------------------------------------
  title('4. Discussion : Youssef pose une question avant de faire son offre');
  await step('Youssef écrit : « Le robinet est ancien ou récent ? »', () =>
    assertSucceeds(chat('youssef', 'fuite', 'youssef', 'sara', { text: 'Bonjour, le robinet est ancien ou récent ?' })));
  await step('Sara reçoit la notification « Message de Youssef »', () => waitPush('sara', 'chatMessage'));
  await step('Sara voit la question dans « Questions des artisans »', async () => {
    const s = await assertSucceeds(getDocs(collection(db('sara'), 'requests/fuite/chats')));
    expect(s.docs.length === 1 && s.docs[0].data().lastFrom === 'youssef', 'discussion absente');
  });
  await step('Sara envoie une photo (Storage + message)', async () => {
    await assertSucceeds(uploadBytes(ref(st('sara'), 'chats/fuite/youssef/photo_1.jpg'),
      new Uint8Array([1, 2, 3]), { contentType: 'image/jpeg' }));
    await assertSucceeds(chat('sara', 'fuite', 'youssef', 'sara',
      { photo: 'chats/fuite/youssef/photo_1.jpg' }, 'photo'));
  });
  await step('Sara répond par un message vocal de 12 s', async () => {
    await assertSucceeds(uploadBytes(ref(st('sara'), 'chats/fuite/youssef/vocal_1.m4a'),
      new Uint8Array([1, 2, 3]), { contentType: 'audio/mp4' }));
    await assertSucceeds(chat('sara', 'fuite', 'youssef', 'sara',
      { voice: 'chats/fuite/youssef/vocal_1.m4a', voiceSeconds: 12 }, 'voice'));
  });
  await step('Youssef reçoit la notification de la réponse', () => waitPush('youssef', 'chatMessage'));
  await step('Karim ne peut ni lire ni écrire dans la discussion de Youssef', async () => {
    await assertFails(getDocs(collection(db('karim'), 'requests/fuite/chats/youssef/messages')));
    await assertFails(chat('karim', 'fuite', 'youssef', 'sara', { text: 'intrus' }));
  });
  await step('Karim ne peut pas lire les photos de la discussion', async () => {
    const { getBytes } = await import('firebase/storage');
    await assertFails(getBytes(ref(st('karim'), 'chats/fuite/youssef/photo_1.jpg')));
  });

  // ------------------------------------------------------------------
  title('5. Offres, contre-proposition, refus et reprise');
  await step('Youssef propose 250 DH, 15 min', () =>
    assertSucceeds(sendOffer('youssef', 'fuite', 250, 15, 'Je change le joint et le flexible')));
  await step('Sara reçoit « Nouvelle offre »', () => waitPush('sara', 'newOffer'));
  await step('Karim propose 220 DH, 30 min', () =>
    assertSucceeds(sendOffer('karim', 'fuite', 220, 30, 'Disponible tout de suite')));
  await step('Sara reçoit la 2e offre', () => waitPush('sara', 'newOffer'));
  await step('Hamza (hors zone mais même métier) peut quand même faire une offre s’il la voit', async () => {
    await assertSucceeds(sendOffer('hamza', 'fuite', 300, 60, 'Je peux passer en fin de journée'));
    await waitPush('sara', 'newOffer');
  });
  await step('Ali (non validé) ne peut pas faire d’offre', () =>
    assertFails(sendOffer('ali', 'fuite', 100, 15, 'moins cher')));
  await step('Un artisan ne peut pas tricher sur sa note dans l’offre', async () => {
    const d = db('karim');
    await assertFails(updateDoc(doc(d, 'requests/fuite/offers/karim'), { artisanRatingSum: 50, artisanRatingCount: 10 }));
  });
  await step('Sara propose 200 DH à Youssef (au lieu de 250)', () =>
    assertSucceeds(updateDoc(doc(db('sara'), 'requests/fuite/offers/youssef'), {
      counterPrice: 200, counterStatus: 'pending', counterCount: 1, counterAt: serverTimestamp(),
    })));
  await step('Youssef reçoit « Le client propose 200 DH »', () => waitPush('youssef', 'counterOffer'));
  await step('Youssef accepte 200 DH', () =>
    assertSucceeds(updateDoc(doc(db('youssef'), 'requests/fuite/offers/youssef'), { price: 200, counterStatus: 'accepted' })));
  await step('Sara reçoit « Youssef accepte 200 DH »', () => waitPush('sara', 'counterAccepted'));
  await step('Sara refuse l’offre de Karim', () =>
    assertSucceeds(updateDoc(doc(db('sara'), 'requests/fuite/offers/karim'), { status: 'declined' })));
  await step('Karim ne peut plus modifier son offre refusée (message « Votre offre déjà refusée »)', () =>
    assertFails(updateDoc(doc(db('karim'), 'requests/fuite/offers/karim'), { price: 180 })));
  await step('Sara reprend l’offre de Karim', () =>
    assertSucceeds(updateDoc(doc(db('sara'), 'requests/fuite/offers/karim'), { status: 'pending' })));
  await step('Karim reçoit « Le client reconsidère votre offre »', () => waitPush('karim', 'offerReconsidered'));
  await step('Sara écrit à Karim depuis son offre (bouton « Message »)', () =>
    assertSucceeds(chat('sara', 'fuite', 'karim', 'sara', { text: 'Vous avez les pièces ?' })));
  await step('Karim reçoit le message de Sara', () => waitPush('karim', 'chatMessage'));

  // ------------------------------------------------------------------
  title('6. Sara choisit Youssef (transaction)');
  const CODE = '4821';
  await step('Acceptation : demande attribuée, code de début, téléphone partagé', () => {
    // Une seule connexion pour toute l'opération (comme l'application).
    const d = db('sara');
    return assertSucceeds(runTransaction(d, async (tx) => {
      const r = doc(d, 'requests/fuite');
      await tx.get(r);
      tx.update(r, { status: 'assigned', assignedArtisanId: 'youssef', acceptedOfferId: 'youssef', agreedPrice: 200 });
      tx.set(doc(d, 'requests/fuite/private/start'), { code: CODE });
      tx.set(doc(d, 'requests/fuite/contact/client'), { phone: P.sara.phone });
      tx.update(doc(d, 'requests/fuite/offers/youssef'), { status: 'accepted' });
    }));
  });
  await step('Sara refuse les autres offres', async () => {
    for (const u of ['karim', 'hamza']) {
      await assertSucceeds(updateDoc(doc(db('sara'), `requests/fuite/offers/${u}`), { status: 'declined' }));
    }
  });
  await step('Youssef reçoit « Offre acceptée »', () => waitPush('youssef', 'offerAccepted'));
  await step('Youssef lit le téléphone de Sara ; Karim non', async () => {
    await assertSucceeds(getDoc(doc(db('youssef'), 'requests/fuite/contact/client')));
    await assertFails(getDoc(doc(db('karim'), 'requests/fuite/contact/client')));
  });
  await step('Youssef ne peut pas lire le code de début (il doit le demander à Sara)', () =>
    assertFails(getDoc(doc(db('youssef'), 'requests/fuite/private/start'))));
  await step('Karim ne voit plus la demande (plus ouverte)', () =>
    assertFails(getDoc(doc(db('karim'), 'requests/fuite'))));
  await step('Prix convenu = 200 DH', async () => {
    const r = await adminRead('requests/fuite');
    expect(r.agreedPrice === 200, `prix ${r.agreedPrice}`);
  });

  // ------------------------------------------------------------------
  title('7. Intervention : en route, sur place, terminé');
  await step('Youssef passe « En route »', () =>
    assertSucceeds(updateDoc(doc(db('youssef'), 'requests/fuite'), { status: 'on_the_way' })));
  await step('Sara reçoit « Youssef est en route »', () => waitPush('sara', 'onTheWay'));
  await step('Position de Youssef partagée et lue par Sara', async () => {
    await assertSucceeds(setDoc(doc(db('youssef'), 'requests/fuite/tracking/artisan'),
      { lat: 35.7800, lng: -5.7880, updatedAt: serverTimestamp() }));
    await assertSucceeds(getDoc(doc(db('sara'), 'requests/fuite/tracking/artisan')));
    await assertFails(getDoc(doc(db('omar'), 'requests/fuite/tracking/artisan')));
  });
  await step('Mauvais code de début refusé', () =>
    assertFails(updateDoc(doc(db('youssef'), 'requests/fuite'), { status: 'on_site', startCodeAttempt: '0000' })));
  await step('Bon code (donné par Sara) accepté → « Sur place »', () =>
    assertSucceeds(updateDoc(doc(db('youssef'), 'requests/fuite'), { status: 'on_site', startCodeAttempt: CODE })));
  await step('Sara reçoit « Youssef est sur place »', () => waitPush('sara', 'onSite'));
  await step('Youssef termine l’intervention (+1 intervention)', async () => {
    const d = db('youssef');
    const b = writeBatch(d);
    b.update(doc(d, 'requests/fuite'), { status: 'done', doneAt: serverTimestamp() });
    b.update(doc(d, 'artisans/youssef'), { jobsCount: 1, lastJobId: 'fuite' });
    await assertSucceeds(b.commit());
  });
  await step('Sara reçoit « Intervention terminée »', () => waitPush('sara', 'done'));
  await step('Youssef ne peut pas compter l’intervention deux fois', () =>
    assertFails(updateDoc(doc(db('youssef'), 'artisans/youssef'), { jobsCount: 2, lastJobId: 'fuite' })));
  await step('Discussion fermée après la fin', () =>
    assertFails(chat('youssef', 'fuite', 'youssef', 'sara', { text: 'Merci !' })));

  // ------------------------------------------------------------------
  title('8. Notes et avis');
  await step('Sara donne 5 étoiles à Youssef', async () => {
    const d = db('sara');
    const b = writeBatch(d);
    b.set(doc(d, 'reviews/fuite_sara'), { requestId: 'fuite', fromUid: 'sara', toUid: 'youssef',
      stars: 5, comment: 'Rapide et propre, merci', createdAt: serverTimestamp() });
    b.update(doc(d, 'artisans/youssef'), { ratingSum: 5, ratingCount: 1, lastReviewId: 'fuite_sara' });
    await assertSucceeds(b.commit());
  });
  await step('Youssef note Sara 5 étoiles', () =>
    assertSucceeds(setDoc(doc(db('youssef'), 'reviews/fuite_youssef'), { requestId: 'fuite',
      fromUid: 'youssef', toUid: 'sara', stars: 5, comment: 'Cliente agréable', createdAt: serverTimestamp() })));
  await step('Impossible de noter deux fois', async () => {
    const d = db('sara');
    const b = writeBatch(d);
    b.set(doc(d, 'reviews/fuite_sara'), { requestId: 'fuite', fromUid: 'sara', toUid: 'youssef',
      stars: 1, comment: '', createdAt: serverTimestamp() });
    b.update(doc(d, 'artisans/youssef'), { ratingSum: 6, ratingCount: 2, lastReviewId: 'fuite_sara' });
    await assertFails(b.commit());
  });
  await step('Fiche publique de Youssef mise à jour (★ 5,0 · 1 intervention)', async () => {
    await sleep(3000);
    const pub = await adminRead('publicArtisans/youssef');
    expect(pub.ratingSum === 5 && pub.ratingCount === 1 && pub.jobsCount === 1,
      `note ${pub.ratingSum}/${pub.ratingCount}, ${pub.jobsCount} interv.`);
    return '★ 5,0 (1 avis), 1 intervention';
  });

  // ------------------------------------------------------------------
  title('9. Omar : demande d’électricité annulée puis republiée');
  await step('Omar publie « Prise qui fait des étincelles » (sans prix)', () =>
    assertSucceeds(createRequest('omar', 'prise', { trade: 'electricite',
      description: 'Prise du salon qui fait des étincelles', address: 'Iberia, Tanger', at: OMAR_HOME, price: null })));
  await step('Rachid (électricien, 0,9 km) est prévenu', () => waitPush('rachid', 'newRequest'));
  await step('Les plombiers ne sont pas prévenus', async () => { for (const u of ['youssef', 'karim']) await noPush(u, u === 'youssef' ? 2500 : 0); });
  await step('Omar annule sa demande', () =>
    assertSucceeds(updateDoc(doc(db('omar'), 'requests/prise'), { status: 'cancelled' })));
  await step('Rachid ne peut plus faire d’offre sur la demande annulée', () =>
    assertFails(sendOffer('rachid', 'prise', 150, 30, 'ok')));
  await step('Omar republie (« Republier la demande », mêmes informations)', async () => {
    const old = await adminRead('requests/prise');
    await assertSucceeds(createRequest('omar', 'prise2', { trade: old.trade,
      description: old.description, address: old.address, at: old.location, price: 150 }));
  });
  await step('Rachid est prévenu de la nouvelle demande', () => waitPush('rachid', 'newRequest'));
  await step('Rachid fait une offre sur la demande republiée', async () => {
    await assertSucceeds(sendOffer('rachid', 'prise2', 150, 15, 'J’arrive avec une prise neuve'));
    await waitPush('omar', 'newOffer');
  });

  // ------------------------------------------------------------------
  title('10. Nadia bloque Karim');
  await step('Nadia bloque Karim', () =>
    assertSucceeds(setDoc(doc(db('nadia'), 'blocks/nadia_karim'),
      { blockerUid: 'nadia', blockedUid: 'karim', blockedName: 'Karim Idrissi', createdAt: serverTimestamp() })));
  await step('Nadia publie une demande de carrelage', () =>
    assertSucceeds(createRequest('nadia', 'carreaux', { trade: 'carrelage',
      description: 'Carreaux cassés dans la salle de bain', address: 'Marshan, Tanger', at: NADIA_HOME, price: 400 })));
  await step('Karim bloqué : pas d’offre possible', () =>
    assertFails(sendOffer('karim', 'carreaux', 350, 30, 'Je peux')));
  await step('Karim bloqué : pas de message possible', () =>
    assertFails(chat('karim', 'carreaux', 'karim', 'nadia', { text: 'Bonjour' })));

  // ------------------------------------------------------------------
  title('11. Tentatives de fraude');
  await step('Prix négatif refusé', () => assertFails(createRequest('omar', 'neg', { trade: 'plomberie',
    description: 'Test de prix négatif ici', address: 'Iberia, Tanger', at: OMAR_HOME, price: -50 })));
  await step('Demande au nom d’un autre client refusée', () => assertFails(setDoc(doc(db('omar'), 'requests/faux'), {
    clientId: 'sara', trade: 'plomberie', description: 'Fausse demande au nom de Sara', photos: [], voiceUrl: null,
    address: 'Malabata', location: SARA_HOME, when: 'now', clientPrice: 100, status: 'open',
    assignedArtisanId: null, acceptedOfferId: null, startCode: null, createdAt: serverTimestamp() })));
  await step('Un client ne peut pas se donner le rôle d’administrateur', () =>
    assertFails(setDoc(doc(db('omar'), 'admins/omar'), { x: 1 })));
  await step('Un artisan ne peut pas se mettre 50 étoiles', () =>
    assertFails(updateDoc(doc(db('karim'), 'artisans/karim'), { ratingSum: 50, ratingCount: 10 })));
  await step('Personne ne lit les signalements sauf l’admin', () =>
    assertFails(getDocs(collection(db('sara'), 'reports'))));

  // ------------------------------------------------------------------
  title('12. Suppression de compte (exigence Google Play)');
  await step('Mehdi demande la suppression de son compte', () =>
    assertSucceeds(setDoc(doc(db('mehdi'), 'deletionRequests/mehdi'), { requestedAt: serverTimestamp() })));
  await step('Profil et fiche artisan effacés par la Cloud Function', async () => {
    const t0 = Date.now();
    while (Date.now() - t0 < 15000) {
      if (!(await adminRead('users/mehdi')) && !(await adminRead('artisans/mehdi'))) return;
      await sleep(500);
    }
    throw new Error('données toujours présentes');
  });

  await env.cleanup();
}

const started = Date.now();
await main().catch((e) => {
  results.push({ section: 'Erreur générale', step: 'La simulation s’est arrêtée', ok: false, detail: String(e?.stack ?? e) });
  console.error(e);
});
const ok = results.filter((r) => r.ok).length;
console.log(`\n=== ${ok}/${results.length} étapes réussies en ${Math.round((Date.now() - started) / 1000)} s ===`);
writeFileSync(process.env.SIM_OUT ?? 'simulation-results.json',
  JSON.stringify({ at: new Date().toISOString(), ok, total: results.length, results }, null, 2));
process.exit(0);
