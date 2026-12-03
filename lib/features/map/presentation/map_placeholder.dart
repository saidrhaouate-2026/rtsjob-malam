import 'package:material_ui/material_ui.dart';

import '../domain/nearby_artisan.dart';
import '../../requests/domain/service_request.dart';

/// Carte simplifiée (tests, démo web) : un fond et un point par artisan,
/// placés selon leur position relative.
Widget placeholderArtisanMap(
  GeoLocation center,
  List<NearbyArtisan> artisans,
  ValueChanged<NearbyArtisan> onSelect,
) => _PlaceholderMap(center: center, artisans: artisans, onSelect: onSelect);

class _PlaceholderMap extends StatelessWidget {
  const _PlaceholderMap({
    required this.center,
    required this.artisans,
    required this.onSelect,
  });

  final GeoLocation center;
  final List<NearbyArtisan> artisans;
  final ValueChanged<NearbyArtisan> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, box) {
        // ± 0,05° autour du centre ≈ ± 5 km.
        Offset at(GeoLocation p) => Offset(
          (box.maxWidth / 2 + (p.lng - center.lng) / 0.05 * box.maxWidth / 2)
              .clamp(12, box.maxWidth - 12),
          (box.maxHeight / 2 - (p.lat - center.lat) / 0.05 * box.maxHeight / 2)
              .clamp(12, box.maxHeight - 12),
        );
        return Container(
          key: const Key('map-placeholder'),
          color: colors.primary.withValues(alpha: 0.08),
          child: Stack(
            children: [
              Positioned(
                left: box.maxWidth / 2 - 8,
                top: box.maxHeight / 2 - 8,
                child: const Icon(Icons.my_location, size: 16),
              ),
              for (final a in artisans)
                Positioned(
                  left: at(a.location).dx - 14,
                  top: at(a.location).dy - 28,
                  child: GestureDetector(
                    onTap: () => onSelect(a),
                    child: Icon(
                      Icons.location_on,
                      color: colors.primary,
                      size: 28,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
