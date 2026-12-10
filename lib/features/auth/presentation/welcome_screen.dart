import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/session_redirect.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/language_sheet.dart';
import '../../profile/domain/app_user.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../profile/presentation/role_screen.dart';
import 'auth_providers.dart';
import 'intro_screen.dart';

/// Premier écran : s'inscrire comme client (A) ou artisan (B), ou se connecter.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    // Tout premier lancement : courte présentation de Hand.
    if (!ref.watch(introSeenProvider)) {
      return IntroScreen(
        onDone: () => ref.read(introSeenProvider.notifier).markSeen(),
      );
    }

    void start(UserRole? role) {
      ref.read(passwordResetProvider.notifier).set(false);
      ref.read(pendingRoleProvider.notifier).set(role);
      // Inscription : vérification du numéro par SMS (une seule fois).
      // Connexion : numéro + mot de passe.
      context.push(role == null ? AppRoutes.loginPassword : AppRoutes.login);
    }

    return Scaffold(
      appBar: AppBar(actions: const [LanguageButton(), SizedBox(width: 4)]),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppLogo(size: 72),
            ),
            const SizedBox(height: 16),
            Text(l10n.appName, style: text.displaySmall),
            const SizedBox(height: 6),
            Text(
              l10n.tagline,
              style: text.titleMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 28),
            Text(l10n.signUpTitle, style: text.titleLarge),
            const SizedBox(height: 12),
            RoleCard(
              key: const Key('welcome-client'),
              icon: Icons.home_repair_service_outlined,
              title: l10n.welcomeClientTitle,
              subtitle: l10n.iAmClientHint,
              accent: AppColors.clientAccent,
              onTap: () => start(UserRole.client),
            ),
            const SizedBox(height: 12),
            RoleCard(
              key: const Key('welcome-artisan'),
              icon: Icons.construction,
              title: l10n.welcomeArtisanTitle,
              subtitle: l10n.iAmArtisanHint,
              accent: AppColors.artisanAccent,
              onTap: () => start(UserRole.artisan),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                l10n.alreadyAccount,
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 4),
            OutlinedButton(
              key: const Key('welcome-sign-in'),
              onPressed: () => start(null),
              child: Text(l10n.signIn),
            ),
          ],
        ),
      ),
    );
  }
}
