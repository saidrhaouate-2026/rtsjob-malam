import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../profile/domain/app_user.dart';
import '../../../profile/presentation/profile_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/language_sheet.dart';
import '../../../requests/domain/service_request.dart';
import '../../../requests/presentation/request_providers.dart';
import '../../../requests/presentation/request_widgets.dart';
import '../../../invite/presentation/invite.dart';
import '../../../trades/domain/trade.dart';
import '../../../trades/domain/trade_search.dart';

/// Accueil client (écran 1).
class ClientHomeScreen extends ConsumerWidget {
  const ClientHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final user = ref.watch(currentUserProvider).value;
    final firstName = user?.name.trim().split(' ').first ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          const LanguageButton(),
          // Un artisan peut aussi être client : il passe d'un mode à l'autre.
          if (user?.role == UserRole.artisan)
            IconButton(
              key: const Key('switch-to-artisan'),
              tooltip: l10n.switchToArtisan,
              icon: const Icon(Icons.swap_horiz),
              onPressed: () {
                ref.read(appModeProvider.notifier).set(AppMode.artisan);
                context.go(AppRoutes.artisanRequests);
              },
            ),
          IconButton(
            key: const Key('open-history'),
            tooltip: l10n.myRequestsTitle,
            icon: const Icon(Icons.history),
            onPressed: () => context.push(AppRoutes.clientHistory),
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
          // Compte client qui a touché « Artisan » : un compte créé comme
          // client reste client.
          if (user?.role == UserRole.client &&
              ref.watch(pendingRoleProvider) == UserRole.artisan)
            Card(
              key: const Key('client-only-notice'),
              color: colors.primary.withValues(alpha: 0.10),
              child: ListTile(
                leading: Icon(Icons.info_outline, color: colors.primary),
                title: Text(l10n.clientOnlyNotice),
                trailing: IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonLabel,
                  icon: const Icon(Icons.close),
                  onPressed: () =>
                      ref.read(pendingRoleProvider.notifier).set(null),
                ),
              ),
            ),
          Text(
            firstName.isEmpty ? l10n.hello : l10n.helloName(firstName),
            style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(l10n.whatDoYouNeed, style: text.headlineMedium),
          const SizedBox(height: 16),
          const _SearchBox(),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.95,
            children: [
              for (final trade in Trade.featured)
                _TradeTile(
                  trade: trade,
                  onTap: () =>
                      context.push(AppRoutes.newRequest(trade: trade.id)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              key: const Key('all-trades'),
              onPressed: () => _showAllTrades(context),
              icon: const Icon(Icons.apps),
              label: Text(l10n.allTrades(Trade.values.length)),
            ),
          ),
          const SizedBox(height: 16),
          _UrgentCard(
            onTap: () => context.push(AppRoutes.newRequest(urgent: true)),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('open-map'),
            onPressed: () => context.push(AppRoutes.clientMap),
            icon: const Icon(Icons.map_outlined),
            label: Text(l10n.mapOpen),
          ),
          const SizedBox(height: 12),
          InviteCard(artisan: user?.role == UserRole.artisan),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: Text(l10n.lastRequest, style: text.titleMedium)),
              TextButton(
                key: const Key('see-all-requests'),
                onPressed: () => context.push(AppRoutes.clientHistory),
                child: Text(l10n.seeAll),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const _LastRequestCard(),
        ],
      ),
    );
  }
}

/// Recherche : on tape son besoin, l'application propose le bon métier.
class _SearchBox extends StatefulWidget {
  const _SearchBox();

  @override
  State<_SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<_SearchBox> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(Trade? trade) {
    final text = _controller.text.trim();
    FocusScope.of(context).unfocus();
    context.push(
      AppRoutes.newRequest(
        trade: trade?.id,
        description: text.isEmpty ? null : text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final labels = {for (final t in Trade.values) t: t.label(l10n)};
    final results = TradeSearch.search(_controller.text, labels);
    final typed = _controller.text.trim().length >= 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('search-field'),
          controller: _controller,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _open(results.firstOrNull),
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(_controller.clear),
                  ),
          ),
        ),
        if (typed) ...[
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final t in results)
                  ListTile(
                    key: Key('search-result-${t.id}'),
                    leading: Icon(t.icon, color: colors.primary),
                    title: Text(t.label(l10n)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(t),
                  ),
                if (results.isEmpty)
                  ListTile(
                    key: const Key('search-no-result'),
                    leading: const Icon(Icons.apps),
                    title: Text(l10n.searchNoResult),
                    subtitle: Text(
                      l10n.searchNoResultHint,
                      style: text.bodySmall,
                    ),
                    onTap: () => _open(null),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Tous les métiers, dans une feuille qui monte du bas de l'écran.
void _showAllTrades(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.92,
      builder: (ctx, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(l10n.allTradesTitle, style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.95,
            children: [
              for (final trade in Trade.values)
                _TradeTile(
                  key: Key('sheet-trade-${trade.id}'),
                  trade: trade,
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push(AppRoutes.newRequest(trade: trade.id));
                  },
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _TradeTile extends StatelessWidget {
  const _TradeTile({super.key, required this.trade, required this.onTap});

  final Trade trade;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                ),
                child: Icon(trade.icon, color: colors.primary),
              ),
              const SizedBox(height: 10),
              Text(
                trade.label(AppLocalizations.of(context)),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UrgentCard extends StatelessWidget {
  const _UrgentCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.primary,
      borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.bolt, color: colors.onPrimary, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.urgentHelp,
                      style: text.titleMedium?.copyWith(
                        color: colors.onPrimary,
                      ),
                    ),
                    Text(
                      l10n.urgentHelpSubtitle,
                      style: text.bodyMedium?.copyWith(
                        color: colors.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: colors.onPrimary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dernière demande du client, ou message « pas encore de demande ».
class _LastRequestCard extends ConsumerWidget {
  const _LastRequestCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final ServiceRequest? request = ref.watch(latestRequestProvider).value;

    if (request == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.inbox_outlined, color: colors.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.noRequestYet,
                  style: text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      key: const Key('last-request'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.clientRequest(request.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                ),
                child: Icon(request.trade.icon, color: colors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(request.trade.label(l10n), style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      request.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    StatusChip(request.status),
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
