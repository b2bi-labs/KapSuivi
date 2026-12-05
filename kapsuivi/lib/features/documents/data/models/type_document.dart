/// Nature d'un document listé par le module Documents. Aujourd'hui, seul le
/// bilan existe ; les prescriptions d'exercice (Phase 4) s'y ajouteront.
///
/// Dart pur. Le [code] est la valeur écrite dans le JSON d'une requête
/// favorite : ne jamais le renommer.
enum TypeDocument {
  bilan('bilan', 'Bilan');

  const TypeDocument(this.code, this.libelle);

  final String code;
  final String libelle;

  /// Lecture tolérante : un code inconnu donne `null` (à ignorer).
  static TypeDocument? depuisCode(Object? code) {
    for (final t in values) {
      if (t.code == code) return t;
    }
    return null;
  }
}
