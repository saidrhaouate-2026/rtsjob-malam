// Publie les règles directement via l'API Firebase Rules (sans passer par la
// vérification des services de « firebase deploy »).
// Usage : node deploy-rules.mjs <firestore|storage>
// Identifiants : GOOGLE_APPLICATION_CREDENTIALS (clé du compte de service).
import { readFileSync } from 'node:fs';
import { GoogleAuth } from 'google-auth-library';

const PROJECT = 'malam-a1f50';
const BUCKET = `${PROJECT}.firebasestorage.app`;
const target = process.argv[2];
const cfg = {
  firestore: { file: '../firestore.rules', release: 'cloud.firestore' },
  storage: { file: '../storage.rules', release: `firebase.storage/${BUCKET}` },
}[target];
if (!cfg) {
  console.error('Usage : node deploy-rules.mjs <firestore|storage>');
  process.exit(2);
}

const auth = new GoogleAuth({ scopes: ['https://www.googleapis.com/auth/cloud-platform'] });
const client = await auth.getClient();
const base = `https://firebaserules.googleapis.com/v1/projects/${PROJECT}`;
const name = cfg.file.split('/').pop();

async function call(method, url, data) {
  try {
    const res = await client.request({ method, url, data });
    return res.data;
  } catch (e) {
    const msg = e.response?.data?.error?.message ?? e.message;
    console.error(`Échec ${method} ${url.replace(base, '')} : ${msg}`);
    process.exit(1);
  }
}

// 1. Créer le jeu de règles (Google vérifie aussi la syntaxe).
const ruleset = await call('POST', `${base}/rulesets`, {
  source: { files: [{ name, content: readFileSync(cfg.file, 'utf8') }] },
});
console.log('Règles compilées :', ruleset.name);

// 2. Le mettre en service (mise à jour, ou création au premier déploiement).
const releaseName = `projects/${PROJECT}/releases/${cfg.release}`;
let done;
try {
  done = (await client.request({
    method: 'PATCH',
    url: `${base}/releases/${cfg.release}`,
    data: { release: { name: releaseName, rulesetName: ruleset.name } },
  })).data;
} catch (e) {
  if (e.response?.status === 404) {
    done = await call('POST', `${base}/releases`, { name: releaseName, rulesetName: ruleset.name });
  } else {
    console.error('Échec de la mise en service :', e.response?.data?.error?.message ?? e.message);
    process.exit(1);
  }
}
console.log(`Publié (${target}) :`, done.name, '→', done.rulesetName);
