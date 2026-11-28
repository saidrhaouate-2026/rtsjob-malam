import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/language_sheet.dart';

/// Disponibilité de l'artisan. Pour l'instant locale ; à l'étape 4 elle sera
/// enregistrée dans Firestore (`artisans/{uid}.online`).
class ArtisanOnlineNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final artisanOnlineProvider = NotifierProvider<ArtisanOnlineNotifier, bool>(
  ArtisanOnlineNotifier.new,
);

/// Demandes à proximité (écran 6). Les vraies demandes arrivent à l'étape 4.
class ArtisanRequestsScreen extends ConsumerWidget {
  const ArtisanRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final online = ref.watch(artisanOnlineProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.nearbyRequests),
        actions: [
          const LanguageButton(),
          IconButton(
            key: const Key('switch-to-client'),
            tooltip: l10n.switchToClient,
            icon: const Icon(Icons.swap_horiz),
            onPressed: () {
              ref.read(appModeProvider.notifier).set(AppMode.client);
              context.go(AppRoutes.clientHome);
            },
          ),
          IconButton(
            key: const Key('open-profile'),
            tooltip: l10n.myProfile,
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push(AppRoutes.profile),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Card(
            child: SwitchListTile(
              key: const Key('online-switch'),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              value: online,
              onChanged: ref.read(artisanOnlineProvider.notifier).set,
              secondary: Icon(
                Icons.circle,
                size: 14,
                color: online ? colors.primary : colors.onSurfaceVariant,
              ),
              title: Text(
                online ? l10n.available : l10n.offline,
                style: text.titleMedium,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: l10n.todayEarnings,
                  value: l10n.priceInDirhams(0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(label: l10n.todayJobs, value: '0'),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Icon(
            online ? Icons.radar : Icons.wifi_tethering_off,
            size: 48,
            color: online ? colors.primary : colors.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.noNearbyRequests,
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            online ? l10n.waitingRequestsHint : l10n.goOnlineHint,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: text.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(value, style: text.headlineSmall),
          ],
        ),
      ),
    );
  }
}
