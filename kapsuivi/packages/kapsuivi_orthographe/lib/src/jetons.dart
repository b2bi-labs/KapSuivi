/// Un mot repéré dans un texte (positions en unités UTF-16, comme `TextRange`).
class Jeton {
  const Jeton(this.debut, this.fin, this.texte);

  final int debut;
  final int fin;
  final String texte;

  @override
  String toString() => 'Jeton($debut, $fin, $texte)';
}

// Lettres (avec marques combinantes) et chiffres, reliés par apostrophe
// droite ou typographique et par trait d'union : « l'épaule », « supra-épineux ».
final RegExp _mot = RegExp(
  r"[\p{L}\p{M}\p{N}]+(?:['’\-][\p{L}\p{M}\p{N}]+)*",
  unicode: true,
);
final RegExp _chiffre = RegExp(r'\p{N}', unicode: true);

/// Préfixes d'élision : « l'», « d'», « qu'»... Le mot qui suit est vérifié seul.
const Set<String> _elisions = {
  'l', 'd', 'j', 'm', 't', 's', 'n', 'c', 'qu', 'jusqu', 'lorsqu', 'puisqu',
  'quoiqu',
};

/// Tous les mots du [texte], dans l'ordre.
List<Jeton> extraireJetons(String texte) => [
      for (final m in _mot.allMatches(texte)) Jeton(m.start, m.end, m[0]!),
    ];

/// `true` si le mot doit être soumis au dictionnaire.
///
/// Sont ignorés : mots avec chiffres (« L5-S1 », « 90° »), lettres seules,
/// mots entièrement en majuscules (sigles : EVA, GMFCS) et mots faisant partie
/// d'une adresse (courriel, lien).
bool doitEtreVerifie(String texte, Jeton j) {
  final mot = j.texte;
  if (mot.length < 2) return false;
  if (_chiffre.hasMatch(mot)) return false;
  if (mot == mot.toUpperCase() && mot != mot.toLowerCase()) return false;
  return !_dansAdresse(texte, j);
}

/// Le mot appartient à un groupe sans espace qui contient `@`, `://` ou
/// commence par `www.`.
bool _dansAdresse(String texte, Jeton j) {
  var a = j.debut;
  while (a > 0 && !_estEspace(texte.codeUnitAt(a - 1))) {
    a--;
  }
  var b = j.fin;
  while (b < texte.length && !_estEspace(texte.codeUnitAt(b))) {
    b++;
  }
  final groupe = texte.substring(a, b);
  return groupe.contains('@') ||
      groupe.contains('://') ||
      groupe.toLowerCase().startsWith('www.');
}

bool _estEspace(int c) =>
    c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D || c == 0xA0;

/// Si [mot] commence par une élision (« l'épaule »), renvoie la longueur du
/// préfixe, apostrophe comprise (2 pour « l' »), sinon 0.
int longueurElision(String mot) {
  final i = mot.indexOf(RegExp(r"['’]"));
  if (i <= 0 || i >= mot.length - 1) return 0;
  return _elisions.contains(mot.substring(0, i).toLowerCase()) ? i + 1 : 0;
}
