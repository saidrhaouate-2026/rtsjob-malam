import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../l10n/generated/app_localizations.dart';

/// Page de téléchargement (site Firebase Hosting) : renvoie vers Google Play.
const inviteLink = 'https://malam-a1f50.web.app/telecharger';

/// Ouvre le menu de partage du téléphone (WhatsApp, SMS…). L'utilisateur
/// choisit lui-même à qui envoyer : rien n'est envoyé automatiquement.
typedef InviteSharer = Future<void> Function(String text, String subject);

final inviteSharerProvider = Provider<InviteSharer>(
  (ref) => (text, subject) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  },
);

/// Carte « Inviter des amis » (accueil client, demandes artisan).
class InviteCard extends ConsumerWidget {
  const InviteCard({super.key, required this.artisan});

  /// Message pour inviter d'autres artisans (sinon : des clients).
  final bool artisan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Card(
      key: const Key('invite-card'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => shareInvite(context, ref, artisan: artisan),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.person_add_alt_1, color: colors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.inviteTitle, style: text.titleMedium),
                    Text(
                      artisan ? l10n.inviteArtisanHint : l10n.inviteClientHint,
                      style: text.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.share_outlined, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> shareInvite(
  BuildContext context,
  WidgetRef ref, {
  required bool artisan,
}) async {
  final l10n = AppLocalizations.of(context);
  final message = artisan
      ? l10n.inviteMessageArtisan(inviteLink)
      : l10n.inviteMessageClient(inviteLink);
  try {
    await ref.read(inviteSharerProvider)(message, l10n.inviteSubject);
  } catch (_) {
    // Partage annulé ou indisponible : rien à faire.
  }
}
