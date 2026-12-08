// Ajoute les empreintes SHA-1 / SHA-256 de android/fingerprints.json :
//  - dans l'application Android de Firebase (connexion Google, SMS) ;
//  - dans la clé Google Maps (seulement les SHA-1, avec le nom du paquet).
// N'enlève jamais rien : une empreinte déjà présente est laissée telle quelle.
// Droits nécessaires du compte de service : « Firebase Admin » (ou
// « Administrateur Firebase ») et « API Keys Admin ».
import { readFileSync } from 'node:fs';
import { GoogleAuth } from 'google-auth-library';

const PROJECT = 'malam-a1f50';
const cfg = JSON.parse(readFileSync('../android/fingerprints.json', 'utf8'));
const client = await new GoogleAuth({
  scopes: ['https://www.googleapis.com/auth/cloud-platform'],
}).getClient();
const headers = { 'x-goog-user-project': PROJECT };
const hex = (s) => s.replace(/:/g, '').toLowerCase();
const req = (o) => client.request({ headers, ...o }).then((r) => r.data);
const why = (e) =>
  e.response?.status === 403
    ? 'droit manquant (voir les rôles en haut de ce fichier)'
    : `${e.response?.status ?? ''} ${e.response?.data?.error?.message ?? e.message}`;

let failed = false;

// ---------- Firebase ----------
try {
  const apps = await req({
    url: `https://firebase.googleapis.com/v1beta1/projects/${PROJECT}/androidApps`,
  });
  const app = (apps.apps ?? []).find((a) => a.packageName === cfg.package);
  if (!app) throw new Error(`application ${cfg.package} introuvable`);
  const existing = new Set(
    ((await req({ url: `https://firebase.googleapis.com/v1beta1/${app.name}/sha` }))
      .certificates ?? []).map((c) => c.shaHash.toLowerCase()),
  );
  for (const c of cfg.certificates) {
    for (const [type, value] of [['SHA_1', c.sha1], ['SHA_256', c.sha256]]) {
      if (!value) continue;
      if (existing.has(hex(value))) continue;
      await req({
        url: `https://firebase.googleapis.com/v1beta1/${app.name}/sha`,
        method: 'POST',
        data: { shaHash: hex(value), certType: type },
      });
      console.log(`Firebase : ${type} ajoutée (${c.name})`);
    }
  }
  console.log('Firebase : empreintes à jour');
} catch (e) {
  failed = true;
  console.log(`::warning title=Empreintes Firebase::${why(e)}`);
}

// ---------- Clé Google Maps ----------
try {
  const keys = await req({
    url: `https://apikeys.googleapis.com/v2/projects/${PROJECT}/locations/global/keys`,
  });
  const key = (keys.keys ?? []).find((k) => k.displayName === cfg.mapsKeyName);
  if (!key) throw new Error(`clé « ${cfg.mapsKeyName} » introuvable`);
  const restrictions = key.restrictions ?? {};
  const apps = restrictions.androidKeyRestrictions?.allowedApplications ?? [];
  const have = new Set(apps.map((a) => `${a.packageName}|${hex(a.sha1Fingerprint)}`));
  const added = [];
  for (const c of cfg.certificates) {
    if (!c.sha1 || have.has(`${cfg.package}|${hex(c.sha1)}`)) continue;
    apps.push({ packageName: cfg.package, sha1Fingerprint: c.sha1.toUpperCase() });
    added.push(c.name);
  }
  if (added.length) {
    await req({
      url: `https://apikeys.googleapis.com/v2/${key.name}?updateMask=restrictions.androidKeyRestrictions`,
      method: 'PATCH',
      data: { restrictions: { androidKeyRestrictions: { allowedApplications: apps } } },
    });
    console.log(`Clé Maps : ajoutée(s) : ${added.join(', ')}`);
  }
  console.log('Clé Maps : empreintes à jour');
} catch (e) {
  failed = true;
  console.log(`::warning title=Empreintes clé Maps::${why(e)}`);
}

// Un droit manquant ne bloque pas le reste de la publication.
if (failed) console.log('Certaines empreintes n’ont pas pu être vérifiées.');
