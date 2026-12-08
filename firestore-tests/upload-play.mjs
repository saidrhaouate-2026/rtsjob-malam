// Envoie le fichier AAB dans Google Play, piste « Internal testing ».
// Usage : node upload-play.mjs <fichier.aab> [notes.txt]
// Le compte de service doit être invité dans Play Console (Utilisateurs et
// autorisations) avec le droit de publier sur les pistes de test.
import { readFileSync } from 'node:fs';
import { GoogleAuth } from 'google-auth-library';

const PACKAGE = 'ma.rtsjob.malem';
const TRACK = process.env.PLAY_TRACK || 'internal';
const [aab, notesFile] = process.argv.slice(2);
const notes = notesFile ? readFileSync(notesFile, 'utf8').trim().slice(0, 500) : '';

const client = await new GoogleAuth({
  scopes: ['https://www.googleapis.com/auth/androidpublisher'],
}).getClient();
const base = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${PACKAGE}`;
const req = (o) => client.request(o).then((r) => r.data);

try {
  const edit = await req({ url: `${base}/edits`, method: 'POST', data: {} });
  console.log('Envoi du fichier AAB…');
  const bundle = await req({
    url: `https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/${PACKAGE}/edits/${edit.id}/bundles?uploadType=media`,
    method: 'POST',
    headers: { 'Content-Type': 'application/octet-stream' },
    body: readFileSync(aab),
    timeout: 600000,
  });
  console.log(`Version ${bundle.versionCode} envoyée`);
  const release = (status) => ({
    track: TRACK,
    releases: [{
      versionCodes: [String(bundle.versionCode)],
      status,
      ...(notes ? { releaseNotes: [{ language: 'fr-FR', text: notes }] } : {}),
    }],
  });
  try {
    await req({ url: `${base}/edits/${edit.id}/tracks/${TRACK}`, method: 'PUT', data: release('completed') });
  } catch (e) {
    // Application jamais publiée : Google n'accepte que des brouillons.
    if (!/draft/i.test(e.response?.data?.error?.message ?? '')) throw e;
    await req({ url: `${base}/edits/${edit.id}/tracks/${TRACK}`, method: 'PUT', data: release('draft') });
    console.log('Créée en brouillon : à publier dans Play Console.');
  }
  await req({ url: `${base}/edits/${edit.id}:commit`, method: 'POST' });
  console.log(`::notice title=Google Play::Version ${bundle.versionCode} publiée sur la piste ${TRACK}`);
} catch (e) {
  const msg = e.response?.data?.error?.message ?? e.message;
  console.log(`::error title=Google Play::${msg}`);
  if (e.response?.status === 403 || e.response?.status === 401) {
    console.log('Le compte de service n’est pas (encore) invité dans Play Console, ou l’API Google Play Android Developer n’est pas activée.');
  }
  process.exit(1);
}
