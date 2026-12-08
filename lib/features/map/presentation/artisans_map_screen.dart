import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/router/session_redirect.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../moderation/presentation/moderation_providers.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_providers.dart';
import '../../trades/domain/trade.dart';
import '../domain/nearby_artisan.dart';
import 'map_providers.dart';

/// Carte des artisans disponibles autour du client (positions arrondies).
class ArtisansMapScreen extends ConsumerStatefulWidget {
  const ArtisansMapScreen({super.key});

  /// Centre de Tanger, si la position du téléphone n'est pas disponible.
  static const tangier = GeoLocation(lat: 35.7595, lng: -5.8340);

  @override
  ConsumerState<ArtisansMapScreen> createState() => _ArtisansMapScreenState();
}

class _ArtisansMapScreenState extends ConsumerState<ArtisansMapScreen> {
  GeoLocation? _center;
  bool _fallback = false;
  Trade? _trade;
  String? _selected;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    try {
      final here = await ref.read(locationServiceProvider).currentPosition();
      if (mounted) setState(() => _center = here);
    } catch (_) {
      if (mounted) {
        setState(() {
          _center = ArtisansMapScreen.tangier;
          _fallback = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final center = _center;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.mapTitle)),
      body: center == null
          ? const Center(child: CircularProgressIndicator())
          : Builder(
              builder: (context) {
                final blocked = ref.watch(blockedIdsProvider);
                final all = [
                  for (final a
                      in ref.watch(nearbyArtisansProvider(center)).value ??
                          const <NearbyArtisan>[])
                    if (!blocked.contains(a.uid)) a,
                ];
                final found = NearbySearch.around(center, all, trade: _trade);
                final present = {for (final a in all) ...a.trades};
                return ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    SizedBox(
                      height: 320,
                      child: ref.watch(artisanMapBuilderProvider)(center, [
                        for (final e in found) e.$1,
                      ], (a) => setState(() => _selected = a.uid)),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                      child: Text(
                        _fallback ? l10n.mapFallbackCenter : l10n.mapApprox,
                        style: text.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          ChoiceChip(
                            key: const Key('map-filter-all'),
                            label: Text(l10n.mapAllTrades),
                            selected: _trade == null,
                            onSelected: (_) => setState(() => _trade = null),
                          ),
                          for (final t in Trade.values)
                            if (present.contains(t))
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 8,
                                ),
                                child: ChoiceChip(
                                  key: Key('map-filter-${t.id}'),
                                  avatar: Icon(t.icon, size: 16),
                                  label: Text(t.label(l10n)),
                                  selected: _trade == t,
                                  onSelected: (_) => setState(() => _trade = t),
                                ),
                              ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (found.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.mapEmpty,
                          key: const Key('map-empty'),
                          textAlign: TextAlign.center,
                          style: text.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      for (final (a, km) in found)
                        _ArtisanTile(
                          artisan: a,
                          km: km,
                          selected: a.uid == _selected,
                          onRequest: () => context.push(
                            AppRoutes.newRequest(
                              trade: (_trade ?? a.trades.firstOrNull)?.id,
                            ),
                          ),
                        ),
                  ],
                );
              },
            ),
    );
  }
}

class _ArtisanTile extends StatelessWidget {
  const _ArtisanTile({
    required this.artisan,
    required this.km,
    required this.selected,
    required this.onRequest,
  });

  final NearbyArtisan artisan;
  final double km;
  final bool selected;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final a = artisan;
    return Card(
      key: Key('map-artisan-${a.uid}'),
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius),
        side: BorderSide(
          color: selected ? colors.primary : colors.outline,
          width: selected ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: colors.primary.withValues(alpha: 0.12),
              child: Text(
                a.firstName.isEmpty ? '?' : a.firstName[0].toUpperCase(),
                style: text.titleMedium?.copyWith(color: colors.primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          a.firstName,
                          style: text.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (a.verified) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.verified, size: 18, color: colors.primary),
                      ],
                    ],
                  ),
                  Text(
                    tradesSummary([for (final t in a.trades) t.label(l10n)]),
                    key: Key('map-trades-${a.uid}'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (a.ratingCount > 0)
                        '★ ${l10n.ratingValue(NumberFormat('0.0', locale).format(a.rating), a.ratingCount)}',
                      l10n.jobsInPeriod(a.jobsCount),
                      '≈ ${l10n.distanceKm(NumberFormat('0.0', locale).format(km))}',
                    ].join(' · '),
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              key: Key('map-request-${a.uid}'),
              onPressed: onRequest,
              child: Text(l10n.mapRequest),
            ),
          ],
        ),
      ),
    );
  }
}

/// Métiers d'un artisan en une ligne courte : les 3 premiers, puis « +N ».
/// Ex. « Plomberie · Électricité · Peinture +13 ».
String tradesSummary(List<String> labels, {int max = 3}) {
  if (labels.length <= max) return labels.join(' · ');
  return '${labels.take(max).join(' · ')} +${labels.length - max}';
}
