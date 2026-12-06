/// Indicateur d'anniversaire de la carte « Rappel patient » (spec `memo-suivi`,
/// R4 et design §4.1). Dart pur.
class IndicateurAnniversaire {
  const IndicateurAnniversaire({required this.jours, required this.passe});

  /// Nombre de jours entre l'anniversaire et aujourd'hui (0 = aujourd'hui).
  final int jours;

  /// Vrai si l'anniversaire est passé (« il y a x jours »), faux s'il est à
  /// venir ou aujourd'hui.
  final bool passe;

  /// « aujourd'hui », « dans 3 jours », « il y a 1 jour ».
  String get libelle {
    if (jours == 0) return 'aujourd\'hui';
    final unite = jours == 1 ? 'jour' : 'jours';
    return passe ? 'il y a $jours $unite' : 'dans $jours $unite';
  }

  @override
  bool operator ==(Object other) =>
      other is IndicateurAnniversaire &&
      other.jours == jours &&
      other.passe == passe;

  @override
  int get hashCode => Object.hash(jours, passe);

  @override
  String toString() => 'IndicateurAnniversaire($libelle)';
}

/// Fenêtre d'affichage de part et d'autre de l'anniversaire, en jours (R4.2).
const int fenetreAnniversaireJours = 7;

/// Indicateur d'anniversaire du patient né le [dateNaissance], vu depuis
/// [aujourdhui] ; null hors de la fenêtre de ±[fenetreAnniversaireJours] jours
/// (bornes incluses, R4.3). Seuls le jour, le mois et l'année comptent.
///
/// Le 29 février est fêté le **1er mars** les années non bissextiles. Le calcul
/// se fait en dates civiles UTC : un changement d'heure ne décale pas un jour.
IndicateurAnniversaire? indicateurAnniversaire(
    DateTime dateNaissance, DateTime aujourdhui) {
  final jour = DateTime.utc(aujourdhui.year, aujourdhui.month, aujourdhui.day);

  DateTime occurrence(int annee) {
    final bissextile =
        (annee % 4 == 0 && annee % 100 != 0) || annee % 400 == 0;
    if (dateNaissance.month == 2 && dateNaissance.day == 29 && !bissextile) {
      return DateTime.utc(annee, 3, 1);
    }
    return DateTime.utc(annee, dateNaissance.month, dateNaissance.day);
  }

  // Anniversaire le plus proche à venir (aujourd'hui compris) et le plus récent
  // passé : on essaie les années voisines.
  DateTime? prochain;
  DateTime? precedent;
  for (final annee in [jour.year - 1, jour.year, jour.year + 1]) {
    final o = occurrence(annee);
    if (!o.isBefore(jour) && (prochain == null || o.isBefore(prochain))) {
      prochain = o;
    }
    if (!o.isAfter(jour) && (precedent == null || o.isAfter(precedent))) {
      precedent = o;
    }
  }

  final avant = prochain!.difference(jour).inDays;
  if (avant <= fenetreAnniversaireJours) {
    return IndicateurAnniversaire(jours: avant, passe: false);
  }
  final apres = jour.difference(precedent!).inDays;
  if (apres <= fenetreAnniversaireJours) {
    return IndicateurAnniversaire(jours: apres, passe: true);
  }
  return null;
}
