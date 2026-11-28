// Crée l'espace Storage par défaut du projet (europe-west1) s'il n'existe
// pas encore. Sans effet s'il existe déjà.
// Identifiants : GOOGLE_APPLICATION_CREDENTIALS (clé du compte de service).
import { GoogleAuth } from 'google-auth-library';

const PROJECT = 'malam-a1f50';
const client = await new GoogleAuth({
  scopes: ['https://www.googleapis.com/auth/cloud-platform'],
}).getClient();
const url = `https://firebasestorage.googleapis.com/v1alpha/projects/${PROJECT}/defaultBucket`;

try {
  const existing = (await client.request({ url })).data;
  console.log('Storage existe déjà :', existing.bucket?.name ?? existing.name);
  process.exit(0);
} catch (e) {
  if (e.response?.status !== 404) {
    console.error('Lecture impossible :', e.response?.data?.error?.message ?? e.message);
    process.exit(1);
  }
}

try {
  const created = (
    await client.request({
      method: 'POST',
      url,
      data: { location: 'EUROPE-WEST1' },
    })
  ).data;
  console.log('Storage créé :', created.bucket?.name ?? created.name, created.location ?? '');
} catch (e) {
  console.error('Création impossible :', e.response?.data?.error?.message ?? e.message);
  process.exit(1);
}
