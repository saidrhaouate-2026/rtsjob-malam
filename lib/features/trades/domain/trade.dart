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
  locksmith('serrurerie', Icons.vpn_key_outlined);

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
      };
}
