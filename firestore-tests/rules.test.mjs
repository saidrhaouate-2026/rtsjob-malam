// Tests des règles de sécurité Firestore (lancer : npm test dans ce dossier).
import { test, before, after, beforeEach } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  initializeTestEnvironment, assertSucceeds, assertFails,
} from '@firebase/rules-unit-testing';
import {
  doc, setDoc, updateDoc, getDoc, writeBatch, serverTimestamp, Timestamp,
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
  b.set(doc(db, 'users/said'), profile('artisan'));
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
