import 'trade.dart';

/// Recherche : on tape un besoin (« fuite », « prise », « clim », « زليج »…)
/// et on retrouve le bon métier. Mots en français, en arabe et en darija.
abstract final class TradeSearch {
  static const keywords = <Trade, List<String>>{
    Trade.plumbing: [
      'plomb',
      'fuite',
      'robinet',
      'eau',
      'tuyau',
      'wc',
      'toilette',
      'chasse',
      'chauffe-eau',
      'chauffe eau',
      'evier',
      'lavabo',
      'douche',
      'canalisation',
      'bouche',
      'debouch',
      'سباك',
      'ترصيص',
      'بلومبي',
      'ماء',
      'روبيني',
      'تسرب',
      'طواليط',
    ],
    Trade.electricity: [
      'electri',
      'prise',
      'courant',
      'lumiere',
      'lampe',
      'ampoule',
      'disjoncteur',
      'fil',
      'cable',
      'tableau',
      'interrupteur',
      'compteur',
      'court-circuit',
      'كهرباء',
      'كهربائي',
      'ضو',
      'بريز',
      'تريسيان',
    ],
    Trade.painting: [
      'peint',
      'mur',
      'plafond',
      'facade',
      'enduit',
      'صباغة',
      'صباغ',
      'دهان',
    ],
    Trade.carpentry: [
      'menuis',
      'bois',
      'porte',
      'placard',
      'armoire',
      'meuble',
      'cuisine',
      'etagere',
      'نجار',
      'نجارة',
      'خشب',
      'باب',
      'دولاب',
    ],
    Trade.airConditioning: [
      'clim',
      'froid',
      'chauffage',
      'climatiseur',
      'pompe a chaleur',
      'كليماتيزور',
      'تكييف',
      'مكيف',
      'كليم',
    ],
    Trade.locksmith: [
      'serrur',
      'cle',
      'verrou',
      'porte bloquee',
      'cylindre',
      'cadenas',
      'قفل',
      'ساروت',
      'مفتاح',
    ],
    Trade.masonry: [
      'macon',
      'beton',
      'ciment',
      'brique',
      'construction',
      'mur',
      'fissure',
      'بناء',
      'بني',
      'إسمنت',
      'سيما',
      'ياجور',
    ],
    Trade.tiling: [
      'carrel',
      'carreau',
      'zellige',
      'faience',
      'sol',
      'زليج',
      'بلاط',
      'زلايجي',
    ],
    Trade.plaster: [
      'platre',
      'gebs',
      'faux plafond',
      'staff',
      'corniche',
      'جبس',
      'جبص',
    ],
    Trade.aluminium: [
      'alumin',
      'fenetre',
      'vitre',
      'verre',
      'baie',
      'miroir',
      'ألمنيوم',
      'زجاج',
      'شرجم',
      'لومينيوم',
    ],
    Trade.ironwork: [
      'fer',
      'soud',
      'portail',
      'grille',
      'rampe',
      'ferronn',
      'حداد',
      'حديد',
      'لحام',
      'سودور',
    ],
    Trade.waterproofing: [
      'etanch',
      'infiltration',
      'humidite',
      'toit',
      'terrasse',
      'fuite toit',
      'عزل',
      'رطوبة',
      'سطح',
      'تسرب',
    ],
    Trade.appliances: [
      'machine a laver',
      'lave-linge',
      'frigo',
      'refrigerateur',
      'four',
      'lave-vaisselle',
      'congelateur',
      'electromenager',
      'ثلاجة',
      'فريجيدير',
      'ماشينا',
      'غسالة',
      'فرن',
    ],
    Trade.gardening: [
      'jardin',
      'gazon',
      'arbre',
      'taille',
      'plante',
      'pelouse',
      'حديقة',
      'جردة',
      'جنان',
      'عشب',
    ],
    Trade.cleaning: [
      'menage',
      'nettoy',
      'proprete',
      'femme de menage',
      'vitres',
      'تنظيف',
      'نظافة',
      'خدامة',
    ],
    Trade.moving: [
      'demenag',
      'transport',
      'camion',
      'carton',
      'رحيل',
      'نقل',
      'تراسبور',
    ],
  };

  static String _plain(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[àâä]'), 'a')
      .replaceAll(RegExp('[îï]'), 'i')
      .replaceAll(RegExp('[ôö]'), 'o')
      .replaceAll(RegExp('[ùûü]'), 'u')
      .replaceAll('ç', 'c')
      .trim();

  /// Métiers qui correspondent au texte, du plus pertinent au moins.
  /// [labels] : noms affichés des métiers (dans la langue de l'écran).
  static List<Trade> search(String query, Map<Trade, String> labels) {
    final q = _plain(query);
    if (q.length < 2) return const [];
    final words = q.split(RegExp(r'\s+')).where((w) => w.length >= 2);
    final scores = <Trade, int>{};
    for (final t in Trade.values) {
      var score = 0;
      final label = _plain(labels[t] ?? '');
      if (label.contains(q)) score += 5;
      for (final k in keywords[t]!) {
        final key = _plain(k);
        if (q.contains(key)) score += 3;
        for (final w in words) {
          if (key.startsWith(w) || w.startsWith(key)) score += 2;
        }
      }
      if (score > 0) scores[t] = score;
    }
    final out = scores.keys.toList()
      ..sort((a, b) => scores[b]!.compareTo(scores[a]!));
    return out.take(4).toList();
  }
}
