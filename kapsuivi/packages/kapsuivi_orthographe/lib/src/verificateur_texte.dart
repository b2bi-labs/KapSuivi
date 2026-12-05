import 'dart:collection';

import 'hunspell_natif.dart';
import 'jetons.dart';

/// Un mot erroné dans un texte, avec ses suggestions (peut être vide, voir
/// [VerificateurTexte.verifier]).
class MotErrone {
  const MotErrone(this.debut, this.fin, this.suggestions);

  final int debut;
  final int fin;
  final List<String> suggestions;

  @override
  String toString() => 'MotErrone($debut, $fin, $suggestions)';
}

/// Vérifie un texte entier avec un [Dictionnaire].
///
/// Le calcul des suggestions est coûteux (de l'ordre de 100 ms par mot sur un
/// PC) alors que la vérification d'un mot est quasi instantanée. [verifier]
/// calcule donc les suggestions dans la limite d'un budget de temps ; les mots
/// restants sont renvoyés sans suggestion, puis complétés par
/// [completerCache] (utilisables à la vérification suivante).
class VerificateurTexte {
  VerificateurTexte(
    this._dico, {
    this.budgetSuggestions = const Duration(milliseconds: 400),
    this.maxSuggestions = 5,
    this.tailleCache = 500,
    this.formesCombinantes = const {},
  });

  final Dictionnaire _dico;
  final Duration budgetSuggestions;
  final int maxSuggestions;
  final int tailleCache;

  /// Préfixes anatomiques qui forment des mots composés avec un trait d'union
  /// (« ilio », « sacro », « coraco »...), en minuscules. Un composé dont tous
  /// les éléments sauf le dernier sont de ces préfixes, et dont le dernier est un
  /// mot correct, est accepté : « ilio-lombaire », « thoraco-lombaire ».
  final Set<String> formesCombinantes;

  /// Mot → suggestions déjà calculées (ordre d'insertion = ancienneté).
  final LinkedHashMap<String, List<String>> _cache =
      LinkedHashMap<String, List<String>>();
  final LinkedHashSet<String> _enAttente = LinkedHashSet<String>();

  /// Mots erronés de [texte].
  List<MotErrone> verifier(String texte) {
    final chrono = Stopwatch()..start();
    final resultat = <MotErrone>[];
    for (final j in extraireJetons(texte)) {
      if (!doitEtreVerifie(texte, j)) continue;
      var mot = j.texte;
      var debut = j.debut;
      if (_accepte(mot)) continue;

      // « l'épaule » : si le mot entier est inconnu, on juge le mot qui suit
      // l'élision, et c'est lui seul qui sera souligné.
      final elision = longueurElision(mot);
      if (elision > 0) {
        mot = mot.substring(elision);
        debut += elision;
        if (_accepte(mot)) continue;
      }

      var suggestions = _cache[mot];
      if (suggestions == null) {
        if (chrono.elapsed < budgetSuggestions) {
          suggestions = _calculer(mot);
        } else {
          _enAttente.add(mot);
          suggestions = const [];
        }
      }
      resultat.add(MotErrone(debut, debut + mot.length, suggestions));
    }
    return resultat;
  }

  bool _accepte(String mot) => _dico.valide(mot) || _composeAdmis(mot);

  bool _composeAdmis(String mot) {
    if (formesCombinantes.isEmpty) return false;
    final parts = mot.split('-');
    if (parts.length < 2) return false;
    for (var i = 0; i < parts.length - 1; i++) {
      if (!formesCombinantes.contains(parts[i].toLowerCase())) return false;
    }
    final dernier = parts.last;
    return dernier.isNotEmpty && _dico.valide(dernier);
  }

  /// Nombre de mots dont les suggestions restent à calculer.
  int get enAttente => _enAttente.length;

  /// Calcule les suggestions d'un mot en attente. Renvoie `false` quand il n'y
  /// en a plus. Conçu pour être appelé mot par mot, en laissant la boucle
  /// d'événements respirer entre deux appels.
  bool completerUnMot() {
    if (_enAttente.isEmpty) return false;
    final mot = _enAttente.first;
    _enAttente.remove(mot);
    if (!_cache.containsKey(mot)) _calculer(mot);
    return _enAttente.isNotEmpty;
  }

  /// « lépaule » -> « l'épaule » : apostrophe d'élision oubliée.
  String? _elisionOubliee(String mot) {
    for (final prefixe in const ['qu', 'l', 'd', 'j', 'm', 't', 's', 'n', 'c']) {
      if (mot.length > prefixe.length + 1 &&
          mot.toLowerCase().startsWith(prefixe)) {
        final candidat =
            "${mot.substring(0, prefixe.length)}'${mot.substring(prefixe.length)}";
        if (_dico.valide(candidat)) return candidat;
      }
    }
    return null;
  }

  static const Map<String, List<String>> _accentsE = {
    'e': ['e', 'é', 'è', 'ê'],
    'E': ['E', 'É', 'È', 'Ê'],
  };
  static const Map<String, List<String>> _accentsTous = {
    'e': ['e', 'é', 'è', 'ê'],
    'E': ['E', 'É', 'È', 'Ê'],
    'a': ['a', 'à', 'â'],
    'A': ['A', 'À', 'Â'],
    'i': ['i', 'î', 'ï'],
    'o': ['o', 'ô'],
    'u': ['u', 'ù', 'û'],
    'c': ['c', 'ç'],
  };

  /// « reeducation » -> « rééducation » : essaie les accents sur les lettres
  /// d'un mot qui n'en porte aucun, d'abord sur les « e » seuls (cas le plus
  /// courant), puis sur toutes les voyelles. Renvoie au plus 3 mots exacts.
  List<String> _accentsRestaures(String mot) {
    if (mot.runes.any((r) => r > 0x7F)) return const [];
    final trouves = <String>[];
    for (final (table, plafond) in [(_accentsE, 4096), (_accentsTous, 30000)]) {
      final lettres = mot.split('');
      final options = [for (final l in lettres) table[l] ?? [l]];
      var combinaisons = 1;
      for (final o in options) {
        combinaisons *= o.length;
        if (combinaisons > plafond) break;
      }
      if (combinaisons <= 1 || combinaisons > plafond) continue;
      for (var n = 0; n < combinaisons && trouves.length < 3; n++) {
        var reste = n;
        final b = StringBuffer();
        for (var i = 0; i < lettres.length; i++) {
          final k = options[i].length;
          b.write(options[i][reste % k]);
          reste ~/= k;
        }
        final candidat = b.toString();
        if (candidat != mot && _dico.valide(candidat)) trouves.add(candidat);
      }
      if (trouves.isNotEmpty) break;
    }
    return trouves;
  }
  /// Abandonne le calcul des suggestions en attente.
  void viderAttente() => _enAttente.clear();

  List<String> _calculer(String mot) {
    // Les fautes les plus fréquentes au clavier d'abord (accents oubliés,
    // apostrophe oubliée) : ce sont des mots exacts du dictionnaire, alors que
    // les suggestions de Hunspell sont des approximations.
    final candidats = <String>[];
    void ajouter(String s) {
      if (s != mot && !candidats.contains(s)) candidats.add(s);
    }

    _accentsRestaures(mot).forEach(ajouter);
    final elision = _elisionOubliee(mot);
    if (elision != null) ajouter(elision);
    _dico.suggere(mot, max: maxSuggestions).forEach(ajouter);

    final liste = candidats.take(maxSuggestions).toList(growable: false);
    _cache[mot] = liste;
    if (_cache.length > tailleCache) {
      _cache.remove(_cache.keys.first);
    }
    return liste;
  }
}

/// Charge une liste de termes d'appoint dans [dico].
///
/// Format : un terme par ligne, `terme` ou `terme<TAB>exemple` (le terme prend
/// les règles de flexion de l'exemple, déjà connu du dictionnaire). Les lignes
/// vides et celles qui commencent par `#` sont ignorées. Renvoie le nombre de
/// termes ajoutés.
int chargerTermesAppoint(Dictionnaire dico, String contenu) {
  var n = 0;
  for (final brut in contenu.split('\n')) {
    final ligne = brut.trim();
    if (ligne.isEmpty || ligne.startsWith('#') || ligne.startsWith('@')) {
      continue;
    }
    final parts = ligne.split('\t');
    final terme = parts[0].trim();
    if (terme.isEmpty) continue;
    final exemple = parts.length > 1 ? parts[1].trim() : null;
    dico.ajouter(terme, exemple: exemple);
    n++;
  }
  return n;
}

/// Préfixes combinants déclarés dans la liste d'appoint, par des lignes
/// `@combinantes ilio sacro coraco ...` (séparés par des espaces).
Set<String> lireFormesCombinantes(String contenu) {
  final formes = <String>{};
  for (final brut in contenu.split('\n')) {
    final ligne = brut.trim();
    if (!ligne.startsWith('@combinantes')) continue;
    for (final f in ligne.substring('@combinantes'.length).split(RegExp(r'\s+'))) {
      if (f.isNotEmpty) formes.add(f.toLowerCase());
    }
  }
  return formes;
}
