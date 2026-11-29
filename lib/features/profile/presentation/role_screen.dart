import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/session_redirect.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/language_sheet.dart';
import '../domain/app_user.dart';
import 'profile_providers.dart';

/// Après la vérification du numéro : client ou artisan ?
class RoleScreen extends ConsumerWidget {
  const RoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    void choose(UserRole role) {
      ref.read(pendingRoleProvider.notifier).set(role);
      context.push(AppRoutes.setupProfile);
    }

    return Scaffold(
      appBar: AppBar(actions: const [LanguageButton(), SizedBox(width: 4)]),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(l10n.welcomeQuestion, style: text.headlineMedium),
            const SizedBox(height: 20),
            RoleCard(
              key: const Key('role-client'),
              icon: Icons.home_repair_service_outlined,
              title: l10n.iAmClient,
              subtitle: l10n.iAmClientHint,
              accent: AppColors.clientAccent,
              onTap: () => choose(UserRole.client),
            ),
            const SizedBox(height: 12),
            RoleCard(
              key: const Key('role-artisan'),
              icon: Icons.construction,
              title: l10n.iAmArtisan,
              subtitle: l10n.iAmArtisanHint,
              accent: AppColors.artisanAccent,
              onTap: () => choose(UserRole.artisan),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grande carte de choix « Je suis client » / « Je suis artisan ».
class RoleCard extends StatelessWidget {
  const RoleCard({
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
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
