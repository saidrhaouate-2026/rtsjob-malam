// Active la connexion « e-mail / mot de passe » de Firebase Authentication,
// utilisée pour le mot de passe lié au numéro de téléphone (sans effet si
// elle l'est déjà). Les autres réglages ne sont pas touchés.
import { GoogleAuth } from 'google-auth-library';

const PROJECT = 'malam-a1f50';
const client = await new GoogleAuth({
  scopes: ['https://www.googleapis.com/auth/cloud-platform'],
}).getClient();
const url = `https://identitytoolkit.googleapis.com/admin/v2/projects/${PROJECT}/config`;
const headers = { 'x-goog-user-project': PROJECT };

const config = (await client.request({ url, headers })).data;
const email = config.signIn?.email ?? {};
if (email.enabled && email.passwordRequired !== false) {
  console.log('Connexion par mot de passe : déjà activée');
} else {
  await client.request({
    url: `${url}?updateMask=signIn.email.enabled,signIn.email.passwordRequired`,
    method: 'PATCH',
    headers,
    data: { signIn: { email: { enabled: true, passwordRequired: true } } },
  });
  console.log('Connexion par mot de passe : activée');
}
console.log(`Téléphone : ${config.signIn?.phoneNumber?.enabled ? 'activé' : 'NON'}`);
