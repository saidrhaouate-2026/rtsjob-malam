// Diagnostic des SMS (lecture seule : rien n'est modifié).
// Affiche, sous forme de « notices » GitHub, les réglages qui décident si un
// code SMS part : protection anti-fraude, pays autorisés, clés reCAPTCHA
// et répartition des notes de risque. Aucune donnée secrète n'est affichée.
import { GoogleAuth } from 'google-auth-library';

const PROJECT = 'malam-a1f50';
const client = await new GoogleAuth({
  scopes: ['https://www.googleapis.com/auth/cloud-platform'],
}).getClient();
const headers = { 'x-goog-user-project': PROJECT };
const note = (msg) => console.log(`::notice title=Diagnostic SMS::${msg}`);
const get = async (url) => {
  try {
    return (await client.request({ url, headers })).data;
  } catch (e) {
    note(`Lecture impossible (${url.split('/').slice(-2).join('/')}) : ${e.response?.status ?? e.message}`);
    return null;
  }
};

const config = await get(
  `https://identitytoolkit.googleapis.com/admin/v2/projects/${PROJECT}/config`,
);
if (config) {
  note(`Téléphone activé : ${config.signIn?.phoneNumber?.enabled}`);
  note(`Pays SMS : ${JSON.stringify(config.smsRegionConfig ?? {})}`);
  const r = config.recaptchaConfig ?? {};
  note(`Mode téléphone : ${r.phoneEnforcementState} ; e-mail : ${r.emailPasswordEnforcementState}`);
  note(`Seuils SMS : ${JSON.stringify(r.tollFraudManagedRules ?? [])} ; règles : ${JSON.stringify(r.managedRules ?? [])}`);
  note(`Clés reCAPTCHA liées : ${(r.recaptchaKeys ?? []).map((k) => k.type).join(', ')}`);
}

const keys = await get(
  `https://recaptchaenterprise.googleapis.com/v1/projects/${PROJECT}/keys`,
);
for (const k of keys?.keys ?? []) {
  const a = k.androidSettings;
  if (!a) continue;
  note(
    `Clé Android « ${k.displayName} » : tous paquets=${a.allowAllPackageNames ?? false}, ` +
      `paquets=${JSON.stringify(a.allowedPackageNames ?? [])}, ` +
      `hors Play=${a.supportNonGoogleAppStoreDistribution ?? false}`,
  );
  const m = await get(`https://recaptchaenterprise.googleapis.com/v1/${k.name}/metrics`);
  for (const s of m?.scoreMetrics?.slice(-7) ?? []) {
    note(`Notes ${s.startTime?.slice(0, 10)} : ${JSON.stringify(s.overallMetrics?.scoreBuckets ?? {})}`);
  }
  for (const c of m?.challengeMetrics?.slice(-3) ?? []) {
    note(`Vérifications ${c.startTime?.slice(0, 10)} : ${JSON.stringify(c)}`);
  }
}

const apps = await get(
  `https://firebase.googleapis.com/v1beta1/projects/${PROJECT}/androidApps`,
);
for (const app of apps?.apps ?? []) {
  const sha = await get(`https://firebase.googleapis.com/v1beta1/${app.name}/sha`);
  const list = (sha?.certificates ?? []).map(
    (c) => `${c.certType}:${c.shaHash.slice(0, 8)}`,
  );
  note(`App ${app.packageName} : ${list.length} empreintes (${list.join(' ')})`);
}
