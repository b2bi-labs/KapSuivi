// Logique pure du banc d'essai de la dérivation du PIN (spec securite-cles,
// tâche 2.1) : médiane, règle de décision. Testable sans appareil.

/// Mesure native d'un nombre d'itérations.
class MesureKdf {
  const MesureKdf(this.iterations, this.natifMs);

  final int iterations;

  /// Médiane des durées natives, en millisecondes.
  final double natifMs;
}

/// Médiane d'une liste non vide.
double mediane(List<double> valeurs) {
  if (valeurs.isEmpty) throw ArgumentError('Aucune valeur.');
  final t = [...valeurs]..sort();
  final m = t.length ~/ 2;
  return t.length.isOdd ? t[m] : (t[m - 1] + t[m]) / 2;
}

/// Plus grand nombre d'itérations dont la durée native ne dépasse pas
/// [seuilMs], ou `null` si aucune mesure ne convient.
int? iterationsRetenues(List<MesureKdf> mesures, {double seuilMs = 1000}) {
  int? retenu;
  for (final m in mesures) {
    if (m.natifMs <= seuilMs && (retenu == null || m.iterations > retenu)) {
      retenu = m.iterations;
    }
  }
  return retenu;
}

/// Nombre d'itérations **retenu** pour l'application (spec `securite-cles`,
/// décision du 3 décembre 2026) : fixe, mesuré à environ 1 s sur la Galaxy Tab
/// S5e SM-T720 (la tablette cible, la plus lente des plateformes).
const iterationsRetenuesApplication = 250000;

/// Verdict en clair : les [minimum] itérations (par défaut celles retenues pour
/// l'application) tiennent-elles en [seuilMs] ou moins sur cet appareil ?
String verdict(
  List<MesureKdf> mesures, {
  double seuilMs = 1000,
  int minimum = iterationsRetenuesApplication,
}) {
  final retenu = iterationsRetenues(mesures, seuilMs: seuilMs);
  if (retenu == null || retenu < minimum) {
    return 'À REVOIR : $minimum itérations ne tiennent pas en '
        '${seuilMs.toStringAsFixed(0)} ms sur cet appareil. '
        'Revoir la décision avant la livraison des clés.';
  }
  return 'OK : $minimum itérations tiennent en '
      '${seuilMs.toStringAsFixed(0)} ms ou moins sur cet appareil '
      '(jusqu\'à $retenu itérations dans la limite).';
}
