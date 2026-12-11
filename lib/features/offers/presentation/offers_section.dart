import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../map/presentation/map_providers.dart';
import '../../media/presentation/user_avatar.dart';
import '../../moderation/presentation/moderation_providers.dart';
import '../../moderation/presentation/moderation_widgets.dart';

import '../../../core/router/session_redirect.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/error_snackbar.dart';
import '../../artisan/presentation/artisan_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../requests/domain/geo_distance.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_providers.dart';
import '../../tracking/presentation/tracking_providers.dart';
import '../../tracking/presentation/tracking_widgets.dart';
import '../domain/offer.dart';
import 'counter_offer_widgets.dart';

/// Offres reçues par le client, en temps réel (écran 3).
class OffersSection extends ConsumerWidget {
  const OffersSection({super.key, required this.request});

  final ServiceRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final all = ref.watch(offersForRequestProvider(request.id)).value ?? [];
    final blocked = ref.watch(blockedIdsProvider);
    final pending = [
      for (final o in all)
        if (o.status == OfferStatus.pending && !blocked.contains(o.artisanId))
          o,
    ];
    // Offres refusées : le client peut les reprendre tant que la demande
    // est ouverte.
    final declined = [
      if (request.status == RequestStatus.open)
        for (final o in all)
          if (o.status == OfferStatus.declined &&
              !blocked.contains(o.artisanId))
            o,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pending.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.local_offer_outlined,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.offersAppearHere,
                      style: text.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          Text(
            '${l10n.offersReceived} (${pending.length})',
            style: text.titleMedium,
          ),
          const SizedBox(height: 10),
          for (final o in pending) ...[
            OfferCard(request: request, offer: o),
            const SizedBox(height: 10),
          ],
        ],
        if (declined.isNotEmpty) ...[
          const SizedBox(height: 10),
          _DeclinedOffers(offers: declined),
        ],
      ],
    );
  }
}

/// Photo de l'artisan avec un point vert (disponible) ou rouge (hors ligne).
class ArtisanStatusAvatar extends ConsumerWidget {
  const ArtisanStatusAvatar({
    super.key,
    required this.uid,
    required this.name,
    this.photoPath,
    this.radius = 22,
  });

  final String uid;
  final String name;
  final String? photoPath;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final online = ref.watch(artisanOnlineProvider(uid)).value;
    final dot = radius * 0.55;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        UserAvatar(name: name, photoPath: photoPath, radius: radius),
        if (online != null)
          PositionedDirectional(
            end: -1,
            bottom: -1,
            child: Semantics(
              label: online ? l10n.artisanOnline : l10n.artisanOffline,
              child: Container(
                key: Key('status-${online ? 'on' : 'off'}-$uid'),
                width: dot,
                height: dot,
                decoration: BoxDecoration(
                  color: online ? AppColors.online : AppColors.offline,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.surface,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// « Offres refusées (n) » : repliée, avec « Reprendre cette offre ».
class _DeclinedOffers extends ConsumerStatefulWidget {
  const _DeclinedOffers({required this.offers});

  final List<Offer> offers;

  @override
  ConsumerState<_DeclinedOffers> createState() => _DeclinedOffersState();
}

class _DeclinedOffersState extends ConsumerState<_DeclinedOffers> {
  String? _busy;

  Future<void> _reconsider(Offer o) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = o.artisanId);
    try {
      await ref
          .read(offerRepositoryProvider)
          .reconsider(o.requestId, o.artisanId);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.offerReconsideredSnack)),
      );
    } catch (e) {
      showErrorSnackBar(messenger, l10n.saveError, e);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Card(
      key: const Key('declined-offers'),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        title: Text(
          l10n.declinedOffersTitle(widget.offers.length),
          style: text.titleSmall,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          for (final o in widget.offers)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ArtisanStatusAvatar(
                        uid: o.artisanId,
                        name: o.artisanName,
                        photoPath: o.artisanPhoto,
                        radius: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(o.artisanName, style: text.titleSmall),
                      ),
                      Text(
                        l10n.priceInDirhams(o.price),
                        style: text.titleMedium?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: Key('reconsider-${o.artisanId}'),
                    onPressed: _busy == null ? () => _reconsider(o) : null,
                    icon: const Icon(Icons.undo),
                    label: Text(l10n.reconsiderOffer),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class OfferCard extends ConsumerStatefulWidget {
  const OfferCard({super.key, required this.request, required this.offer});

  final ServiceRequest request;
  final Offer offer;

  @override
  ConsumerState<OfferCard> createState() => _OfferCardState();
}

class _OfferCardState extends ConsumerState<OfferCard> {
  bool _busy = false;

  Future<void> _accept() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final o = widget.offer;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.acceptConfirmTitle),
        content: Text(l10n.acceptConfirmBody(o.artisanName, o.price)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.keepRequest),
          ),
          FilledButton(
            key: const Key('confirm-accept'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.acceptOffer),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(requestRepositoryProvider)
          .acceptOffer(
            widget.request,
            widget.offer,
            clientPhone: ref.read(currentUserProvider).value?.phone ?? '',
          );
    } catch (e) {
      showErrorSnackBar(messenger, l10n.acceptError, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _decline() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(offerRepositoryProvider)
          .decline(widget.request.id, widget.offer.artisanId);
      messenger.showSnackBar(SnackBar(content: Text(l10n.offerDeclinedSnack)));
    } catch (e) {
      showErrorSnackBar(messenger, l10n.saveError, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _counter() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final price = await showCounterDialog(
      context,
      offer: widget.offer,
      clientPrice: widget.request.clientPrice,
    );
    if (price == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(offerRepositoryProvider)
          .proposeCounter(widget.offer, price);
      messenger.showSnackBar(SnackBar(content: Text(l10n.counterSentSnack)));
    } catch (e) {
      showErrorSnackBar(messenger, l10n.counterError, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final o = widget.offer;
    final locale = Localizations.localeOf(context).toString();
    final where = widget.request.location;
    final km = where != null && o.artisanLocation != null
        ? NumberFormat(
            '0.0',
            locale,
          ).format(distanceKm(where, o.artisanLocation!))
        : null;

    return Card(
      key: Key('offer-${o.artisanId}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ArtisanStatusAvatar(
                  uid: o.artisanId,
                  name: o.artisanName,
                  photoPath: o.artisanPhoto,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(o.artisanName, style: text.titleMedium),
                          if (o.artisanVerified)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified,
                                  size: 16,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  l10n.verifiedBadge,
                                  style: text.labelMedium?.copyWith(
                                    color: colors.primary,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: AppColors.artisanAccent,
                          ),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              o.artisanRatingCount == 0
                                  ? l10n.newArtisan
                                  : l10n.ratingValue(
                                      NumberFormat(
                                        '0.0',
                                        locale,
                                      ).format(o.artisanRating),
                                      o.artisanRatingCount,
                                    ),
                              style: text.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        l10n.jobsCount(o.artisanJobs),
                        style: text.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  l10n.priceInDirhams(o.price),
                  key: Key('offer-price-${o.artisanId}'),
                  style: text.headlineSmall?.copyWith(color: colors.primary),
                ),
                ModerationMenu(
                  targetUid: o.artisanId,
                  targetName: o.artisanName,
                  refId: o.requestId,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.directions_car_outlined,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    km == null
                        ? l10n.etaOnly(o.etaMinutes)
                        : l10n.distanceAndEta(km, o.etaMinutes),
                    style: text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            if (o.message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                ),
                child: Text(
                  '«\u00A0${o.message}\u00A0»',
                  style: text.bodyMedium,
                ),
              ),
            ],
            if (o.counterStatus != CounterStatus.none) ...[
              const SizedBox(height: 8),
              _CounterInfo(offer: o),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: Key('decline-${o.artisanId}'),
                    onPressed: _busy ? null : _decline,
                    child: Text(l10n.declineOffer),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    key: Key('accept-${o.artisanId}'),
                    onPressed: _busy ? null : _accept,
                    child: Text(l10n.acceptOffer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              children: [
                if (o.canCounter)
                  TextButton.icon(
                    key: Key('counter-${o.artisanId}'),
                    onPressed: _busy ? null : _counter,
                    icon: const Icon(Icons.handshake_outlined),
                    label: Text(l10n.counterOfferButton),
                  ),
                TextButton.icon(
                  key: Key('message-${o.artisanId}'),
                  onPressed: () => context.push(
                    AppRoutes.clientChat(o.requestId, o.artisanId),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: Text(l10n.messageArtisan),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// État de la proposition de prix du client sur cette offre.
class _CounterInfo extends StatelessWidget {
  const _CounterInfo({required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final o = offer;
    final (icon, label, color) = switch (o.counterStatus) {
      CounterStatus.pending => (
        Icons.hourglass_top,
        l10n.counterPendingLabel(o.counterPrice ?? 0, o.artisanName),
        colors.onSurfaceVariant,
      ),
      CounterStatus.accepted => (
        Icons.check_circle_outline,
        l10n.counterAcceptedLabel(o.artisanName),
        colors.primary,
      ),
      _ => (
        Icons.info_outline,
        l10n.counterDeclinedLabel(o.artisanName),
        colors.onSurfaceVariant,
      ),
    };
    return Row(
      key: Key('counter-info-${o.artisanId}'),
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(label, style: text.bodyMedium?.copyWith(color: color)),
        ),
      ],
    );
  }
}

/// Après acceptation : suivi (étapes), contact, prix, code de début, notation.
class AssignedSection extends ConsumerWidget {
  const AssignedSection({super.key, required this.request});

  final ServiceRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final offers = ref.watch(offersForRequestProvider(request.id)).value ?? [];
    final chosen = offers
        .where((o) => o.artisanId == request.assignedArtisanId)
        .firstOrNull;
    final code = ref.watch(startCodeProvider(request.id)).value;
    final name = chosen?.artisanName ?? '';
    final status = request.status;
    final showCode =
        status == RequestStatus.assigned || status == RequestStatus.onTheWay;

    final title = switch (status) {
      RequestStatus.onTheWay => l10n.statusOnTheWayClient(name),
      RequestStatus.onSite => l10n.statusOnSiteClient(name),
      RequestStatus.done => l10n.statusDoneClient,
      _ => l10n.artisanChosenTitle,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          key: const Key('assigned-section'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        key: const Key('tracking-title'),
                        style: text.titleMedium,
                      ),
                    ),
                    if (request.assignedArtisanId != null)
                      ModerationMenu(
                        targetUid: request.assignedArtisanId!,
                        targetName: name,
                        refId: request.id,
                      ),
                  ],
                ),
                if (status == RequestStatus.assigned && chosen != null) ...[
                  const SizedBox(height: 6),
                  Text(name, style: text.headlineSmall),
                ],
                const SizedBox(height: 16),
                TrackingStepper(status: status),
                if (status == RequestStatus.onTheWay) ...[
                  const SizedBox(height: 12),
                  _LiveTracking(request: request),
                ],
                if (chosen != null && showCode) ...[
                  const SizedBox(height: 12),
                  Text(
                    l10n.arrivesIn(chosen.etaMinutes),
                    style: text.bodyMedium,
                  ),
                ],
                if (chosen != null && status != RequestStatus.done) ...[
                  const SizedBox(height: 12),
                  ContactButtons(phone: chosen.artisanPhone),
                ],
                if (showCode && code != null) ...[
                  const Divider(height: 28),
                  Text(l10n.startCodeTitle, style: text.titleMedium),
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      code.split('').join(' '),
                      key: const Key('start-code'),
                      style: text.displaySmall?.copyWith(
                        color: colors.primary,
                        letterSpacing: 6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.startCodeHint,
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                if (request.agreedPrice != null || chosen != null) ...[
                  const Divider(height: 28),
                  PriceDetail(price: request.agreedPrice ?? chosen!.price),
                ],
              ],
            ),
          ),
        ),
        if (status == RequestStatus.done &&
            request.assignedArtisanId != null) ...[
          const SizedBox(height: 12),
          ReviewCard(
            request: request,
            toUid: request.assignedArtisanId!,
            title: l10n.rateArtisanTitle(name),
            artisanRated: true,
          ),
        ],
      ],
    );
  }
}

/// Pendant « En route » : carte avec la position de l'artisan, distance et
/// heure de la dernière mise à jour.
class _LiveTracking extends ConsumerWidget {
  const _LiveTracking({required this.request});

  final ServiceRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final pos = ref.watch(artisanPositionProvider(request.id)).value;
    if (pos == null) {
      return Text(
        l10n.waitingArtisanPosition,
        key: const Key('waiting-position'),
        style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
      );
    }
    final now = ref.watch(clockProvider)();
    final minutes = pos.updatedAt == null
        ? 0
        : now.difference(pos.updatedAt!).inMinutes.clamp(0, 999);
    final km = request.location == null
        ? null
        : distanceKm(request.location!, pos.location);
    final locale = Localizations.localeOf(context).toString();
    return Column(
      key: const Key('live-tracking'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
          child: SizedBox(
            height: 200,
            child: ref.watch(trackingMapBuilderProvider)(
              request.location,
              pos.location,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          [
            if (km != null)
              l10n.artisanDistance(NumberFormat('0.0', locale).format(km)),
            l10n.positionUpdated(minutes),
          ].join(' · '),
          style: text.bodySmall,
        ),
      ],
    );
  }
}
