/// Villes proposées dans le profil. [id] est la valeur enregistrée dans
/// Firestore (`users.city`) : ne pas la modifier (la liste est recopiée dans
/// firestore.rules).
///
/// La mise en relation se fait par distance GPS : la ville sert seulement à
/// l'affichage et aux statistiques.
class MoroccanCity {
  const MoroccanCity(this.id, this.ar);

  final String id;
  final String ar;

  String label(String languageCode) => languageCode == 'ar' ? ar : id;

  static const all = [
    MoroccanCity('Tanger', 'طنجة'),
    MoroccanCity('Casablanca', 'الدار البيضاء'),
    MoroccanCity('Rabat', 'الرباط'),
    MoroccanCity('Salé', 'سلا'),
    MoroccanCity('Témara', 'تمارة'),
    MoroccanCity('Kénitra', 'القنيطرة'),
    MoroccanCity('Mohammédia', 'المحمدية'),
    MoroccanCity('Fès', 'فاس'),
    MoroccanCity('Meknès', 'مكناس'),
    MoroccanCity('Marrakech', 'مراكش'),
    MoroccanCity('Agadir', 'أكادير'),
    MoroccanCity('Oujda', 'وجدة'),
    MoroccanCity('Tétouan', 'تطوان'),
    MoroccanCity('Martil', 'مرتيل'),
    MoroccanCity('M\'diq', 'المضيق'),
    MoroccanCity('Fnideq', 'الفنيدق'),
    MoroccanCity('Asilah', 'أصيلة'),
    MoroccanCity('Larache', 'العرائش'),
    MoroccanCity('Ksar El Kébir', 'القصر الكبير'),
    MoroccanCity('Al Hoceïma', 'الحسيمة'),
    MoroccanCity('Nador', 'الناظور'),
    MoroccanCity('Berkane', 'بركان'),
    MoroccanCity('Taza', 'تازة'),
    MoroccanCity('El Jadida', 'الجديدة'),
    MoroccanCity('Safi', 'آسفي'),
    MoroccanCity('Essaouira', 'الصويرة'),
    MoroccanCity('Settat', 'سطات'),
    MoroccanCity('Khouribga', 'خريبكة'),
    MoroccanCity('Béni Mellal', 'بني ملال'),
    MoroccanCity('Khémisset', 'الخميسات'),
    MoroccanCity('Errachidia', 'الرشيدية'),
    MoroccanCity('Ouarzazate', 'ورزازات'),
    MoroccanCity('Guelmim', 'كلميم'),
    MoroccanCity('Laâyoune', 'العيون'),
    MoroccanCity('Dakhla', 'الداخلة'),
  ];

  static MoroccanCity? fromId(String? id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }
}
