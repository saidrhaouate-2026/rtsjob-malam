import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';

/// Métiers proposés. [id] est la valeur enregistrée dans Firestore
/// (`artisans.trades`, `requests.trade`) : ne pas la modifier.
enum Trade {
  plumbing('plomberie', Icons.plumbing),
  electricity('electricite', Icons.electrical_services),
  painting('peinture', Icons.format_paint_outlined),
  carpentry('menuiserie', Icons.carpenter),
  airConditioning('climatisation', Icons.ac_unit),
  locksmith('serrurerie', Icons.vpn_key_outlined),
  masonry('maconnerie', Icons.foundation),
  tiling('carrelage', Icons.grid_on),
  plaster('platre', Icons.architecture),
  aluminium('aluminium', Icons.window_outlined),
  ironwork('ferronnerie', Icons.construction),
  waterproofing('etancheite', Icons.water_drop_outlined),
  appliances('electromenager', Icons.kitchen_outlined),
  gardening('jardinage', Icons.yard_outlined),
  cleaning('menage', Icons.cleaning_services_outlined),
  moving('demenagement', Icons.local_shipping_outlined);

  /// Métiers affichés en grandes tuiles sur l'accueil du client.
  static const featured = [
    plumbing,
    electricity,
    painting,
    carpentry,
    airConditioning,
    locksmith,
  ];

  const Trade(this.id, this.icon);

  final String id;
  final IconData icon;

  /// Retrouve un métier depuis sa valeur Firestore (null si inconnue).
  static Trade? fromId(String? id) {
    for (final t in values) {
      if (t.id == id) return t;
    }
    return null;
  }

  String label(AppLocalizations l10n) => switch (this) {
    Trade.plumbing => l10n.tradePlumbing,
    Trade.electricity => l10n.tradeElectricity,
    Trade.painting => l10n.tradePainting,
    Trade.carpentry => l10n.tradeCarpentry,
    Trade.airConditioning => l10n.tradeAirConditioning,
    Trade.locksmith => l10n.tradeLocksmith,
    Trade.masonry => l10n.tradeMasonry,
    Trade.tiling => l10n.tradeTiling,
    Trade.plaster => l10n.tradePlaster,
    Trade.aluminium => l10n.tradeAluminium,
    Trade.ironwork => l10n.tradeIronwork,
    Trade.waterproofing => l10n.tradeWaterproofing,
    Trade.appliances => l10n.tradeAppliances,
    Trade.gardening => l10n.tradeGardening,
    Trade.cleaning => l10n.tradeCleaning,
    Trade.moving => l10n.tradeMoving,
  };
}
