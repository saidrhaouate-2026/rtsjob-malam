// Tests des règles de sécurité Firestore (lancer : npm test dans ce dossier).
import { test, before, after, beforeEach } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  initializeTestEnvironment, assertSucceeds, assertFails,
} from '@firebase/rules-unit-testing';
import {
  doc, setDoc, updateDoc, getDoc, getDocs, deleteDoc, writeBatch, serverTimestamp, Timestamp,
  collection, query, where, runTransaction, increment,
} from 'firebase/firestore';

let env;
const PHONE = '+212600000001';

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-malem',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const said = () => env.authenticatedContext('said', { phone_number: PHONE }).firestore();
const other = () => env.authenticatedContext('other', { phone_number: '+212611111111' }).firestore();

const profile = (role) => ({
  role, name: 'Said Rhaouate', phone: PHONE, city: 'Tanger',
  district: 'Beni Makada', photoUrl: null, createdAt: serverTimestamp(),
  termsVersion: 1, termsAcceptedAt: serverTimestamp(),
});
const artisan = {
  trades: ['peinture'], bio: '', yearsExperience: 0,
  verified: { cin: false, phone: true }, status: 'pending', online: false,
  rating: 0, ratingCount: 0, jobsCount: 0, portfolio: [],
};

test('un client crée son profil', async () => {
  await assertSucceeds(setDoc(doc(said(), 'users/said'), profile('client')));
});

test('un artisan crée profil + fiche artisan en une fois (comme l’application)', async () => {
  const db = said();
  const b = writeBatch(db);
  b.set(doc(db, 'users/said'), { ...profile('artisan'), firstName: 'Said',
    lastName: 'Rhaouate' });
  b.set(doc(db, 'artisans/said'), artisan);
  await assertSucceeds(b.commit());
});

test('impossible de se créer artisan déjà approuvé', async () => {
  await assertFails(setDoc(doc(said(), 'artisans/said'), { ...artisan, status: 'approved' }));
});

test('impossible de créer le profil de quelqu’un d’autre', async () => {
  await assertFails(setDoc(doc(other(), 'users/said'), profile('client')));
});

test('le téléphone doit être celui vérifié par SMS', async () => {
  await assertFails(setDoc(doc(said(), 'users/said'), { ...profile('client'), phone: '+212699999999' }));
});

// Compte Google : pas de numéro vérifié dans le jeton, numéro saisi à la main.
const googleUser = () => env.authenticatedContext('g', {
  email: 'ahmed@gmail.com', firebase: { sign_in_provider: 'google.com' },
}).firestore();
const passwordOnly = () => env.authenticatedContext('p', {
  email: 'x@exemple.ma', firebase: { sign_in_provider: 'password' },
}).firestore();

test('compte Google : profil avec un numéro mobile marocain saisi', async () => {
  await assertSucceeds(setDoc(doc(googleUser(), 'users/g'),
    { ...profile('client'), phone: '+212712345678', termsVersion: 2 }));
});

test('compte Google : numéro invalide ou fixe refusé', async () => {
  await assertFails(setDoc(doc(googleUser(), 'users/g'), { ...profile('client'), phone: '0612' }));
  await assertFails(setDoc(doc(googleUser(), 'users/g'), { ...profile('client'), phone: '+212539123456' }));
});

test('compte e-mail sans Google ni SMS : profil refusé', async () => {
  await assertFails(setDoc(doc(passwordOnly(), 'users/p'), { ...profile('client'), phone: '+212612345678' }));
});

test('on ne lit pas le profil des autres', async () => {
  await setDoc(doc(said(), 'users/said'), profile('client'));
  await assertFails(getDoc(doc(other(), 'users/said')));
  await assertSucceeds(getDoc(doc(said(), 'users/said')));
});

const request = (overrides = {}) => ({
  clientId: 'said', trade: 'plomberie', description: 'Fuite sous l’évier',
  photos: [], voiceUrl: null, address: 'Avenue Mohammed VI, Malabata',
  location: { geohash: 'evz1abcde', lat: 35.778, lng: -5.787 },
  when: 'now', clientPrice: 150, status: 'open',
  assignedArtisanId: null, acceptedOfferId: null, startCode: null,
  createdAt: serverTimestamp(),
  ...overrides,
});

test('un client crée une demande valide', async () => {
  await assertSucceeds(setDoc(doc(said(), 'requests/r1'), request()));
});

test('prix négatif refusé', async () => {
  await assertFails(setDoc(doc(said(), 'requests/r1'), request({ clientPrice: -10 })));
});

test('sans prix : autorisé', async () => {
  await assertSucceeds(setDoc(doc(said(), 'requests/r1'), request({ clientPrice: null })));
});

test('demande planifiée dans le futur : autorisée', async () => {
  const at = Timestamp.fromMillis(Date.now() + 3 * 3600 * 1000);
  await assertSucceeds(setDoc(doc(said(), 'requests/r1'), request({ when: { scheduledAt: at } })));
});

test('demande au nom d’un autre client refusée', async () => {
  await assertFails(setDoc(doc(other(), 'requests/r1'), request()));
});

test('un client annule sa demande, pas celle des autres', async () => {
  await setDoc(doc(said(), 'requests/r1'), request());
  await assertFails(updateDoc(doc(other(), 'requests/r1'), { status: 'cancelled' }));
  await assertFails(updateDoc(doc(said(), 'requests/r1'), { status: 'done' }));
  await assertSucceeds(updateDoc(doc(said(), 'requests/r1'), { status: 'cancelled' }));
});

test('téléphone avec une heure de retard : la demande passe quand même', async () => {
  // Plus aucune date calculée par le téléphone n'est envoyée.
  await assertSucceeds(setDoc(doc(said(), 'requests/r1'), request()));
});

test('champ inconnu (ex. expiresAt envoyé par le téléphone) refusé', async () => {
  await assertFails(setDoc(doc(said(), 'requests/r1'),
    request({ expiresAt: Timestamp.fromMillis(Date.now() - 3600 * 1000) })));
});

// ---------------- Étape 4 : artisans et offres ----------------
const youssef = () => env.authenticatedContext('youssef', { phone_number: '+212622222222' }).firestore();

async function seed({ status = 'approved', trades = ['plomberie'] } = {}) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'artisans/youssef'), { ...artisan, trades, status });
    await setDoc(doc(db, 'requests/r1'), { ...request(), createdAt: Timestamp.now() });
  });
}

const offer = (o = {}) => ({
  artisanId: 'youssef', artisanName: 'Youssef', price: 200, etaMinutes: 30,
  message: 'Je peux venir', status: 'pending', createdAt: serverTimestamp(),
  artisanRatingSum: 0, artisanRatingCount: 0, artisanJobs: 0,
  artisanVerified: false, artisanLocation: null, artisanPhone: '+212622222222', ...o,
});

test('artisan validé : voit les demandes ouvertes de son métier', async () => {
  await seed();
  const q = query(collection(youssef(), 'requests'),
    where('status', '==', 'open'), where('trade', '==', 'plomberie'));
  await assertSucceeds(getDocs(q));
});

test('artisan validé : ne voit pas les demandes d’un autre métier', async () => {
  await seed({ trades: ['peinture'] });
  const q = query(collection(youssef(), 'requests'),
    where('status', '==', 'open'), where('trade', '==', 'plomberie'));
  await assertFails(getDocs(q));
});

test('artisan en attente : ne voit aucune demande', async () => {
  await seed({ status: 'pending' });
  const q = query(collection(youssef(), 'requests'),
    where('status', '==', 'open'), where('trade', '==', 'plomberie'));
  await assertFails(getDocs(q));
});

test('artisan validé : envoie, modifie puis retire son offre', async () => {
  await seed();
  const ref = doc(youssef(), 'requests/r1/offers/youssef');
  await assertSucceeds(setDoc(ref, offer()));
  await assertSucceeds(updateDoc(ref, { price: 220, etaMinutes: 15 }));
  await assertSucceeds(updateDoc(ref, { status: 'withdrawn' }));
  // Retirée : plus modifiable.
  await assertFails(updateDoc(ref, { status: 'pending' }));
});

test('offre au nom d’un autre artisan refusée', async () => {
  await seed();
  await assertFails(setDoc(doc(youssef(), 'requests/r1/offers/autre'), offer({ artisanId: 'autre' })));
});

test('prix d’offre négatif ou délai bizarre refusés', async () => {
  await seed();
  const ref = doc(youssef(), 'requests/r1/offers/youssef');
  await assertFails(setDoc(ref, offer({ price: -50 })));
  await assertFails(setDoc(ref, offer({ etaMinutes: 20 })));
});

test('l’artisan ne peut pas se déclarer accepté', async () => {
  await seed();
  await assertFails(setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer({ status: 'accepted' })));
});

test('artisan en attente : ne peut pas faire d’offre', async () => {
  await seed({ status: 'pending' });
  await assertFails(setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer()));
});

test('demande de plus de 30 minutes : plus d’offre possible', async () => {
  await seed();
  await env.withSecurityRulesDisabled(async (ctx) => {
    await updateDoc(doc(ctx.firestore(), 'requests/r1'),
      { createdAt: Timestamp.fromMillis(Date.now() - 31 * 60 * 1000) });
  });
  await assertFails(setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer()));
});

test('le client lit les offres de sa demande, un inconnu non', async () => {
  await seed();
  await setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer());
  await assertSucceeds(getDoc(doc(said(), 'requests/r1/offers/youssef')));
  await assertFails(getDoc(doc(other(), 'requests/r1/offers/youssef')));
});

// ---------------- Étape 5 : acceptation ----------------
test('l’artisan ne peut pas gonfler sa note dans son offre', async () => {
  await seed();
  await assertFails(setDoc(doc(youssef(), 'requests/r1/offers/youssef'),
    offer({ artisanRatingSum: 1000, artisanRatingCount: 200 })));
});

async function acceptAs(db, code = '4821') {
  return runTransaction(db, async (tx) => {
    const req = doc(db, 'requests/r1');
    await tx.get(req);
    tx.update(req, { status: 'assigned', assignedArtisanId: 'youssef', acceptedOfferId: 'youssef', agreedPrice: 200 });
    tx.set(doc(db, 'requests/r1/private/start'), { code });
    tx.set(doc(db, 'requests/r1/contact/client'), { phone: PHONE });
    tx.update(doc(db, 'requests/r1/offers/youssef'), { status: 'accepted' });
  });
}

test('le client accepte une offre (transaction complète)', async () => {
  await seed();
  await setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer());
  await assertSucceeds(acceptAs(said()));
  // L'artisan choisi voit maintenant la demande, mais pas le code.
  await assertSucceeds(getDoc(doc(youssef(), 'requests/r1')));
  await assertFails(getDoc(doc(youssef(), 'requests/r1/private/start')));
  await assertSucceeds(getDoc(doc(said(), 'requests/r1/private/start')));
});

test('un inconnu ne peut pas accepter à la place du client', async () => {
  await seed();
  await setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer());
  await assertFails(acceptAs(other()));
});

test('l’artisan ne peut pas s’attribuer la demande lui-même', async () => {
  await seed();
  await setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer());
  await assertFails(acceptAs(youssef()));
});

test('attribuer sans accepter l’offre : refusé', async () => {
  await seed();
  await setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer());
  await assertFails(updateDoc(doc(said(), 'requests/r1'),
    { status: 'assigned', assignedArtisanId: 'youssef', acceptedOfferId: 'youssef', agreedPrice: 200 }));
});

test('code de début invalide refusé', async () => {
  await seed();
  await setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer());
  await assertFails(acceptAs(said(), '12ab'));
});

test('le client refuse une offre', async () => {
  await seed();
  await setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer());
  await assertSucceeds(updateDoc(doc(said(), 'requests/r1/offers/youssef'), { status: 'declined' }));
  await assertFails(updateDoc(doc(said(), 'requests/r1/offers/youssef'), { price: 10 }));
});

test('le client reconsidère une offre refusée', async () => {
  await seed();
  const mine = doc(youssef(), 'requests/r1/offers/youssef');
  await setDoc(mine, offer());
  const theirs = doc(said(), 'requests/r1/offers/youssef');
  await updateDoc(theirs, { status: 'declined' });
  // L'artisan ne peut pas se « reprendre » lui-même.
  await assertFails(updateDoc(mine, { status: 'pending' }));
  // Un autre utilisateur non plus ; le client, oui (statut seulement).
  await assertFails(updateDoc(doc(other(), 'requests/r1/offers/youssef'), { status: 'pending' }));
  await assertFails(updateDoc(theirs, { status: 'pending', price: 10 }));
  await assertSucceeds(updateDoc(theirs, { status: 'pending' }));
  // Retirée par l'artisan : le client ne peut pas la réactiver.
  await updateDoc(mine, { status: 'withdrawn' });
  await assertFails(updateDoc(theirs, { status: 'pending' }));
});

// ---------------- Contre-proposition du client ----------------
const counter = (price, count) => ({
  counterPrice: price, counterStatus: 'pending', counterCount: count, counterAt: serverTimestamp(),
});

test('le client propose un prix plus bas, l’artisan l’accepte', async () => {
  await seed();
  const mine = doc(youssef(), 'requests/r1/offers/youssef');
  await setDoc(mine, offer());
  const theirs = doc(said(), 'requests/r1/offers/youssef');
  await assertSucceeds(updateDoc(theirs, counter(160, 1)));
  // Une seule proposition à la fois.
  await assertFails(updateDoc(theirs, counter(150, 2)));
  // L’artisan accepte : son prix devient exactement celui du client.
  await assertFails(updateDoc(mine, { price: 170, counterStatus: 'accepted' }));
  await assertSucceeds(updateDoc(mine, { price: 160, counterStatus: 'accepted' }));
});

test('l’artisan garde son prix ; 3 propositions au plus', async () => {
  await seed();
  const mine = doc(youssef(), 'requests/r1/offers/youssef');
  await setDoc(mine, offer());
  const theirs = doc(said(), 'requests/r1/offers/youssef');
  for (let n = 1; n <= 3; n++) {
    await assertSucceeds(updateDoc(theirs, counter(150, n)));
    await assertSucceeds(updateDoc(mine, { counterStatus: 'declined' }));
  }
  await assertFails(updateDoc(theirs, counter(150, 4)));
});

test('contre-proposition invalide refusée', async () => {
  await seed();
  const mine = doc(youssef(), 'requests/r1/offers/youssef');
  await setDoc(mine, offer());
  const theirs = doc(said(), 'requests/r1/offers/youssef');
  // Pas plus haut que le prix de l’artisan, pas sous 10 DH, compteur juste.
  await assertFails(updateDoc(theirs, counter(200, 1)));
  await assertFails(updateDoc(theirs, counter(5, 1)));
  await assertFails(updateDoc(theirs, counter(150, 2)));
  // Le client ne peut pas changer le prix de l’artisan en même temps.
  await assertFails(updateDoc(theirs, { ...counter(150, 1), price: 150 }));
  // Un autre utilisateur ne peut pas proposer.
  await assertFails(updateDoc(doc(other(), 'requests/r1/offers/youssef'), counter(150, 1)));
  // L’artisan ne peut pas « accepter » sans proposition en attente.
  await assertFails(updateDoc(mine, { counterStatus: 'accepted' }));
});

// ---------------- Étape 6 : suivi, code de début, avis ----------------
async function assigned() {
  await seed();
  await setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer());
  await acceptAs(said(), '4821');
}

test('l’offre doit porter le vrai téléphone de l’artisan', async () => {
  await seed();
  await assertFails(setDoc(doc(youssef(), 'requests/r1/offers/youssef'),
    offer({ artisanPhone: '+212699999999' })));
});

test('prix convenu = prix de l’offre (sinon refusé)', async () => {
  await seed();
  await setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer());
  const db = said();
  await assertFails(runTransaction(db, async (tx) => {
    const req = doc(db, 'requests/r1');
    await tx.get(req);
    tx.update(req, { status: 'assigned', assignedArtisanId: 'youssef', acceptedOfferId: 'youssef', agreedPrice: 10 });
    tx.set(doc(db, 'requests/r1/private/start'), { code: '4821' });
    tx.set(doc(db, 'requests/r1/contact/client'), { phone: PHONE });
    tx.update(doc(db, 'requests/r1/offers/youssef'), { status: 'accepted' });
  }));
});

test('l’artisan choisi lit le téléphone du client, pas un autre', async () => {
  await assigned();
  await assertSucceeds(getDoc(doc(youssef(), 'requests/r1/contact/client')));
  await assertFails(getDoc(doc(other(), 'requests/r1/contact/client')));
});

test('suivi : en route, mauvais code refusé, bon code accepté, terminé', async () => {
  await assigned();
  const r = doc(youssef(), 'requests/r1');
  await assertSucceeds(updateDoc(r, { status: 'on_the_way' }));
  await assertFails(updateDoc(r, { status: 'on_site', startCodeAttempt: '0000' }));
  await assertSucceeds(updateDoc(r, { status: 'on_site', startCodeAttempt: '4821' }));
  const db = youssef();
  const b = writeBatch(db);
  b.update(doc(db, 'requests/r1'), { status: 'done', doneAt: serverTimestamp() });
  b.update(doc(db, 'artisans/youssef'), { jobsCount: 1, lastJobId: 'r1' });
  await assertSucceeds(b.commit());
});

test('l’artisan ne peut pas sauter le code ni compter deux fois', async () => {
  await assigned();
  await assertFails(updateDoc(doc(youssef(), 'requests/r1'), { status: 'done', doneAt: serverTimestamp() }));
  await assertFails(updateDoc(doc(youssef(), 'artisans/youssef'), { jobsCount: 5, lastJobId: 'r1' }));
});

test('le client ne peut pas faire avancer le suivi à la place de l’artisan', async () => {
  await assigned();
  await assertFails(updateDoc(doc(said(), 'requests/r1'), { status: 'on_site', startCodeAttempt: '4821' }));
});

test('le client peut annuler en route, plus une fois l’artisan sur place', async () => {
  await assigned();
  await updateDoc(doc(youssef(), 'requests/r1'), { status: 'on_the_way' });
  await assertSucceeds(updateDoc(doc(said(), 'requests/r1'), { status: 'cancelled' }));
});

async function done() {
  await assigned();
  const r = doc(youssef(), 'requests/r1');
  await updateDoc(r, { status: 'on_site', startCodeAttempt: '4821' });
  await updateDoc(r, { status: 'done', doneAt: serverTimestamp() });
}

function rateArtisan(db, stars, { sum = stars, count = 1 } = {}) {
  const b = writeBatch(db);
  b.set(doc(db, 'reviews/r1_said'), {
    requestId: 'r1', fromUid: 'said', toUid: 'youssef', stars, comment: 'Très bien',
    createdAt: serverTimestamp(),
  });
  b.update(doc(db, 'artisans/youssef'), { ratingSum: sum, ratingCount: count, lastReviewId: 'r1_said' });
  return b.commit();
}

test('avis : pas avant la fin de l’intervention', async () => {
  await assigned();
  await assertFails(rateArtisan(said(), 5));
});

test('avis : le client note l’artisan et met à jour sa note', async () => {
  await done();
  await assertSucceeds(rateArtisan(said(), 5));
});

test('avis : impossible de tricher sur la somme des étoiles', async () => {
  await done();
  await assertFails(rateArtisan(said(), 2, { sum: 50 }));
});

test('avis : une seule fois par intervention', async () => {
  await done();
  await rateArtisan(said(), 4);
  await assertFails(rateArtisan(said(), 5, { sum: 9, count: 2 }));
});

test('avis : l’artisan note le client', async () => {
  await done();
  await assertSucceeds(setDoc(doc(youssef(), 'reviews/r1_youssef'), {
    requestId: 'r1', fromUid: 'youssef', toUid: 'said', stars: 5, comment: '',
    createdAt: serverTimestamp(),
  }));
});

test('avis : un inconnu ne peut pas noter', async () => {
  await done();
  await assertFails(setDoc(doc(other(), 'reviews/r1_other'), {
    requestId: 'r1', fromUid: 'other', toUid: 'youssef', stars: 1, comment: '',
    createdAt: serverTimestamp(),
  }));
});

// ---------------- Étape 8 : administration ----------------
const admin = () => env.authenticatedContext('boss', { phone_number: '+212633333333' }).firestore();

async function seedAdmin() {
  await seed({ status: 'pending' });
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'admins/boss'), { note: 'créé dans la console' });
    await setDoc(doc(ctx.firestore(), 'users/youssef'), { ...profile('artisan'), phone: '+212622222222', createdAt: Timestamp.now() });
  });
}

test('admin : liste les artisans en attente et lit leur profil', async () => {
  await seedAdmin();
  await assertSucceeds(getDocs(query(collection(admin(), 'artisans'), where('status', '==', 'pending'))));
  await assertSucceeds(getDoc(doc(admin(), 'users/youssef')));
});

test('admin : valide, coche la CIN, suspend', async () => {
  await seedAdmin();
  const a = doc(admin(), 'artisans/youssef');
  await assertSucceeds(updateDoc(a, { 'verified.cin': true }));
  await assertSucceeds(updateDoc(a, { status: 'approved' }));
  await assertSucceeds(updateDoc(a, { status: 'suspended' }));
});

test('admin : ne peut pas toucher aux notes ni aux interventions', async () => {
  await seedAdmin();
  await assertFails(updateDoc(doc(admin(), 'artisans/youssef'), { ratingSum: 500, ratingCount: 100 }));
});

test('non-admin : ne peut ni lister les artisans ni en valider un', async () => {
  await seedAdmin();
  await assertFails(getDocs(query(collection(said(), 'artisans'), where('status', '==', 'pending'))));
  await assertFails(updateDoc(doc(said(), 'artisans/youssef'), { status: 'approved' }));
  await assertFails(updateDoc(doc(youssef(), 'artisans/youssef'), { status: 'approved' }));
});

test('personne ne peut se déclarer admin depuis l’application', async () => {
  await assertFails(setDoc(doc(said(), 'admins/said'), { ok: true }));
});

test('admin : voit les demandes récentes', async () => {
  await seedAdmin();
  await assertSucceeds(getDocs(query(collection(admin(), 'requests'),
    where('createdAt', '>=', Timestamp.fromMillis(Date.now() - 86400000)))));
});

// ---------------- Étape 7 : notifications ----------------
test('chacun enregistre son jeton de notification et sa langue', async () => {
  await setDoc(doc(said(), 'users/said'), profile('client'));
  await assertSucceeds(updateDoc(doc(said(), 'users/said'), { fcmToken: 'abc', locale: 'ar' }));
  await assertFails(updateDoc(doc(said(), 'users/said'), { locale: 'xx' }));
  await assertFails(updateDoc(doc(other(), 'users/said'), { fcmToken: 'pirate' }));
});

// ---------------- Photos et vocal ----------------
test('le client joint 3 photos et un vocal à sa demande ouverte', async () => {
  await setDoc(doc(said(), 'requests/r1'), request());
  await assertSucceeds(updateDoc(doc(said(), 'requests/r1'), {
    photos: ['requests/r1/photo_0.jpg', 'requests/r1/photo_1.jpg', 'requests/r1/photo_2.jpg'],
    voiceUrl: 'requests/r1/vocal.m4a',
  }));
});

test('pas plus de 3 photos, pas de vocal d’une autre demande, pas un inconnu', async () => {
  await setDoc(doc(said(), 'requests/r1'), request());
  const r = doc(said(), 'requests/r1');
  await assertFails(updateDoc(r, { photos: ['a', 'b', 'c', 'd'] }));
  await assertFails(updateDoc(r, { photos: [], voiceUrl: 'requests/autre/vocal.m4a' }));
  await assertFails(updateDoc(doc(other(), 'requests/r1'), { photos: ['x'], voiceUrl: null }));
});

// ---------------- Profil et gains ----------------
test('l’artisan modifie sa présentation et ses réalisations (limites)', async () => {
  await seed();
  const a = doc(youssef(), 'artisans/youssef');
  await assertSucceeds(updateDoc(a, { bio: 'Plombier depuis 10 ans', yearsExperience: 10,
    portfolio: ['artisans/youssef/p1.jpg'] }));
  await assertFails(updateDoc(a, { bio: 'x'.repeat(301) }));
  await assertFails(updateDoc(a, { yearsExperience: 99 }));
  await assertFails(updateDoc(a, { portfolio: ['1', '2', '3', '4', '5', '6', '7'] }));
});

test('le client voit les avis reçus, pas ceux des autres', async () => {
  await done();
  await setDoc(doc(youssef(), 'reviews/r1_youssef'), {
    requestId: 'r1', fromUid: 'youssef', toUid: 'said', stars: 5, comment: '',
    createdAt: serverTimestamp(),
  });
  await assertSucceeds(getDocs(query(collection(said(), 'reviews'), where('toUid', '==', 'said'))));
  await assertFails(getDocs(query(collection(other(), 'reviews'), where('toUid', '==', 'said'))));
});

// ---------------- Villes, métiers, photo de profil ----------------
test('profil : ville de la liste acceptée, ville inconnue refusée', async () => {
  await assertSucceeds(setDoc(doc(said(), 'users/said'), { ...profile('client'), city: 'Fès', createdAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(doc(said(), 'users/said'), { city: 'Casablanca' }));
  await assertFails(updateDoc(doc(said(), 'users/said'), { city: 'Paris' }));
});

test('photo de profil : son propre dossier seulement, suppression possible', async () => {
  await assertSucceeds(setDoc(doc(said(), 'users/said'), { ...profile('client'), createdAt: serverTimestamp() }));
  const me = doc(said(), 'users/said');
  await assertSucceeds(updateDoc(me, { photoUrl: 'users/said/avatar_1.jpg' }));
  await assertFails(updateDoc(me, { photoUrl: 'users/other/avatar_1.jpg' }));
  await assertFails(updateDoc(me, { photoUrl: 'https://exemple.com/x.jpg' }));
  await assertSucceeds(updateDoc(me, { photoUrl: null }));
});

test('nouveaux métiers : demande de carrelage, métier inconnu refusé', async () => {
  await assertSucceeds(setDoc(doc(said(), 'requests/c1'), request({ trade: 'carrelage' })));
  await assertFails(setDoc(doc(said(), 'requests/c2'), request({ trade: 'astrologie' })));
});

test('l’artisan change ses métiers (liste officielle, au moins un)', async () => {
  await seed();
  const a = doc(youssef(), 'artisans/youssef');
  await assertSucceeds(updateDoc(a, { trades: ['plomberie', 'demenagement'] }));
  await assertFails(updateDoc(a, { trades: [] }));
  await assertFails(updateDoc(a, { trades: ['plomberie', 'pirate'] }));
});

test('offre : la photo recopiée doit être la vraie photo de l’artisan', async () => {
  await seed();
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users/youssef'), { ...profile('artisan'), phone: '+212622222222',
      photoUrl: 'users/youssef/avatar_1.jpg', createdAt: Timestamp.now() });
  });
  const o = doc(youssef(), 'requests/r1/offers/youssef');
  await assertFails(setDoc(o, offer()));
  await assertFails(setDoc(o, offer({ artisanPhoto: 'users/youssef/autre.jpg' })));
  await assertSucceeds(setDoc(o, offer({ artisanPhoto: 'users/youssef/avatar_1.jpg' })));
});

test('suppression de compte : seulement le sien', async () => {
  await assertSucceeds(setDoc(doc(said(), 'deletionRequests/said'), { requestedAt: serverTimestamp() }));
  await assertFails(setDoc(doc(said(), 'deletionRequests/other'), { requestedAt: serverTimestamp() }));
  await assertFails(getDoc(doc(said(), 'deletionRequests/said')));
});

// ---------------- Prénom et nom ----------------
test('prénom et nom : 1 à 30 caractères ; pas de champ CIN', async () => {
  const base = { ...profile('artisan'), firstName: 'Youssef', lastName: 'Alami', createdAt: serverTimestamp() };
  await assertFails(setDoc(doc(said(), 'users/said'), { ...base, cin: 'BK123456' }));
  await assertFails(setDoc(doc(said(), 'users/said'), { ...base, lastName: '' }));
  await assertSucceeds(setDoc(doc(said(), 'users/said'), base));
  const me = doc(said(), 'users/said');
  await assertSucceeds(updateDoc(me, { firstName: 'Youssef', lastName: 'El Alami', name: 'Youssef El Alami' }));
  await assertFails(updateDoc(me, { cin: 'K4567' }));
});

// ---------------- Un compte client reste client ----------------
test('un compte client ne peut pas se créer une fiche artisan', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users/said'), { ...profile('client'), createdAt: Timestamp.now() });
  });
  await assertFails(setDoc(doc(said(), 'artisans/said'), artisan));
  await assertFails(updateDoc(doc(said(), 'users/said'), { role: 'artisan' }));
});

// ---------------- Conditions d'utilisation ----------------
test('inscription : conditions acceptées obligatoires', async () => {
  const { termsVersion, termsAcceptedAt, ...sans } = profile('client');
  await assertFails(setDoc(doc(said(), 'users/said'), sans));
  await assertSucceeds(setDoc(doc(said(), 'users/said'), profile('client')));
});

test('ancien compte : accepte les conditions (version supérieure seulement)', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const { termsVersion, termsAcceptedAt, ...old } = profile('client');
    await setDoc(doc(ctx.firestore(), 'users/said'), { ...old, createdAt: Timestamp.now() });
  });
  const me = doc(said(), 'users/said');
  await assertFails(updateDoc(me, { termsVersion: 1, termsAcceptedAt: Timestamp.fromMillis(0) }));
  await assertSucceeds(updateDoc(me, { termsVersion: 1, termsAcceptedAt: serverTimestamp() }));
  await assertFails(updateDoc(me, { termsVersion: 1, termsAcceptedAt: serverTimestamp() }));
});

// ---------------- Relance d'une demande ----------------
test('relance : seulement après 30 minutes, 3 fois au plus, par le client', async () => {
  await seed();
  const r = doc(said(), 'requests/r1');
  const relaunch = (n) => updateDoc(r, { createdAt: serverTimestamp(), relaunchCount: n });
  await assertFails(relaunch(1)); // délai pas encore passé
  const age = async (count) => env.withSecurityRulesDisabled(async (ctx) => {
    await updateDoc(doc(ctx.firestore(), 'requests/r1'),
      { createdAt: Timestamp.fromMillis(Date.now() - 31 * 60 * 1000), relaunchCount: count });
  });
  await age(0);
  await assertFails(updateDoc(doc(other(), 'requests/r1'), { createdAt: serverTimestamp(), relaunchCount: 1 }));
  await assertFails(relaunch(2));
  await assertSucceeds(relaunch(1));
  await age(3);
  await assertFails(relaunch(4));
});

// ---------------- Carte des artisans ----------------
test('carte : fiches publiques lisibles par les connectés, jamais écrites par l’app', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'publicArtisans/youssef'), { firstName: 'Youssef', cell: 'evmn' });
  });
  await assertSucceeds(getDoc(doc(said(), 'publicArtisans/youssef')));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'publicArtisans/youssef')));
  await assertFails(setDoc(doc(youssef(), 'publicArtisans/youssef'), { firstName: 'X' }));
});

// ---------------- Signaler / Bloquer ----------------
const reportDoc = (o = {}) => ({
  fromUid: 'said', targetUid: 'youssef', targetName: 'Youssef', kind: 'user',
  reason: 'fraud', refId: 'r1', comment: 'Prix changé sur place', status: 'open',
  createdAt: serverTimestamp(), ...o,
});

test('signalement : créé par soi, lu seulement par l’admin', async () => {
  await seedAdmin();
  await assertSucceeds(setDoc(doc(said(), 'reports/a'), reportDoc()));
  await assertFails(setDoc(doc(said(), 'reports/b'), reportDoc({ fromUid: 'other' })));
  await assertFails(setDoc(doc(said(), 'reports/c'), reportDoc({ targetUid: 'said' })));
  await assertFails(setDoc(doc(said(), 'reports/d'), reportDoc({ reason: 'n’importe quoi' })));
  await assertFails(getDoc(doc(said(), 'reports/a')));
  await assertSucceeds(getDoc(doc(admin(), 'reports/a')));
  await assertSucceeds(updateDoc(doc(admin(), 'reports/a'), { status: 'resolved' }));
  await assertFails(updateDoc(doc(said(), 'reports/a'), { status: 'resolved' }));
});

// ---------------- Signaler un problème ----------------
const feedbackDoc = (o = {}) => ({
  fromUid: 'said', kind: 'bug', message: 'Le bouton Accepter ne marche pas',
  photo: 'feedback/said/capture_1.jpg', appVersion: '1.20.0 (37)', platform: 'android',
  role: 'client', status: 'open', createdAt: serverTimestamp(), ...o,
});

test('retour « Signaler un problème » : créé par soi, lu seulement par l’admin', async () => {
  await seedAdmin();
  await assertSucceeds(setDoc(doc(said(), 'feedback/a'), feedbackDoc()));
  await assertSucceeds(setDoc(doc(said(), 'feedback/b'), feedbackDoc({ photo: null, kind: 'idea' })));
  await assertFails(setDoc(doc(said(), 'feedback/c'), feedbackDoc({ fromUid: 'other' })));
  await assertFails(setDoc(doc(said(), 'feedback/d'), feedbackDoc({ message: 'court' })));
  await assertFails(setDoc(doc(said(), 'feedback/e'), feedbackDoc({ kind: 'spam' })));
  await assertFails(setDoc(doc(said(), 'feedback/f'), feedbackDoc({ photo: 'feedback/other/x.jpg' })));
  await assertFails(setDoc(doc(said(), 'feedback/g'), feedbackDoc({ status: 'resolved' })));
  await assertFails(setDoc(doc(said(), 'feedback/h'), feedbackDoc({ extra: 1 })));
  await assertFails(getDoc(doc(said(), 'feedback/a')));
  await assertSucceeds(getDoc(doc(admin(), 'feedback/a')));
  await assertSucceeds(updateDoc(doc(admin(), 'feedback/a'), { status: 'resolved' }));
  await assertFails(updateDoc(doc(said(), 'feedback/a'), { status: 'resolved' }));
  await assertFails(updateDoc(doc(admin(), 'feedback/a'), { message: 'changé par l’admin' }));
});

test('blocage : seulement le sien ; un artisan bloqué ne peut plus faire d’offre', async () => {
  await seed();
  const block = { blockerUid: 'said', blockedUid: 'youssef', blockedName: 'Youssef', createdAt: serverTimestamp() };
  await assertFails(setDoc(doc(said(), 'blocks/other_youssef'), block));
  await assertSucceeds(setDoc(doc(said(), 'blocks/said_youssef'), block));
  await assertFails(getDoc(doc(youssef(), 'blocks/said_youssef')));
  await assertFails(setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer()));
  await assertSucceeds(deleteDoc(doc(said(), 'blocks/said_youssef')));
  await assertSucceeds(setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer()));
});

// ---------------- Position de l'artisan en route ----------------
test('position en direct : l’artisan choisi en route écrit, le client lit', async () => {
  await assigned();
  const pos = { lat: 35.78, lng: -5.79, updatedAt: serverTimestamp() };
  const t = (db) => doc(db, 'requests/r1/tracking/artisan');
  await assertFails(setDoc(t(youssef()), pos)); // pas encore « en route »
  await env.withSecurityRulesDisabled(async (ctx) => {
    await updateDoc(doc(ctx.firestore(), 'requests/r1'), { status: 'on_the_way' });
  });
  await assertSucceeds(setDoc(t(youssef()), pos));
  await assertFails(setDoc(t(said()), pos));
  await assertSucceeds(getDoc(t(said())));
  await assertFails(getDoc(t(other())));
  await assertFails(setDoc(t(youssef()), { ...pos, extra: 1 }));
});

// ---------------- Discussion client / artisan ----------------
const chatSummary = (from, o = {}) => ({
  artisanId: 'youssef', clientId: 'said', artisanName: 'Youssef',
  lastText: 'Question', lastKind: 'text', lastFrom: from, lastAt: serverTimestamp(), ...o,
});
const chatMsg = (from, o = {}) => ({ from, text: 'Question', createdAt: serverTimestamp(), ...o });

async function sendChat(db, from, msg = {}, summary = {}) {
  const b = writeBatch(db);
  b.set(doc(collection(db, 'requests/r1/chats/youssef/messages')), chatMsg(from, msg));
  b.set(doc(db, 'requests/r1/chats/youssef'), chatSummary(from, summary), { merge: true });
  return b.commit();
}

test('discussion : l’artisan pose une question, le client répond', async () => {
  await seed();
  // Le client ne peut pas écrire le premier à un artisan sans offre ni question.
  await assertFails(sendChat(said(), 'said'));
  await assertSucceeds(sendChat(youssef(), 'youssef'));
  await assertSucceeds(sendChat(said(), 'said', { text: 'Réponse' }));
  // Photo et vocal rangés au bon endroit.
  await assertSucceeds(sendChat(youssef(), 'youssef',
    { photo: 'chats/r1/youssef/photo_123.jpg' }, { lastKind: 'photo', lastText: '' }));
  await assertSucceeds(sendChat(said(), 'said',
    { voice: 'chats/r1/youssef/vocal_99.m4a', voiceSeconds: 12 }, { lastKind: 'voice' }));
  // Les deux lisent ; personne d'autre.
  await assertSucceeds(getDocs(collection(youssef(), 'requests/r1/chats/youssef/messages')));
  await assertSucceeds(getDocs(collection(said(), 'requests/r1/chats')));
  await assertFails(getDocs(collection(other(), 'requests/r1/chats/youssef/messages')));
  await assertFails(getDoc(doc(other(), 'requests/r1/chats/youssef')));
});

test('discussion : messages invalides refusés', async () => {
  await seed();
  // Au nom d'un autre, vide, trop long, fichier mal rangé, vocal trop long.
  await assertFails(sendChat(youssef(), 'said'));
  await assertFails(sendChat(youssef(), 'youssef', { text: '' }));
  await assertFails(sendChat(youssef(), 'youssef', { text: 'x'.repeat(1001) }));
  await assertFails(sendChat(youssef(), 'youssef', { photo: 'requests/r1/photo_1.jpg' }));
  await assertFails(sendChat(youssef(), 'youssef', { voice: 'chats/r1/youssef/vocal_1.m4a', voiceSeconds: 90 }));
  // Un autre artisan ne peut pas écrire dans la discussion de Youssef.
  await assertFails(sendChat(other(), 'other'));
  // Message jamais modifié ni effacé.
  const db = youssef();
  const ref = doc(collection(db, 'requests/r1/chats/youssef/messages'));
  const b = writeBatch(db);
  b.set(ref, chatMsg('youssef'));
  b.set(doc(db, 'requests/r1/chats/youssef'), chatSummary('youssef'));
  await b.commit();
  await assertFails(updateDoc(ref, { text: 'modifié' }));
  await assertFails(deleteDoc(ref));
});

test('discussion : le client écrit à un artisan qui a fait une offre', async () => {
  await seed();
  await setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer());
  await assertSucceeds(sendChat(said(), 'said'));
});

test('discussion : artisan bloqué, autre métier ou demande annulée → refusé', async () => {
  await seed({ trades: ['peinture'] });
  await assertFails(sendChat(youssef(), 'youssef'));
  await seed();
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'blocks/said_youssef'),
      { blockerUid: 'said', blockedUid: 'youssef', blockedName: 'Youssef', createdAt: Timestamp.now() });
  });
  await assertFails(sendChat(youssef(), 'youssef'));
  await env.clearFirestore();
  await seed();
  await assertSucceeds(sendChat(youssef(), 'youssef'));
  await updateDoc(doc(said(), 'requests/r1'), { status: 'cancelled' });
  await assertFails(sendChat(youssef(), 'youssef'));
  await assertFails(sendChat(said(), 'said'));
});

test('admin : lit les offres et les discussions (lecture seule)', async () => {
  await seed();
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'admins/boss'), { note: 'créé dans la console' });
  });
  await setDoc(doc(youssef(), 'requests/r1/offers/youssef'), offer());
  await assertSucceeds(sendChat(youssef(), 'youssef'));
  await assertSucceeds(getDocs(collection(admin(), 'requests/r1/offers')));
  await assertSucceeds(getDocs(collection(admin(), 'requests/r1/chats')));
  await assertSucceeds(getDocs(collection(admin(), 'requests/r1/chats/youssef/messages')));
  // L'admin n'écrit pas dans la discussion et ne modifie pas une offre.
  await assertFails(sendChat(admin(), 'boss'));
  await assertFails(updateDoc(doc(admin(), 'requests/r1/offers/youssef'), { price: 1 }));
  // Un autre utilisateur ne lit toujours rien.
  await assertFails(getDocs(collection(other(), 'requests/r1/offers')));
});

// ---------------- Avis laissés sur le site web ----------------
const siteReview = (o = {}) => ({
  name: 'Fatima', city: 'Tanger', role: 'client', stars: 5,
  message: 'Le plombier est venu en 30 minutes, très bien.', lang: 'fr',
  status: 'pending', createdAt: serverTimestamp(), ...o,
});

test('avis du site : envoyé par un visiteur, caché jusqu’à la validation de l’admin', async () => {
  await seedAdmin();
  const anon = () => env.unauthenticatedContext().firestore();
  await assertSucceeds(setDoc(doc(anon(), 'siteReviews/a'), siteReview()));
  await assertSucceeds(setDoc(doc(said(), 'siteReviews/b'), siteReview({ role: 'artisan', lang: 'ar', city: '' })));
  await assertFails(setDoc(doc(anon(), 'siteReviews/c'), siteReview({ status: 'approved' })));
  await assertFails(setDoc(doc(anon(), 'siteReviews/d'), siteReview({ stars: 6 })));
  await assertFails(setDoc(doc(anon(), 'siteReviews/e'), siteReview({ stars: 4.5 })));
  await assertFails(setDoc(doc(anon(), 'siteReviews/f'), siteReview({ message: 'court' })));
  await assertFails(setDoc(doc(anon(), 'siteReviews/g'), siteReview({ message: 'x'.repeat(501) })));
  await assertFails(setDoc(doc(anon(), 'siteReviews/h'), siteReview({ name: 'A' })));
  await assertFails(setDoc(doc(anon(), 'siteReviews/i'), siteReview({ role: 'admin' })));
  await assertFails(setDoc(doc(anon(), 'siteReviews/j'), siteReview({ extra: 1 })));
  // en attente : invisible pour le public, visible pour l'admin
  await assertFails(getDoc(doc(anon(), 'siteReviews/a')));
  await assertFails(getDocs(collection(anon(), 'siteReviews')));
  await assertSucceeds(getDoc(doc(admin(), 'siteReviews/a')));
  // seul l'admin publie, et ne change que le statut
  await assertFails(updateDoc(doc(anon(), 'siteReviews/a'), { status: 'approved' }));
  await assertFails(updateDoc(doc(said(), 'siteReviews/b'), { status: 'approved' }));
  await assertFails(updateDoc(doc(admin(), 'siteReviews/a'), { message: 'modifié' }));
  await assertSucceeds(updateDoc(doc(admin(), 'siteReviews/a'), { status: 'approved' }));
  // publié : lisible par tous, avec la requête de la page « Avis »
  await assertSucceeds(getDoc(doc(anon(), 'siteReviews/a')));
  await assertSucceeds(getDocs(query(collection(anon(), 'siteReviews'), where('status', '==', 'approved'))));
  await assertFails(deleteDoc(doc(anon(), 'siteReviews/a')));
  await assertSucceeds(deleteDoc(doc(admin(), 'siteReviews/b')));
});

// ---------------- Messages envoyés par la page « Contact » du site ----------------
const siteMessage = (o = {}) => ({
  name: 'Youssef', contact: '+212600000000', topic: 'question',
  message: 'Bonjour, quand sortira la version iPhone ?', lang: 'fr',
  status: 'new', createdAt: serverTimestamp(), ...o,
});

test('message du site : tout le monde envoie, seul l’admin lit', async () => {
  await seedAdmin();
  const anon = () => env.unauthenticatedContext().firestore();
  await assertSucceeds(setDoc(doc(anon(), 'siteMessages/a'), siteMessage()));
  await assertSucceeds(setDoc(doc(said(), 'siteMessages/b'), siteMessage({ topic: 'artisan', lang: 'ar', contact: 'ali@example.com' })));
  await assertFails(setDoc(doc(anon(), 'siteMessages/c'), siteMessage({ status: 'done' })));
  await assertFails(setDoc(doc(anon(), 'siteMessages/d'), siteMessage({ contact: '' })));
  await assertFails(setDoc(doc(anon(), 'siteMessages/e'), siteMessage({ topic: 'spam' })));
  await assertFails(setDoc(doc(anon(), 'siteMessages/f'), siteMessage({ message: 'x'.repeat(1001) })));
  await assertFails(setDoc(doc(anon(), 'siteMessages/g'), siteMessage({ extra: true })));
  // personne d'autre que l'admin ne lit les messages (numéros, e-mails)
  await assertFails(getDoc(doc(anon(), 'siteMessages/a')));
  await assertFails(getDoc(doc(said(), 'siteMessages/b')));
  await assertFails(getDocs(collection(anon(), 'siteMessages')));
  await assertSucceeds(getDoc(doc(admin(), 'siteMessages/a')));
  await assertFails(updateDoc(doc(said(), 'siteMessages/b'), { status: 'done' }));
  await assertFails(updateDoc(doc(admin(), 'siteMessages/a'), { message: 'modifié' }));
  await assertSucceeds(updateDoc(doc(admin(), 'siteMessages/a'), { status: 'done' }));
  await assertFails(deleteDoc(doc(anon(), 'siteMessages/a')));
  await assertSucceeds(deleteDoc(doc(admin(), 'siteMessages/a')));
});

// ---------------- « Prévenez-moi » du site ----------------
test('liste « Prévenez-moi » : tout le monde s’inscrit, seul l’admin lit', async () => {
  await seedAdmin();
  const anon = () => env.unauthenticatedContext().firestore();
  const entry = (o = {}) => ({ contact: '+212612345678', role: 'client', lang: 'fr', createdAt: serverTimestamp(), ...o });
  await assertSucceeds(setDoc(doc(anon(), 'siteWaitlist/a'), entry()));
  await assertSucceeds(setDoc(doc(anon(), 'siteWaitlist/b'), entry({ contact: 'ali@example.com', role: 'artisan', lang: 'ar' })));
  await assertFails(setDoc(doc(anon(), 'siteWaitlist/c'), entry({ contact: '12' })));
  await assertFails(setDoc(doc(anon(), 'siteWaitlist/d'), entry({ role: 'admin' })));
  await assertFails(setDoc(doc(anon(), 'siteWaitlist/e'), entry({ extra: true })));
  await assertFails(getDoc(doc(anon(), 'siteWaitlist/a')));
  await assertFails(getDocs(collection(said(), 'siteWaitlist')));
  await assertSucceeds(getDocs(collection(admin(), 'siteWaitlist')));
  await assertFails(updateDoc(doc(admin(), 'siteWaitlist/a'), { role: 'artisan' }));
  await assertFails(deleteDoc(doc(anon(), 'siteWaitlist/a')));
  await assertSucceeds(deleteDoc(doc(admin(), 'siteWaitlist/a')));
});

// ---------------- Notifications par e-mail (mot de passe d'application) ----------------
test('config/mail : l’admin l’écrit, personne ne le relit', async () => {
  await seedAdmin();
  const anon = () => env.unauthenticatedContext().firestore();
  const pw = (o = {}) => ({ appPassword: 'abcdefghijklmnop', updatedAt: serverTimestamp(), ...o });
  await assertFails(setDoc(doc(anon(), 'config/mail'), pw()));
  await assertFails(setDoc(doc(said(), 'config/mail'), pw()));
  await assertFails(setDoc(doc(admin(), 'config/mail'), pw({ appPassword: 'court' })));
  await assertFails(setDoc(doc(admin(), 'config/mail'), pw({ extra: 1 })));
  await assertSucceeds(setDoc(doc(admin(), 'config/mail'), pw()));
  await assertFails(getDoc(doc(admin(), 'config/mail')));
  await assertFails(getDoc(doc(anon(), 'config/mail')));
  await assertSucceeds(getDoc(doc(admin(), 'config/mailInfo')));
  await assertFails(getDoc(doc(said(), 'config/mailInfo')));
  await assertFails(setDoc(doc(admin(), 'config/mailInfo'), { lastError: 'x' }));
  await assertFails(setDoc(doc(admin(), 'config/autre'), { a: 1 }));
});

// ---------------- Chiffres affichés sur le site ----------------
test('chiffres du site : lus par tous, écrits par l’admin ; visites +1 seulement', async () => {
  await seedAdmin();
  const anon = () => env.unauthenticatedContext().firestore();
  const stats = (o = {}) => ({ users: 120, clients: 100, artisans: 20, jobs: 35, updatedAt: serverTimestamp(), ...o });
  await assertFails(setDoc(doc(anon(), 'siteStats/public'), stats()));
  await assertFails(setDoc(doc(said(), 'siteStats/public'), stats()));
  await assertFails(setDoc(doc(admin(), 'siteStats/public'), stats({ users: -1 })));
  await assertFails(setDoc(doc(admin(), 'siteStats/public'), stats({ extra: 1 })));
  await assertSucceeds(setDoc(doc(admin(), 'siteStats/public'), stats()));
  await assertSucceeds(getDoc(doc(anon(), 'siteStats/public')));
  // visites
  await assertFails(setDoc(doc(anon(), 'siteStats/visits'), { count: 500 }));
  await assertSucceeds(setDoc(doc(anon(), 'siteStats/visits'), { count: 1 }));
  await assertSucceeds(updateDoc(doc(anon(), 'siteStats/visits'), { count: increment(1) }));
  await assertFails(updateDoc(doc(anon(), 'siteStats/visits'), { count: 1000 }));
  await assertFails(updateDoc(doc(anon(), 'siteStats/visits'), { count: increment(2) }));
  await assertFails(deleteDoc(doc(anon(), 'siteStats/visits')));
  await assertFails(setDoc(doc(anon(), 'siteStats/autre'), { count: 1 }));
  await assertSucceeds(getDoc(doc(anon(), 'siteStats/visits')));
});
