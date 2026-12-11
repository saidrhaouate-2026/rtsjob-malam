import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../chat/presentation/chat_entry_widgets.dart';
import '../../../invite/presentation/invite.dart';
import '../../../navigation/presentation/app_drawer.dart';
import '../../../moderation/domain/moderation.dart';
import '../../../moderation/presentation/moderation_widgets.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/error_snackbar.dart';
import '../../../../shared/widgets/language_sheet.dart';
import '../../../auth/presentation/auth_providers.dart';
import '../../../offers/domain/offer.dart';
import '../../../requests/data/location_service.dart';
import '../../../requests/domain/geo_distance.dart';
import '../../../requests/domain/service_request.dart';
import '../../../requests/presentation/request_providers.dart';
import '../../../requests/presentation/request_widgets.dart';
import '../../domain/artisan_profile.dart';
import '../../../media/presentation/media_widgets.dart';
import '../../../tracking/domain/mission_flow.dart';
import '../../presentation/artisan_providers.dart';
import '../../../offers/presentation/counter_offer_widgets.dart';

/// Demandes à proximité (écran 6).
class ArtisanRequestsScreen extends ConsumerStatefulWidget {
  const ArtisanRequestsScreen({super.key});

  @override
  ConsumerState<ArtisanRequestsScreen> createState() =>
      _ArtisanRequestsScreenState();
}

class _ArtisanRequestsScreenState extends ConsumerState<ArtisanRequestsScreen> {
  Timer? _ticker;
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    // Comptes à rebours et rayon élargi après 5 min : on recalcule chaque seconde.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _locationMessage(AppLocalizations l10n, LocationFailure f) =>
      switch (f) {
        LocationFailure.serviceDisabled => l10n.locationServiceDisabled,
        LocationFailure.permissionDenied => l10n.locationPermissionDenied,
        LocationFailure.unavailable => l10n.locationUnavailable,
      };

  Future<void> _setOnline(bool online) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final uid = ref.read(authRepositoryProvider).currentUid;
    if (uid == null) return;
    setState(() => _switching = true);
    try {
      GeoLocation? at;
      if (online) {
        at = await ref.read(locationServiceProvider).currentPosition();
      }
      await ref
          .read(artisanRepositoryProvider)
          .setOnline(uid, online: online, at: at);
    } on LocationException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(_locationMessage(l10n, e.failure))),
      );
    } catch (e) {
      showErrorSnackBar(messenger, l10n.saveError, e);
    } finally {
      if (mounted) setState(() => _switching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final artisan = ref.watch(currentArtisanProvider).value;
    final now0 = ref.watch(clockProvider)();
    bool today(DateTime? d) =>
        d != null &&
        d.year == now0.year &&
        d.month == now0.month &&
        d.day == now0.day;
    final assigned = ref.watch(assignedToMeProvider).value ?? const [];
    // Missions en cours + missions terminées aujourd'hui.
    final missions = [
      for (final r in assigned)
        if (MissionFlow.isActive(r.status) ||
            (r.status == RequestStatus.done && today(r.doneAt)))
          r,
    ];
    final doneToday = [
      for (final r in assigned)
        if (r.status == RequestStatus.done && today(r.doneAt)) r,
    ];
    final earningsToday = doneToday.fold<int>(
      0,
      (sum, r) => sum + (r.agreedPrice ?? 0),
    );
    final openAsync = ref.watch(openRequestsForArtisanProvider);
    final open = openAsync.value ?? const [];
    // Erreur de lecture (ex. règles de sécurité pas à jour) : on l'affiche.
    final loadError = openAsync.hasError ? errorCode(openAsync.error!) : null;
    final now = ref.watch(clockProvider)();
    final online = artisan?.online ?? false;
    final approved = artisan?.isApproved ?? false;

    // Demandes visibles, de la plus proche à la plus lointaine.
    final here = artisan?.location;
    final visible = <(ServiceRequest, double)>[
      if (artisan != null && here != null && online && approved)
        for (final r in open)
          // Jamais ses propres demandes (un artisan peut aussi être client).
          if (r.clientId != artisan.uid &&
              Matching.isVisible(
                request: r,
                artisanLocation: here,
                trades: artisan.trades,
                now: now,
              ))
            (r, distanceKm(here, r.location!)),
    ]..sort((a, b) => a.$2.compareTo(b.$2));

    // Demandes où le client propose un autre prix : affichées en premier.
    bool countered(ServiceRequest r) =>
        ref.watch(myOfferProvider(r.id)).value?.hasPendingCounter ?? false;
    final withCounter = [
      for (final e in visible)
        if (countered(e.$1)) e,
    ];
    final others = [
      for (final e in visible)
        if (!countered(e.$1)) e,
    ];

    return Scaffold(
      appBar: AppBar(
        leading: const MenuButton(),
        title: Text(l10n.nearbyRequests),
        actions: const [LanguageButton(), SizedBox(width: 4)],
      ),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (artisan != null && !approved) ...[
            _StatusBanner(status: artisan.status),
            const SizedBox(height: 12),
          ],
          Card(
            child: SwitchListTile(
              key: const Key('online-switch'),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              value: online,
              onChanged: approved && !_switching ? _setOnline : null,
              secondary: _switching
                  ? const SizedBox.square(
                      dimension: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      Icons.circle,
                      key: Key(online ? 'my-status-on' : 'my-status-off'),
                      size: 14,
                      color: online ? AppColors.online : AppColors.offline,
                    ),
              title: Text(
                _switching
                    ? l10n.goingOnline
                    : (online ? l10n.available : l10n.offline),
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
                  value: l10n.priceInDirhams(earningsToday),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: l10n.todayJobs,
                  value: '${doneToday.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ---------- Missions acceptées par les clients ----------
          for (final mission in missions) ...[
            _MissionCard(request: mission),
            const SizedBox(height: 12),
          ],
          // ---------- Prix proposés par les clients ----------
          if (withCounter.isNotEmpty) ...[
            Row(
              key: const Key('counter-section'),
              children: [
                Icon(Icons.handshake_outlined, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.counterSectionTitle(withCounter.length),
                    style: text.titleMedium?.copyWith(color: colors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final (request, km) in withCounter) ...[
              _RequestCard(request: request, km: km, now: now),
              const SizedBox(height: 12),
            ],
            if (others.isNotEmpty) ...[
              Text(l10n.otherRequestsTitle, style: text.titleMedium),
              const SizedBox(height: 10),
            ],
          ],
          if (loadError != null) ...[
            Container(
              key: const Key('load-error'),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.error.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppSizes.radius),
              ),
              child: Text(
                '${l10n.loadRequestsError}\n$loadError',
                style: text.bodyMedium,
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (visible.isEmpty) ...[
            const SizedBox(height: 24),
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
          ] else
            for (final (request, km) in others) ...[
              _RequestCard(request: request, km: km, now: now),
              const SizedBox(height: 12),
            ],
          const SizedBox(height: 16),
          const InviteCard(artisan: true),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status});

  final ArtisanStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final suspended = status == ArtisanStatus.suspended;
    return Container(
      key: const Key('status-banner'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            suspended ? Icons.block : Icons.hourglass_top,
            color: colors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suspended ? l10n.accountSuspended : l10n.accountPending,
                  style: text.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  suspended
                      ? l10n.accountSuspendedHint
                      : l10n.accountPendingHint,
                  style: text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard({
    required this.request,
    required this.km,
    required this.now,
  });

  final ServiceRequest request;
  final double km;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final offer = ref.watch(myOfferProvider(request.id)).value;
    final price = request.clientPrice;
    final pendingOffer = offer != null && offer.status == OfferStatus.pending;

    final countered = pendingOffer && offer.hasPendingCounter;
    return Card(
      key: Key('request-${request.id}'),
      shape: countered
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
              side: BorderSide(color: colors.primary, width: 2),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                  ),
                  child: Icon(request.trade.icon, color: colors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    request.trade.label(l10n),
                    style: text.titleMedium,
                  ),
                ),
                Text(
                  l10n.distanceKm(
                    NumberFormat(
                      '0.0',
                      Localizations.localeOf(context).toString(),
                    ).format(km),
                  ),
                  style: text.titleMedium?.copyWith(color: colors.primary),
                ),
                ModerationMenu(
                  targetUid: request.clientId,
                  targetName: l10n.clientOfRequest(request.trade.label(l10n)),
                  kind: ReportKind.request,
                  refId: request.id,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(request.description, style: text.bodyLarge),
            RequestMediaView(request: request),
            const SizedBox(height: 8),
            InfoRow(icon: Icons.place_outlined, text: request.address),
            InfoRow(
              icon: Icons.schedule,
              text: whenLabel(context, request.when),
            ),
            InfoRow(
              icon: Icons.timer_outlined,
              text: l10n.timeLeft(
                formatCountdown(request.expiresAt.difference(now)),
              ),
            ),
            const Divider(height: 24),
            if (pendingOffer) ...[
              Text(
                l10n.myOfferSummary(offer.price, offer.etaMinutes),
                key: Key('my-offer-${request.id}'),
                style: text.titleMedium?.copyWith(color: colors.primary),
              ),
              if (countered) ...[
                const SizedBox(height: 10),
                CounterOfferBanner(offer: offer),
              ],
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () =>
                    context.push(AppRoutes.artisanOffer(request.id)),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.editMyOffer),
              ),
            ] else if (offer?.status == OfferStatus.declined ||
                offer?.status == OfferStatus.withdrawn) ...[
              // Plus d'offre possible sur cette demande.
              Row(
                key: Key('offer-closed-${request.id}'),
                children: [
                  Icon(Icons.block, size: 20, color: colors.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      offer!.status == OfferStatus.declined
                          ? l10n.offerAlreadyDeclined
                          : l10n.offerWithdrawnLabel,
                      style: text.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              if (price != null)
                FilledButton(
                  key: Key('accept-price-${request.id}'),
                  onPressed: () => context.push(
                    AppRoutes.artisanOffer(request.id, price: price),
                  ),
                  child: Text(l10n.acceptClientPrice(price)),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    l10n.noClientPriceHint,
                    style: text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton(
                key: Key('propose-${request.id}'),
                onPressed: () =>
                    context.push(AppRoutes.artisanOffer(request.id)),
                child: Text(l10n.proposeMyPrice),
              ),
            ],
            const SizedBox(height: 4),
            AskClientButton(requestId: request.id),
          ],
        ),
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

/// Une demande dont le client a accepté l'offre de cet artisan.
class _MissionCard extends ConsumerWidget {
  const _MissionCard({required this.request});

  final ServiceRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final offer = ref.watch(myOfferProvider(request.id)).value;
    return Container(
      key: Key('mission-${request.id}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        border: Border.all(color: colors.primary, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  request.status == RequestStatus.assigned
                      ? l10n.missionAccepted
                      : request.status.label(l10n),
                  style: text.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${request.trade.label(l10n)} · ${request.description}',
            style: text.bodyLarge,
          ),
          const SizedBox(height: 6),
          InfoRow(icon: Icons.place_outlined, text: request.address),
          InfoRow(icon: Icons.schedule, text: whenLabel(context, request.when)),
          if (offer != null)
            InfoRow(
              icon: Icons.payments_outlined,
              text: l10n.agreedPrice(offer.price),
            ),
          if (request.status == RequestStatus.assigned) ...[
            const SizedBox(height: 6),
            Text(
              l10n.missionHint,
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: Key('open-mission-${request.id}'),
              onPressed: () =>
                  context.push(AppRoutes.artisanMission(request.id)),
              child: Text(l10n.openMission),
            ),
          ),
        ],
      ),
    );
  }
}
