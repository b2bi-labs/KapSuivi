/// Fil de l'onglet Suivi : notes envoyées et événements reçus, fusionnés et
/// triés (spec `suivi`, design §3.2). Dart pur, sans Flutter.
sealed class ItemFil {
  const ItemFil();

  /// Date d'affichage et de tri.
  DateTime get date;

  /// Identifiant stable dans le fil (`note:<uuid>`, `bilan:<uuid>`,
  /// `valeur:<uuid>`) : clé de liste, et dernier critère de tri.
  String get cle;
}

/// Note envoyée par le kiné : texte et/ou une photo (R4).
class NoteFil extends ItemFil {
  const NoteFil({
    required this.uuid,
    required this.date,
    this.texte,
    this.photoId,
    this.ordre = 0,
  });

  final String uuid;

  /// Ordre d'écriture (clé locale croissante) : départage des notes envoyées
  /// dans la même seconde (la base garde les dates à la seconde).
  final int ordre;

  @override
  final DateTime date;

  /// Texte libre ; null pour une photo seule.
  final String? texte;

  /// Identifiant du média chiffré ; null s'il n'y a pas de photo.
  final String? photoId;

  @override
  String get cle => 'note:$uuid';
}

/// Message reçu, généré par le système : jamais modifiable ni supprimable
/// (R3.3).
sealed class Evenement extends ItemFil {
  const Evenement();
}

/// Un bilan a été créé dans le traitement.
class EvenementBilan extends Evenement {
  const EvenementBilan({
    required this.bilanUuid,
    required this.titre,
    required this.date,
  });

  final String bilanUuid;
  final String titre;

  @override
  final DateTime date;

  @override
  String get cle => 'bilan:$bilanUuid';
}

/// Une valeur d'un champ **suivi** a été saisie dans un bilan.
class EvenementMesure extends Evenement {
  const EvenementMesure({
    required this.valeurUuid,
    required this.bilanUuid,
    required this.ligneeUuid,
    required this.libelle,
    required this.resume,
    required this.date,
  });

  /// Ligne `bilan_valeurs` : un événement par ligne, à sa première saisie.
  final String valeurUuid;
  final String bilanUuid;

  /// Lignée du champ : positionne le panneau des courbes (R3.4).
  final String ligneeUuid;
  final String libelle;

  /// Valeur lisible (« 6 mm »).
  final String resume;

  @override
  final DateTime date;

  @override
  String get cle => 'valeur:$valeurUuid';
}

/// Jour civil (heure ignorée) en UTC : la différence de deux jours est exacte
/// même à travers un changement d'heure.
DateTime _jourCivil(DateTime d) {
  final l = d.toLocal();
  return DateTime.utc(l.year, l.month, l.day);
}

/// Deux dates tombent-elles le même jour civil local ?
bool memeJourCivil(DateTime a, DateTime b) => _jourCivil(a) == _jourCivil(b);

/// Libellé **humanisé** d'un jour, suivi de la date entre parenthèses :
/// « Aujourd'hui (06/12/2026) », « Hier (05/12/2026) », « Il y a 3 jours
/// (03/12/2026) ». Un jour futur n'a pas de formule : la date seule.
String libelleJour(DateTime date, DateTime maintenant) {
  final jour = _jourCivil(date);
  final ecart = _jourCivil(maintenant).difference(jour).inDays;
  String deux(int n) => n.toString().padLeft(2, '0');
  final l = date.toLocal();
  final complete = '${deux(l.day)}/${deux(l.month)}/${l.year}';
  if (ecart < 0) return complete;
  final humain = switch (ecart) {
    0 => 'Aujourd\'hui',
    1 => 'Hier',
    _ => 'Il y a $ecart jours',
  };
  return '$humain ($complete)';
}

/// Fusionne [notes] et [evenements] : date **croissante** (le plus récent en
/// bas) ; à date égale, l'événement avant la note, pour qu'une note envoyée
/// juste après un bilan reste en dessous ; puis la clé, pour un ordre stable.
List<ItemFil> fusionnerFil(
    Iterable<NoteFil> notes, Iterable<Evenement> evenements) {
  final tous = <ItemFil>[...evenements, ...notes];
  tous.sort((a, b) {
    final d = a.date.compareTo(b.date);
    if (d != 0) return d;
    final rangA = a is Evenement ? 0 : 1;
    final rangB = b is Evenement ? 0 : 1;
    if (rangA != rangB) return rangA - rangB;
    if (a is NoteFil && b is NoteFil && a.ordre != b.ordre) {
      return a.ordre.compareTo(b.ordre);
    }
    return a.cle.compareTo(b.cle);
  });
  return tous;
}

/// Notes du **dernier jour** (date civile locale) qui en contient au moins une,
/// dans l'ordre chronologique ; vide s'il n'y a aucune note (carte Suivi du
/// Mémo, `memo-suivi` R7.1). Les événements n'y figurent pas.
List<NoteFil> notesDuDernierJour(Iterable<NoteFil> notes) {
  if (notes.isEmpty) return const [];
  final derniere = notes.reduce((a, b) => a.date.isAfter(b.date) ? a : b).date;
  final liste = [
    for (final n in notes)
      if (memeJourCivil(n.date, derniere)) n,
  ]..sort((a, b) {
      final d = a.date.compareTo(b.date);
      if (d != 0) return d;
      return a.ordre != b.ordre
          ? a.ordre.compareTo(b.ordre)
          : a.cle.compareTo(b.cle);
    });
  return liste;
}
