/// Largeurs d'une colonne de tableau, **remplissage de case inclus** :
/// [min] = plus petite largeur où le contenu reste lisible, [pref] = largeur du
/// contenu sans retour à la ligne (R2.42b).
typedef LargeurColonne = ({double min, double pref});

/// Résultat de [repartirColonnes] : une largeur par colonne et le drapeau
/// [defilement] (le tableau, large de Σ[largeurs], dépasse la place offerte).
typedef RepartitionColonnes = ({List<double> largeurs, bool defilement});

/// Répartit la largeur [largeur] (*L*) entre les colonnes d'un tableau
/// (R2.42c, design §9.6.2). Dart pur : réutilisée par l'éditeur, la
/// réalisation et — à terme — le PDF (#9).
///
/// Trois régimes, **continus** en *L* (aucun saut aux frontières) :
///
/// 1. **Σpref ≤ L** : `pref + surplus × pref / Σpref` ; le tableau occupe *L*.
/// 2. **Σmin ≤ L < Σpref** : `min + (L − Σmin) × (pref − min) / Σ(pref − min)` ;
///    le tableau occupe *L*, aucune colonne n'est sous son minimum.
/// 3. **Σmin > L** : chaque colonne vaut `min`, le tableau mesure Σmin et
///    [defilement] est vrai.
///
/// Garde-fous : une mesure négative ou non finie vaut 0 ; `pref` est relevée à
/// `min` si elle lui est inférieure ; si Σpref est nulle (régime 1), *L* est
/// réparti également ; si Σ(pref − min) est nulle (régime 2, uniquement par
/// erreur d'arrondi), le surplus est réparti également ; une largeur
/// disponible non finie ou négative est traitée comme le régime 3.
RepartitionColonnes repartirColonnes(
    List<LargeurColonne> colonnes, double largeur) {
  if (colonnes.isEmpty) return (largeurs: const [], defilement: false);

  double sain(double v) => v.isFinite && v > 0 ? v : 0;
  final mins = [for (final c in colonnes) sain(c.min)];
  final prefs = [
    for (var i = 0; i < colonnes.length; i++)
      sain(colonnes[i].pref) < mins[i] ? mins[i] : sain(colonnes[i].pref),
  ];
  final sMin = mins.fold<double>(0, (a, b) => a + b);
  final sPref = prefs.fold<double>(0, (a, b) => a + b);
  final n = colonnes.length;

  // Régime 3 : pas assez de place (ou largeur inexploitable).
  if (!largeur.isFinite || largeur < sMin) {
    return (largeurs: List.unmodifiable(mins), defilement: true);
  }

  // Régime 1 : tout le contenu tient sans retour à la ligne.
  if (largeur >= sPref) {
    final surplus = largeur - sPref;
    final largeurs = sPref > 0
        ? [for (final p in prefs) p + surplus * p / sPref]
        : List<double>.filled(n, largeur / n);
    return (largeurs: List.unmodifiable(largeurs), defilement: false);
  }

  // Régime 2 : entre Σmin et Σpref, les contenus passent à la ligne.
  final surplus = largeur - sMin;
  final sEcart = sPref - sMin;
  final largeurs = [
    for (var i = 0; i < n; i++)
      mins[i] +
          (sEcart > 0
              ? surplus * (prefs[i] - mins[i]) / sEcart
              : surplus / n),
  ];
  return (largeurs: List.unmodifiable(largeurs), defilement: false);
}
