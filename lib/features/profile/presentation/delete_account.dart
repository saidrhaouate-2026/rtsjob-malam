import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/error_snackbar.dart';
import '../../auth/presentation/auth_providers.dart';
import 'profile_providers.dart';

/// « Supprimer mon compte » : confirmation, demande de suppression (traitée
/// par une Cloud Function), puis déconnexion. Utilisé par le profil et le menu.
Future<void> confirmAndDeleteAccount(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  // Lus tout de suite : l'écran appelant (ex. le menu) peut se fermer ensuite.
  final auth = ref.read(authRepositoryProvider);
  final users = ref.read(userRepositoryProvider);
  final phoneAuth = ref.read(phoneAuthControllerProvider.notifier);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.deleteAccountTitle),
      content: Text(l10n.deleteAccountBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('confirm-delete-account'),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(ctx).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.deleteAccountConfirm),
        ),
      ],
    ),
  );
  if (ok != true) return;
  final uid = auth.currentUid;
  if (uid == null) return;
  try {
    await users.requestDeletion(uid);
    messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountDone)));
    phoneAuth.reset();
    await auth.signOut();
  } catch (e) {
    showErrorSnackBar(messenger, l10n.saveError, e);
  }
}
