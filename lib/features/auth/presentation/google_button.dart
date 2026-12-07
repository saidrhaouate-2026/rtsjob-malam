import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/auth_repository.dart';
import 'auth_error_detail.dart';
import 'auth_error_text.dart';
import 'auth_providers.dart';

/// Bouton « Continuer avec Google » : connexion avec le compte Gmail du
/// téléphone, sans SMS. La suite (profil ou accueil) se fait toute seule.
class GoogleSignInButton extends ConsumerStatefulWidget {
  const GoogleSignInButton({super.key});

  @override
  ConsumerState<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends ConsumerState<GoogleSignInButton> {
  bool _busy = false;
  AuthException? _error;

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
    } on AuthException catch (e) {
      // Fenêtre fermée par l'utilisateur : rien à signaler.
      if (mounted && e.failure != AuthFailure.cancelled) {
        setState(() => _error = e);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          key: const Key('google-sign-in'),
          onPressed: _busy ? null : _signIn,
          icon: _busy
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const _GoogleMark(),
          label: Text(l10n.continueWithGoogle),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.googleHint,
          textAlign: TextAlign.center,
          style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        if (_error case final e?) ...[
          const SizedBox(height: 8),
          Text(
            e.failure.message(l10n),
            key: const Key('google-error'),
            style: text.bodyMedium?.copyWith(color: colors.error),
          ),
          AuthErrorDetail(e.debugMessage),
        ],
      ],
    );
  }
}

/// Séparateur « ou avec votre numéro ».
class OrDivider extends StatelessWidget {
  const OrDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// Lettre « G » de Google, dessinée sans image ni emoji.
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: const Text(
        'G',
        style: TextStyle(
          color: Color(0xFF4285F4),
          fontWeight: FontWeight.w700,
          fontSize: 15,
          height: 1,
        ),
      ),
    );
  }
}
