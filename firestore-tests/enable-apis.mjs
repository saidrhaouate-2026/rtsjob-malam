// Active les services Google nécessaires aux Cloud Functions (sans effet
// s'ils le sont déjà). Identifiants : GOOGLE_APPLICATION_CREDENTIALS.
import { GoogleAuth } from 'google-auth-library';

const PROJECT = 'malam-a1f50';
const APIS = [
  'cloudbilling.googleapis.com',
  'firebasestorage.googleapis.com',
  'firebasehosting.googleapis.com',
  // Connexion par SMS sur Android : vérification de l'application.
  'playintegrity.googleapis.com',
  'identitytoolkit.googleapis.com',
  // Carte des artisans dans l'application Android.
  'maps-android-backend.googleapis.com',
  // Envoi automatique des versions dans Google Play.
  'androidpublisher.googleapis.com',
  // Ajout automatique des empreintes SHA-1 dans la clé Google Maps.
  'apikeys.googleapis.com',
];

const client = await new GoogleAuth({
  scopes: ['https://www.googleapis.com/auth/cloud-platform'],
}).getClient();

for (const api of APIS) {
  const url = `https://serviceusage.googleapis.com/v1/projects/${PROJECT}/services/${api}`;
  const state = (await client.request({ url })).data.state;
  if (state === 'ENABLED') {
    console.log(`${api} : déjà activé`);
    continue;
  }
  await client.request({ method: 'POST', url: `${url}:enable` });
  console.log(`${api} : activation demandée`);
  // Attendre que l'activation soit effective (jusqu'à 2 minutes).
  for (let i = 0; i < 24; i++) {
    await new Promise((r) => setTimeout(r, 5000));
    if ((await client.request({ url })).data.state === 'ENABLED') break;
  }
  console.log(`${api} : activé`);
}
