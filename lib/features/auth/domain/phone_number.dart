/// Numéros de téléphone marocains (CLAUDE.md : format +212).
abstract final class MoroccanPhone {
  static const countryCode = '+212';

  /// Transforme ce que tape l'utilisateur en numéro international `+2126XXXXXXXX`.
  ///
  /// Accepte : `0612345678`, `612345678`, `06 12 34 56 78`, `+212612345678`,
  /// `00212612345678`, `+212 (0)6…`. Seuls les mobiles (06 et 07) sont acceptés,
  /// car il faut pouvoir recevoir un SMS. Renvoie `null` si le numéro est invalide.
  static String? normalize(String input) {
    var digits = input.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.startsWith('+')) {
      digits = digits.substring(1);
    } else if (digits.startsWith('00')) {
      digits = digits.substring(2);
    }
    if (digits.contains('+')) return null;

    if (digits.startsWith('212')) {
      digits = digits.substring(3);
      if (digits.startsWith('0')) digits = digits.substring(1); // +212 (0)6…
    } else if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }

    if (!RegExp(r'^[67][0-9]{8}$').hasMatch(digits)) return null;
    return '$countryCode$digits';
  }

  /// `+212612345678` → `+212 6 12 34 56 78` (affichage).
  static String format(String e164) {
    if (!e164.startsWith(countryCode) || e164.length != 13) return e164;
    final n = e164.substring(4);
    return '$countryCode ${n[0]} ${n.substring(1, 3)} ${n.substring(3, 5)} '
        '${n.substring(5, 7)} ${n.substring(7, 9)}';
  }
}
