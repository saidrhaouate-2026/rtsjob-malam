import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  chatPreview,
  counterEvent,
  approxPoint,
  distanceKm,
  message,
  publicArtisan,
  retentionCutoff,
  scheduledAction,
  selectArtisans,
  statusEvent,
} from './logic';

const malabata = { lat: 35.778, lng: -5.787 };

test('distance : 0,01° de latitude ≈ 1,1 km', () => {
  assert.ok(Math.abs(distanceKm(malabata, { lat: 35.788, lng: -5.787 }) - 1.11) < 0.02);
});

test('sélection 0–5 km puis 5–10 km, jamais le client', () => {
  const artisans = [
    { uid: 'proche', location: { lat: 35.79, lng: -5.787 } }, // ~1,3 km
    { uid: 'moyen', location: { lat: 35.84, lng: -5.787 } }, // ~6,9 km
    { uid: 'loin', location: { lat: 35.9, lng: -5.787 } }, // ~13,6 km
    { uid: 'client', location: malabata },
    { uid: 'sans-position', location: null },
  ];
  const req = { clientId: 'client', location: malabata };
  assert.deepEqual(selectArtisans(req, artisans, 0, 5).map((a) => a.uid), ['proche']);
  assert.deepEqual(selectArtisans(req, artisans, 5, 10).map((a) => a.uid), ['moyen']);
});

test('messages en français et en arabe', () => {
  const fr = message({ kind: 'newRequest', trade: 'plomberie', km: 1.24, price: 250 }, 'fr');
  assert.equal(fr.title, 'Nouvelle demande de plomberie à 1,2 km');
  assert.equal(fr.body, 'Le client propose 250 DH.');
  const ar = message({ kind: 'newOffer', artisanName: 'Haitam', price: 300 }, 'ar');
  assert.equal(ar.body, 'Haitam يقترح 300 درهم.');
});

test('proposition de prix du client → notifications', () => {
  assert.equal(counterEvent(undefined, 'pending'), 'counterOffer');
  assert.equal(counterEvent('declined', 'pending'), 'counterOffer');
  assert.equal(counterEvent('pending', 'accepted'), 'counterAccepted');
  assert.equal(counterEvent('pending', 'declined'), 'counterDeclined');
  assert.equal(counterEvent('accepted', 'accepted'), null);
  assert.equal(counterEvent(undefined, undefined), null);
  const fr = message({ kind: 'counterOffer', price: 350, offerPrice: 500 }, 'fr');
  assert.equal(fr.title, 'Le client propose 350 DH');
  const ar = message({ kind: 'counterAccepted', artisanName: 'Haitam', price: 350 }, 'ar');
  assert.equal(ar.title, 'Haitam قبل 350 درهم');
  const again = message({ kind: 'offerReconsidered', price: 500 }, 'fr');
  assert.equal(again.title, 'Le client reconsidère votre offre');
});

test('changements de statut → notification', () => {
  assert.equal(statusEvent('open', 'assigned'), 'offerAccepted');
  assert.equal(statusEvent('assigned', 'on_the_way'), 'onTheWay');
  assert.equal(statusEvent('on_the_way', 'on_site'), 'onSite');
  assert.equal(statusEvent('on_site', 'done'), 'done');
  assert.equal(statusEvent('assigned', 'cancelled'), 'cancelled');
  assert.equal(statusEvent('open', 'cancelled'), null);
  assert.equal(statusEvent('open', 'open'), null);
});

test('conservation : 24 mois, fins de mois gérées', () => {
  assert.equal(
    retentionCutoff(new Date('2026-11-29T03:00:00Z')).toISOString(),
    '2024-11-29T03:00:00.000Z',
  );
  assert.equal(
    retentionCutoff(new Date('2028-02-29T03:00:00Z')).toISOString(),
    '2026-02-28T03:00:00.000Z',
  );
});

test('carte : position arrondie, seulement artisans validés et disponibles', () => {
  assert.deepEqual(approxPoint({ lat: 35.77812, lng: -5.78699 }), { lat: 35.78, lng: -5.785 });
  const a = {
    status: 'approved', online: true, trades: ['plomberie'], ratingSum: 9, ratingCount: 2,
    jobsCount: 3, verified: { cin: true },
    location: { lat: 35.77812, lng: -5.78699, geohash: 'evmn4abcd' },
  };
  const p = publicArtisan(a, { firstName: 'Youssef', lastName: 'Alami', phone: '+212600' })!;
  assert.equal(p.firstName, 'Youssef');
  assert.equal(p.cell, 'evmn');
  assert.deepEqual(p.location, { lat: 35.78, lng: -5.785 });
  assert.equal((p as any).phone, undefined);
  assert.equal(publicArtisan({ ...a, online: false }, {}), null);
  assert.equal(publicArtisan({ ...a, status: 'pending' }, {}), null);
});

test('robot de chaque minute : élargir à 5 min, prévenir le client à 30 min', () => {
  const r = { status: 'open', widened: false, noOfferNotified: false };
  assert.equal(scheduledAction({ ...r, ageMin: 3 }), null);
  assert.equal(scheduledAction({ ...r, ageMin: 6 }), 'widen');
  assert.equal(scheduledAction({ ...r, ageMin: 6, widened: true }), null);
  assert.equal(scheduledAction({ ...r, ageMin: 31, widened: true }), 'noOffer');
  assert.equal(scheduledAction({ ...r, ageMin: 31, noOfferNotified: true }), null);
  assert.equal(scheduledAction({ ...r, ageMin: 45 }), null);
  assert.equal(scheduledAction({ ...r, ageMin: 31, status: 'assigned' }), null);
});

test('« Personne n’a répondu » : relancer, ou nouvelle demande après 3 relances', () => {
  const fr = message({ kind: 'noOffer', trade: 'plomberie', relaunchesLeft: 2 }, 'fr');
  assert.equal(fr.title, "Personne n'a encore répondu (plomberie)");
  assert.match(fr.body, /Relancez/);
  const last = message({ kind: 'noOffer', trade: 'plomberie', relaunchesLeft: 0 }, 'ar');
  assert.match(last.body, /انشر طلباً جديداً/);
});

test('discussion : notification du message', () => {
  const fromArtisan = message(
    { kind: 'chatMessage', fromName: 'Youssef', text: 'Quel robinet ?', media: null },
    'fr',
  );
  assert.equal(fromArtisan.title, 'Message de Youssef');
  assert.equal(fromArtisan.body, 'Quel robinet ?');
  const fromClient = message({ kind: 'chatMessage', fromName: null, text: '', media: 'voice' }, 'ar');
  assert.equal(fromClient.title, 'رسالة من الزبون');
  assert.equal(fromClient.body, 'رسالة صوتية');
  assert.equal(chatPreview('x'.repeat(150)).length, 100);
});
