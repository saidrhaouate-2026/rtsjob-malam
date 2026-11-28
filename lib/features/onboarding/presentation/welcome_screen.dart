import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/language_sheet.dart';

/// Premier écran : choix de la langue et du mode (client ou artisan).
/// À l'étape 2, il sera précédé de l'inscription par téléphone.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    void choose(AppMode mode) {
      ref.read(appModeProvider.notifier).set(mode);
      context.go(mode == AppMode.client
          ? AppRoutes.clientHome
          : AppRoutes.artisanRequests);
    }

    return Scaffold(
      appBar: AppBar(actions: const [LanguageButton(), SizedBox(width: 4)]),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                ),
                child: Icon(Icons.handyman, color: colors.onPrimary, size: 32),
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.appName, style: text.displaySmall),
            const SizedBox(height: 8),
            Text(
              l10n.tagline,
              style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 40),
            Text(l10n.welcomeQuestion, style: text.titleMedium),
            const SizedBox(height: 12),
            _RoleCard(
              key: const Key('role-client'),
              icon: Icons.home_repair_service_outlined,
              title: l10n.iAmClient,
              subtitle: l10n.iAmClientHint,
              accent: AppColors.clientAccent,
              onTap: () => choose(AppMode.client),
            ),
            const SizedBox(height: 12),
            _RoleCard(
              key: const Key('role-artisan'),
              icon: Icons.construction,
              title: l10n.iAmArtisan,
              subtitle: l10n.iAmArtisanHint,
              accent: AppColors.artisanAccent,
              onTap: () => choose(AppMode.artisan),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: text.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              // Flèche qui s'inverse automatiquement en arabe.
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
